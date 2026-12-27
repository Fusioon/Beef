#pragma once

#include "BeefySysLib/Common.h"
#include "BeefySysLib/util/Array.h"
#include "BeefySysLib/util/CritSect.h"
#include "BeefySysLib/util/Dictionary.h"
#include "BeefySysLib/util/String.h"
#include "BfSystem.h"

NS_BF_BEGIN

// These are the names that are contextual in the syntax of an 'asm' block. Matching is case-insensitive.
bool BfAsmIsPrefixName(const StringView& name); // lock, rep, repe...
bool BfAsmIsSizeName(const StringView& name); // The part before the 'ptr'
bool BfAsmIsPtrName(const StringView& name);
bool BfAsmIsSegmentName(const StringView& name);
bool BfAsmIsCallerSavedName(const StringView& name); // Stands for a set of registers inside of 'clobbers'
int BfAsmGetSizeBits(const StringView& name); // Zero if this isn't a size name

// NULL-terminated lists, for autocomplete
extern const char* const gBfAsmPrefixNames[];
extern const char* const gBfAsmSizeNames[];
extern const char* const gBfAsmSegmentNames[];
extern const char* const gBfAsmClobberNames[]; // These can be used inside of 'clobbers', besides registers

enum BfAsmRegClass : uint8
{
	BfAsmRegClass_None,
	BfAsmRegClass_GPR,
	BfAsmRegClass_GPRHigh, // ah, bh, ch, dh
	BfAsmRegClass_XMM,
	BfAsmRegClass_YMM,
	BfAsmRegClass_ZMM,
	BfAsmRegClass_MMX,
	BfAsmRegClass_X87,
	BfAsmRegClass_Mask, // k0-k7
	BfAsmRegClass_Segment,
	BfAsmRegClass_Control,
	BfAsmRegClass_Debug,
	BfAsmRegClass_Tile,
	BfAsmRegClass_IP,
	// These don't have a name in the source, so FindRegister doesn't return them
	BfAsmRegClass_Flags, // eflags
	BfAsmRegClass_Status // mxcsr, fpsw, fpcw
};

class BfAsmRegister
{
public:
	String mName; // Intel name, lower case
	uint32 mLLVMReg;
	int mBitSize;
	BfAsmRegClass mClass;
	int mEncoding; // Hardware encoding
	bool mIsReserved; // The stack and instruction pointers can't be bound or clobbered
	const BfAsmRegister* mFullRegister; // The widest register that contains this one. Never NULL, can be 'this'
};

// State that isn't a register operand
enum BfAsmStatusFlags : uint8
{
	BfAsmStatusFlags_None = 0,
	BfAsmStatusFlags_EFlags = 1, // The arithmetic flags
	BfAsmStatusFlags_Direction = 2,
	BfAsmStatusFlags_X87 = 4, // x87 status and control words
	BfAsmStatusFlags_MXCSR = 8
};

enum BfAsmOperandKind : uint8
{
	BfAsmOperandKind_Other, // Immediates and labels
	BfAsmOperandKind_Register,
	BfAsmOperandKind_Memory
};

// An operand as it occurs in the source text
class BfAsmOperandInfo
{
public:
	BfAsmOperandKind mKind;
	const BfAsmRegister* mRegister; // For BfAsmOperandKind_Register

	// These are found through the register or the memory access rather than through the position of the operand, so when a register
	//  (or a register that overlaps with it) is used in multiple operands then all of them get marked with the combined effects.
	bool mIsRead;
	bool mIsWritten;
};

class BfAsmInstInfo
{
public:
	bool mSuccess;
	String mError;
	int mErrorColumn; // Zero-based index into the text, or -1

	// These hold the actual registers rather than the full ones - use mFullRegister for clobbers. Without duplicates.
	Array<const BfAsmRegister*> mExplicitDefs; // Written through an operand
	Array<const BfAsmRegister*> mImplicitDefs; // Written without being mentioned
	Array<const BfAsmRegister*> mExplicitUses; // Read through a (non-memory) operand
	Array<const BfAsmRegister*> mMemoryUses; // Address registers
	Array<const BfAsmRegister*> mImplicitUses;
	BfAsmStatusFlags mStatusDefs;
	BfAsmStatusFlags mStatusUses;

	Array<BfAsmOperandInfo> mOperands; // In source order

