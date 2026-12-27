#include "BfInlineAsm.h"

#pragma warning(push)
#pragma warning(disable:4141)
#pragma warning(disable:4146)
#pragma warning(disable:4244)
#pragma warning(disable:4267)
#pragma warning(disable:4291)
#pragma warning(disable:4624)
#pragma warning(disable:4800)
#pragma warning(disable:4996)

#include "llvm/ADT/SmallString.h"
#include "llvm/ADT/StringRef.h"
#include "llvm/MC/MCAsmBackend.h"
#include "llvm/MC/MCAsmInfo.h"
#include "llvm/MC/MCCodeEmitter.h"
#include "llvm/MC/MCContext.h"
#include "llvm/MC/MCInst.h"
#include "llvm/MC/MCInstPrinter.h"
#include "llvm/MC/MCInstrInfo.h"
#include "llvm/MC/MCObjectFileInfo.h"
#include "llvm/MC/MCObjectWriter.h"
#include "llvm/MC/MCParser/MCAsmParser.h"
#include "llvm/MC/MCParser/MCTargetAsmParser.h"
#include "llvm/MC/MCRegisterInfo.h"
#include "llvm/MC/MCStreamer.h"
#include "llvm/MC/MCSubtargetInfo.h"
#include "llvm/MC/MCTargetOptions.h"
#include "llvm/MC/TargetRegistry.h"
#include "llvm/IR/InlineAsm.h"
#include "llvm/Support/MemoryBuffer.h"
#include "llvm/Support/SourceMgr.h"
#include "llvm/Support/TargetSelect.h"
#include "llvm/Support/raw_ostream.h"
#include "llvm/TargetParser/Triple.h"

#pragma warning(pop)

#include "BeefySysLib/util/HashSet.h"
#include "BeefySysLib/util/AllocDebug.h"

USING_NS_BF;

// The LLVM headers with the X86 definitions are private to LLVM and aren't available when we build against an installed LLVM, so
//  everything here goes through the target-independent interfaces and we recognize registers and register classes by name.

// From MCTargetDesc/X86BaseInfo.h - MCInst flags
#define X86_IP_HAS_REPEAT_NE 4
#define X86_IP_HAS_REPEAT 8

// An x86 memory reference is always base, scale, index, displacement, segment
#define X86_MEM_OPERANDS 5

//////////////////////////////////////////////////////////////////////////

const char* const Beefy::gBfAsmPrefixNames[] = { "lock", "rep", "repe", "repne", "repnz", "repz", NULL };
const char* const Beefy::gBfAsmSizeNames[] = { "byte", "dword", "fword", "mmword", "qword", "tbyte", "word", "xmmword", "ymmword", "zmmword", NULL };
const char* const Beefy::gBfAsmSegmentNames[] = { "cs", "ds", "es", "fs", "gs", "ss", NULL };
const char* const Beefy::gBfAsmClobberNames[] = { "callersaved", NULL };

// LLVM doesn't model everything these do to registers. This was compiled by going through all instructions that LLVM marks as having
//  unmodeled side effects. Privileged instructions that only affect the processor state aren't included.
static const char* const gUnknownEffectMnemonics[] =
{
	// Transfer control to code we can't see
	"syscall", "sysenter", "sysexit", "sysexitq", "sysret", "sysretq", "int", "into", "iret", "iretd", "iretq", "rsm", "uiret",
	"vmcall", "vmmcall", "vmgexit", "vmlaunch", "vmresume", "vmrun", "vmfunc", "tdcall", "tdcalls", "seamcall", "seamret", "seamops",
	"enclu", "encls", "enclv", "getsec", "eretu", "erets", "xbegin", "xabort", "skinit",
	// Restore register state from memory
	"fxrstor", "fxrstor64", "xrstor", "xrstor64", "xrstors", "xrstors64", "frstor", "fldenv", "ldtilecfg",
	// Repeat over a buffer without LLVM knowing about all of the registers which that updates
	"rdmsrlist", "wrmsrlist", "montmul", "xsha1", "xsha256", "xstore", "xstorerng", "xcryptcbc", "xcryptcfb", "xcryptctr", "xcryptecb",
	"xcryptofb",
	NULL
};

// Directives that emit data, the only ones that make sense inside of a function
static const char* const gDataDirectives[] =
{
	"_emit", ".byte", ".short", ".word", ".2byte", ".int", ".long", ".4byte", ".quad", ".8byte", NULL
};

static bool EqualsIgnoreCase(const StringView& lhs, const char* rhs)
{
	for (int i = 0; i < (int)lhs.mLength; i++)
	{
		if ((rhs[i] == 0) || (tolower((uint8)lhs[i]) != tolower((uint8)rhs[i])))
			return false;
	}
	return rhs[lhs.mLength] == 0;
}

static bool IsInNameList(const char* const* names, const StringView& name)
{
	for (int i = 0; names[i] != NULL; i++)
	{
		if (EqualsIgnoreCase(name, names[i]))
			return true;
	}
	return false;
}

bool Beefy::BfAsmIsPrefixName(const StringView& name)
{
	return IsInNameList(gBfAsmPrefixNames, name);
}

bool Beefy::BfAsmIsSizeName(const StringView& name)
{
	return IsInNameList(gBfAsmSizeNames, name);
}

bool Beefy::BfAsmIsPtrName(const StringView& name)
{
	return EqualsIgnoreCase(name, "ptr");
}

bool Beefy::BfAsmIsSegmentName(const StringView& name)
{
	return IsInNameList(gBfAsmSegmentNames, name);
}

bool Beefy::BfAsmIsCallerSavedName(const StringView& name)
{
	return EqualsIgnoreCase(name, "callersaved");
}

static void MakeLower(StringImpl& str)
{
	for (int i = 0; i < (int)str.length(); i++)
		str[i] = (char)tolower((uint8)str[i]);
}

// Whether a lower case string can be a mnemonic
static bool IsWord(const StringImpl& str)
{
	for (int i = 0; i < (int)str.length(); i++)
	{
		char c = str[i];
		if (!(((c >= 'a') && (c <= 'z')) || ((i > 0) && (((c >= '0') && (c <= '9')) || (c == '_')))))
			return false;
	}
	return !str.IsEmpty();
}

static llvm::StringRef ToStringRef(const StringImpl& str)
{
	return llvm::StringRef(str.c_str(), str.length());
}

static String FromStringRef(const llvm::StringRef& str)
{
	return String(str.data(), (intptr)str.size());
}

//////////////////////////////////////////////////////////////////////////

struct BfAsmTarget::LLVMState
{
	llvm::Triple mTriple;
	const llvm::Target* mTarget;
	std::unique_ptr<llvm::MCRegisterInfo> mRegisterInfo;
	std::unique_ptr<llvm::MCAsmInfo> mAsmInfo;
	std::unique_ptr<llvm::MCInstrInfo> mInstrInfo;
	std::unique_ptr<llvm::MCSubtargetInfo> mSubtargetInfo;
	std::unique_ptr<llvm::MCInstPrinter> mInstPrinter; // Only used for initialization
};

namespace
{
	// Captures what the parser emits
	class AnalyzeStreamer : public llvm::MCStreamer
	{
	public:
		llvm::SmallVector<llvm::MCInst, 2> mInsts;
		bool mHadData;

	public:
		AnalyzeStreamer(llvm::MCContext& context) : MCStreamer(context)
		{
			mHadData = false;
		}

		virtual void emitInstruction(const llvm::MCInst& inst, const llvm::MCSubtargetInfo& subtargetInfo) override
		{
			mInsts.push_back(inst);
		}

		virtual void emitBytes(llvm::StringRef data) override
		{
			mHadData = true;
		}

		virtual void emitValueImpl(const llvm::MCExpr* value, unsigned size, llvm::SMLoc loc) override
		{
			mHadData = true;
		}

		virtual bool emitSymbolAttribute(llvm::MCSymbol* symbol, llvm::MCSymbolAttr attribute) override
		{
			return true;
		}

		virtual void emitCommonSymbol(llvm::MCSymbol* symbol, uint64_t size, llvm::Align byteAlignment) override
		{
		}
	};

	// Everything that gets mutated during a parse. Used for only a single parse.
	class ParseSession
	{
	public:
		BfAsmTarget::LLVMState* mState;
		llvm::SourceMgr mSourceMgr;
		llvm::MCTargetOptions mOptions;
		std::unique_ptr<llvm::MCContext> mContext;
		std::unique_ptr<llvm::MCObjectFileInfo> mObjectFileInfo;

		bool mHasError;
		String mError;
		int mErrorLine; // Zero-based
		int mErrorColumn;

	public:
		static void DiagHandler(const llvm::SMDiagnostic& diag, void* context)
		{
			auto session = (ParseSession*)context;
			if ((diag.getKind() != llvm::SourceMgr::DK_Error) || (session->mHasError))
				return;
			session->mHasError = true;
			session->mError = FromStringRef(diag.getMessage());
			session->mErrorLine = diag.getLineNo() - 1;
			session->mErrorColumn = diag.getColumnNo();
		}

