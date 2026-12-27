#include "BfInlineAsm.h"
#include "BfCompiler.h"
#include "BfExprEvaluator.h"
#include "BfModule.h"
#include "BfParser.h"

#pragma warning(disable:4996)

USING_NS_BF;

NS_BF_BEGIN

// Checks an 'asm' statement, infers what its instructions modify, and creates the backend-neutral description of it.
//
// This all needs to work with incomplete nodes and in methods that don't generate any code, since that's how the IDE gets its errors.
class BfInlineAsmEvaluator
{
public:
	struct Binding
	{
		BfInlineAsmBinding* mNode;
		BfInlineAsmBindingKind mKind;
		String mName;
		const BfAsmRegister* mFixedReg; // NULL if the register is chosen by the backend
		BfIRInlineAsmRegClass mRegClass;
		int mBitSize;
		int mAlign;
		BfIRValue mValue;
		BfIRValue mAddr;
		BfExprEvaluator* mExprEvaluator; // For the target of an output
		int mOperandIdx;
		const BfAsmRegister* mStandInReg; // Takes the place of the chosen register for analyzing the instructions
		bool mFailed; // Already has an error
		bool mIsUnresolved; // Depends on a generic parameter
		bool mNoRex;

		Binding()
		{
			mNode = NULL;
			mKind = BfInlineAsmBindingKind_None;
			mFixedReg = NULL;
			mRegClass = BfIRInlineAsmRegClass_GPR;
			mBitSize = 0;
			mAlign = 1;
			mExprEvaluator = NULL;
			mOperandIdx = -1;
			mStandInReg = NULL;
			mFailed = false;
			mIsUnresolved = false;
			mNoRex = false;
		}

		bool HasInput() const { return (mKind == BfInlineAsmBindingKind_In) || (mKind == BfInlineAsmBindingKind_InOut); }
		bool HasOutput() const { return (mKind == BfInlineAsmBindingKind_Out) || (mKind == BfInlineAsmBindingKind_InOut); }
	};

	struct Label
	{
		BfIdentifierNode* mNode;
		String mName;
	};

	enum PartKind
	{
		PartKind_Text,
		PartKind_Binding,
		PartKind_Memory,
		PartKind_Label
	};

	// A piece of the text of an instruction
	struct Part
	{
		PartKind mKind;
		String mText;
		int mIdx;
	};

	struct Operand
	{
		BfInlineAsmOperand* mNode;
		Array<Part> mParts;
		const BfAsmRegister* mRegister; // When it's an explicit register
		int mMemoryIdx; // When it's the memory of a Beef value
		bool mIsLabel;
		bool mIsConstant;
		int64 mConstant;
		int mBitSize; // Of a memory operand, or zero if it isn't known

		Operand()
		{
			mNode = NULL;
			mRegister = NULL;
			mMemoryIdx = -1;
			mIsLabel = false;
			mIsConstant = false;
			mConstant = 0;
			mBitSize = 0;
		}
	};

	struct Instruction
	{
		BfInlineAsmInstruction* mNode;
		int mLabelIdx;
		String mPrefix;
		String mMnemonic; // Lower case, empty when there's just a label
		Array<Operand> mOperands;
		Array<const BfAsmRegister*> mMentionedRegs;
		bool mFailed;
		bool mIsUnresolved;
		bool mUsesStandIn;
		BfAsmInstInfo mInfo;

		Instruction()
		{
			mNode = NULL;
			mLabelIdx = -1;
			mFailed = false;
			mIsUnresolved = false;
			mUsesStandIn = false;
		}
	};

	// One mention of a Beef value as a memory operand
	struct Memory
	{
		BfExpression* mExpression;
		BfExprEvaluator* mExprEvaluator;
		BfTypedValue mResult;
		int mBitSize;
		int mOperandIdx;
		BfLocalVariable* mTempLocal; // The value of this local (without a field) needed to be copied for getting an address
	};

	enum ValueKind
	{
		ValueKind_Failed,
		ValueKind_Unresolved, // Depends on a generic parameter
		ValueKind_Constant,
		ValueKind_Memory
	};

public:
	BfModule* mModule;
	BfAsmTarget* mAsmTarget;
	BfInlineAsmStatement* mAsmStmt;
	bool mIs64Bit;
	int mRegisterBits;

	OwnedArray<BfExprEvaluator> mExprEvaluators;
	Array<Binding> mBindings;
	Array<Label> mLabels;
	OwnedArray<Instruction> mInstructions;
	Array<Memory> mMemory;

	Array<const BfAsmRegister*> mExplicitClobbers;
	bool mHasClobbersClause;

	Array<const BfAsmRegister*> mWrittenRegs; // Full registers, including the explicit clobbers
	bool mTouchesX87Stack;
	bool mClobbersMemory;
	bool mUsesStack;
	bool mHasUnknownEffects;

	bool mFailed;
	bool mIsUnresolved;

	BfIRInlineAsm mInlineAsm;

public:
	BfInlineAsmEvaluator(BfModule* module, BfAsmTarget* asmTarget, BfInlineAsmStatement* asmStmt)
	{
		mModule = module;
		mAsmTarget = asmTarget;
		mAsmStmt = asmStmt;
		mIs64Bit = asmTarget->mMachineType == BfMachineType_x64;
		mRegisterBits = mIs64Bit ? 64 : 32;
		mHasClobbersClause = false;
		mTouchesX87Stack = false;
		mClobbersMemory = false;
		mUsesStack = false;
		mHasUnknownEffects = false;
		mFailed = false;
		mIsUnresolved = false;
	}

	void Fail(const StringImpl& error, BfAstNode* refNode)
	{
		mFailed = true;
		mModule->Fail(error, refNode);
	}

	static void AddRegister(Array<const BfAsmRegister*>& registers, const BfAsmRegister* asmReg)
	{
		if (!registers.Contains(asmReg))
			registers.Add(asmReg);
	}

	static bool IsStackPointer(const BfAsmRegister* asmReg)
	{
		return (asmReg->mClass == BfAsmRegClass_GPR) && (asmReg->mIsReserved);
	}

	static bool IsFramePointer(const BfAsmRegister* asmReg)
	{
		return (asmReg->mClass == BfAsmRegClass_GPR) && (asmReg->mEncoding == 5);
	}

	BfExprEvaluator* CreateExprEvaluator()
	{
		auto exprEvaluator = new BfExprEvaluator(mModule);
		mExprEvaluators.Add(exprEvaluator);
		return exprEvaluator;
	}

	static BfExpression* RemoveParens(BfExpression* expr)
	{
		while (auto parenExpr = BfNodeDynCastExact<BfParenthesizedExpression>(expr))
			expr = parenExpr->mExpression;
		return expr;
	}

	// Only a bare identifier can be the name of something other than a Beef value
	static BfIdentifierNode* GetBareIdentifier(BfAstNode* node)
	{
		if (node == NULL)
			return NULL;
		return BfNodeDynCastExact<BfIdentifierNode>(node);
	}

	// Also handles the 'st(1)' form
	const BfAsmRegister* FindRegister(BfExpression* expr)
	{
		if (auto identifier = GetBareIdentifier(expr))
			return mAsmTarget->FindRegister(identifier->ToStringView());

		if (auto invocationExpr = BfNodeDynCastExact<BfInvocationExpression>(expr))
		{
			auto target = GetBareIdentifier(invocationExpr->mTarget);
			if ((target == NULL) || (mAsmTarget->FindRegister(target->ToStringView()) == NULL) || (invocationExpr->mArguments.size() != 1))
				return NULL;
			auto literalExpr = BfNodeDynCastExact<BfLiteralExpression>(invocationExpr->mArguments[0]);
			if ((literalExpr == NULL) || (!BfIRConstHolder::IsInt(literalExpr->mValue.mTypeCode)))
				return NULL;
			return mAsmTarget->FindRegister(StrFormat("%s(%d)", target->ToString().c_str(), literalExpr->mValue.mInt32));
		}
		return NULL;
	}

