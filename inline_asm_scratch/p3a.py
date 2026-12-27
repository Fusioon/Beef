exec(open(__file__.replace('p3a.py','rw.py')).read())
rw('Compiler/BfIRBuilder.h',[
('''	BfIRCmd_Fence,
	BfIRCmd_StackSave,
''','''	BfIRCmd_Fence,
	BfIRCmd_InlineAsm,
	BfIRCmd_StackSave,
'''),
('''class BfIRBuilder : public BfIRConstHolder
''','''//////////////////////////////////////////////////////////////////////////

enum BfIRInlineAsmOperandKind : uint8
{
	BfIRInlineAsmOperandKind_In, // mValue goes into the register
	BfIRInlineAsmOperandKind_Out, // The register gets stored at mAddr
	BfIRInlineAsmOperandKind_InOut, // Both
	BfIRInlineAsmOperandKind_Mem // The memory at mAddr
};

enum BfIRInlineAsmRegClass : uint8
{
	BfIRInlineAsmRegClass_GPR, // An integer of mBitSize
	BfIRInlineAsmRegClass_XMM // A 'float' or 'double', depending on mBitSize
};

enum BfIRInlineAsmOperandFlags : uint8
{
	BfIRInlineAsmOperandFlags_None = 0,
	// The code changes the register of an 'In' operand, so the register doesn't hold the input value anymore afterwards. This isn't set
	//  for a fixed register that is also used by an 'Out' operand.
	BfIRInlineAsmOperandFlags_Modified = 1,
	// A compiler-chosen register that is used in the same instruction as ah/bh/ch/dh, so its encoding can't need a REX prefix (ie: it
	//  must be the a, b, c, or d register)
	BfIRInlineAsmOperandFlags_NoRex = 2,
	// How the code accesses a 'Mem' operand. Neither is set for something like 'lea', which just needs the address.
	BfIRInlineAsmOperandFlags_MemRead = 4,
	BfIRInlineAsmOperandFlags_MemWritten = 8
};

enum BfIRInlineAsmFlags : uint8
{
	BfIRInlineAsmFlags_None = 0,
	BfIRInlineAsmFlags_ClobbersMemory = 1, // Accesses memory other than through the 'Mem' operands
	BfIRInlineAsmFlags_UsesStack = 2 // Moves the stack pointer. It always gets restored by the end of the code.
};

struct BfIRInlineAsmOperandBase
{
	BfIRInlineAsmOperandKind mKind;
	BfIRInlineAsmRegClass mRegClass;
	BfIRInlineAsmOperandFlags mFlags;
	// The size of the value and of the register. For 'Mem' this is the size of the type, or zero if that's not a whole register size.
	int mBitSize;
	int mAlign; // Of mAddr, in bytes
	String mRegister; // Intel name in lower case, or empty if it's the choice of the backend

	BfIRInlineAsmOperandBase()
	{
		mKind = BfIRInlineAsmOperandKind_In;
		mRegClass = BfIRInlineAsmRegClass_GPR;
		mFlags = BfIRInlineAsmOperandFlags_None;
		mBitSize = 0;
		mAlign = 1;
	}

	bool HasValue() const { return (mKind == BfIRInlineAsmOperandKind_In) || (mKind == BfIRInlineAsmOperandKind_InOut); }
	bool HasAddr() const { return mKind != BfIRInlineAsmOperandKind_In; }
};

// Source position of a line in the text, zero-based
struct BfIRInlineAsmLine
{
	int mLine;
	int mColumn;
};

// Everything about an asm block that doesn't depend on values
struct BfIRInlineAsmBase
{
	// Intel syntax, with one instruction or label definition per line and without a newline at the end. These are the placeholders:
	//  $0   The operand with that index. Bound operands are replaced by the name of a register with the size of the operand, and memory
	//        operands by an address including the brackets. Operands with a fixed register don't occur, they are mentioned by name.
	//  $L0  The label with that index
	//  $$   A dollar sign
	String mText;
	int mLabelCount;
	BfIRInlineAsmFlags mFlags;
	// Everything that the code changes apart from the operands. These are full registers (such as 'rax', 'zmm0', 'st(0)', 'mm0').
	//  The arithmetic flags, direction flag, and x87/SSE status are not included, they must always be treated as clobbered.
	Array<String> mClobbers;
	Array<BfIRInlineAsmLine> mLines; // For every line in the text
	String mLocation; // The source location of the block, in a form that can be appended to an error message

	BfIRInlineAsmBase()
	{
		mLabelCount = 0;
		mFlags = BfIRInlineAsmFlags_None;
	}

	// 'getOperand' and 'getLabel' append what should replace the placeholder with that index
	template <typename TOperandFunc, typename TLabelFunc>
	void ExpandText(StringImpl& outText, const TOperandFunc& getOperand, const TLabelFunc& getLabel, const char* dollarStr = "$") const
	{
		int textLen = (int)mText.length();
		for (int i = 0; i < textLen; i++)
		{
			char c = mText[i];
			if ((c != '$') || (i + 1 >= textLen))
			{
				outText.Append(c);
				continue;
			}

			i++;
			if (mText[i] == '$')
			{
				outText += dollarStr;
				continue;
			}
			bool isLabel = mText[i] == 'L';
			if (isLabel)
				i++;
			int idx = 0;
			while ((i < textLen) && (mText[i] >= '0') && (mText[i] <= '9'))
				idx = idx * 10 + (mText[i++] - '0');
			i--;
			if (isLabel)
				getLabel(idx, outText);
			else
				getOperand(idx, outText);
		}
	}
};

struct BfIRInlineAsmOperand : public BfIRInlineAsmOperandBase
{
	BfIRValue mValue;
	BfIRValue mAddr;
};

struct BfIRInlineAsm : public BfIRInlineAsmBase
{
	Array<BfIRInlineAsmOperand> mOperands;
};

// Reads what BfIRBuilder::CreateInlineAsm wrote, for any code generator with a 'Read' method. TOperand is a BfIRInlineAsmOperandBase
//  with an mValue and an mAddr, and both are always assigned.
template <typename TCodeGen, typename TOperand>
void BfIRReadInlineAsm(TCodeGen& codeGen, BfIRInlineAsmBase& inlineAsm, Array<TOperand>& operands)
{
	int flags = 0;
	codeGen.Read(inlineAsm.mText);
	codeGen.Read(inlineAsm.mLocation);
	codeGen.Read(flags);
	inlineAsm.mFlags = (BfIRInlineAsmFlags)flags;
	codeGen.Read(inlineAsm.mLabelCount);

	int operandCount = 0;
	codeGen.Read(operandCount);
	for (int operandIdx = 0; operandIdx < operandCount; operandIdx++)
	{
		TOperand operand;
		int kind = 0;
		int regClass = 0;
		int operandFlags = 0;
		codeGen.Read(kind);
		codeGen.Read(regClass);
		codeGen.Read(operandFlags);
		codeGen.Read(operand.mBitSize);
		codeGen.Read(operand.mAlign);
		codeGen.Read(operand.mRegister);
		operand.mKind = (BfIRInlineAsmOperandKind)kind;
		operand.mRegClass = (BfIRInlineAsmRegClass)regClass;
		operand.mFlags = (BfIRInlineAsmOperandFlags)operandFlags;
		operand.mValue = NULL;
		operand.mAddr = NULL;
		if (operand.HasValue())
			codeGen.Read(operand.mValue);
		if (operand.HasAddr())
			codeGen.Read(operand.mAddr);
		operands.Add(operand);
	}

	int clobberCount = 0;
	codeGen.Read(clobberCount);
	for (int clobberIdx = 0; clobberIdx < clobberCount; clobberIdx++)
	{
		String clobber;
		codeGen.Read(clobber);
		inlineAsm.mClobbers.Add(clobber);
	}

	int lineCount = 0;
	codeGen.Read(lineCount);
	for (int lineIdx = 0; lineIdx < lineCount; lineIdx++)
	{
		BfIRInlineAsmLine line;
		codeGen.Read(line.mLine);
		codeGen.Read(line.mColumn);
		inlineAsm.mLines.Add(line);
	}
}

//////////////////////////////////////////////////////////////////////////

class BfIRBuilder : public BfIRConstHolder
'''),
('''	void CreateFence(BfIRFenceType fenceType);
''','''	void CreateFence(BfIRFenceType fenceType);
	void CreateInlineAsm(const BfIRInlineAsm& inlineAsm);
'''),
])
rw('Compiler/BfIRBuilder.cpp',[('''BfIRValue BfIRBuilder::CreateStackSave()
''','''void BfIRBuilder::CreateInlineAsm(const BfIRInlineAsm& inlineAsm)
{
	if (mIgnoreWrites)
		return;

	// This must match BfIRReadInlineAsm
	WriteCmd(BfIRCmd_InlineAsm, inlineAsm.mText, inlineAsm.mLocation, (int)inlineAsm.mFlags, inlineAsm.mLabelCount, (int)inlineAsm.mOperands.size());
	for (auto& operand : inlineAsm.mOperands)
	{
		WriteArg((int)operand.mKind, (int)operand.mRegClass, (int)operand.mFlags, operand.mBitSize, operand.mAlign, operand.mRegister);
		if (operand.HasValue())
			Write(operand.mValue);
		if (operand.HasAddr())
			Write(operand.mAddr);
	}
	Write((int)inlineAsm.mClobbers.size());
	for (auto& clobber : inlineAsm.mClobbers)
		Write(clobber);
	Write((int)inlineAsm.mLines.size());
	for (auto& line : inlineAsm.mLines)
		WriteArg(line.mLine, line.mColumn);
	NEW_CMD_INSERTED;
}

BfIRValue BfIRBuilder::CreateStackSave()
''')])
rw('Compiler/CeMachine.h',[('''	CeErrorKind_ObjectDynCheckFailed
''','''	CeErrorKind_ObjectDynCheckFailed,
	CeErrorKind_InlineAsm
''')])
rw('Compiler/CeMachine.cpp',[('''				_Fail("Dynamic cast check failed");
				break;
			default:
''','''				_Fail("Dynamic cast check failed");
				break;
			case CeErrorKind_InlineAsm:
				_Fail("Inline assembly cannot be executed at compile time");
				break;
			default:
''')])
rw('Backend/BeModule.h',[('''class BeFenceInst;
''','''class BeFenceInst;
class BeInlineAsmInst;
'''),('''	virtual void Visit(BeFenceInst* fenceInst) {}
''','''	virtual void Visit(BeFenceInst* fenceInst) {}
	virtual void Visit(BeInlineAsmInst* inlineAsmInst) {}
'''),('''	virtual void Visit(BeFenceInst* fenceInst) override;
''','''	virtual void Visit(BeFenceInst* fenceInst) override;
	virtual void Visit(BeInlineAsmInst* inlineAsmInst) override;
'''),('''class BeStackSaveInst : public BeInst
''','''struct BeInlineAsmOperand : public BfIRInlineAsmOperandBase
{
	BeValue* mValue; // Only for In and InOut, otherwise NULL
	BeValue* mAddr; // Only for Out, InOut, and Mem, otherwise NULL
};

class BeInlineAsmInst : public BeInst
{
public:
	BE_VALUE_TYPE(BeInlineAsmInst, BeInst);

	BfIRInlineAsmBase mInlineAsm;
	Array<BeInlineAsmOperand> mOperands;

	virtual void HashInst(BeHashContext& hashCtx) override
	{
		hashCtx.Mixin(TypeId);
		hashCtx.MixinStr(mInlineAsm.mText);
		hashCtx.MixinStr(mInlineAsm.mLocation);
		hashCtx.Mixin(mInlineAsm.mFlags);
		for (auto& operand : mOperands)
		{
			hashCtx.Mixin(operand.mKind);
			hashCtx.Mixin(operand.mRegClass);
			hashCtx.Mixin(operand.mFlags);
			hashCtx.Mixin(operand.mBitSize);
			hashCtx.Mixin(operand.mAlign);
			hashCtx.MixinStr(operand.mRegister);
			if (operand.mValue != NULL)
				operand.mValue->HashReference(hashCtx);
			if (operand.mAddr != NULL)
				operand.mAddr->HashReference(hashCtx);
		}
		hashCtx.Mixin((int)mInlineAsm.mClobbers.size());
		for (auto& clobber : mInlineAsm.mClobbers)
			hashCtx.MixinStr(clobber);
		for (auto& line : mInlineAsm.mLines)
		{
			hashCtx.Mixin(line.mLine);
			hashCtx.Mixin(line.mColumn);
		}
	}
};

class BeStackSaveInst : public BeInst
''')])
rw('Backend/BeModule.cpp',[('''void BeInliner::Visit(BeStackSaveInst* stackSaveInst)
''','''void BeInliner::Visit(BeInlineAsmInst* inlineAsmInst)
{
	auto destInlineAsmInst = AllocInstOwned(inlineAsmInst);
	destInlineAsmInst->mInlineAsm = inlineAsmInst->mInlineAsm;
	for (auto& operand : inlineAsmInst->mOperands)
	{
		BeInlineAsmOperand destOperand = operand;
		if (operand.mValue != NULL)
			destOperand.mValue = Remap(operand.mValue);
		if (operand.mAddr != NULL)
			destOperand.mAddr = Remap(operand.mAddr);
		destInlineAsmInst->mOperands.Add(destOperand);
	}
}

void BeInliner::Visit(BeStackSaveInst* stackSaveInst)
'''),('''				DISPLAY_INST0(BeFenceInst, "fence");
''','''				DISPLAY_INST0(BeFenceInst, "fence");
				case BeInlineAsmInst::TypeId:
					{
						auto castedInst = (BeInlineAsmInst*)inst;
						auto& inlineAsm = castedInst->mInlineAsm;
						str += "asm";
						if ((inlineAsm.mFlags & BfIRInlineAsmFlags_ClobbersMemory) != 0)
							str += " memory";
						if ((inlineAsm.mFlags & BfIRInlineAsmFlags_UsesStack) != 0)
							str += " stack";
						for (int operandIdx = 0; operandIdx < castedInst->mOperands.size(); operandIdx++)
						{
							auto& operand = castedInst->mOperands[operandIdx];
							const char* kindNames[] = { "in", "out", "inout", "mem" };
							str += StrFormat("%s $%d:%s", (operandIdx == 0) ? "" : ",", operandIdx, kindNames[operand.mKind]);
							if ((operand.mFlags & BfIRInlineAsmOperandFlags_Modified) != 0)
								str += " modified";
							if (!operand.mRegister.IsEmpty())
								str += " " + operand.mRegister;
							if (operand.mValue != NULL)
							{
								str += " ";
								dc.ToString(str, operand.mValue);
							}
							if (operand.mAddr != NULL)
							{
								str += " @";
								dc.ToString(str, operand.mAddr);
							}
						}
						str += " clobbers(";
						for (int clobberIdx = 0; clobberIdx < inlineAsm.mClobbers.size(); clobberIdx++)
						{
							if (clobberIdx > 0)
								str += ", ";
							str += inlineAsm.mClobbers[clobberIdx];
						}
						str += ")\\n    ";
						for (char c : inlineAsm.mText)
						{
							str += c;
							if (c == '\\n')
								str += "    ";
						}
					}
					break;
''')])
rw('Backend/BeMCContext.cpp',[('''			case BeStackSaveInst::TypeId:
			{
				auto stackVReg''','''			case BeInlineAsmInst::TypeId:
			{
				auto castedInst = (BeInlineAsmInst*)inst;
				SoftFail("Inline assembly is not yet supported by the Beef backend" + castedInst->mInlineAsm.mLocation);
			}
			break;
			case BeStackSaveInst::TypeId:
			{
				auto stackVReg''')])
rw('Backend/BeIRCodeGen.cpp',[('''	"Fence",
''','''	"Fence",
	"InlineAsm",
'''),('''	case BfIRCmd_StackSave:
''','''	case BfIRCmd_InlineAsm:
		{
			auto inst = mBeModule->AllocInstOwned<BeInlineAsmInst>();
			BfIRReadInlineAsm(*this, inst->mInlineAsm, inst->mOperands);
			SetResult(curId, inst);
		}
		break;
	case BfIRCmd_StackSave:
''')])
rw('Compiler/BfIRCodeGen.h',[('''	llvm::LLVMContext* mLLVMContext;
''','''	llvm::LLVMContext* mLLVMContext;
	Array<String> mInlineAsmLocations; // The 'srcloc' metadata of an asm block is the index in here
''')])