		ParseSession(BfAsmTarget::LLVMState* state, const StringImpl& text)
		{
			mState = state;
			mHasError = false;
			mErrorLine = -1;
			mErrorColumn = -1;

			mSourceMgr.setDiagHandler(DiagHandler, this);
			mSourceMgr.AddNewSourceBuffer(llvm::MemoryBuffer::getMemBufferCopy(ToStringRef(text), "asm"), llvm::SMLoc());

			mContext.reset(new llvm::MCContext(state->mTriple, state->mAsmInfo.get(), state->mRegisterInfo.get(), state->mSubtargetInfo.get(),
				&mSourceMgr, &mOptions));
			mObjectFileInfo.reset(state->mTarget->createMCObjectFileInfo(*mContext, true));
			mContext->setObjectFileInfo(mObjectFileInfo.get());
			// The default handler prints to stderr
			mContext->setDiagnosticHandler([this](const llvm::SMDiagnostic& diag, bool isInlineAsm, const llvm::SourceMgr& sourceMgr,
				std::vector<const llvm::MDNode*>& locInfos)
				{
					DiagHandler(diag, this);
				});
		}

		bool Run(llvm::MCStreamer& streamer, bool finalize)
		{
			std::unique_ptr<llvm::MCAsmParser> parser(llvm::createMCAsmParser(mSourceMgr, *mContext, streamer, *mState->mAsmInfo));
			std::unique_ptr<llvm::MCTargetAsmParser> targetParser(mState->mTarget->createMCAsmParser(*mState->mSubtargetInfo, *parser,
				*mState->mInstrInfo, mOptions));
			parser->setAssemblerDialect(llvm::InlineAsm::AD_Intel);
			parser->setTargetParser(*targetParser);

			bool failed = parser->Run(false, !finalize);
			if ((failed) && (!mHasError))
			{
				mHasError = true;
				mError = "Invalid instruction";
			}
			return !mHasError;
		}
	};
}

//////////////////////////////////////////////////////////////////////////

BfAsmInstInfo::BfAsmInstInfo()
{
	mSuccess = false;
	mErrorColumn = -1;
	mStatusDefs = BfAsmStatusFlags_None;
	mStatusUses = BfAsmStatusFlags_None;
	mMayLoad = false;
	mMayStore = false;
	mTouchesX87Stack = false;
	mIsCall = false;
	mIsReturn = false;
	mIsBranch = false;
	mIsIndirectBranch = false;
	mIsConditionalBranch = false;
	mIsDirective = false;
	mUnknownEffects = false;
}

//////////////////////////////////////////////////////////////////////////

BfAsmTarget::BfAsmTarget(BfMachineType machineType)
{
	mMachineType = machineType;
	mLLVMState = new LLVMState();
	mHasMnemonics = false;
	mWarmUpThread = NULL;
	mCancelWarmUp = false;
}

BfAsmTarget::~BfAsmTarget()
{
	for (auto& infoKV : mMnemonicInfos)
		delete infoKV.mValue;
	delete mLLVMState;
}

static CritSect gAsmTargetCritSect;
static BfAsmTarget* gAsmTargets[2] = { NULL };

BfAsmTarget* BfAsmTarget::Get(BfMachineType machineType)
{
	static bool sTargetFailed[2] = { false };

	int targetIdx;
	if (machineType == BfMachineType_x64)
		targetIdx = 0;
	else if (machineType == BfMachineType_x86)
		targetIdx = 1;
	else
		return NULL;

	AutoCrit autoCrit(gAsmTargetCritSect);
	if ((gAsmTargets[targetIdx] == NULL) && (!sTargetFailed[targetIdx]))
	{
		// These do nothing when they have already been called
		LLVMInitializeX86TargetInfo();
		LLVMInitializeX86Target(); // BfIRCodeGen expects a registered target to be able to generate code
		LLVMInitializeX86TargetMC();
		LLVMInitializeX86AsmParser();

		auto asmTarget = new BfAsmTarget(machineType);
		if (asmTarget->Init())
			gAsmTargets[targetIdx] = asmTarget;
		else
		{
			delete asmTarget;
			sTargetFailed[targetIdx] = true;
		}
	}
	return gAsmTargets[targetIdx];
}

bool BfAsmTarget::Init()
{
	auto state = mLLVMState;

	// This doesn't need to match the triple we generate code for, since the instruction encodings are the same everywhere. We use an
	//  ELF target since that is the simplest object format to get the assembled code back out of.
	state->mTriple = llvm::Triple((mMachineType == BfMachineType_x64) ? "x86_64-pc-linux-gnu" : "i386-pc-linux-gnu");

	std::string error;
	state->mTarget = llvm::TargetRegistry::lookupTarget(state->mTriple, error);
	if (state->mTarget == NULL)
		return false;

	llvm::MCTargetOptions options;
	state->mRegisterInfo.reset(state->mTarget->createMCRegInfo(state->mTriple));
	if (!state->mRegisterInfo)
		return false;
	state->mAsmInfo.reset(state->mTarget->createMCAsmInfo(*state->mRegisterInfo, state->mTriple, options));
	state->mInstrInfo.reset(state->mTarget->createMCInstrInfo());
	state->mSubtargetInfo.reset(state->mTarget->createMCSubtargetInfo(state->mTriple, "", ""));
	if ((!state->mAsmInfo) || (!state->mInstrInfo) || (!state->mSubtargetInfo))
		return false;
	state->mInstPrinter.reset(state->mTarget->createMCInstPrinter(state->mTriple, llvm::InlineAsm::AD_Intel, *state->mAsmInfo,
		*state->mInstrInfo, *state->mRegisterInfo));
	if (!state->mInstPrinter)
		return false;

	InitRegisters();
	return true;
}