	Binding* FindBinding(const StringView& name, int* outIdx = NULL)
	{
		for (int bindingIdx = 0; bindingIdx < mBindings.size(); bindingIdx++)
		{
			auto& binding = mBindings[bindingIdx];
			if ((binding.mFixedReg == NULL) && (binding.mName == name))
			{
				if (outIdx != NULL)
					*outIdx = bindingIdx;
				return &binding;
			}
		}
		return NULL;
	}

	int FindLabel(const StringView& name)
	{
		for (int labelIdx = 0; labelIdx < mLabels.size(); labelIdx++)
		{
			if (mLabels[labelIdx].mName == name)
				return labelIdx;
		}
		return -1;
	}

	//////////////////////////////////////////////////////////////////////////
	// Bindings

	bool IsUnresolvedType(BfType* type)
	{
		return (type->IsVar()) || (type->IsLet()) || (type->IsGenericParam()) || (type->IsUnspecializedType());
	}

	// What kind of register can hold a type. This is the place for adding vector types.
	bool GetTypeRegister(BfType* type, BfIRInlineAsmRegClass& outRegClass, int& outBitSize)
	{
		mModule->PopulateType(type, BfPopulateType_Data);
		while ((type->IsTypedPrimitive()) && (!type->IsFunction()))
		{
			auto underlyingType = type->GetUnderlyingType();
			if ((underlyingType == NULL) || (underlyingType == type))
				return false;
			type = underlyingType;
		}

		outBitSize = type->mSize * 8;
		if (type->IsFloat())
		{
			outRegClass = BfIRInlineAsmRegClass_XMM;
			return true;
		}
		outRegClass = BfIRInlineAsmRegClass_GPR;
		return (type->IsIntegralOrBool()) || (type->IsPointer()) || (type->IsObjectOrInterface()) || (type->IsFunction()) || (type->IsNull());
	}

	// Sets the register class and size, and makes sure that a fixed register matches
	bool ResolveBindingType(Binding& binding, BfType* type, BfAstNode* refNode)
	{
		if (IsUnresolvedType(type))
		{
			binding.mIsUnresolved = true;
			return true;
		}

		if (!GetTypeRegister(type, binding.mRegClass, binding.mBitSize))
		{
			Fail(StrFormat("Type '%s' cannot be bound to a register", mModule->TypeToString(type).c_str()), refNode);
			return false;
		}

		bool isGPR = binding.mRegClass == BfIRInlineAsmRegClass_GPR;
		if (binding.mFixedReg == NULL)
		{
			if ((isGPR) && (binding.mBitSize > mRegisterBits))
			{
				Fail(StrFormat("Type '%s' (%d bytes) doesn't fit in a register of this target", mModule->TypeToString(type).c_str(),
					binding.mBitSize / 8), refNode);
				return false;
			}
			return true;
		}

		if (isGPR != (binding.mFixedReg->mClass == BfAsmRegClass_GPR))
		{
			Fail(StrFormat("Type '%s' cannot be bound to '%s', it needs %s register", mModule->TypeToString(type).c_str(), binding.mFixedReg->mName.c_str(),
				isGPR ? "a general-purpose" : "an xmm"), refNode);
			return false;
		}

		if ((isGPR) && (binding.mBitSize != binding.mFixedReg->mBitSize))
		{
			String error = StrFormat("Type '%s' (%d bytes) cannot be bound to '%s' (%d bytes)", mModule->TypeToString(type).c_str(),
				binding.mBitSize / 8, binding.mFixedReg->mName.c_str(), binding.mFixedReg->mBitSize / 8);
			auto sizedReg = mAsmTarget->GetSizedRegister(binding.mFixedReg, binding.mBitSize);
			if (sizedReg != NULL)
				error += StrFormat(", bind it to '%s' or cast the value", sizedReg->mName.c_str());
			else
				error += ", cast the value";
			Fail(error, refNode);
			return false;
		}
		return true;
	}

	bool ResolveInput(Binding& binding, BfExpression* expr)
	{
		auto typedValue = mModule->CreateValueFromExpression(expr, NULL, BfEvalExprFlags_AllowIntUnknown);
		if ((!typedValue) || (typedValue.mType == NULL))
			return false;

		if ((binding.mFixedReg != NULL) && (binding.mFixedReg->mClass == BfAsmRegClass_GPR) && (typedValue.mType->IsInteger()) &&
			(typedValue.mValue.IsConst()) && (!typedValue.IsAddr()))
		{
			// Constants adapt to the register like they do for assignments
			int regBits = binding.mFixedReg->mBitSize;
			if ((typedValue.mType->IsIntUnknown()) || (typedValue.mType->mSize * 8 != regBits))
			{
				BfTypeCode signedType = (regBits == 8) ? BfTypeCode_Int8 : (regBits == 16) ? BfTypeCode_Int16 : (regBits == 32) ? BfTypeCode_Int32 : BfTypeCode_Int64;
				BfTypeCode unsignedType = (regBits == 8) ? BfTypeCode_UInt8 : (regBits == 16) ? BfTypeCode_UInt16 : (regBits == 32) ? BfTypeCode_UInt32 : BfTypeCode_UInt64;
				auto castValue = mModule->Cast(expr, typedValue, mModule->GetPrimitiveType(signedType), BfCastFlags_SilentFail);
				if (!castValue)
					castValue = mModule->Cast(expr, typedValue, mModule->GetPrimitiveType(unsignedType), BfCastFlags_SilentFail);
				if (castValue)
					typedValue = castValue;
			}
		}
		mModule->FixIntUnknown(typedValue);

		if (!ResolveBindingType(binding, typedValue.mType, expr))
			return false;
		if (!binding.mIsUnresolved)
		{
			typedValue = mModule->LoadOrAggregateValue(typedValue);
			binding.mValue = typedValue.mValue;
		}
		return true;
	}

	bool ResolveOutput(Binding& binding, BfExpression* expr)
	{
		auto checkExpr = RemoveParens(expr);
		if (checkExpr == NULL)
			return false;

		auto exprEvaluator = CreateExprEvaluator();
		exprEvaluator->Evaluate(checkExpr);
		auto typedValue = mModule->RemoveRef(exprEvaluator->mResult);
		if ((!typedValue) || (typedValue.mType == NULL))
			return false;
		binding.mExprEvaluator = exprEvaluator;

		if (typedValue.mType->IsVar())
		{
			binding.mIsUnresolved = true;
			return true;
		}

		if (binding.mKind == BfInlineAsmBindingKind_InOut)
			exprEvaluator->CheckResultForReading(typedValue);
		if (!typedValue)
			return false;
		if ((!typedValue.IsAddr()) && (exprEvaluator->mResultLocalVar == NULL))
		{
			if (!IsUnresolvedType(typedValue.mType))
			{
				Fail(StrFormat("An '%s' binding needs a value that can be assigned to", (binding.mKind == BfInlineAsmBindingKind_Out) ? "out" : "inout"), expr);
				return false;
			}
		}
		else if (!exprEvaluator->CheckModifyResult(typedValue, checkExpr, "assign to"))
			return false;

		if (!ResolveBindingType(binding, typedValue.mType, expr))
			return false;
		if (!binding.mIsUnresolved)
		{
			binding.mAddr = typedValue.mValue;
			binding.mAlign = typedValue.mType->mAlign;
			if (binding.mKind == BfInlineAsmBindingKind_InOut)
				binding.mValue = mModule->LoadValue(typedValue).mValue;
		}
		return true;
	}

