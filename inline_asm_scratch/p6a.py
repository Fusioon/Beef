from rw import rw
rw('Compiler/BfInlineAsm.h', [
('''// Knowledge about the assembly language of a target, in Intel syntax.
//
// This can be used from multiple threads: the LLVM tables are immutable after creation, everything that LLVM mutates while parsing is
//  created for each call, and mCritSect guards the lazily created mnemonic data.
''','''enum BfAsmOperandTypeKind : uint8
{
	BfAsmOperandTypeKind_FixedRegister, // Only accepts mRegister
	BfAsmOperandTypeKind_Register,
	BfAsmOperandTypeKind_Memory,
	BfAsmOperandTypeKind_Immediate,
	BfAsmOperandTypeKind_Label
};

// Something that an operand can be
struct BfAsmOperandType
{
	BfAsmOperandTypeKind mKind;
	BfAsmRegClass mRegClass; // For registers
	int mBitSize; // For registers and memory. This is zero for memory when any size is accepted.
	const BfAsmRegister* mRegister;

	bool operator==(const BfAsmOperandType& other) const
	{
		return (mKind == other.mKind) && (mRegClass == other.mRegClass) && (mBitSize == other.mBitSize) && (mRegister == other.mRegister);
	}

	bool Accepts(const BfAsmRegister* asmReg) const;
	String ToString() const; // Such as 'r64', 'm32', 'xmm', or 'imm'
};

// One combination of operands. Every operand has a list of alternatives.
class BfAsmForm
{
public:
	Array<Array<BfAsmOperandType>> mOperands;

public:
	String ToString(const StringImpl& mnemonic) const;
};

class BfAsmMnemonicInfo
{
public:
	Array<BfAsmForm> mForms; // Empty when they can't be found, which includes most aliases

public:
	// Returns whether there's any information about the operand
	bool GetOperandTypes(int operandIdx, Array<BfAsmOperandType>& outTypes) const;
};

// Knowledge about the assembly language of a target, in Intel syntax.
//
// This can be used from multiple threads: the LLVM tables are immutable after creation, everything that LLVM mutates while parsing is
//  created for each call, and mCritSect guards the lazily created mnemonic data. Creating the list of mnemonics takes long enough that
//  it has a separate mMnemonicsCritSect, so that it doesn't block anything else.
'''),
('''	CritSect mCritSect;
	Array<String> mMnemonics;
	bool mHasMnemonics;
	Dictionary<String, bool> mMnemonicCache;
''','''	CritSect mMnemonicsCritSect; // Gets locked before mCritSect
	Array<String> mMnemonics;
	bool mHasMnemonics;
	BfpThread* mWarmUpThread;
	volatile bool mCancelWarmUp;

	CritSect mCritSect;
	Dictionary<String, bool> mMnemonicCache;
	Dictionary<String, Array<uint32>> mMnemonicOpcodes;
	Dictionary<String, BfAsmMnemonicInfo*> mMnemonicInfos;
'''),
('''	void InitMnemonics();
	bool TryMnemonic(const StringImpl& mnemonic, String* outError);
''','''	static void BFP_CALLTYPE WarmUpThreadProc(void* param);
	bool InitMnemonics(bool isWarmUp);
	void InitMnemonicOpcodes();
	void InitMnemonicInfo(const StringImpl& mnemonic, BfAsmMnemonicInfo* mnemonicInfo);
	bool TryParse(const StringImpl& text, String* outError); // Returns true if it's a single instruction
	bool TryMnemonic(const StringImpl& mnemonic, String* outError);
'''),
('''	const Array<String>& GetMnemonics();
''','''	const Array<String>& GetMnemonics();
	// Creates the list for GetMnemonics on another thread. Does nothing if that has already been started.
	void WarmUp();
	// Must be called before the program exits
	static void Shutdown();
	// Which operands an instruction accepts. Never returns NULL, and the result never gets deleted. This is only meant for helping
	//  the user, since it doesn't include every alias or anything that we don't support.
	const BfAsmMnemonicInfo* GetMnemonicInfo(const StringView& mnemonic);
'''),
])
rw('Compiler/BfInlineAsm.cpp', [
('''	mMachineType = machineType;
	mLLVMState = new LLVMState();
	mHasMnemonics = false;
}

BfAsmTarget::~BfAsmTarget()
{
	delete mLLVMState;
}
''','''	mMachineType = machineType;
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
'''),
('''	static CritSect sCritSect;
	static BfAsmTarget* sTargets[2] = { NULL };
	static bool sTargetFailed''','''	static bool sTargetFailed'''),
('''	AutoCrit autoCrit(sCritSect);
	if ((sTargets[targetIdx] == NULL) && (!sTargetFailed[targetIdx]))''','''	AutoCrit autoCrit(gAsmTargetCritSect);
	if ((gAsmTargets[targetIdx] == NULL) && (!sTargetFailed[targetIdx]))'''),
('''			sTargets[targetIdx] = asmTarget;''','''			gAsmTargets[targetIdx] = asmTarget;'''),
('''	return sTargets[targetIdx];
''','''	return gAsmTargets[targetIdx];
'''),
('''// Tries to parse the mnemonic without any operands. The most common result is that this fails because operands are expected, which
//  still means that it's a mnemonic.
bool BfAsmTarget::TryMnemonic(const StringImpl& mnemonic, String* outError)
{
	ParseSession session(mLLVMState, mnemonic);
	AnalyzeStreamer streamer(*session.mContext);
	mLLVMState->mTarget->createNullTargetStreamer(streamer);
	if (session.Run(streamer, false))
		return !streamer.mInsts.empty();
	if (outError != NULL)
		*outError = session.mError;
	return !session.mError.StartsWith("invalid instruction mnemonic");
}
''','''bool BfAsmTarget::TryParse(const StringImpl& text, String* outError)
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
'''),
('''	AutoCrit autoCrit(mCritSect);
	bool* isValidPtr = NULL;
	if (mMnemonicCache.TryGetValue(mnemonic, &isValidPtr))
		return *isValidPtr;
	bool isValid = TryMnemonic(mnemonic, NULL);
	mMnemonicCache[mnemonic] = isValid;
	return isValid;
}

const Array<String>& BfAsmTarget::GetMnemonics()
{
	AutoCrit autoCrit(mCritSect);
	if (!mHasMnemonics)
	{
		InitMnemonics();
		mHasMnemonics = true;
	}
	return mMnemonics;
}

void BfAsmTarget::InitMnemonics()
{
''','''	{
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
'''),
('''	for (auto& mnemonic : candidates)
	{
		if ((!IsWord(mnemonic))''','''	for (auto& mnemonic : candidates)
	{
		if ((isWarmUp) && (mCancelWarmUp))
		{
			mMnemonics.Clear();
			return false;
		}

		if ((!IsWord(mnemonic))'''),
('''			continue;
		mMnemonicCache[mnemonic] = true;
''','''			continue;
		{
			AutoCrit autoCrit(mCritSect);
			mMnemonicCache[mnemonic] = true;
		}
'''),
('''			return strcmp(lhs.c_str(), rhs.c_str()) < 0;
		});
}
''','''			return strcmp(lhs.c_str(), rhs.c_str()) < 0;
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
		String mnemonic = FromStringRef(llvm::StringRef(mnemonicPair.first).trim());
		MakeLower(mnemonic);
		mMnemonicOpcodes[mnemonic].Add(opcode);
	}
}

// Whether the name ends in something like '64i32', which has the accumulator as an operand that isn't in the description
static bool HasImplicitAccumulator(const llvm::StringRef& opcodeName)
{
	if ((opcodeName.starts_with("PUSH")) || (opcodeName.starts_with("AA")) || (opcodeName.starts_with("XBEGIN")))
		return false;
	auto prefix = opcodeName.rtrim("0123456789");
	if ((prefix.size() == opcodeName.size()) || (!prefix.consume_back("i")))
		return false;
	return (!prefix.empty()) && (isdigit((uint8)prefix.back()));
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

	Array<uint32>* opcodes = NULL;
	if (!mMnemonicOpcodes.TryGetValue(baseName, &opcodes))
		return;

	// For checking the operands with the parser, since the descriptions don't contain everything that is required
	struct Sample
	{
		BfAsmOperandType mType;
		String mText;
	};

	HashSet<String> triedForms;
	for (auto opcode : *opcodes)
	{
		auto& instrDesc = instrInfo->get(opcode);
		llvm::StringRef opcodeName = instrInfo->getName(opcode);

		// These need APX
		if ((opcodeName.contains("_ND")) || (opcodeName.contains("_NF")) || (opcodeName.contains("_EVEX")) || (opcodeName.contains("_REX2")))
			continue;
		if (HasImplicitAccumulator(opcodeName))
			continue;

		Array<Sample> samples;
		int memorySampleIdx = -1;
		bool isSupported = true;
		bool isStringInst = false;

		auto _AddFixedRegister = [&](const char* name)
			{
				auto asmReg = FindRegister(name);
				samples.Add(Sample { { BfAsmOperandTypeKind_FixedRegister, asmReg->mClass, asmReg->mBitSize, asmReg }, asmReg->mName });
			};

		int operandCount = (int)instrDesc.getNumOperands();
		for (int operandIdx = 0; operandIdx < operandCount; operandIdx++)
		{
			auto& operandInfo = instrDesc.operands()[operandIdx];
			if (operandInfo.OperandType == llvm::MCOI::OPERAND_MEMORY)
			{
				int memOperandCount = 1;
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
			_AddFixedRegister("cl");
		else if ((opcodeName.starts_with("XCHG")) && (opcodeName.ends_with("ar")))
			continue;
		else if ((baseName == "in") || (baseName == "out"))
		{
			bool isPort = samples.IsEmpty();
			samples.Clear();
			const char* accumReg = (opcodeName.contains("8")) ? "al" : (opcodeName.contains("16")) ? "ax" : "eax";
			if (baseName == "in")
				_AddFixedRegister(accumReg);
			if (isPort)
				_AddFixedRegister("dx");
			else
				samples.Add(Sample { { BfAsmOperandTypeKind_Immediate, BfAsmRegClass_None, 0, NULL }, "1" });
			if (baseName == "out")
				_AddFixedRegister(accumReg);
		}

		String formKey;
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
'''),
])