void BfAsmTarget::InitRegisters()
{
	auto registerInfo = mLLVMState->mRegisterInfo.get();
	bool is64Bit = mMachineType == BfMachineType_x64;

	auto _AddRegister = [&](llvm::MCRegister reg, BfAsmRegClass regClass, int bitSize)
		{
			if (mLLVMRegisterMap.ContainsKey(reg.id()))
				return;

			// These can't be written in the source, and a name such as 'flags' must be free to refer to something else
			bool isStatus = (regClass == BfAsmRegClass_Flags) || (regClass == BfAsmRegClass_Status);

			std::string name;
			if (isStatus)
			{
				name = registerInfo->getName(reg);
			}
			else
			{
				llvm::raw_string_ostream nameStream(name);
				mLLVMState->mInstPrinter->printRegName(nameStream, reg);
				nameStream.flush();
			}

			auto asmReg = mRegisters.Alloc();
			asmReg->mName = FromStringRef(name);
			MakeLower(asmReg->mName);
			asmReg->mLLVMReg = reg.id();
			asmReg->mBitSize = bitSize;
			asmReg->mClass = regClass;
			asmReg->mEncoding = registerInfo->getEncodingValue(reg);
			asmReg->mIsReserved = false;
			asmReg->mFullRegister = asmReg;
			mLLVMRegisterMap[reg.id()] = asmReg;
			if (!isStatus)
				mRegisterMap[asmReg->mName] = asmReg;
		};

	struct RegClassEntry
	{
		const char* mName;
		BfAsmRegClass mClass;
		int mMaxCount32; // How many of these there are in 32-bit mode
	};

	static const RegClassEntry regClassEntries[] =
	{
		{ "GR64", BfAsmRegClass_GPR, 0 },
		{ "GR32", BfAsmRegClass_GPR, 8 },
		{ "GR16", BfAsmRegClass_GPR, 8 },
		{ "GR8", BfAsmRegClass_GPR, 8 },
		{ "VR128X", BfAsmRegClass_XMM, 8 },
		{ "VR256X", BfAsmRegClass_YMM, 8 },
		{ "VR512", BfAsmRegClass_ZMM, 8 },
		{ "VR64", BfAsmRegClass_MMX, 8 },
		{ "RST", BfAsmRegClass_X87, 8 },
		{ "VK64", BfAsmRegClass_Mask, 8 },
		{ "SEGMENT_REG", BfAsmRegClass_Segment, 8 },
		{ "CONTROL_REG", BfAsmRegClass_Control, 8 },
		{ "DEBUG_REG", BfAsmRegClass_Debug, 8 },
		{ "TILE", BfAsmRegClass_Tile, 0 },
	};

	for (auto& entry : regClassEntries)
	{
		for (auto& regClass : registerInfo->regclasses())
		{
			if (strcmp(registerInfo->getRegClassName(&regClass), entry.mName) != 0)
				continue;

			for (unsigned regIdx = 0; regIdx < regClass.getNumRegs(); regIdx++)
			{
				llvm::MCRegister reg = regClass.getRegister(regIdx);
				llvm::StringRef llvmName = registerInfo->getName(reg);
				int encoding = registerInfo->getEncodingValue(reg);
				auto asmRegClass = entry.mClass;

				// The instruction pointer is in the GPR classes, but it isn't a GPR
				if (llvmName.ends_with("IP"))
					continue;

				if (asmRegClass == BfAsmRegClass_GPR)
				{
					// R16 and higher require APX
					if (encoding >= 16)
						continue;
					if ((entry.mName[2] == '8') && (llvmName.size() == 2) && (llvmName[1] == 'H'))
						asmRegClass = BfAsmRegClass_GPRHigh;
					else if ((!is64Bit) && (entry.mName[2] == '8') && (encoding >= 4)) // sil, dil, bpl, spl
						continue;
				}
				else if (asmRegClass == BfAsmRegClass_Control)
				{
					if ((encoding == 1) || ((encoding > 4) && (encoding != 8)))
						continue;
				}
				else if (asmRegClass == BfAsmRegClass_Debug)
				{
					if (encoding >= 8)
						continue;
				}

				if ((!is64Bit) && (encoding >= entry.mMaxCount32))
					continue;

				_AddRegister(reg, asmRegClass, regClass.getSizeInBits());
			}
		}
	}

	for (unsigned regIdx = 1; regIdx < registerInfo->getNumRegs(); regIdx++)
	{
		llvm::MCRegister reg(regIdx);
		llvm::StringRef llvmName = registerInfo->getName(reg);
		if (((llvmName == "RIP") && (is64Bit)) || (llvmName == "EIP"))
			_AddRegister(reg, BfAsmRegClass_IP, (llvmName == "RIP") ? 64 : 32);
		else if (llvmName == "EFLAGS")
			_AddRegister(reg, BfAsmRegClass_Flags, 32);
		else if (llvmName == "MXCSR")
			_AddRegister(reg, BfAsmRegClass_Status, 32);
		else if ((llvmName == "FPSW") || (llvmName == "FPCW"))
			_AddRegister(reg, BfAsmRegClass_Status, 16);
	}

	for (auto asmReg : mRegisters)
	{
		for (llvm::MCRegister superReg : registerInfo->superregs_inclusive(llvm::MCRegister(asmReg->mLLVMReg)))
		{
			BfAsmRegister* superAsmReg = NULL;
			if ((mLLVMRegisterMap.TryGetValue(superReg.id(), &superAsmReg)) && (superAsmReg->mBitSize > asmReg->mFullRegister->mBitSize))
				asmReg->mFullRegister = superAsmReg;
		}
	}

	// Encoding 4 is the stack pointer, except for the high-byte registers
	for (auto asmReg : mRegisters)
		asmReg->mIsReserved = (asmReg->mClass == BfAsmRegClass_IP) || ((asmReg->mClass == BfAsmRegClass_GPR) && (asmReg->mEncoding == 4));

	// The parser also accepts 'st' for the top of the stack
	BfAsmRegister* st0 = NULL;
	for (auto asmReg : mRegisters)
	{
		if ((asmReg->mClass == BfAsmRegClass_X87) && (asmReg->mEncoding == 0))
			st0 = asmReg;
	}
	if (st0 != NULL)
	{
		mRegisterMap["st"] = st0;
		mRegisterMap["st(0)"] = st0;
	}
}

const BfAsmRegister* BfAsmTarget::GetLLVMRegister(uint32 llvmReg)
{
	BfAsmRegister* asmReg = NULL;
	mLLVMRegisterMap.TryGetValue(llvmReg, &asmReg);
	return asmReg;
}

const BfAsmRegister* BfAsmTarget::FindRegister(const StringView& name)
{
	String lowerName(name);
	MakeLower(lowerName);
	BfAsmRegister* asmReg = NULL;
	mRegisterMap.TryGetValue(lowerName, &asmReg);
	return asmReg;
}

//////////////////////////////////////////////////////////////////////////

bool BfAsmTarget::TryParse(const StringImpl& text, String* outError)
{
	ParseSession session(mLLVMState, text);
	AnalyzeStreamer streamer(*session.mContext);
	mLLVMState->mTarget->createNullTargetStreamer(streamer);
	if (session.Run(streamer, false))
		return streamer.mInsts.size() == 1;
	if (outError != NULL)
		*outError = session.mError;
	return false;
}

// Tries to parse the mnemonic without any operands. The most common result is that this fails because operands are expected, which
//  still means that it's a mnemonic.
bool BfAsmTarget::TryMnemonic(const StringImpl& mnemonic, String* outError)
{
	String error;
	if (TryParse(mnemonic, &error))
		return true;
	if (outError != NULL)
		*outError = error;
	return (!error.IsEmpty()) && (!error.StartsWith("invalid instruction mnemonic"));
}

const BfAsmRegister* BfAsmTarget::GetSizedRegister(const BfAsmRegister* asmReg, int bitSize)
{
	if (asmReg == NULL)
		return NULL;
	for (auto checkReg : mRegisters)
	{
		if ((checkReg->mFullRegister == asmReg->mFullRegister) && (checkReg->mClass == BfAsmRegClass_GPR) && (checkReg->mBitSize == bitSize))
			return checkReg;
	}
	return NULL;
}

void BfAsmTarget::GetCallerSavedRegisters(BfPlatformType platformType, BfSIMDSetting simdSetting, Array<const BfAsmRegister*>& outRegs)
{
	bool isWin64 = (mMachineType == BfMachineType_x64) && (platformType == BfPlatformType_Windows);
	bool isSysV64 = (mMachineType == BfMachineType_x64) && (!isWin64);

	for (auto asmReg : mRegisters)
	{
		if ((asmReg->mFullRegister != asmReg) || (asmReg->mIsReserved))
			continue;

		bool isCallerSaved = false;
		switch (asmReg->mClass)
		{
		case BfAsmRegClass_GPR:
			// Encodings 0-2 are ax, cx, and dx, and 6-7 are si and di
			isCallerSaved = (asmReg->mEncoding <= 2) || ((asmReg->mEncoding >= 8) && (asmReg->mEncoding <= 11)) ||
				((isSysV64) && ((asmReg->mEncoding == 6) || (asmReg->mEncoding == 7)));
			break;
		case BfAsmRegClass_XMM:
		case BfAsmRegClass_YMM:
		case BfAsmRegClass_ZMM:
			if (asmReg->mEncoding >= 16)
				isCallerSaved = simdSetting >= BfSIMDSetting_AVX512;
			else
				isCallerSaved = (!isWin64) || (asmReg->mEncoding <= 5) || (simdSetting >= BfSIMDSetting_AVX);
			break;
		case BfAsmRegClass_Mask:
			isCallerSaved = simdSetting >= BfSIMDSetting_AVX512;
			break;
		case BfAsmRegClass_X87:
		case BfAsmRegClass_MMX:
			isCallerSaved = true;
			break;
		default:
			break;
		}
		if ((isCallerSaved) && (!outRegs.Contains(asmReg)))
			outRegs.Add(asmReg);
	}
}

bool BfAsmTarget::IsMnemonic(const StringView& name)
{
	String mnemonic(name);
	MakeLower(mnemonic);

	if (IsInNameList(gDataDirectives, mnemonic))
		return true;
	if ((BfAsmIsPrefixName(mnemonic)) || (BfAsmIsSegmentName(mnemonic)))
		return false;
	// Don't let anything through that the parser doesn't see as a single word
	if (!IsWord(mnemonic))
		return false;

	{
		AutoCrit autoCrit(mCritSect);
		bool* isValidPtr = NULL;
		if (mMnemonicCache.TryGetValue(mnemonic, &isValidPtr))
			return *isValidPtr;
	}
	bool isValid = TryMnemonic(mnemonic, NULL);
	AutoCrit autoCrit(mCritSect);
	mMnemonicCache[mnemonic] = isValid;
	return isValid;
}

const Array<String>& BfAsmTarget::GetMnemonics()
{
	AutoCrit autoCrit(mMnemonicsCritSect);
	if (!mHasMnemonics)
		mHasMnemonics = InitMnemonics(false);
	return mMnemonics;
}

void BFP_CALLTYPE BfAsmTarget::WarmUpThreadProc(void* param)
{
	BfpThread_SetName(NULL, "AsmMnemonics", NULL);
	auto asmTarget = (BfAsmTarget*)param;
	AutoCrit autoCrit(asmTarget->mMnemonicsCritSect);
	if (!asmTarget->mHasMnemonics)
		asmTarget->mHasMnemonics = asmTarget->InitMnemonics(true);
}

void BfAsmTarget::WarmUp()
{
	AutoCrit autoCrit(mCritSect);
	if ((mWarmUpThread == NULL) && (!mCancelWarmUp))
		mWarmUpThread = BfpThread_Create(WarmUpThreadProc, (void*)this, 1024 * 1024, BfpThreadCreateFlag_StackSizeReserve);
}