	void ResolveClobbers(BfInlineAsmBinding* bindingNode)
	{
		mHasClobbersClause = true;
		for (auto& regNode : bindingNode->mRegisters)
		{
			if (regNode == NULL)
				continue;
			auto asmReg = mAsmTarget->FindRegister(regNode->ToStringView());
			if (asmReg == NULL)
			{
				if ((regNode->Equals("memory")) || (regNode->Equals("flags")) || (regNode->Equals("cc")))
					Fail(StrFormat("'%s' is not a register. Changes to memory and flags are always expected.", regNode->ToString().c_str()), regNode);
				else
					Fail(StrFormat("'%s' is not a register", regNode->ToString().c_str()), regNode);
			}
			else if ((asmReg->mIsReserved) || (IsFramePointer(asmReg)))
				Fail(StrFormat("'%s' cannot be clobbered", asmReg->mName.c_str()), regNode);
			else
				AddRegister(mExplicitClobbers, asmReg->mFullRegister);
		}
	}

	void ResolveBindings()
	{
		for (auto& bindingNode : mAsmStmt->mBindings)
		{
			if (bindingNode == NULL)
				continue;

			Binding binding;
			binding.mNode = bindingNode;
			binding.mKind = bindingNode->GetKind();
			if (binding.mKind == BfInlineAsmBindingKind_Clobbers)
			{
				ResolveClobbers(bindingNode);
				continue;
			}

			if ((binding.mKind == BfInlineAsmBindingKind_None) || (bindingNode->mNameNode == NULL))
			{
				// The error for this has already been reported, but the expression can still be used by autocomplete
				mFailed = true;
				if (bindingNode->mExpression != NULL)
					mModule->CreateValueFromExpression(bindingNode->mExpression);
				continue;
			}

			auto nameNode = bindingNode->mNameNode;
			binding.mName = nameNode->ToString();
			binding.mFixedReg = mAsmTarget->FindRegister(binding.mName);
			if (binding.mFixedReg != NULL)
			{
				auto regClass = binding.mFixedReg->mClass;
				if (regClass == BfAsmRegClass_GPRHigh)
				{
					Fail(StrFormat("Register '%s' cannot be bound, bind '%s' and move the value", binding.mName.c_str(),
						mAsmTarget->GetSizedRegister(binding.mFixedReg, 8)->mName.c_str()), nameNode);
					binding.mFailed = true;
				}
				else if (((regClass != BfAsmRegClass_GPR) && (regClass != BfAsmRegClass_XMM)) || (binding.mFixedReg->mIsReserved) ||
					(IsFramePointer(binding.mFixedReg)))
				{
					Fail(StrFormat("Register '%s' cannot be bound", binding.mName.c_str()), nameNode);
					binding.mFailed = true;
				}
			}

			for (auto& checkBinding : mBindings)
			{
				if (binding.mFixedReg == NULL)
				{
					if ((checkBinding.mFixedReg == NULL) && (checkBinding.mName == binding.mName))
					{
						Fail(StrFormat("'%s' is already bound", binding.mName.c_str()), nameNode);
						binding.mFailed = true;
						break;
					}
				}
				else if ((checkBinding.mFixedReg != NULL) && (checkBinding.mFixedReg->mFullRegister == binding.mFixedReg->mFullRegister))
				{
					bool sameInput = (checkBinding.HasInput()) && (binding.HasInput());
					bool sameOutput = (checkBinding.HasOutput()) && (binding.HasOutput());
					if ((sameInput) || (sameOutput))
					{
						if (checkBinding.mFixedReg == binding.mFixedReg)
							Fail(StrFormat("Register '%s' is already bound as an %s", binding.mName.c_str(), sameInput ? "input" : "output"), nameNode);
						else
							Fail(StrFormat("Register '%s' is already bound as an %s through '%s'", binding.mName.c_str(), sameInput ? "input" : "output",
								checkBinding.mFixedReg->mName.c_str()), nameNode);
						binding.mFailed = true;
						break;
					}
				}
			}

			BfExpression* expr = bindingNode->mExpression;
			if ((expr == NULL) && (bindingNode->mEqualsToken == NULL))
			{
				if (binding.mFixedReg != NULL)
				{
					Fail(StrFormat("Binding a register needs a value, such as '%s %s = value'", bindingNode->mKindNode->ToString().c_str(), binding.mName.c_str()), nameNode);
					binding.mFailed = true;
				}
				else
					expr = nameNode;
			}

			// Always do this, so there can be errors for both the register and the value
			if ((expr == NULL) || (!((binding.HasOutput()) ? ResolveOutput(binding, expr) : ResolveInput(binding, expr))))
			{
				mFailed = true;
				binding.mFailed = true;
			}
			if (binding.mIsUnresolved)
				mIsUnresolved = true;
			mBindings.Add(binding);
		}
	}

	//////////////////////////////////////////////////////////////////////////
	// Operands

	ValueKind EvaluateValue(BfExpression* expr, int64& outConstant, int& outMemoryIdx)
	{
		auto checkExpr = RemoveParens(expr);
		if (checkExpr == NULL)
		{
			mFailed = true;
			return ValueKind_Failed;
		}

		// The parentheses must be removed because they turn a local variable into a value, and here they are how to refer to a local
		//  variable that has the name of a register
		auto exprEvaluator = CreateExprEvaluator();
		exprEvaluator->Evaluate(checkExpr);
		auto result = exprEvaluator->mResult;
		if ((!result) || (result.mType == NULL))
		{
			if (result.mType != NULL)
				Fail("A type cannot be used as an operand", expr);
			mFailed = true;
			return ValueKind_Failed;
		}

		result = mModule->RemoveRef(result);
		if ((result.mKind == BfTypedValueKind_GenericConstValue) || (IsUnresolvedType(result.mType)))
		{
			exprEvaluator->MarkResultUsed();
			mIsUnresolved = true;
			return ValueKind_Unresolved;
		}

		if ((!result.IsAddr()) && (!result.IsSplat()) && (result.mValue.IsConst()))
		{
			auto constant = mModule->mBfIRBuilder->GetConstant(result.mValue);
			if (constant->mConstType == BfConstType_Undef)
			{
				mIsUnresolved = true;
				return ValueKind_Unresolved;
			}
			if ((constant->mTypeCode == BfTypeCode_Boolean) || (BfIRConstHolder::IsInt(constant->mTypeCode)) || (BfIRConstHolder::IsChar(constant->mTypeCode)))
			{
				outConstant = constant->mInt64;
				if (constant->mTypeCode == BfTypeCode_Boolean)
					outConstant = constant->mBool ? 1 : 0;
				return ValueKind_Constant;
			}
		}

		bool isLocalValue = (exprEvaluator->mResultLocalVar != NULL) &&
			((BfNodeIsA<BfIdentifierNode>(checkExpr)) || (BfNodeIsA<BfMemberReferenceExpression>(checkExpr)) || (BfNodeIsA<BfThisExpression>(checkExpr)));
		if ((!result.IsAddr()) && (!isLocalValue))
		{
			Fail(StrFormat("'%s' is neither a constant nor a variable, use an 'in' binding to put its value into a register", expr->ToString().c_str()), expr);
			return ValueKind_Failed;
		}

		mModule->PopulateType(result.mType, BfPopulateType_Data);
		if (result.mType->IsValuelessType())
		{
			Fail(StrFormat("Type '%s' doesn't have any storage", mModule->TypeToString(result.mType).c_str()), expr);
			return ValueKind_Failed;
		}

		Memory memory;
		memory.mExpression = checkExpr;
		memory.mExprEvaluator = exprEvaluator;
		memory.mResult = result;
		memory.mBitSize = 0;
		memory.mOperandIdx = -1;
		memory.mTempLocal = NULL;
		switch (result.mType->mSize)
		{
		case 1:
		case 2:
		case 4:
		case 8:
		case 16:
		case 32:
		case 64:
			memory.mBitSize = result.mType->mSize * 8;
			break;
		}
		outMemoryIdx = (int)mMemory.size();
		mMemory.Add(memory);
		return ValueKind_Memory;
	}

	static void AddText(Operand& operand, const StringImpl& text)
	{
		if ((operand.mParts.IsEmpty()) || (operand.mParts.back().mKind != PartKind_Text))
		{
			Part part;
			part.mKind = PartKind_Text;
			part.mIdx = -1;
			operand.mParts.Add(part);
		}
		operand.mParts.back().mText += text;
	}