	bool mMayLoad;
	bool mMayStore;
	bool mTouchesX87Stack; // Uses the x87/MMX register stack, whose register effects can't be expressed as individual registers
	bool mIsCall;
	bool mIsReturn;
	bool mIsBranch;
	bool mIsIndirectBranch;
	bool mIsConditionalBranch;
	bool mIsDirective; // Data, doesn't have an instruction

	// The register effects can't be inferred from the instruction, so they must be specified explicitly
	bool mUnknownEffects;
	String mUnknownReason;

public:
	BfAsmInstInfo();
};

enum BfAsmOperandTypeKind : uint8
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
class BfAsmTarget
{
public:
	struct LLVMState;

	struct Opcode
	{
		uint32 mOpcode;
		String mFixedOperands; // Operands which are just part of the text for LLVM
	};

	BfMachineType mMachineType;
	LLVMState* mLLVMState;

	OwnedArray<BfAsmRegister> mRegisters;
	Dictionary<String, BfAsmRegister*> mRegisterMap;
	Dictionary<uint32, BfAsmRegister*> mLLVMRegisterMap;

	CritSect mMnemonicsCritSect; // Gets locked before mCritSect
	Array<String> mMnemonics;
	bool mHasMnemonics;
	BfpThread* mWarmUpThread;
	volatile bool mCancelWarmUp;

	CritSect mCritSect;
	Dictionary<String, bool> mMnemonicCache;
	Dictionary<String, Array<Opcode>> mMnemonicOpcodes;
	Dictionary<String, BfAsmMnemonicInfo*> mMnemonicInfos;

protected:
	BfAsmTarget(BfMachineType machineType);
	~BfAsmTarget();

	bool Init();
	void InitRegisters();
	static void BFP_CALLTYPE WarmUpThreadProc(void* param);
	bool InitMnemonics(bool isWarmUp);
	void InitMnemonicOpcodes();
	void InitMnemonicInfo(const StringImpl& mnemonic, BfAsmMnemonicInfo* mnemonicInfo);
	bool TryParse(const StringImpl& text, String* outError); // Returns true if it's a single instruction
	bool TryMnemonic(const StringImpl& mnemonic, String* outError);
	const BfAsmRegister* GetLLVMRegister(uint32 llvmReg);

public:
	// Returns NULL if inline assembly isn't supported for the machine type. The result is shared and never gets deleted.
	static BfAsmTarget* Get(BfMachineType machineType);

	// Case-insensitive. Returns NULL for registers that don't exist in the target's mode.
	const BfAsmRegister* FindRegister(const StringView& name);
	const OwnedArray<BfAsmRegister>& GetRegisters() { return mRegisters; }
	// The general-purpose register of the specified size that starts at the lowest bit of the same full register. Can return NULL.
	const BfAsmRegister* GetSizedRegister(const BfAsmRegister* asmReg, int bitSize);
	// The full registers that a function with the C calling convention is allowed to change. Status registers aren't included.
	//  'simdSetting' is the widest instruction set the compiled code can use. This matters because Win64 functions only preserve the
	//  low 128 bits of xmm6-xmm15, and the registers that only exist with AVX-512 can't hold anything without it.
	void GetCallerSavedRegisters(BfPlatformType platformType, BfSIMDSetting simdSetting, Array<const BfAsmRegister*>& outRegs);

	// Case-insensitive. Prefixes aren't mnemonics. The supported data directives (such as '.byte' and '_emit') are.
	bool IsMnemonic(const StringView& name);
	// Sorted. The first call is slow, since this has to verify every mnemonic.
	const Array<String>& GetMnemonics();
	// Creates the list for GetMnemonics on another thread. Does nothing if that has already been started.
	void WarmUp();
	// Must be called before the program exits
	static void Shutdown();
	// Which operands an instruction accepts. Never returns NULL, and the result never gets deleted. This is only meant for helping
	//  the user, since it doesn't include every alias or anything that we don't support.
	const BfAsmMnemonicInfo* GetMnemonicInfo(const StringView& mnemonic);

	// Analyzes a single instruction, including its prefixes. All operands must already be registers, immediates, memory expressions, or
	//  (for branches) labels, which don't have to be defined.
	bool AnalyzeInstruction(const StringImpl& intelText, BfAsmInstInfo& outInfo);

	// Assembles lines of instructions and labels to position-independent machine code. Fails if anything needs a relocation.
	//  'outLineOffsets' gets the offset of every line in the text, including lines without an instruction.
	bool Assemble(const StringImpl& intelText, Array<uint8>& outBytes, Array<int>* outLineOffsets, String& outError, int* outErrorLine = NULL);
};

NS_BF_END