void BfAsmTarget::Shutdown()
{
	AutoCrit autoCrit(gAsmTargetCritSect);
	for (auto asmTarget : gAsmTargets)
	{
		if (asmTarget == NULL)
			continue;

		BfpThread* warmUpThread = NULL;
		{
			AutoCrit autoCrit(asmTarget->mCritSect);
			asmTarget->mCancelWarmUp = true;
			warmUpThread = asmTarget->mWarmUpThread;
			asmTarget->mWarmUpThread = NULL;
		}
		if (warmUpThread != NULL)
		{
			BfpThread_WaitFor(warmUpThread, -1);
			BfpThread_Release(warmUpThread);
		}
	}
}

// Returns false if this was canceled, in which case the list is empty
bool BfAsmTarget::InitMnemonics(bool isWarmUp)
{
	HashSet<String> candidates;

	auto instrInfo = mLLVMState->mInstrInfo.get();
	for (unsigned opcode = 0; opcode < instrInfo->getNumOpcodes(); opcode++)
	{
		if (instrInfo->get(opcode).isPseudo())
			continue;

		llvm::MCInst inst;
		inst.setOpcode(opcode);
		auto mnemonicPair = mLLVMState->mInstPrinter->getMnemonic(inst);
		if (mnemonicPair.first == NULL)
			continue;

		// Opcodes that include a prefix are printed as "lock\t...", in which case the mnemonic also exists by itself
		String mnemonic = FromStringRef(llvm::StringRef(mnemonicPair.first).trim());
		MakeLower(mnemonic);
		candidates.Add(mnemonic);
	}

	// The printer gets the condition code from an operand
	const char* conditions[] = { "o", "no", "b", "c", "nae", "ae", "nb", "nc", "e", "z", "ne", "nz", "be", "na", "a", "nbe", "s", "ns",
		"p", "pe", "np", "po", "l", "nge", "ge", "nl", "le", "ng", "g", "nle" };
	const char* conditionPrefixes[] = { "j", "set", "cmov" };
	for (auto conditionPrefix : conditionPrefixes)
		for (auto condition : conditions)
			candidates.Add(String(conditionPrefix) + condition);

	// The same thing applies to the predicates of vector compares
	const char* predicates[] = { "eq", "lt", "le", "unord", "neq", "nlt", "nle", "ord", "eq_uq", "nge", "ngt", "false", "neq_oq", "ge", "gt",
		"true", "eq_os", "lt_oq", "le_oq", "unord_s", "neq_us", "nlt_uq", "nle_uq", "ord_s", "eq_us", "nge_uq", "ngt_uq", "false_os",
		"neq_os", "ge_oq", "gt_oq", "true_us" };
	const char* predicatePrefixes[] = { "cmp", "vcmp" };
	const char* predicateSuffixes[] = { "ps", "pd", "ss", "sd", "ph", "sh" };
	for (auto predicatePrefix : predicatePrefixes)
		for (auto predicate : predicates)
			for (auto predicateSuffix : predicateSuffixes)
				candidates.Add(String(predicatePrefix) + predicate + predicateSuffix);

	const char* intPredicates[] = { "eq", "lt", "le", "neq", "nlt", "nle" };
	const char* intPredicateSuffixes[] = { "b", "w", "d", "q", "ub", "uw", "ud", "uq" };
	for (auto predicate : intPredicates)
		for (auto predicateSuffix : intPredicateSuffixes)
			candidates.Add(String("vpcmp") + predicate + predicateSuffix);

	// Aliases, which the printer doesn't use
	const char* aliases[] = { "sal", "wait", "fwait", "pushad", "popad", "pushfq", "popfq", "loopz", "loopnz", "jcxz", "jecxz", "jrcxz",
		"int3", "retn", "retf", "iretd", "movabs", "xlat", "xlatb", "ud2a", "fcompi", "fucompi", "pause", "icebp" };
	for (auto alias : aliases)
		candidates.Add(alias);

	for (auto& mnemonic : candidates)
	{
		if ((isWarmUp) && (mCancelWarmUp))
		{
			mMnemonics.Clear();
			return false;
		}

		if ((!IsWord(mnemonic)) || (BfAsmIsPrefixName(mnemonic)) || (BfAsmIsSegmentName(mnemonic)))
			continue;

		String error;
		if (!TryMnemonic(mnemonic, &error))
			continue;
		{
			AutoCrit autoCrit(mCritSect);
			mMnemonicCache[mnemonic] = true;
		}
		// Something like "instruction requires: Not 64-bit mode"
		if (error.Contains("64-bit mode"))
			continue;
		mMnemonics.Add(mnemonic);
	}

	for (int i = 0; gDataDirectives[i] != NULL; i++)
		mMnemonics.Add(gDataDirectives[i]);

	std::sort(mMnemonics.begin(), mMnemonics.end(), [](const String& lhs, const String& rhs)
		{
			return strcmp(lhs.c_str(), rhs.c_str()) < 0;
		});
	return true;
}

//////////////////////////////////////////////////////////////////////////

struct BfAsmSizeEntry
{
	const char* mName;
	int mBitSize;
};

static const BfAsmSizeEntry gMemorySizes[] =
{
	{ "byte", 8 }, { "word", 16 }, { "dword", 32 }, { "fword", 48 }, { "qword", 64 }, { "tbyte", 80 }, { "xmmword", 128 }, { "ymmword", 256 },
	{ "zmmword", 512 }
};

int Beefy::BfAsmGetSizeBits(const StringView& name)
{
	if (EqualsIgnoreCase(name, "mmword"))
		return 64;
	for (auto& memorySize : gMemorySizes)
	{
		if (EqualsIgnoreCase(name, memorySize.mName))
			return memorySize.mBitSize;
	}
	return 0;
}

bool BfAsmOperandType::Accepts(const BfAsmRegister* asmReg) const
{
	if (mKind == BfAsmOperandTypeKind_FixedRegister)
		return asmReg == mRegister;
	if (mKind != BfAsmOperandTypeKind_Register)
		return false;
	auto regClass = (asmReg->mClass == BfAsmRegClass_GPRHigh) ? BfAsmRegClass_GPR : asmReg->mClass;
	return (regClass == mRegClass) && (asmReg->mBitSize == mBitSize);
}

String BfAsmOperandType::ToString() const
{
	switch (mKind)
	{
	case BfAsmOperandTypeKind_FixedRegister:
		return mRegister->mName;
	case BfAsmOperandTypeKind_Memory:
		return (mBitSize == 0) ? "mem" : StrFormat("m%d", mBitSize);
	case BfAsmOperandTypeKind_Immediate:
		return "imm";
	case BfAsmOperandTypeKind_Label:
		return "label";
	default:
		break;
	}

	switch (mRegClass)
	{
	case BfAsmRegClass_XMM: return "xmm";
	case BfAsmRegClass_YMM: return "ymm";
	case BfAsmRegClass_ZMM: return "zmm";
	case BfAsmRegClass_MMX: return "mm";
	case BfAsmRegClass_X87: return "st(i)";
	case BfAsmRegClass_Mask: return "k";
	case BfAsmRegClass_Segment: return "sreg";
	case BfAsmRegClass_Control: return "cr";
	case BfAsmRegClass_Debug: return "dr";
	case BfAsmRegClass_Tile: return "tmm";
	default: return StrFormat("r%d", mBitSize);
	}
}

String BfAsmForm::ToString(const StringImpl& mnemonic) const
{
	String str = mnemonic;
	for (int operandIdx = 0; operandIdx < mOperands.size(); operandIdx++)
	{
		str += (operandIdx == 0) ? " " : ", ";
		for (int typeIdx = 0; typeIdx < mOperands[operandIdx].size(); typeIdx++)
		{
			if (typeIdx > 0)
				str += "/";
			str += mOperands[operandIdx][typeIdx].ToString();
		}
	}
	return str;
}

bool BfAsmMnemonicInfo::GetOperandTypes(int operandIdx, Array<BfAsmOperandType>& outTypes) const
{
	for (auto& form : mForms)
	{
		if (operandIdx >= form.mOperands.size())
			continue;
		for (auto& operandType : form.mOperands[operandIdx])
		{
			if (!outTypes.Contains(operandType))
				outTypes.Add(operandType);
		}
	}
	return !outTypes.IsEmpty();
}

void BfAsmTarget::InitMnemonicOpcodes()
{
	auto instrInfo = mLLVMState->mInstrInfo.get();
	for (unsigned opcode = 0; opcode < instrInfo->getNumOpcodes(); opcode++)
	{
		if (instrInfo->get(opcode).isPseudo())
			continue;
		llvm::MCInst inst;
		inst.setOpcode(opcode);
		auto mnemonicPair = mLLVMState->mInstPrinter->getMnemonic(inst);
		if (mnemonicPair.first == NULL)
			continue;
		auto textPair = llvm::StringRef(mnemonicPair.first).trim().split('\t');
		String mnemonic = FromStringRef(textPair.first);
		MakeLower(mnemonic);
		Opcode mnemonicOpcode;
		mnemonicOpcode.mOpcode = opcode;
		mnemonicOpcode.mFixedOperands = FromStringRef(textPair.second.trim());
		mMnemonicOpcodes[mnemonic].Add(mnemonicOpcode);
	}
}