	static void AddPart(Operand& operand, PartKind partKind, int idx)
	{
		Part part;
		part.mKind = partKind;
		part.mIdx = idx;
		operand.mParts.Add(part);
	}

	void AddRegisterText(Instruction& inst, Operand& operand, const BfAsmRegister* asmReg)
	{
		AddRegister(inst.mMentionedRegs, asmReg);
		AddText(operand, asmReg->mName);
	}

	bool AddBinding(Instruction& inst, Operand& operand, int bindingIdx)
	{
		auto& binding = mBindings[bindingIdx];
		inst.mUsesStandIn = true;
		if (binding.mFailed)
			inst.mFailed = true;
		if (binding.mIsUnresolved)
			inst.mIsUnresolved = true;
		AddPart(operand, PartKind_Binding, bindingIdx);
		return !binding.mFailed;
	}

	void AddMemory(Instruction& inst, Operand& operand, int memoryIdx, const StringImpl& sizeName)
	{
		auto& memory = mMemory[memoryIdx];
		operand.mMemoryIdx = memoryIdx;
		if (operand.mNode->mSegmentNode != NULL)
		{
			Fail("A segment override with a Beef variable is not supported yet", operand.mNode->mSegmentNode);
			inst.mFailed = true;
		}

		if (sizeName.IsEmpty())
		{
			operand.mBitSize = memory.mBitSize;
			// These just use the address
			bool isSizeless = (inst.mMnemonic == "lea") || (inst.mMnemonic == "invlpg") || (inst.mMnemonic == "clwb") || (inst.mMnemonic == "cldemote") ||
				(inst.mMnemonic.StartsWith("prefetch")) || (inst.mMnemonic.StartsWith("clflush"));
			const char* implicitSize = NULL;
			switch (memory.mBitSize)
			{
			case 8: implicitSize = "byte"; break;
			case 16: implicitSize = "word"; break;
			case 32: implicitSize = "dword"; break;
			case 64: implicitSize = "qword"; break;
			case 128: implicitSize = "xmmword"; break;
			case 256: implicitSize = "ymmword"; break;
			case 512: implicitSize = "zmmword"; break;
			}
			if ((implicitSize != NULL) && (!isSizeless))
				AddText(operand, StrFormat("%s ptr ", implicitSize));
		}
		AddPart(operand, PartKind_Memory, memoryIdx);
	}

	bool IsBranchMnemonic(const StringImpl& mnemonic)
	{
		return (mnemonic.StartsWith("j")) || (mnemonic.StartsWith("loop"));
	}

	// Returns whether 'expr' is the name of a register or a binding
	bool GetAddressRegister(BfExpression* expr, const BfAsmRegister*& outReg, int& outBindingIdx)
	{
		outReg = FindRegister(expr);
		outBindingIdx = -1;
		if (outReg != NULL)
			return true;
		auto identifier = GetBareIdentifier(expr);
		return (identifier != NULL) && (FindBinding(identifier->ToStringView(), &outBindingIdx) != NULL);
	}

	void ResolveBracketOperand(Instruction& inst, Operand& operand, const StringImpl& sizeName)
	{
		int64 displacement = 0;
		int memoryIdx = -1;
		int termCount = 0;
		bool hasRegister = false;
		bool hasConstant = false;

		// Goes into the text after checking for the special case of a single Beef variable
		Operand addressOperand;

		for (auto& term : operand.mNode->mTerms)
		{
			if ((term == NULL) || (term->mExpression == NULL))
			{
				mFailed = true;
				inst.mFailed = true;
				continue;
			}
			termCount++;

			bool isNegative = (term->mSignToken != NULL) && (term->mSignToken->GetToken() == BfToken_Minus);
			BfExpression* expr = term->mExpression;
			BfExpression* scaleExpr = term->mScale;

			// Only a literal scale on the right side has its own node
			if (auto binaryExpr = BfNodeDynCastExact<BfBinaryOperatorExpression>(expr))
			{
				if ((binaryExpr->mOp == BfBinaryOp_Multiply) && (scaleExpr == NULL) && (binaryExpr->mLeft != NULL) && (binaryExpr->mRight != NULL))
				{
					const BfAsmRegister* checkReg = NULL;
					int checkBindingIdx = -1;
					if (GetAddressRegister(binaryExpr->mLeft, checkReg, checkBindingIdx))
					{
						expr = binaryExpr->mLeft;
						scaleExpr = binaryExpr->mRight;
					}
					else if (GetAddressRegister(binaryExpr->mRight, checkReg, checkBindingIdx))
					{
						expr = binaryExpr->mRight;
						scaleExpr = binaryExpr->mLeft;
					}
				}
			}

			const BfAsmRegister* asmReg = NULL;
			int bindingIdx = -1;
			if (GetAddressRegister(expr, asmReg, bindingIdx))
			{
				if (isNegative)
				{
					Fail("A register cannot be subtracted in an address", term);
					inst.mFailed = true;
				}

				if (hasRegister)
					AddText(addressOperand, " + ");
				hasRegister = true;
				if (asmReg != NULL)
					AddRegisterText(inst, addressOperand, asmReg);
				else if (AddBinding(inst, addressOperand, bindingIdx))
				{
					auto& binding = mBindings[bindingIdx];
					if ((!binding.mIsUnresolved) && ((binding.mRegClass != BfIRInlineAsmRegClass_GPR) || (binding.mBitSize != mRegisterBits)))
					{
						Fail(StrFormat("'%s' cannot be used in an address, its type must have a size of %d bytes", binding.mName.c_str(), mRegisterBits / 8), expr);
						inst.mFailed = true;
					}
				}

				if (scaleExpr != NULL)
				{
					int64 scale = 0;
					int scaleMemoryIdx = -1;
					auto valueKind = EvaluateValue(scaleExpr, scale, scaleMemoryIdx);
					if (valueKind == ValueKind_Constant)
					{
						if ((scale == 1) || (scale == 2) || (scale == 4) || (scale == 8))
							AddText(addressOperand, StrFormat("*%d", (int)scale));
						else
						{
							Fail("The scale in an address must be 1, 2, 4, or 8", scaleExpr);
							inst.mFailed = true;
						}
					}
					else if (valueKind == ValueKind_Unresolved)
						inst.mIsUnresolved = true;
					else
					{
						if (valueKind == ValueKind_Memory)
							Fail("The scale in an address must be 1, 2, 4, or 8", scaleExpr);
						inst.mFailed = true;
					}
				}
				continue;
			}

			auto identifier = GetBareIdentifier(expr);
			if ((identifier != NULL) && (FindLabel(identifier->ToStringView()) != -1))
			{
				Fail("The address of a label is not supported yet", identifier);
				inst.mFailed = true;
				continue;
			}

			int64 value = 0;
			int valueMemoryIdx = -1;
			auto valueKind = EvaluateValue(expr, value, valueMemoryIdx);
			switch (valueKind)
			{
			case ValueKind_Constant:
				if (scaleExpr != NULL)
					value *= term->mScale->mValue.mInt64;
				displacement += isNegative ? -value : value;
				hasConstant = true;
				break;
			case ValueKind_Unresolved:
				hasConstant = true;
				inst.mIsUnresolved = true;
				break;
			case ValueKind_Memory:
				if ((operand.mNode->mTerms.size() == 1) && (scaleExpr == NULL) && (!isNegative))
					memoryIdx = valueMemoryIdx;
				else
				{
					Fail(StrFormat("The variable '%s' cannot be part of an address, bind a pointer with 'in' and index from it", expr->ToString().c_str()), expr);
					inst.mFailed = true;
				}
				break;
			default:
				inst.mFailed = true;
				break;
			}
		}

		if (memoryIdx != -1)
		{
			AddMemory(inst, operand, memoryIdx, sizeName);
			return;
		}

		if ((!hasRegister) && (!hasConstant))
		{
			// The error for an empty address has already been reported
			mFailed = true;
			inst.mFailed = true;
		}

		AddText(operand, "[");
		for (auto& part : addressOperand.mParts)
		{
			if (part.mKind == PartKind_Text)
				AddText(operand, part.mText);
			else
				operand.mParts.Add(part);
		}
		if (!hasRegister)
			AddText(operand, StrFormat("%lld", displacement));
		else if (displacement < 0)
			AddText(operand, StrFormat(" - %llu", 0 - (uint64)displacement));
		else if (displacement > 0)
			AddText(operand, StrFormat(" + %lld", displacement));
		AddText(operand, "]");
	}