void BfAsmTarget::InitMnemonicInfo(const StringImpl& mnemonic, BfAsmMnemonicInfo* mnemonicInfo)
{
	auto registerInfo = mLLVMState->mRegisterInfo.get();
	auto instrInfo = mLLVMState->mInstrInfo.get();

	// The condition isn't part of the name for LLVM
	String baseName = mnemonic;
	bool hasCondition = false;
	if (!mMnemonicOpcodes.ContainsKey(baseName))
	{
		for (auto prefix : { "cmov", "set", "j" })
		{
			if (mnemonic.StartsWith(prefix))
			{
				baseName = prefix;
				hasCondition = true;
				break;
			}
		}
		if (mnemonic == "sal")
			baseName = "shl";
	}

	Array<Opcode>* opcodes = NULL;
	if (!mMnemonicOpcodes.TryGetValue(baseName, &opcodes))
		return;

	// For checking the operands with the parser, since the descriptions don't contain everything that is required
	struct Sample
	{
		BfAsmOperandType mType;
		String mText;
	};

	HashSet<String> triedForms;
	for (auto& mnemonicOpcode : *opcodes)
	{
		auto& instrDesc = instrInfo->get(mnemonicOpcode.mOpcode);
		llvm::StringRef opcodeName = instrInfo->getName(mnemonicOpcode.mOpcode);

		// These need APX
		if ((opcodeName.contains("_ND")) || (opcodeName.contains("_NF")) || (opcodeName.contains("_EVEX")) || (opcodeName.contains("_REX2")))
			continue;
		Array<Sample> samples;
		int memorySampleIdx = -1;
		bool isSupported = true;
		bool isStringInst = false;

		auto _AddFixedRegister = [&](const BfAsmRegister* asmReg)
			{
				samples.Add(Sample { { BfAsmOperandTypeKind_FixedRegister, asmReg->mClass, asmReg->mBitSize, asmReg }, asmReg->mName });
			};

		if (!mnemonicOpcode.mFixedOperands.IsEmpty())
		{
			llvm::SmallVector<llvm::StringRef, 4> names;
			ToStringRef(mnemonicOpcode.mFixedOperands).split(names, ',', -1, false);
			for (auto name : names)
			{
				auto asmReg = FindRegister(FromStringRef(name.trim()));
				if (asmReg == NULL)
					isSupported = false;
				else if ((asmReg->mClass == BfAsmRegClass_GPR) && (asmReg->mEncoding == 0) && (baseName != "in") && (baseName != "out"))
					isSupported = false; // The short encodings for the accumulator, which are also available for any register
				else
					_AddFixedRegister(asmReg);
			}
			if (!isSupported)
				continue;
		}

		int operandCount = (int)instrDesc.getNumOperands();
		bool isLEA = (opcodeName.starts_with("LEA")) && (operandCount == X86_MEM_OPERANDS + 1);
		for (int operandIdx = 0; operandIdx < operandCount; operandIdx++)
		{
			auto& operandInfo = instrDesc.operands()[operandIdx];
			// The 64-bit 'lea' doesn't describe its operand as memory
			if ((operandInfo.OperandType == llvm::MCOI::OPERAND_MEMORY) || ((isLEA) && (operandIdx == 1)))
			{
				int memOperandCount = isLEA ? X86_MEM_OPERANDS : 1;
				while ((memOperandCount < X86_MEM_OPERANDS) && (operandIdx + memOperandCount < operandCount) &&
					(instrDesc.operands()[operandIdx + memOperandCount].OperandType == llvm::MCOI::OPERAND_MEMORY))
					memOperandCount++;
				if (memOperandCount < X86_MEM_OPERANDS)
				{
					// The operands of string instructions are optional and always the same. The others are absolute addresses, for which
					//  there are also instructions with a normal memory operand.
					if ((opcodeName.starts_with("MOV")) && (opcodeName.size() > 3) && (isdigit((uint8)opcodeName[3])))
						isSupported = false;
					isStringInst = true;
					break;
				}

				String text = (mMachineType == BfMachineType_x64) ? "[rbx" : "[ebx";
				int indexClass = instrDesc.operands()[operandIdx + 2].RegClass;
				if (indexClass >= 0)
				{
					auto indexReg = GetLLVMRegister(registerInfo->getRegClass(indexClass).getRegister(0));
					if ((indexReg != NULL) && (indexReg->mClass != BfAsmRegClass_GPR))
						text += StrFormat(" + %smm7", (indexReg->mClass == BfAsmRegClass_XMM) ? "x" : (indexReg->mClass == BfAsmRegClass_YMM) ? "y" : "z");
				}
				if (memorySampleIdx != -1)
					isSupported = false;
				memorySampleIdx = (int)samples.size();
				samples.Add(Sample { { BfAsmOperandTypeKind_Memory, BfAsmRegClass_None, 0, NULL }, text + "]" });
				operandIdx += X86_MEM_OPERANDS - 1;
				continue;
			}

			if (instrDesc.getOperandConstraint(operandIdx, llvm::MCOI::TIED_TO) != -1)
				continue;
			if (operandInfo.OperandType >= llvm::MCOI::OPERAND_FIRST_TARGET)
			{
				// Either the condition or a rounding mode, which we don't support
				if (!hasCondition)
					isSupported = false;
				continue;
			}
			if (operandInfo.RegClass >= 0)
			{
				auto& regClass = registerInfo->getRegClass(operandInfo.RegClass);
				llvm::StringRef className = registerInfo->getRegClassName(&regClass);
				if (className.ends_with("WM")) // The mask of an AVX-512 instruction
				{
					isSupported = false;
					break;
				}

				const BfAsmRegister* asmReg = NULL;
				for (unsigned regIdx = 0; regIdx < regClass.getNumRegs(); regIdx++)
				{
					// Different registers for the different operands, because some instructions require that
					auto checkReg = GetLLVMRegister(regClass.getRegister(regIdx));
					if ((checkReg == NULL) || (checkReg->mIsReserved))
						continue;
					if ((asmReg == NULL) || (checkReg->mEncoding == (int)samples.size() + 1))
						asmReg = checkReg;
					if (asmReg->mEncoding == samples.size() + 1)
						break;
				}
				if (asmReg == NULL)
				{
					isSupported = false;
					break;
				}
				auto asmRegClass = (asmReg->mClass == BfAsmRegClass_GPRHigh) ? BfAsmRegClass_GPR : asmReg->mClass;
				samples.Add(Sample { { BfAsmOperandTypeKind_Register, asmRegClass, asmReg->mBitSize, NULL }, asmReg->mName });
				continue;
			}
			if (operandInfo.OperandType == llvm::MCOI::OPERAND_PCREL)
				samples.Add(Sample { { BfAsmOperandTypeKind_Label, BfAsmRegClass_None, 0, NULL }, "bfasm_label" });
			else
				samples.Add(Sample { { BfAsmOperandTypeKind_Immediate, BfAsmRegClass_None, 0, NULL }, "1" });
		}
		if (!isSupported)
			continue;
		if (isStringInst)
		{
			samples.Clear();
			memorySampleIdx = -1;
		}

		// These are just part of the text for LLVM
		if ((opcodeName.ends_with("CL")) && ((opcodeName.starts_with("SH")) || (opcodeName.starts_with("SA")) || (opcodeName.starts_with("RO")) ||
			(opcodeName.starts_with("RC"))))
			_AddFixedRegister(FindRegister("cl"));
		else if ((opcodeName.starts_with("XCHG")) && (opcodeName.ends_with("ar")))
			continue;
		else if ((baseName == "out") && (samples.size() == 1))
			_AddFixedRegister(FindRegister(opcodeName.contains("8") ? "al" : opcodeName.contains("16") ? "ax" : "eax"));

		String formKey = "-";
		for (auto& sample : samples)
			formKey += sample.mType.ToString() + "," + ((sample.mType.mKind == BfAsmOperandTypeKind_Memory) ? sample.mText : String()) + ";";
		if (!triedForms.Add(formKey))
			continue;

		auto _IsValid = [&](const char* sizeName)
			{
				String text = mnemonic;
				for (int sampleIdx = 0; sampleIdx < samples.size(); sampleIdx++)
				{
					text += (sampleIdx == 0) ? " " : ", ";
					if ((sampleIdx == memorySampleIdx) && (sizeName != NULL))
						text += StrFormat("%s ptr ", sizeName);
					text += samples[sampleIdx].mText;
				}
				String error;
				return (TryParse(text, &error)) || (error.StartsWith("ambiguous operand size"));
			};

		if (!_IsValid(NULL))
			continue;

		BfAsmForm form;
		for (int sampleIdx = 0; sampleIdx < samples.size(); sampleIdx++)
		{
			Array<BfAsmOperandType> operandTypes;
			if (sampleIdx == memorySampleIdx)
			{
				for (auto& memorySize : gMemorySizes)
				{
					if (_IsValid(memorySize.mName))
						operandTypes.Add(BfAsmOperandType { BfAsmOperandTypeKind_Memory, BfAsmRegClass_None, memorySize.mBitSize, NULL });
				}
				if (operandTypes.size() == BF_ARRAY_COUNT(gMemorySizes))
					operandTypes.Clear();
			}
			if (operandTypes.IsEmpty())
				operandTypes.Add(samples[sampleIdx].mType);
			form.mOperands.Add(operandTypes);
		}
		mnemonicInfo->mForms.Add(form);
	}

	// Combine the forms that have only one different operand
	auto _GetKey = [](const BfAsmOperandType& operandType)
		{
			return ((int64)operandType.mKind << 48) | ((int64)operandType.mRegClass << 40) | ((int64)operandType.mBitSize << 24) |
				((operandType.mRegister != NULL) ? operandType.mRegister->mLLVMReg : 0);
		};
	auto _TryCombine = [&](BfAsmForm& form, const BfAsmForm& addForm)
		{
			if (form.mOperands.size() != addForm.mOperands.size())
				return false;
			int differentIdx = -1;
			for (int operandIdx = 0; operandIdx < form.mOperands.size(); operandIdx++)
			{
				auto& lhs = form.mOperands[operandIdx];
				auto& rhs = addForm.mOperands[operandIdx];
				bool isEqual = lhs.size() == rhs.size();
				for (int typeIdx = 0; (isEqual) && (typeIdx < lhs.size()); typeIdx++)
					isEqual = lhs[typeIdx] == rhs[typeIdx];
				if (isEqual)
					continue;
				if (differentIdx != -1)
					return false;
				differentIdx = operandIdx;
			}
			if (differentIdx == -1)
				return true;

			auto& operandTypes = form.mOperands[differentIdx];
			for (auto& operandType : addForm.mOperands[differentIdx])
			{
				if (!operandTypes.Contains(operandType))
					operandTypes.Add(operandType);
			}
			std::sort(operandTypes.begin(), operandTypes.end(), [&](const BfAsmOperandType& lhs, const BfAsmOperandType& rhs)
				{
					return _GetKey(lhs) < _GetKey(rhs);
				});
			return true;
		};

	auto& forms = mnemonicInfo->mForms;
	bool didCombine = true;
	while (didCombine)
	{
		didCombine = false;
		for (int formIdx = 0; formIdx < forms.size(); formIdx++)
		{
			for (int checkIdx = formIdx + 1; checkIdx < forms.size(); checkIdx++)
			{
				if (_TryCombine(forms[formIdx], forms[checkIdx]))
				{
					forms.RemoveAt(checkIdx);
					checkIdx--;
					didCombine = true;
				}
			}
		}
	}
}