	void ResolveOperand(Instruction& inst, Operand& operand)
	{
		auto operandNode = operand.mNode;

		String sizeName;
		if (operandNode->mSizeNode != NULL)
		{
			sizeName = operandNode->mSizeNode->ToString();
			MakeLower(sizeName);
			AddText(operand, sizeName + " ptr ");
			if (sizeName == "word")
				operand.mBitSize = 16;
		}

		if (operandNode->mSegmentNode != NULL)
		{
			String segmentName = operandNode->mSegmentNode->ToString();
			MakeLower(segmentName);
			AddText(operand, segmentName + ":");
		}

		if (operandNode->mOpenBracket != NULL)
		{
			ResolveBracketOperand(inst, operand, sizeName);
			return;
		}

		auto expr = operandNode->mExpression;
		if (expr == NULL)
		{
			// The error for this has already been reported
			mFailed = true;
			inst.mFailed = true;
			return;
		}

		operand.mRegister = FindRegister(expr);
		if (operand.mRegister != NULL)
		{
			AddRegisterText(inst, operand, operand.mRegister);
			return;
		}

		if (auto identifier = GetBareIdentifier(expr))
		{
			int bindingIdx = -1;
			if (FindBinding(identifier->ToStringView(), &bindingIdx) != NULL)
			{
				AddBinding(inst, operand, bindingIdx);
				return;
			}

			int labelIdx = FindLabel(identifier->ToStringView());
			if (labelIdx != -1)
			{
				operand.mIsLabel = true;
				AddPart(operand, PartKind_Label, labelIdx);
				return;
			}

			if (IsBranchMnemonic(inst.mMnemonic))
			{
				Fail(StrFormat("'%s' is not a label of this asm block", identifier->ToString().c_str()), identifier);
				inst.mFailed = true;
				return;
			}
		}

		int64 value = 0;
		int memoryIdx = -1;
		auto valueKind = EvaluateValue(expr, value, memoryIdx);
		switch (valueKind)
		{
		case ValueKind_Constant:
			operand.mIsConstant = true;
			operand.mConstant = value;
			if (operandNode->mSegmentNode != NULL)
				AddText(operand, StrFormat("[%lld]", value));
			else
				AddText(operand, StrFormat("%lld", value));
			break;
		case ValueKind_Unresolved:
			inst.mIsUnresolved = true;
			break;
		case ValueKind_Memory:
			AddMemory(inst, operand, memoryIdx, sizeName);
			break;
		default:
			inst.mFailed = true;
			break;
		}
	}

	void ResolveLabels()
	{
		for (auto& instNode : mAsmStmt->mInstructions)
		{
			auto inst = new Instruction();
			mInstructions.Add(inst);
			inst->mNode = instNode;
			if ((instNode == NULL) || (instNode->mLabel == NULL))
				continue;

			Label label;
			label.mNode = instNode->mLabel;
			label.mName = label.mNode->ToString();
			if (mAsmTarget->FindRegister(label.mName) != NULL)
				Fail(StrFormat("Label '%s' has the name of a register", label.mName.c_str()), label.mNode);
			else if (FindBinding(label.mName) != NULL)
				Fail(StrFormat("Label '%s' has the name of a binding", label.mName.c_str()), label.mNode);
			else if (FindLabel(label.mName) != -1)
				Fail(StrFormat("Label '%s' is already defined in this asm block", label.mName.c_str()), label.mNode);
			else
			{
				inst->mLabelIdx = (int)mLabels.size();
				mLabels.Add(label);
			}
		}
	}

	void ResolveInstructions()
	{
		for (auto inst : mInstructions)
		{
			auto instNode = inst->mNode;
			if (instNode == NULL)
				continue;

			for (auto& prefix : instNode->mPrefixes)
			{
				String prefixName = prefix->ToString();
				MakeLower(prefixName);
				inst->mPrefix += prefixName + " ";
			}

			if (instNode->mMnemonic == NULL)
			{
				if (!inst->mPrefix.IsEmpty())
				{
					Fail("Expected an instruction after the prefix", instNode->mPrefixes.back());
					inst->mFailed = true;
				}
				continue;
			}
			inst->mMnemonic = instNode->mMnemonic->ToString();
			MakeLower(inst->mMnemonic);
			if (inst->mMnemonic == "_emit")
				inst->mMnemonic = ".byte"; // For the backends

			for (auto& operandNode : instNode->mOperands)
			{
				if (operandNode == NULL)
				{
					inst->mFailed = true;
					continue;
				}
				Operand operand;
				operand.mNode = operandNode;
				ResolveOperand(*inst, operand);
				inst->mOperands.Add(operand);
			}
			if (instNode->mCommas.size() != BF_MAX(instNode->mOperands.size() - 1, 0))
			{
				// A missing operand, whose error has already been reported
				mFailed = true;
				inst->mFailed = true;
			}

			bool hasHighByte = false;
			for (auto asmReg : inst->mMentionedRegs)
			{
				if (asmReg->mClass == BfAsmRegClass_GPRHigh)
					hasHighByte = true;
			}
			if (hasHighByte)
			{
				for (auto& operand : inst->mOperands)
				{
					for (auto& part : operand.mParts)
					{
						if (part.mKind == PartKind_Binding)
							mBindings[part.mIdx].mNoRex = true;
					}
				}
			}

			if (inst->mFailed)
				mFailed = true;
			if (inst->mIsUnresolved)
				mIsUnresolved = true;
		}
	}

	//////////////////////////////////////////////////////////////////////////
	// Analysis

	// Finds a register for every binding that doesn't use any of 'usedRegs', which are full registers
	bool SelectStandIns(const Array<const BfAsmRegister*>& usedRegs)
	{
		// In reverse order of how likely it is that an instruction implicitly uses them
		static const char* const gprNames64[] = { "r15", "r14", "r13", "r12", "r10", "r9", "r8", "r11", "rbx", "rdi", "rsi", "rdx", "rcx", "rax", NULL };
		static const char* const gprNames32[] = { "ebx", "edi", "esi", "edx", "ecx", "eax", NULL };

		Array<const BfAsmRegister*> takenRegs;
		for (auto asmReg : usedRegs)
			takenRegs.Add(asmReg);

		for (auto& binding : mBindings)
			binding.mStandInReg = NULL;

		// The bindings with fewer choices go first
		for (int pass = 0; pass < 2; pass++)
		{
			for (auto& binding : mBindings)
			{
				if (binding.mFixedReg != NULL)
					continue;

				bool isGPR = (binding.mRegClass == BfIRInlineAsmRegClass_GPR) || (binding.mBitSize == 0);
				int bitSize = (binding.mBitSize != 0) ? binding.mBitSize : mRegisterBits;
				bool onlyLegacy = (isGPR) && ((binding.mNoRex) || ((bitSize == 8) && (!mIs64Bit)));
				if (onlyLegacy != (pass == 0))
					continue;

				if (isGPR)
				{
					auto names = mIs64Bit ? gprNames64 : gprNames32;
					for (int nameIdx = 0; names[nameIdx] != NULL; nameIdx++)
					{
						auto fullReg = mAsmTarget->FindRegister(names[nameIdx]);
						if ((fullReg == NULL) || (takenRegs.Contains(fullReg)) || ((onlyLegacy) && (fullReg->mEncoding >= 4)))
							continue;
						binding.mStandInReg = mAsmTarget->GetSizedRegister(fullReg, bitSize);
						if (binding.mStandInReg != NULL)
							break;
					}
				}
				else
				{
					for (int regIdx = mIs64Bit ? 15 : 7; regIdx >= 0; regIdx--)
					{
						auto asmReg = mAsmTarget->FindRegister(StrFormat("xmm%d", regIdx));
						if ((asmReg == NULL) || (takenRegs.Contains(asmReg->mFullRegister)))
							continue;
						binding.mStandInReg = asmReg;
						break;
					}
				}

				if (binding.mStandInReg == NULL)
				{
					Fail("Not enough free registers for the bindings of this asm block", binding.mNode);
					return false;
				}
				takenRegs.Add(binding.mStandInReg->mFullRegister);
			}
		}
		return true;
	}

	void AnalyzeInstruction(Instruction& inst)
	{
		if ((inst.mMnemonic.IsEmpty()) || (inst.mFailed) || (inst.mIsUnresolved))
			return;

		Array<int> operandEnds;
		String text = inst.mPrefix;
		text += inst.mMnemonic;
		int mnemonicEnd = (int)text.length();
		for (int operandIdx = 0; operandIdx < inst.mOperands.size(); operandIdx++)
		{
			text += (operandIdx == 0) ? " " : ", ";
			for (auto& part : inst.mOperands[operandIdx].mParts)
			{
				switch (part.mKind)
				{
				case PartKind_Text:
					text += part.mText;
					break;
				case PartKind_Binding:
					text += mBindings[part.mIdx].mStandInReg->mName;
					break;
				case PartKind_Memory:
					// Doesn't interfere with anything, since the stack pointer can't be bound
					text += mIs64Bit ? "[rsp + 64]" : "[esp + 64]";
					break;
				case PartKind_Label:
					text += StrFormat("bfasm_label%d", part.mIdx);
					break;
				}
			}
			operandEnds.Add((int)text.length());
		}

		inst.mInfo = BfAsmInstInfo();
		if (mAsmTarget->AnalyzeInstruction(text, inst.mInfo))
			return;

		inst.mFailed = true;
		if (!mAsmTarget->IsMnemonic(inst.mMnemonic))
		{
			Fail(StrFormat("Unknown instruction '%s'", inst.mNode->mMnemonic->ToString().c_str()), inst.mNode->mMnemonic);
			return;
		}

		BfAstNode* refNode = inst.mNode;
		int errorColumn = inst.mInfo.mErrorColumn;
		if (errorColumn >= mnemonicEnd)
		{
			for (int operandIdx = 0; operandIdx < inst.mOperands.size(); operandIdx++)
			{
				if (errorColumn < operandEnds[operandIdx])
				{
					refNode = inst.mOperands[operandIdx].mNode;
					break;
				}
			}
		}
		else if (inst.mNode->mLabel != NULL)
			refNode = inst.mNode->mMnemonic;
		Fail(StrFormat("Invalid instruction: %s", inst.mInfo.mError.c_str()), refNode);
	}

	bool AnalyzeInstructions()
	{
		Array<const BfAsmRegister*> usedRegs;
		for (auto asmReg : mExplicitClobbers)
			AddRegister(usedRegs, asmReg);
		for (auto& binding : mBindings)
		{
			if (binding.mFixedReg != NULL)
				AddRegister(usedRegs, binding.mFixedReg->mFullRegister);
		}
		for (auto inst : mInstructions)
		{
			for (auto asmReg : inst->mMentionedRegs)
				AddRegister(usedRegs, asmReg->mFullRegister);
		}

		if (!SelectStandIns(usedRegs))
			return false;
		for (auto inst : mInstructions)
			AnalyzeInstruction(*inst);

		// Only now do we know which registers are used implicitly
		for (auto inst : mInstructions)
		{
			for (auto asmReg : inst->mInfo.mImplicitDefs)
				AddRegister(usedRegs, asmReg->mFullRegister);
			for (auto asmReg : inst->mInfo.mImplicitUses)
				AddRegister(usedRegs, asmReg->mFullRegister);
		}
		bool hasConflict = false;
		for (auto& binding : mBindings)
		{
			if ((binding.mStandInReg != NULL) && (usedRegs.Contains(binding.mStandInReg->mFullRegister)))
				hasConflict = true;
		}
		if (!hasConflict)
			return true;

		if (!SelectStandIns(usedRegs))
			return false;
		for (auto inst : mInstructions)
		{
			if (inst->mUsesStandIn)
				AnalyzeInstruction(*inst);
		}
		return true;
	}

	bool IsMnemonic(const Instruction& inst, std::initializer_list<const char*> names)
	{
		for (auto name : names)
		{
			if (inst.mMnemonic == name)
				return true;
		}
		return false;
	}

	// How much a push or pop moves the stack pointer, in bytes
	int GetPushSize(const Instruction& inst)
	{
		if (IsMnemonic(inst, { "pushaw", "popaw" }))
			return 16;
		if (IsMnemonic(inst, { "pusha", "popa", "pushad", "popad", "pushal", "popal" }))
			return 32;
		if (IsMnemonic(inst, { "push2", "push2p", "pop2", "pop2p" }))
			return 16;
		if (IsMnemonic(inst, { "pushw", "popw", "pushfw", "popfw" }))
			return 2;
		if ((!inst.mOperands.IsEmpty()) && (inst.mOperands[0].mBitSize == 16))
			return 2;
		if ((inst.mInfo.mOperands.size() > 0) && (inst.mInfo.mOperands[0].mRegister != NULL) &&
			(inst.mInfo.mOperands[0].mRegister->mClass == BfAsmRegClass_GPR) && (inst.mInfo.mOperands[0].mRegister->mBitSize == 16))
			return 2;
		return mRegisterBits / 8;
	}