const BfAsmMnemonicInfo* BfAsmTarget::GetMnemonicInfo(const StringView& name)
{
	String mnemonic(name);
	MakeLower(mnemonic);

	AutoCrit autoCrit(mCritSect);
	if (mMnemonicOpcodes.IsEmpty())
		InitMnemonicOpcodes();
	BfAsmMnemonicInfo** infoPtr = NULL;
	if (mMnemonicInfos.TryAdd(mnemonic, NULL, &infoPtr))
	{
		auto mnemonicInfo = new BfAsmMnemonicInfo();
		*infoPtr = mnemonicInfo;
		if (IsWord(mnemonic))
			InitMnemonicInfo(mnemonic, mnemonicInfo);
	}
	return *infoPtr;
}

//////////////////////////////////////////////////////////////////////////

// Splits an instruction into the mnemonic and its operands, skipping labels and prefixes
static void SplitInstruction(const StringImpl& text, String& outMnemonic, int& outMnemonicStart, Array<String>& outOperands)
{
	int len = (int)text.length();
	int idx = 0;
	while (true)
	{
		while ((idx < len) && (isspace((uint8)text[idx])))
			idx++;
		int wordStart = idx;
		while ((idx < len) && (!isspace((uint8)text[idx])))
			idx++;
		outMnemonicStart = wordStart;
		outMnemonic = text.Substring(wordStart, idx - wordStart);
		MakeLower(outMnemonic);
		if ((idx == len) || ((!BfAsmIsPrefixName(outMnemonic)) && (!outMnemonic.EndsWith(':'))))
			break;
	}

	int depth = 0;
	int operandStart = idx;
	auto _AddOperand = [&]()
		{
			String operand = text.Substring(operandStart, idx - operandStart);
			operand.Trim();
			if ((!operand.IsEmpty()) || (!outOperands.IsEmpty()) || (idx < len))
				outOperands.Add(operand);
		};

	for ( ; idx < len; idx++)
	{
		char c = text[idx];
		if ((c == '[') || (c == '('))
			depth++;
		else if ((c == ']') || (c == ')'))
			depth--;
		else if ((c == ',') && (depth <= 0))
		{
			_AddOperand();
			operandStart = idx + 1;
		}
	}
	_AddOperand();
}