	// Errors for everything that we can't model. Also tracks the stack pointer.
	void CheckInstruction(Instruction& inst, int64& stackOffset)
	{
		auto& info = inst.mInfo;
		auto mnemonicNode = inst.mNode->mMnemonic;
		const char* mnemonic = inst.mMnemonic.c_str();

		bool isFar = false;
		bool hasLabel = false;
		for (auto& operand : inst.mOperands)
		{
			if (operand.mIsLabel)
				hasLabel = true;
			if ((operand.mNode->mSizeNode != NULL) && ((info.mIsCall) || (info.mIsBranch)))
			{
				String sizeName = operand.mNode->mSizeNode->ToString();
				MakeLower(sizeName);
				if ((sizeName == "fword") || (sizeName == "tbyte"))
					isFar = true;
			}
		}

		if ((info.mIsReturn) || (IsMnemonic(inst, { "iret", "iretd", "iretq", "sysret", "sysretq", "sysexit", "sysexitq", "uiret", "rsm", "eretu", "erets" })))
		{
			Fail(StrFormat("'%s' cannot be used because an asm block must be left through its end", mnemonic), mnemonicNode);
			return;
		}
		if ((isFar) || (IsMnemonic(inst, { "ljmp", "lcall", "jmpabs" })))
		{
			Fail(StrFormat("A far '%s' cannot be used in an asm block", mnemonic), mnemonicNode);
			return;
		}
		if ((info.mIsBranch) && (info.mIsIndirectBranch))
		{
			Fail(StrFormat("An indirect '%s' cannot be used because an asm block must be left through its end", mnemonic), mnemonicNode);
			return;
		}
		if ((info.mIsBranch) && (!info.mIsCall) && (!hasLabel))
		{
			Fail(StrFormat("The target of '%s' must be a label of this asm block", mnemonic), inst.mOperands.IsEmpty() ? mnemonicNode : (BfAstNode*)inst.mOperands[0].mNode);
			return;
		}
		if ((hasLabel) && ((!info.mIsBranch) || (info.mIsCall)))
		{
			for (auto& operand : inst.mOperands)
			{
				if (operand.mIsLabel)
					Fail("A label can only be used as the target of a jump", operand.mNode);
			}
			return;
		}
		if ((info.mIsCall) && (!inst.mOperands.IsEmpty()) && (inst.mOperands[0].mIsConstant))
		{
			Fail(StrFormat("The target of '%s' must be a register or a variable", mnemonic), inst.mOperands[0].mNode);
			return;
		}

		if (info.mUnknownEffects)
		{
			mHasUnknownEffects = true;
			if (!mHasClobbersClause)
			{
				Fail(StrFormat("Cannot infer what '%s' modifies; add a 'clobbers(...)' clause listing the registers it changes",
					inst.mNode->mMnemonic->ToString().c_str()), mnemonicNode);
			}
			mClobbersMemory = true;
		}

		for (auto asmReg : info.mExplicitDefs)
		{
			if (IsFramePointer(asmReg))
				Fail(StrFormat("The frame pointer '%s' cannot be modified", asmReg->mName.c_str()), inst.mNode);
			else if (IsStackPointer(asmReg))
			{
				bool isAdd = inst.mMnemonic == "add";
				if ((asmReg == asmReg->mFullRegister) && ((isAdd) || (inst.mMnemonic == "sub")) && (inst.mOperands.size() == 2) &&
					(inst.mOperands[0].mRegister == asmReg) && (inst.mOperands[1].mIsConstant))
				{
					stackOffset += isAdd ? inst.mOperands[1].mConstant : -inst.mOperands[1].mConstant;
					mUsesStack = true;
				}
				else
				{
					Fail(StrFormat("The stack pointer can only be modified by 'push', 'pop', 'add %s, constant', and 'sub %s, constant'",
						asmReg->mFullRegister->mName.c_str(), asmReg->mFullRegister->mName.c_str()), inst.mNode);
				}
			}
		}

		for (auto asmReg : info.mImplicitDefs)
		{
			if (IsFramePointer(asmReg))
				Fail(StrFormat("'%s' cannot be used because it modifies the frame pointer", mnemonic), mnemonicNode);
			else if (IsStackPointer(asmReg))
			{
				mUsesStack = true;
				if (inst.mMnemonic.StartsWith("push"))
					stackOffset -= GetPushSize(inst);
				else if (inst.mMnemonic.StartsWith("pop"))
					stackOffset += GetPushSize(inst);
				else if ((!info.mIsCall) && (!info.mUnknownEffects) && (inst.mMnemonic != "enter") && (inst.mMnemonic != "leave"))
					Fail(StrFormat("'%s' cannot be used because it modifies the stack pointer", mnemonic), mnemonicNode);
			}
		}
		if (info.mIsCall)
			mUsesStack = true;
	}

	void InferEffects()
	{
		for (auto asmReg : mExplicitClobbers)
			AddRegister(mWrittenRegs, asmReg);

		int64 stackOffset = 0;
		bool knowsStackOffset = true;
		for (auto inst : mInstructions)
		{
			if (inst->mMnemonic.IsEmpty())
				continue;
			if ((inst->mFailed) || (inst->mIsUnresolved))
			{
				knowsStackOffset = false;
				continue;
			}

			CheckInstruction(*inst, stackOffset);

			auto& info = inst->mInfo;
			for (auto asmReg : info.mExplicitDefs)
				AddRegister(mWrittenRegs, asmReg->mFullRegister);
			for (auto asmReg : info.mImplicitDefs)
				AddRegister(mWrittenRegs, asmReg->mFullRegister);
			if (info.mTouchesX87Stack)
				mTouchesX87Stack = true;

			bool hasMemory = false;
			for (auto& operand : inst->mOperands)
			{
				if (operand.mMemoryIdx != -1)
					hasMemory = true;
			}
			if (((info.mMayLoad) || (info.mMayStore)) && (!hasMemory))
				mClobbersMemory = true;
		}

		if ((knowsStackOffset) && (stackOffset != 0) && (!mFailed))
		{
			BfAstNode* refNode = mAsmStmt->mCloseBrace;
			if (refNode == NULL)
				refNode = mAsmStmt->mAsmToken;
			Fail(StrFormat("Stack pointer is not restored by the end of the asm block, it is off by %lld bytes", stackOffset), refNode);
		}
	}

	bool IsWritten(const Binding& binding)
	{
		auto asmReg = (binding.mFixedReg != NULL) ? binding.mFixedReg : binding.mStandInReg;
		return (asmReg != NULL) && (mWrittenRegs.Contains(asmReg->mFullRegister));
	}

	//////////////////////////////////////////////////////////////////////////
	// Result

	// Applies the effects on the Beef values and gets the addresses of the memory operands
	void FinishValues()
	{
		for (auto inst : mInstructions)
		{
			for (int operandIdx = 0; operandIdx < inst->mOperands.size(); operandIdx++)
			{
				int memoryIdx = inst->mOperands[operandIdx].mMemoryIdx;
				if (memoryIdx == -1)
					continue;

				auto& memory = mMemory[memoryIdx];
				auto exprEvaluator = memory.mExprEvaluator;
				if ((inst->mFailed) || (inst->mIsUnresolved) || (operandIdx >= inst->mInfo.mOperands.size()))
				{
					// We don't know what happens with it, so don't cause additional errors or warnings
					exprEvaluator->MarkResultUsed();
					exprEvaluator->MarkResultAssigned();
					continue;
				}

				auto& operandInfo = inst->mInfo.mOperands[operandIdx];
				if (operandInfo.mIsRead)
					exprEvaluator->CheckResultForReading(memory.mResult);
				else
					exprEvaluator->MarkResultUsed();
				if ((operandInfo.mIsWritten) && (memory.mResult))
				{
					if (!exprEvaluator->CheckModifyResult(memory.mResult, memory.mExpression, "assign to"))
						mFailed = true;
					else if (!memory.mResult.IsAddr())
						Fail("Cannot assign to this value", memory.mExpression);
					exprEvaluator->MarkResultAssigned();
				}
				if (!memory.mResult)
				{
					mFailed = true;
					continue;
				}
				if (mFailed)
					continue;

				int flags = 0;
				if (operandInfo.mIsRead)
					flags |= BfIRInlineAsmOperandFlags_MemRead;
				if (operandInfo.mIsWritten)
					flags |= BfIRInlineAsmOperandFlags_MemWritten;
				AddMemoryOperand(memoryIdx, flags);
			}
		}

		for (auto& binding : mBindings)
		{
			if ((binding.mKind != BfInlineAsmBindingKind_In) && (binding.mExprEvaluator != NULL))
			{
				binding.mExprEvaluator->MarkResultUsed();
				binding.mExprEvaluator->MarkResultAssigned();
			}
		}
	}

	void AddMemoryOperand(int memoryIdx, int flags)
	{
		auto& memory = mMemory[memoryIdx];

		// Every operand can need a register for its address, so use the same operand when the same variable is mentioned multiple times
		if (!memory.mResult.IsAddr())
		{
			if (memory.mExprEvaluator->mResultLocalVarField == 0)
				memory.mTempLocal = memory.mExprEvaluator->mResultLocalVar;
			for (int checkIdx = 0; checkIdx < memoryIdx; checkIdx++)
			{
				auto& checkMemory = mMemory[checkIdx];
				if ((memory.mTempLocal != NULL) && (checkMemory.mTempLocal == memory.mTempLocal) && (checkMemory.mOperandIdx != -1))
				{
					memory.mOperandIdx = checkMemory.mOperandIdx;
					return;
				}
			}
			memory.mResult = mModule->MakeAddressable(memory.mResult, false, true);
		}

		auto addr = memory.mResult.mValue;
		if (!addr.IsFake())
		{
			for (int operandIdx = 0; operandIdx < mInlineAsm.mOperands.size(); operandIdx++)
			{
				auto& checkOperand = mInlineAsm.mOperands[operandIdx];
				if ((checkOperand.mAddr == addr) && (checkOperand.mBitSize == memory.mBitSize))
				{
					checkOperand.mFlags = (BfIRInlineAsmOperandFlags)(checkOperand.mFlags | flags);
					memory.mOperandIdx = operandIdx;
					return;
				}
			}
		}

		BfIRInlineAsmOperand operand;
		operand.mKind = BfIRInlineAsmOperandKind_Mem;
		operand.mFlags = (BfIRInlineAsmOperandFlags)flags;
		operand.mBitSize = memory.mBitSize;
		operand.mAlign = memory.mResult.mType->mAlign;
		operand.mAddr = addr;
		memory.mOperandIdx = (int)mInlineAsm.mOperands.size();
		mInlineAsm.mOperands.Add(operand);
	}