bool BfAsmTarget::AnalyzeInstruction(const StringImpl& intelText, BfAsmInstInfo& outInfo)
{
	outInfo = BfAsmInstInfo();

	String mnemonic;
	int mnemonicStart = 0;
	Array<String> operands;
	SplitInstruction(intelText, mnemonic, mnemonicStart, operands);

	String text = intelText;
	int columnOffset = 0;
	if (mnemonic == "_emit")
	{
		// LLVM only knows about this inside of Microsoft-style inline assembly
		text = intelText.Substring(0, mnemonicStart);
		text += ".byte";
		text += intelText.Substring(mnemonicStart + mnemonic.length());
	}
	else if ((mnemonic.StartsWith(".")) && (!IsInNameList(gDataDirectives, mnemonic)))
	{
		outInfo.mError = StrFormat("Unsupported directive '%s'", mnemonic.c_str());
		outInfo.mErrorColumn = mnemonicStart;
		return false;
	}

	ParseSession session(mLLVMState, text);
	AnalyzeStreamer streamer(*session.mContext);
	mLLVMState->mTarget->createNullTargetStreamer(streamer);
	if (!session.Run(streamer, false))
	{
		outInfo.mError = session.mError;
		outInfo.mErrorColumn = session.mErrorColumn;
		return false;
	}

	if (streamer.mInsts.empty())
	{
		if (!streamer.mHadData)
		{
			outInfo.mError = "Expected an instruction";
			return false;
		}
		outInfo.mSuccess = true;
		outInfo.mIsDirective = true;
		outInfo.mUnknownEffects = true;
		outInfo.mUnknownReason = StrFormat("'%s' emits raw data", mnemonic.c_str());
		return true;
	}
	if ((streamer.mInsts.size() > 1) || (streamer.mHadData))
	{
		outInfo.mError = "Expected a single instruction";
		return false;
	}

	auto& inst = streamer.mInsts[0];
	auto registerInfo = mLLVMState->mRegisterInfo.get();
	auto& instrDesc = mLLVMState->mInstrInfo->get(inst.getOpcode());

	auto _AddStatus = [&](BfAsmStatusFlags& flags, BfAsmStatusFlags addFlags)
		{
			flags = (BfAsmStatusFlags)(flags | addFlags);
		};

	auto _AddRegister = [&](Array<const BfAsmRegister*>& registers, BfAsmStatusFlags& statusFlags, llvm::MCRegister reg)
		{
			if (!reg.isValid())
				return;

			auto asmReg = GetLLVMRegister(reg.id());
			if (asmReg == NULL)
			{
				llvm::StringRef llvmName = registerInfo->getName(reg);
				if (llvmName == "DF")
					_AddStatus(statusFlags, BfAsmStatusFlags_Direction);
				else if ((mMachineType == BfMachineType_x86) && (llvmName.starts_with("R")))
				{
					// Some descriptions use the 64-bit registers in both modes
					String name32 = String("e") + FromStringRef(llvmName.substr(1));
					asmReg = FindRegister(name32);
				}
			}
			if (asmReg == NULL)
				return;

			switch (asmReg->mClass)
			{
			case BfAsmRegClass_Flags:
				_AddStatus(statusFlags, BfAsmStatusFlags_EFlags);
				return;
			case BfAsmRegClass_Status:
				_AddStatus(statusFlags, (asmReg->mName == "mxcsr") ? BfAsmStatusFlags_MXCSR : BfAsmStatusFlags_X87);
				return;
			case BfAsmRegClass_X87:
			case BfAsmRegClass_MMX:
				outInfo.mTouchesX87Stack = true;
				break;
			default:
				break;
			}
			if (!registers.Contains(asmReg))
				registers.Add(asmReg);
		};

	BfAsmStatusFlags unusedStatus = BfAsmStatusFlags_None;
	bool hasMemOperand = false;
	for (unsigned operandIdx = 0; operandIdx < inst.getNumOperands(); operandIdx++)
	{
		auto& operand = inst.getOperand(operandIdx);
		bool isMemory = (operandIdx < instrDesc.getNumOperands()) &&
			(instrDesc.operands()[operandIdx].OperandType == llvm::MCOI::OPERAND_MEMORY);
		if (isMemory)
			hasMemOperand = true;
		if (!operand.isReg())
			continue;
		if (operandIdx < instrDesc.getNumDefs())
			_AddRegister(outInfo.mExplicitDefs, outInfo.mStatusDefs, operand.getReg());
		else if (isMemory)
			_AddRegister(outInfo.mMemoryUses, outInfo.mStatusUses, operand.getReg());
		else
			_AddRegister(outInfo.mExplicitUses, outInfo.mStatusUses, operand.getReg());
	}
	for (auto reg : instrDesc.implicit_defs())
		_AddRegister(outInfo.mImplicitDefs, outInfo.mStatusDefs, reg);
	for (auto reg : instrDesc.implicit_uses())
		_AddRegister(outInfo.mImplicitUses, outInfo.mStatusUses, reg);

	outInfo.mMayLoad = instrDesc.mayLoad();
	outInfo.mMayStore = instrDesc.mayStore();
	outInfo.mIsCall = instrDesc.isCall();
	outInfo.mIsReturn = instrDesc.isReturn();
	outInfo.mIsBranch = instrDesc.isBranch();
	outInfo.mIsIndirectBranch = instrDesc.isIndirectBranch();
	outInfo.mIsConditionalBranch = instrDesc.isConditionalBranch();
	if (((outInfo.mStatusDefs | outInfo.mStatusUses) & BfAsmStatusFlags_X87) != 0)
		outInfo.mTouchesX87Stack = true;

	auto _AddRegisterByName = [&](Array<const BfAsmRegister*>& registers, const char* name)
		{
			auto asmReg = FindRegister(name);
			if ((asmReg != NULL) && (!registers.Contains(asmReg)))
				registers.Add(asmReg);
		};

	// Corrections for what LLVM doesn't describe
	const char* countReg = (mMachineType == BfMachineType_x64) ? "rcx" : "ecx";
	if ((inst.getFlags() & (X86_IP_HAS_REPEAT | X86_IP_HAS_REPEAT_NE)) != 0)
	{
		// This is just a flag on the instruction, and it only does something for the string instructions
		bool isStringInst = false;
		for (auto asmReg : outInfo.mImplicitDefs)
		{
			if ((asmReg->mClass == BfAsmRegClass_GPR) && ((asmReg->mEncoding == 6) || (asmReg->mEncoding == 7)))
				isStringInst = true;
		}
		if (isStringInst)
		{
			_AddRegisterByName(outInfo.mImplicitDefs, countReg);
			_AddRegisterByName(outInfo.mImplicitUses, countReg);
		}
	}

	llvm::StringRef opcodeName = mLLVMState->mInstrInfo->getName(inst.getOpcode());
	if (opcodeName.starts_with("LOOP"))
	{
		_AddRegisterByName(outInfo.mImplicitDefs, countReg);
		_AddRegisterByName(outInfo.mImplicitUses, countReg);
		if (opcodeName != "LOOP")
			_AddStatus(outInfo.mStatusUses, BfAsmStatusFlags_EFlags);
	}

	const char* stackReg = (mMachineType == BfMachineType_x64) ? "rsp" : "esp";
	const char* frameReg = (mMachineType == BfMachineType_x64) ? "rbp" : "ebp";
	if (opcodeName == "ENTER")
	{
		_AddRegisterByName(outInfo.mImplicitDefs, stackReg);
		_AddRegisterByName(outInfo.mImplicitDefs, frameReg);
		_AddRegisterByName(outInfo.mImplicitUses, stackReg);
		_AddRegisterByName(outInfo.mImplicitUses, frameReg);
		outInfo.mMayLoad = true;
		outInfo.mMayStore = true;
	}

	for (int segIdx = 0; gBfAsmSegmentNames[segIdx] != NULL; segIdx++)
	{
		const char* segName = gBfAsmSegmentNames[segIdx];
		llvm::StringRef checkName = opcodeName;
		if ((checkName.consume_front("PUSH")) && (checkName.consume_front_insensitive(segName)))
		{
			_AddRegisterByName(outInfo.mImplicitDefs, stackReg);
			_AddRegisterByName(outInfo.mImplicitUses, stackReg);
			_AddRegisterByName(outInfo.mImplicitUses, segName);
			outInfo.mMayStore = true;
		}
		else if ((checkName.consume_front("POP")) && (checkName.consume_front_insensitive(segName)))
		{
			_AddRegisterByName(outInfo.mImplicitDefs, stackReg);
			_AddRegisterByName(outInfo.mImplicitUses, stackReg);
			_AddRegisterByName(outInfo.mImplicitDefs, segName);
			outInfo.mMayLoad = true;
		}
		else if ((checkName.consume_front("L")) && (checkName.consume_front_insensitive(segName)) && (checkName.ends_with("rm")))
		{
			// Loads a far pointer
			_AddRegisterByName(outInfo.mImplicitDefs, segName);
			outInfo.mMayLoad = true;
		}
	}

	// Many instructions with unmodeled side effects (including the string instructions) don't specify how they access memory
	if ((hasMemOperand) && (!outInfo.mMayLoad) && (!outInfo.mMayStore) && (instrDesc.hasUnmodeledSideEffects()))
	{
		outInfo.mMayLoad = true;
		outInfo.mMayStore = true;
	}

	if ((opcodeName.starts_with("FARJMP")) || (opcodeName.starts_with("JMPABS")))
	{
		outInfo.mIsBranch = true;
		outInfo.mIsIndirectBranch = true;
	}

	outInfo.mSuccess = true;
	if (IsInNameList(gUnknownEffectMnemonics, mnemonic))
	{
		outInfo.mUnknownEffects = true;
		outInfo.mUnknownReason = StrFormat("the register effects of '%s' aren't known", mnemonic.c_str());
	}
	else if (outInfo.mIsCall)
	{
		outInfo.mUnknownEffects = true;
		outInfo.mUnknownReason = "the called code can modify any register";
	}
	else if (outInfo.mIsReturn)
	{
		outInfo.mUnknownEffects = true;
		outInfo.mUnknownReason = "this leaves the assembly block";
	}
	else if (outInfo.mIsIndirectBranch)
	{
		outInfo.mUnknownEffects = true;
		outInfo.mUnknownReason = "the target of an indirect jump isn't known";
	}

	auto _Overlaps = [&](const Array<const BfAsmRegister*>& registers, const BfAsmRegister* checkReg)
		{
			for (auto asmReg : registers)
			{
				if (registerInfo->regsOverlap(llvm::MCRegister(asmReg->mLLVMReg), llvm::MCRegister(checkReg->mLLVMReg)))
					return true;
			}
			return false;
		};

	for (auto& operand : operands)
	{
		BfAsmOperandInfo operandInfo;
		operandInfo.mKind = BfAsmOperandKind_Other;
		operandInfo.mRegister = FindRegister(operand);
		operandInfo.mIsRead = false;
		operandInfo.mIsWritten = false;
		if (operandInfo.mRegister != NULL)
		{
			operandInfo.mKind = BfAsmOperandKind_Register;
			operandInfo.mIsWritten = (_Overlaps(outInfo.mExplicitDefs, operandInfo.mRegister)) ||
				(_Overlaps(outInfo.mImplicitDefs, operandInfo.mRegister));
			operandInfo.mIsRead = (_Overlaps(outInfo.mExplicitUses, operandInfo.mRegister)) ||
				(_Overlaps(outInfo.mImplicitUses, operandInfo.mRegister));
		}
		else if (operand.Contains('['))
		{
			operandInfo.mKind = BfAsmOperandKind_Memory;
			operandInfo.mIsRead = outInfo.mMayLoad;
			operandInfo.mIsWritten = outInfo.mMayStore;
		}
		outInfo.mOperands.Add(operandInfo);
	}

	// These access both their operand and the stack
	bool isPop = opcodeName.starts_with("POP");
	if ((isPop) || (opcodeName.starts_with("PUSH")) || (outInfo.mIsCall) || (outInfo.mIsBranch))
	{
		for (auto& operandInfo : outInfo.mOperands)
		{
			if (operandInfo.mKind != BfAsmOperandKind_Memory)
				continue;
			operandInfo.mIsRead = (!isPop) || (opcodeName.starts_with("POPCNT"));
			operandInfo.mIsWritten = (isPop) && (!opcodeName.starts_with("POPCNT"));
		}
	}

	return true;
}

//////////////////////////////////////////////////////////////////////////

// Our LLVM dependency package doesn't include the headers for reading object files, but we only need to get the code and the labels
//  out of the object that the assembler just created
#define ELF_SHT_SYMTAB 2
#define ELF_SHT_RELA 4
#define ELF_SHT_REL 9
#define ELF_SHT_NOBITS 8
#define ELF_SHF_ALLOC 2
#define ELF_SHF_EXECINSTR 4

namespace
{
	class ELFReader
	{
	public:
		struct Section
		{
			uint32 mType;
			uint64 mFlags;
			uint64 mOffset;
			uint64 mSize;
			uint32 mLink;
		};

		const char* mData;
		int mSize;
		bool mIsValid;
		bool mIs64Bit;
		Array<Section> mSections;

	public:
		ELFReader(const char* data, int size)
		{
			mData = data;
			mSize = size;
			mIsValid = false;
			if ((size < 0x34) || (memcmp(data, "\x7F" "ELF", 4) != 0))
				return;
			mIs64Bit = data[4] == 2;

			uint64 sectionsOffset = mIs64Bit ? Read<uint64>(0x28) : Read<uint32>(0x20);
			int sectionSize = Read<uint16>(mIs64Bit ? 0x3A : 0x2E);
			int sectionCount = Read<uint16>(mIs64Bit ? 0x3C : 0x30);
			for (int sectionIdx = 0; sectionIdx < sectionCount; sectionIdx++)
			{
				uint64 offset = sectionsOffset + (uint64)sectionIdx * sectionSize;
				Section section;
				section.mType = Read<uint32>(offset + 4);
				section.mFlags = mIs64Bit ? Read<uint64>(offset + 8) : Read<uint32>(offset + 8);
				section.mOffset = mIs64Bit ? Read<uint64>(offset + 0x18) : Read<uint32>(offset + 0x10);
				section.mSize = mIs64Bit ? Read<uint64>(offset + 0x20) : Read<uint32>(offset + 0x14);
				section.mLink = Read<uint32>(offset + (mIs64Bit ? 0x28 : 0x18));
				if ((section.mType != ELF_SHT_NOBITS) &&
					((section.mOffset > (uint64)mSize) || (section.mSize > (uint64)mSize - section.mOffset)))
					return;
				mSections.Add(section);
			}
			mIsValid = true;
		}

		template <typename T>
		T Read(uint64 offset)
		{
			T value = 0;
			if (offset + sizeof(T) <= (uint64)mSize)
				memcpy(&value, mData + offset, sizeof(T));
			return value;
		}

		// Names are null-terminated by the string table
		const char* GetSymbolName(const Section& symbolTable, uint64 symbolOffset)
		{
			if (symbolTable.mLink >= (uint32)mSections.size())
				return "";
			auto& stringTable = mSections[symbolTable.mLink];
			uint32 nameOffset = Read<uint32>(symbolOffset);
			if (nameOffset >= stringTable.mSize)
				return "";
			return mData + stringTable.mOffset + nameOffset;
		}

		uint64 GetRelocationOffset(const Section& relocations)
		{
			return mIs64Bit ? Read<uint64>(relocations.mOffset) : Read<uint32>(relocations.mOffset);
		}

		// Returns an empty string for section-relative relocations
		String GetRelocationSymbolName(const Section& relocations)
		{
			if (relocations.mLink >= (uint32)mSections.size())
				return "";
			auto& symbolTable = mSections[relocations.mLink];
			uint64 symbolIdx = mIs64Bit ? (Read<uint64>(relocations.mOffset + 8) >> 32) : (Read<uint32>(relocations.mOffset + 4) >> 8);
			return GetSymbolName(symbolTable, symbolTable.mOffset + symbolIdx * (mIs64Bit ? 24 : 16));
		}

		template <typename TFunc>
		void ForEachSymbol(const TFunc& func)
		{
			for (auto& section : mSections)
			{
				if (section.mType != ELF_SHT_SYMTAB)
					continue;
				int symbolSize = mIs64Bit ? 24 : 16;
				for (uint64 offset = section.mOffset; offset + symbolSize <= section.mOffset + section.mSize; offset += symbolSize)
					func(GetSymbolName(section, offset), mIs64Bit ? Read<uint64>(offset + 8) : Read<uint32>(offset + 4));
			}
		}
	};
}

bool BfAsmTarget::Assemble(const StringImpl& intelText, Array<uint8>& outBytes, Array<int>* outLineOffsets, String& outError, int* outErrorLine)
{
	outBytes.Clear();
	if (outLineOffsets != NULL)
		outLineOffsets->Clear();
	outError.Clear();
	if (outErrorLine != NULL)
		*outErrorLine = -1;

	// Every line starts with a label of ours, whose address we can then find in the object file
	const char* linePrefix = "__bf_asm_line_";
	String text;
	int lineCount = 0;
	int lineStart = 0;
	while (lineStart <= (int)intelText.length())
	{
		int lineEnd = lineStart;
		while ((lineEnd < (int)intelText.length()) && (intelText[lineEnd] != '\n'))
			lineEnd++;

		String line = intelText.Substring(lineStart, lineEnd - lineStart);
		String mnemonic;
		int mnemonicStart = 0;
		Array<String> operands;
		SplitInstruction(line, mnemonic, mnemonicStart, operands);
		if (mnemonic == "_emit")
			line = line.Substring(0, mnemonicStart) + ".byte" + line.Substring(mnemonicStart + mnemonic.length());

		text += StrFormat("%s%d: ", linePrefix, lineCount);
		text += line;
		text += "\n";
		lineCount++;
		lineStart = lineEnd + 1;
	}

	ParseSession session(mLLVMState, text);
	llvm::SmallVector<char, 1024> objectData;
	{
		llvm::raw_svector_ostream objectStream(objectData);
		auto target = mLLVMState->mTarget;
		std::unique_ptr<llvm::MCAsmBackend> asmBackend(target->createMCAsmBackend(*mLLVMState->mSubtargetInfo, *mLLVMState->mRegisterInfo, session.mOptions));
		std::unique_ptr<llvm::MCCodeEmitter> codeEmitter(target->createMCCodeEmitter(*mLLVMState->mInstrInfo, *session.mContext));
		std::unique_ptr<llvm::MCObjectWriter> objectWriter = asmBackend->createObjectWriter(objectStream);
		std::unique_ptr<llvm::MCStreamer> streamer(target->createMCObjectStreamer(mLLVMState->mTriple, *session.mContext, std::move(asmBackend),
			std::move(objectWriter), std::move(codeEmitter), *mLLVMState->mSubtargetInfo));
		session.Run(*streamer, true);
	}
	if (session.mHasError)
	{
		outError = session.mError;
		if (outErrorLine != NULL)
			*outErrorLine = session.mErrorLine;
		return false;
	}

	ELFReader reader(objectData.data(), (int)objectData.size());
	if (!reader.mIsValid)
	{
		outError = "Unable to read the assembled code";
		return false;
	}

	Array<int> lineOffsets;
	lineOffsets.Resize(lineCount);
	reader.ForEachSymbol([&](const char* name, uint64 value)
		{
			int prefixLen = (int)strlen(linePrefix);
			if (strncmp(name, linePrefix, prefixLen) != 0)
				return;
			int lineIdx = atoi(name + prefixLen);
			if ((lineIdx >= 0) && (lineIdx < lineCount))
				lineOffsets[lineIdx] = (int)value;
		});

	for (auto& section : reader.mSections)
	{
		if (((section.mType == ELF_SHT_REL) || (section.mType == ELF_SHT_RELA)) && (section.mSize != 0))
		{
			String symbolName = reader.GetRelocationSymbolName(section);
			if (symbolName.IsEmpty())
				outError = "Absolute addresses aren't supported";
			else
				outError = StrFormat("Undefined label '%s'", symbolName.c_str());

			if (outErrorLine != NULL)
			{
				// The last line that starts at or before the address that needs to be relocated
				int64 relocationOffset = (int64)reader.GetRelocationOffset(section);
				for (int lineIdx = 0; lineIdx < lineCount; lineIdx++)
				{
					if (lineOffsets[lineIdx] <= relocationOffset)
						*outErrorLine = lineIdx;
				}
			}
			return false;
		}

		if (((section.mFlags & ELF_SHF_ALLOC) == 0) || (section.mSize == 0))
			continue;
		if (((section.mFlags & ELF_SHF_EXECINSTR) == 0) || (!outBytes.IsEmpty()))
		{
			outBytes.Clear();
			outError = "Only code is supported";
			return false;
		}
		outBytes.Insert(0, (const uint8*)reader.mData + section.mOffset, (intptr)section.mSize);
	}

	if (outLineOffsets != NULL)
		*outLineOffsets = lineOffsets;
	return true;
}