	void CheckOutputs()
	{
		if ((mFailed) || (mIsUnresolved) || (mHasUnknownEffects))
			return;
		for (auto& binding : mBindings)
		{
			if ((binding.mKind == BfInlineAsmBindingKind_Out) && (!IsWritten(binding)))
				mModule->Warn(0, StrFormat("'%s' is never written in this asm block", binding.mName.c_str()), binding.mNode->mNameNode);
		}
	}

	void AddLine(const StringImpl& text, BfAstNode* node)
	{
		if (!mInlineAsm.mLines.IsEmpty())
			mInlineAsm.mText += "\n";
		mInlineAsm.mText += text;

		BfIRInlineAsmLine line;
		line.mLine = 0;
		line.mColumn = 0;
		if (auto parserData = node->GetSourceData()->ToParserData())
			parserData->GetLineCharAtIdx(node->GetSrcStart(), line.mLine, line.mColumn);
		mInlineAsm.mLines.Add(line);
	}

	void Emit()
	{
		// The memory operands have already been added
		Array<const BfAsmRegister*> operandRegs;
		for (auto& binding : mBindings)
		{
			BfIRInlineAsmOperand operand;
			operand.mKind = (binding.mKind == BfInlineAsmBindingKind_In) ? BfIRInlineAsmOperandKind_In :
				(binding.mKind == BfInlineAsmBindingKind_Out) ? BfIRInlineAsmOperandKind_Out : BfIRInlineAsmOperandKind_InOut;
			operand.mRegClass = binding.mRegClass;
			operand.mBitSize = binding.mBitSize;
			operand.mAlign = binding.mAlign;
			operand.mValue = binding.mValue;
			operand.mAddr = binding.mAddr;
			if (binding.mFixedReg != NULL)
				operand.mRegister = binding.mFixedReg->mName;

			int flags = 0;
			if (binding.mNoRex)
				flags |= BfIRInlineAsmOperandFlags_NoRex;
			if ((binding.mKind == BfInlineAsmBindingKind_In) && (IsWritten(binding)))
			{
				bool hasOutput = false;
				for (auto& checkBinding : mBindings)
				{
					if ((binding.mFixedReg != NULL) && (checkBinding.mFixedReg != NULL) && (checkBinding.HasOutput()) &&
						(checkBinding.mFixedReg->mFullRegister == binding.mFixedReg->mFullRegister))
						hasOutput = true;
				}
				if (!hasOutput)
				{
					flags |= BfIRInlineAsmOperandFlags_Modified;
					if (binding.mFixedReg != NULL)
						AddRegister(operandRegs, binding.mFixedReg->mFullRegister);
				}
			}
			operand.mFlags = (BfIRInlineAsmOperandFlags)flags;
			if ((binding.HasOutput()) && (binding.mFixedReg != NULL))
				AddRegister(operandRegs, binding.mFixedReg->mFullRegister);
			if (binding.mStandInReg != NULL)
				AddRegister(operandRegs, binding.mStandInReg->mFullRegister);

			binding.mOperandIdx = (int)mInlineAsm.mOperands.size();
			mInlineAsm.mOperands.Add(operand);
		}

		if (mTouchesX87Stack)
		{
			for (int regIdx = 0; regIdx < 8; regIdx++)
			{
				AddRegister(mWrittenRegs, mAsmTarget->FindRegister(StrFormat("st(%d)", regIdx)));
				AddRegister(mWrittenRegs, mAsmTarget->FindRegister(StrFormat("mm%d", regIdx)));
			}
		}
		for (auto asmReg : mWrittenRegs)
		{
			if ((asmReg == NULL) || (IsStackPointer(asmReg)) || (operandRegs.Contains(asmReg)))
				continue;
			switch (asmReg->mClass)
			{
			case BfAsmRegClass_IP:
			case BfAsmRegClass_Segment:
			case BfAsmRegClass_Control:
			case BfAsmRegClass_Debug:
				// The compiler never keeps anything of its own in these
				continue;
			default:
				break;
			}
			mInlineAsm.mClobbers.Add(asmReg->mName);
		}

		for (auto inst : mInstructions)
		{
			if (inst->mLabelIdx != -1)
				AddLine(StrFormat("$L%d:", inst->mLabelIdx), inst->mNode->mLabel);
			if (inst->mMnemonic.IsEmpty())
				continue;

			String text = inst->mPrefix;
			text += inst->mMnemonic;
			for (int operandIdx = 0; operandIdx < inst->mOperands.size(); operandIdx++)
			{
				text += (operandIdx == 0) ? " " : ", ";
				for (auto& part : inst->mOperands[operandIdx].mParts)
				{
					switch (part.mKind)
					{
					case PartKind_Text:
						for (char c : part.mText)
						{
							text += c;
							if (c == '$')
								text += c;
						}
						break;
					case PartKind_Binding:
						text += StrFormat("$%d", mBindings[part.mIdx].mOperandIdx);
						break;
					case PartKind_Memory:
						text += StrFormat("$%d", mMemory[part.mIdx].mOperandIdx);
						break;
					case PartKind_Label:
						text += StrFormat("$L%d", part.mIdx);
						break;
					}
				}
			}
			AddLine(text, inst->mNode->mMnemonic);
		}

		int flags = 0;
		if (mClobbersMemory)
			flags |= BfIRInlineAsmFlags_ClobbersMemory;
		if (mUsesStack)
			flags |= BfIRInlineAsmFlags_UsesStack;
		mInlineAsm.mFlags = (BfIRInlineAsmFlags)flags;
		mInlineAsm.mLabelCount = (int)mLabels.size();
		if (auto parserData = mAsmStmt->GetSourceData()->ToParserData())
		{
			int line = 0;
			int column = 0;
			parserData->GetLineCharAtIdx(mAsmStmt->GetSrcStart(), line, column);
			mInlineAsm.mLocation = StrFormat(" at line %d:%d in %s", line + 1, column + 1, parserData->mFileName.c_str());
		}

		// Evaluating the values changed this
		mModule->UpdateSrcPos(mAsmStmt);
		mModule->mBfIRBuilder->CreateInlineAsm(mInlineAsm);
	}

	void Evaluate()
	{
		ResolveBindings();
		ResolveLabels();
		ResolveInstructions();
		if (AnalyzeInstructions())
			InferEffects();
		FinishValues();
		CheckOutputs();

		if ((mFailed) || (mModule->mBfIRBuilder->mIgnoreWrites))
			return;
		if (mIsUnresolved)
		{
			mModule->InternalError("Unresolved value in asm block", mAsmStmt->mAsmToken);
			return;
		}
		if (mModule->mIsComptimeModule)
		{
			// The method can still be compiled, this only fails when it gets executed
			mModule->mBfIRBuilder->Comptime_Error(CeErrorKind_InlineAsm);
			return;
		}
		Emit();
	}
};

NS_BF_END

void BfModule::Visit(BfInlineAsmStatement* asmStmt)
{
	UpdateSrcPos(asmStmt);

	auto asmTarget = BfAsmTarget::Get(mCompiler->mOptions.mMachineType);
	if (asmTarget == NULL)
	{
		Fail("Inline assembly is not supported for this target", asmStmt->mAsmToken);
		return;
	}

	BfInlineAsmEvaluator asmEvaluator(this, asmTarget, asmStmt);
	asmEvaluator.Evaluate();
}
