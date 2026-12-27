#include "BfInlineAsm.h"
#include "BfAutoComplete.h"
#include "BfCompiler.h"
#include "BfExprEvaluator.h"
#include "BfModule.h"
#include "BfParser.h"
#include "CeMachine.h"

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
		BfType* mType;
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

		// For the IDE
		bool mIsShorthand; // The name is also the value
		bool mIsReferencedSymbol; // For a shorthand, when we are looking for the references of the value
		int mLocalId;

		Binding()
		{
			mNode = NULL;
			mKind = BfInlineAsmBindingKind_None;
			mType = NULL;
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
			mIsShorthand = false;
			mIsReferencedSymbol = false;
			mLocalId = -1;
		}

		bool HasInput() const { return (mKind == BfInlineAsmBindingKind_In) || (mKind == BfInlineAsmBindingKind_InOut); }
		bool HasOutput() const { return (mKind == BfInlineAsmBindingKind_Out) || (mKind == BfInlineAsmBindingKind_InOut); }
	};

	struct Label
	{
		BfIdentifierNode* mNode;
		String mName;
		int mLocalId;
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
		bool mNoRex; // The register that holds the address can't need a REX prefix
		BfLocalVariable* mTempLocal; // The value of this local (without a field) needed to be copied for getting an address

		// Just the name of a local, or of a field of 'this'
		bool IsSimpleVariable()
		{
			return (mExprEvaluator->mResultLocalVar != NULL) && (BfNodeIsExact<BfIdentifierNode>(mExpression));
		}
	};

	// Something in the source that has a meaning which only exists inside of the statement. Used for showing information about it.
	struct Mention
	{
		BfAstNode* mNode;
		const BfAsmRegister* mRegister;
		int mBindingIdx;
		int mLabelIdx;
		int mMemoryIdx;
		Instruction* mInstruction;
		int mOperandIdx;

		Mention()
		{
			mNode = NULL;
			mRegister = NULL;
			mBindingIdx = -1;
			mLabelIdx = -1;
			mMemoryIdx = -1;
			mInstruction = NULL;
			mOperandIdx = -1;
		}
	};

	// Where the cursor is, for autocomplete
	enum CursorKind
	{
		CursorKind_None, // Either there's nothing to add or the expression takes care of it
		CursorKind_BindingKind,
		CursorKind_BindingName,
		CursorKind_Clobber,
		CursorKind_Mnemonic,
		CursorKind_Operand,
		CursorKind_Ptr,
		CursorKind_Address, // Inside of brackets
		CursorKind_Value
	};

	struct CursorContext
	{
		CursorKind mKind;
		String mWord; // What is already there at the cursor
		int mWordStart;
		int mWordEnd;
		String mMnemonic;
		int mOperandIdx;
		bool mAfterPrefix; // An instruction prefix for CursorKind_Mnemonic, a size or a segment for CursorKind_Operand
		bool mHasSegment;

		CursorContext()
		{
			mKind = CursorKind_None;
			mWordStart = -1;
			mWordEnd = -1;
			mOperandIdx = 0;
			mAfterPrefix = false;
			mHasSegment = false;
		}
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

	Array<const BfAsmRegister*> mUsedRegs; // Full registers. Doesn't include what was chosen for bindings without a fixed register.
	Array<const BfAsmRegister*> mWrittenRegs; // Full registers, including the explicit clobbers
	bool mTouchesX87Stack;
	bool mClobbersMemory;
	bool mUsesStack;
	bool mHasUnknownEffects;

	bool mFailed;
	bool mIsUnresolved;

	BfIRInlineAsm mInlineAsm;

	BfAutoComplete* mAutoComplete;
	Array<Mention> mMentions;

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
		mAutoComplete = module->mCompiler->GetAutoComplete();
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

	static String SizeToString(int size)
	{
		return (size == 1) ? "1 byte" : StrFormat("%d bytes", size);
	}

	// Sets the register class and size, and makes sure that a fixed register matches
	bool ResolveBindingType(Binding& binding, BfType* type, BfAstNode* refNode)
	{
		binding.mType = type;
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

		if (binding.mFailed)
			return true;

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
			String error = StrFormat("Type '%s' (%s) cannot be bound to '%s' (%s)", mModule->TypeToString(type).c_str(),
				SizeToString(binding.mBitSize / 8).c_str(), binding.mFixedReg->mName.c_str(), SizeToString(binding.mFixedReg->mBitSize / 8).c_str());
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

	// The widest instruction set that any code in the workspace can use. The options of the current method aren't enough because the
	//  method can be inlined into a method with other options.
	BfSIMDSetting GetMaxSIMDSetting()
	{
		auto compiler = mModule->mCompiler;
		auto system = compiler->mSystem;

		// We don't know what a specific CPU supports
		if (!compiler->mOptions.mTargetCPU.IsEmpty())
			return BfSIMDSetting_AVX512;

		int simdSetting = compiler->mOptions.mSIMDSetting;
		auto _Add = [&](int addSIMDSetting, int fmaSetting)
			{
				simdSetting = BF_MAX(simdSetting, addSIMDSetting);
				if (fmaSetting == BfFMASetting_Enabled) // This enables AVX
					simdSetting = BF_MAX(simdSetting, (int)BfSIMDSetting_AVX);
			};

		_Add(simdSetting, compiler->mOptions.mFMASetting);
		for (auto project : system->mProjects)
			_Add(project->mCodeGenOptions.mSIMDSetting, project->mCodeGenOptions.mFMASetting);
		for (auto& typeOptions : system->mTypeOptions)
			_Add(typeOptions.mSIMDSetting, typeOptions.mFMASetting);
		return (BfSIMDSetting)simdSetting;
	}

	void ResolveClobbers(BfInlineAsmBinding* bindingNode)
	{
		mHasClobbersClause = true;
		for (auto& regNode : bindingNode->mRegisters)
		{
			if (regNode == NULL)
				continue;
			if (BfAsmIsCallerSavedName(regNode->ToStringView()))
			{
				mAsmTarget->GetCallerSavedRegisters(mModule->mCompiler->mOptions.mPlatformType, GetMaxSIMDSetting(), mExplicitClobbers);
				continue;
			}
			auto asmReg = mAsmTarget->FindRegister(regNode->ToStringView());
			if (asmReg != NULL)
				MentionRegister(regNode, asmReg);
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
				MentionRegister(nameNode, binding.mFixedReg);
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
				{
					expr = nameNode;
					binding.mIsShorthand = true;
				}
			}

			// The name of a shorthand always refers to the value
			SetAndRestoreValue<BfAutoComplete::IdentifierKind> prevIdentifierKind;
			if ((mAutoComplete != NULL) && (binding.mIsShorthand))
				prevIdentifierKind.Init(mAutoComplete->mIdentifierKind, BfAutoComplete::IdentifierKind_InlineAsmBinding);
			int prevReferenceCount = GetSymbolReferenceLength();

			// Always do this, so there can be errors for both the register and the value
			if ((expr == NULL) || (!((binding.HasOutput()) ? ResolveOutput(binding, expr) : ResolveInput(binding, expr))))
			{
				mFailed = true;
				binding.mFailed = true;
			}
			if (binding.mFailed)
			{
				// It can still be mentioned in the instructions
				binding.mRegClass = BfIRInlineAsmRegClass_GPR;
				binding.mBitSize = 0;
			}
			if (binding.mIsUnresolved)
				mIsUnresolved = true;

			if (binding.mFixedReg == NULL)
			{
				if (binding.mIsShorthand)
					binding.mIsReferencedSymbol = GetSymbolReferenceLength() != prevReferenceCount;
				binding.mLocalId = AllocLocalId();

				Mention mention;
				mention.mNode = nameNode;
				mention.mBindingIdx = (int)mBindings.size();
				mMentions.Add(mention);
				if (!binding.mIsShorthand)
				{
					mModule->SetElementType(nameNode, BfSourceElementType_Local);
					CheckNameReference(nameNode, nameNode, binding.mLocalId);
				}
			}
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
		memory.mNoRex = false;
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

	void AddRegisterText(Instruction& inst, Operand& operand, const BfAsmRegister* asmReg, BfExpression* expr)
	{
		MentionRegister(expr, asmReg);
		AddRegister(inst.mMentionedRegs, asmReg);
		AddText(operand, asmReg->mName);
	}

	bool AddBinding(Instruction& inst, Operand& operand, int bindingIdx, BfExpression* expr)
	{
		auto& binding = mBindings[bindingIdx];
		if (auto nameNode = GetBareIdentifier(expr))
		{
			Mention mention;
			mention.mNode = nameNode;
			mention.mBindingIdx = bindingIdx;
			mMentions.Add(mention);
			mModule->SetElementType(nameNode, BfSourceElementType_Local);
			if (binding.mIsShorthand)
				CheckShorthandReference(nameNode, binding);
			else
				CheckNameReference(nameNode, binding.mNode->mNameNode, binding.mLocalId);
		}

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

		Mention mention;
		mention.mNode = memory.mExpression;
		mention.mMemoryIdx = memoryIdx;
		mention.mInstruction = &inst;
		mention.mOperandIdx = (int)inst.mOperands.size();
		mMentions.Add(mention);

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
					AddRegisterText(inst, addressOperand, asmReg, expr);
				else if (AddBinding(inst, addressOperand, bindingIdx, expr))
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
			sizeName = ToLower(sizeName);
			AddText(operand, sizeName + " ptr ");
			if (sizeName == "word")
				operand.mBitSize = 16;
		}

		if (operandNode->mSegmentNode != NULL)
		{
			String segmentName = operandNode->mSegmentNode->ToString();
			segmentName = ToLower(segmentName);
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
			AddRegisterText(inst, operand, operand.mRegister, expr);
			return;
		}

		if (auto identifier = GetBareIdentifier(expr))
		{
			int bindingIdx = -1;
			if (FindBinding(identifier->ToStringView(), &bindingIdx) != NULL)
			{
				AddBinding(inst, operand, bindingIdx, expr);
				return;
			}

			int labelIdx = FindLabel(identifier->ToStringView());
			if (labelIdx != -1)
			{
				operand.mIsLabel = true;
				AddPart(operand, PartKind_Label, labelIdx);
				MentionLabel(identifier, labelIdx);
				return;
			}

			if (IsBranchMnemonic(inst.mMnemonic))
			{
				Fail(StrFormat("'%s' is not a label of this asm block", identifier->ToString().c_str()), identifier);
				inst.mFailed = true;
				return;
			}
		}

		if (auto initializerExpr = BfNodeDynCastExact<BfInitializerExpression>(expr))
		{
			// The target gets parsed as a type
			if ((initializerExpr->mTarget != NULL) && (mAsmTarget->FindRegister(initializerExpr->mTarget->ToStringView()) != NULL))
			{
				Fail("AVX-512 decorations are not supported yet", expr);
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
			label.mLocalId = -1;
			if (mAsmTarget->FindRegister(label.mName) != NULL)
				Fail(StrFormat("Label '%s' has the name of a register", label.mName.c_str()), label.mNode);
			else if (FindBinding(label.mName) != NULL)
				Fail(StrFormat("Label '%s' has the name of a binding", label.mName.c_str()), label.mNode);
			else if (FindLabel(label.mName) != -1)
				Fail(StrFormat("Label '%s' is already defined in this asm block", label.mName.c_str()), label.mNode);
			else
			{
				inst->mLabelIdx = (int)mLabels.size();
				label.mLocalId = AllocLocalId();
				mLabels.Add(label);
				MentionLabel(label.mNode, inst->mLabelIdx);
			}
		}
	}

	void ResolveInstructions()
	{
		SetAndRestoreValue<BfAutoComplete::IdentifierKind> prevIdentifierKind;
		if (mAutoComplete != NULL)
			prevIdentifierKind.Init(mAutoComplete->mIdentifierKind, BfAutoComplete::IdentifierKind_InlineAsmOperand);

		for (auto inst : mInstructions)
		{
			auto instNode = inst->mNode;
			if (instNode == NULL)
				continue;

			for (auto& prefix : instNode->mPrefixes)
			{
				String prefixName = prefix->ToString();
				prefixName = ToLower(prefixName);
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
			inst->mMnemonic = ToLower(inst->mMnemonic);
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
						else if (part.mKind == PartKind_Memory)
							mMemory[part.mIdx].mNoRex = true;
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
		// Mostly in reverse order of how likely it is that an instruction implicitly uses them. The Beef backend uses these registers, so
		//  the ones that a function doesn't need to preserve go first.
		static const char* const gprNames64[] = { "r10", "r9", "r8", "r11", "r15", "r14", "r13", "r12", "rbx", "rdi", "rsi", "rdx", "rcx", "rax", NULL };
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
					int regCount = mIs64Bit ? 16 : 8;
					for (int checkIdx = 0; checkIdx < regCount; checkIdx++)
					{
						// Win64 functions must preserve xmm6 and up
						int regIdx = (checkIdx < 6) ? (5 - checkIdx) : (regCount + 5 - checkIdx);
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
		auto& usedRegs = mUsedRegs;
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
				sizeName = ToLower(sizeName);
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
				String error = StrFormat("Cannot infer what '%s' modifies; add a 'clobbers(...)' clause listing the registers it changes",
					inst.mNode->mMnemonic->ToString().c_str());
				if (inst.mMnemonic == "call")
					error += ", or 'clobbers(callersaved)' for a normal function call";
				Fail(error, mnemonicNode);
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
		if (memory.mNoRex)
			flags |= BfIRInlineAsmOperandFlags_NoRex;

		// Every operand can need a register for its address, so use the same operand when the same variable is mentioned multiple times.
		//  The addresses can be different values here, because the pointer of a 'ref' or 'this' gets loaded for every mention.
		if (memory.IsSimpleVariable())
		{
			for (int checkIdx = 0; checkIdx < memoryIdx; checkIdx++)
			{
				auto& checkMemory = mMemory[checkIdx];
				if ((checkMemory.mOperandIdx != -1) && (checkMemory.IsSimpleVariable()) &&
					(checkMemory.mExprEvaluator->mResultLocalVar == memory.mExprEvaluator->mResultLocalVar) &&
					(checkMemory.mExprEvaluator->mResultLocalVarField == memory.mExprEvaluator->mResultLocalVarField) &&
					(checkMemory.mExprEvaluator->mResultFieldInstance == memory.mExprEvaluator->mResultFieldInstance) &&
					(checkMemory.mExpression->ToStringView() == memory.mExpression->ToStringView()))
				{
					auto& checkOperand = mInlineAsm.mOperands[checkMemory.mOperandIdx];
					checkOperand.mFlags = (BfIRInlineAsmOperandFlags)(checkOperand.mFlags | flags);
					memory.mOperandIdx = checkMemory.mOperandIdx;
					return;
				}
			}
		}

		if (!memory.mResult.IsAddr())
		{
			if ((memory.mExprEvaluator->mResultLocalVarField == 0) && (memory.mExprEvaluator->mResultFieldInstance == NULL))
				memory.mTempLocal = memory.mExprEvaluator->mResultLocalVar;
			for (int checkIdx = 0; checkIdx < memoryIdx; checkIdx++)
			{
				auto& checkMemory = mMemory[checkIdx];
				if ((memory.mTempLocal != NULL) && (checkMemory.mTempLocal == memory.mTempLocal) && (checkMemory.mOperandIdx != -1))
				{
					auto& checkOperand = mInlineAsm.mOperands[checkMemory.mOperandIdx];
					checkOperand.mFlags = (BfIRInlineAsmOperandFlags)(checkOperand.mFlags | flags);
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

	void AddFreeRegisters()
	{
		static const char* const names64[] = { "rax", "rcx", "rdx", "r8", "r9", "r10", "r11", "rbx", "rsi", "rdi", "r12", "r13", "r14", "r15", NULL };
		static const char* const names32[] = { "eax", "ecx", "edx", "ebx", "esi", "edi", NULL };

		auto names = mIs64Bit ? names64 : names32;
		for (int nameIdx = 0; names[nameIdx] != NULL; nameIdx++)
		{
			auto asmReg = mAsmTarget->FindRegister(names[nameIdx]);
			if ((asmReg == NULL) || (mUsedRegs.Contains(asmReg)) || (mWrittenRegs.Contains(asmReg)))
				continue;
			bool isStandIn = false;
			for (auto& binding : mBindings)
			{
				if ((binding.mStandInReg != NULL) && (binding.mStandInReg->mFullRegister == asmReg))
					isStandIn = true;
			}
			if (!isStandIn)
				mInlineAsm.mFreeRegisters.Add(asmReg->mName);
		}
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
			else if (binding.mStandInReg != NULL)
				operand.mSuggestedRegister = binding.mStandInReg->mName;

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
		AddFreeRegisters();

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

	//////////////////////////////////////////////////////////////////////////
	// IDE support

	void MentionRegister(BfAstNode* node, const BfAsmRegister* asmReg);
	void MentionLabel(BfIdentifierNode* node, int labelIdx);

	int AllocLocalId();
	int GetSymbolReferenceLength();
	void CheckNameReference(BfIdentifierNode* nameNode, BfIdentifierNode* defNode, int localId);
	void CheckShorthandReference(BfIdentifierNode* nameNode, const Binding& binding);

	CursorContext GetCursorContext(int cursorIdx);
	void CheckAutocomplete();
	void AddRegisterEntries(const CursorContext& context, const Array<BfAsmOperandType>* operandTypes);
	void AddBindingEntries(const CursorContext& context, const Array<BfAsmOperandType>* operandTypes);
	void AddValueEntries(const CursorContext& context);
	void AddNameEntries(const CursorContext& context, const char* entryType, const char* const* names);

	String GetRegisterDescription(const BfAsmRegister* asmReg);
	String GetBindingDescription(const Binding& binding);
	String GetMnemonicForms(const StringImpl& mnemonic, const char* separator);
	String GetRegisterInfo(const BfAsmRegister* asmReg);
	String GetInstructionInfo(Instruction& inst);
	const BfAsmRegister* GetClobberDisplayRegister(const BfAsmRegister* asmReg);
	String GetStatementInfo();
	void CheckResultString();

	//////////////////////////////////////////////////////////////////////////

	void Evaluate()
	{
		if (mModule->mCompiler->mIsResolveOnly)
			mAsmTarget->WarmUp();

		ResolveBindings();
		ResolveLabels();
		if ((mAutoComplete != NULL) && (mAutoComplete->mIsAutoComplete))
			CheckAutocomplete(); // Before the instructions, because these names have priority over what the expressions add
		ResolveInstructions();
		if (AnalyzeInstructions())
			InferEffects();
		FinishValues();
		CheckOutputs();
		if ((mAutoComplete != NULL) && (mAutoComplete->mResolveType == BfResolveType_GetResultString))
			CheckResultString();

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

//////////////////////////////////////////////////////////////////////////

void BfInlineAsmEvaluator::MentionRegister(BfAstNode* node, const BfAsmRegister* asmReg)
{
	if (auto invocationExpr = BfNodeDynCastExact<BfInvocationExpression>(node))
		mModule->SetElementType(invocationExpr->mTarget, BfSourceElementType_PrimitiveType);
	else
		mModule->SetElementType(node, BfSourceElementType_PrimitiveType);

	Mention mention;
	mention.mNode = node;
	mention.mRegister = asmReg;
	mMentions.Add(mention);
}

void BfInlineAsmEvaluator::MentionLabel(BfIdentifierNode* node, int labelIdx)
{
	auto& label = mLabels[labelIdx];
	mModule->SetElementType(node, BfSourceElementType_Namespace);
	CheckNameReference(node, label.mNode, label.mLocalId);

	Mention mention;
	mention.mNode = node;
	mention.mLabelIdx = labelIdx;
	mMentions.Add(mention);
}

// Bindings and labels are treated like local variables for finding their references. The ids need to be the same whenever the method gets
//  processed, so this can't depend on what we are resolving.
int BfInlineAsmEvaluator::AllocLocalId()
{
	auto rootMethodState = mModule->mCurMethodState->GetRootMethodState();
	if (rootMethodState->mCurLocalVarId < 0)
		return -1;
	return rootMethodState->mCurLocalVarId++;
}

int BfInlineAsmEvaluator::GetSymbolReferenceLength()
{
	auto resolvePassData = mModule->mCompiler->mResolvePassData;
	auto parserData = mAsmStmt->GetSourceData()->ToParserData();
	String* references = NULL;
	if ((resolvePassData == NULL) || (parserData == NULL) || (!resolvePassData->mFoundSymbolReferencesParserData.TryGetValue(parserData, &references)))
		return 0;
	return (int)references->length();
}

void BfInlineAsmEvaluator::CheckNameReference(BfIdentifierNode* nameNode, BfIdentifierNode* defNode, int localId)
{
	auto resolvePassData = mModule->mCompiler->mResolvePassData;
	auto methodInstance = mModule->mCurMethodState->GetRootMethodState()->mMethodInstance;
	if ((resolvePassData == NULL) || (methodInstance == NULL) || (localId == -1))
		return;

	auto typeDef = methodInstance->GetOwner()->mTypeDef;
	resolvePassData->HandleLocalReference(nameNode, typeDef, methodInstance->mMethodDef, localId);

	if ((mAutoComplete == NULL) || (!mAutoComplete->mIsGetDefinition) || (!mAutoComplete->IsAutocompleteNode(nameNode)))
		return;
	mAutoComplete->SetDefinitionLocation(defNode, true);
	if (mAutoComplete->mResolveType == BfResolveType_GetSymbolInfo)
	{
		mAutoComplete->mDefType = typeDef;
		mAutoComplete->mDefMethod = methodInstance->mMethodDef;
		mAutoComplete->mReplaceLocalId = localId;
		mAutoComplete->mInsertStartIdx = nameNode->GetSrcStart();
		mAutoComplete->mInsertEndIdx = nameNode->GetSrcEnd();
	}
}

// The name of a shorthand binding such as 'in value' is also the name of the value, so they can only be renamed together
void BfInlineAsmEvaluator::CheckShorthandReference(BfIdentifierNode* nameNode, const Binding& binding)
{
	// The prefixes that select a shadowed variable aren't part of the name
	int prefixCount = 0;
	while ((prefixCount < binding.mName.length()) && (binding.mName[prefixCount] == '@'))
		prefixCount++;

	auto parserData = nameNode->GetSourceData()->ToParserData();
	if ((binding.mIsReferencedSymbol) && (parserData != NULL))
	{
		mModule->mCompiler->mResolvePassData->RecordReplaceNode(parserData, nameNode->GetSrcStart() + prefixCount,
			nameNode->GetSrcLength() - prefixCount);
	}

	if ((mAutoComplete == NULL) || (!mAutoComplete->mIsGetDefinition) || (!mAutoComplete->IsAutocompleteNode(nameNode)))
		return;
	auto headerNameNode = binding.mNode->mNameNode;
	mAutoComplete->SetDefinitionLocation(headerNameNode, true);
	if (mAutoComplete->mResolveType != BfResolveType_GetSymbolInfo)
		return;

	// Find the symbol by pretending that the cursor is in the header
	auto parser = nameNode->GetSourceData()->ToParser();
	{
		SetAndRestoreValue<int> prevCursorIdx(parser->mCursorIdx, headerNameNode->GetSrcEnd());
		SetAndRestoreValue<int> prevCursorCheckIdx(parser->mCursorCheckIdx, headerNameNode->GetSrcEnd());
		SetAndRestoreValue<bool> prevIgnoreErrors(mModule->mIgnoreErrors, true);
		SetAndRestoreValue<bool> prevIgnoreWrites(mModule->mBfIRBuilder->mIgnoreWrites, true);
		BfExprEvaluator exprEvaluator(mModule);
		exprEvaluator.Evaluate(headerNameNode);
	}
	mAutoComplete->mInsertStartIdx = nameNode->GetSrcStart() + prefixCount;
	mAutoComplete->mInsertEndIdx = nameNode->GetSrcEnd();
}

//////////////////////////////////////////////////////////////////////////

// This looks at the text rather than at the nodes, since there usually aren't any nodes yet for what is being typed
BfInlineAsmEvaluator::CursorContext BfInlineAsmEvaluator::GetCursorContext(int cursorIdx)
{
	enum TokenKind
	{
		TokenKind_Word,
		TokenKind_Number,
		TokenKind_Symbol,
		TokenKind_Newline,
		TokenKind_Literal
	};

	struct Token
	{
		TokenKind mKind;
		StringView mText;
		int mStart;

		bool Is(char c) const { return (mKind == TokenKind_Symbol) && (mText[0] == c); }
		bool IsWord(bool(*checkFunc)(const StringView&)) const { return (mKind == TokenKind_Word) && (checkFunc(mText)); }
	};

	CursorContext context;
	auto parserData = mAsmStmt->GetSourceData()->ToParserData();
	if (parserData == NULL)
		return context;
	const char* src = parserData->mSrc;
	int srcLength = parserData->mSrcLength;

	auto _IsWordChar = [](char c)
		{
			return (isalnum((uint8)c)) || (c == '_') || (c == '@') || ((uint8)c >= 128);
		};

	context.mWordStart = cursorIdx;
	while ((context.mWordStart > 0) && (_IsWordChar(src[context.mWordStart - 1])))
		context.mWordStart--;
	context.mWordEnd = cursorIdx;
	while ((context.mWordEnd < srcLength) && (_IsWordChar(src[context.mWordEnd])))
		context.mWordEnd++;
	context.mWord = String(src + context.mWordStart, context.mWordEnd - context.mWordStart);
	if ((!context.mWord.IsEmpty()) && (isdigit((uint8)context.mWord[0])))
		return context;

	// The tokens of the current binding or instruction, up to the word at the cursor
	Array<Token> tokens;
	bool inHeader = false;
	bool inBody = false;
	int depth = 0;
	int idx = mAsmStmt->mAsmToken->GetSrcEnd();
	int endIdx = context.mWordStart;
	while (idx < endIdx)
	{
		Token token;
		token.mKind = TokenKind_Symbol;
		token.mStart = idx;
		char c = src[idx++];
		char nextC = (idx < endIdx) ? src[idx] : 0;
		if ((c == '/') && (nextC == '/'))
		{
			while ((idx < endIdx) && (src[idx] != '\n'))
				idx++;
			if (idx == endIdx)
				return context;
			continue;
		}
		if ((c == '/') && (nextC == '*'))
		{
			int commentDepth = 1;
			idx++;
			while (commentDepth > 0)
			{
				if (idx + 1 >= endIdx)
					return context;
				if ((src[idx] == '*') && (src[idx + 1] == '/'))
				{
					commentDepth--;
					idx++;
				}
				else if ((src[idx] == '/') && (src[idx + 1] == '*'))
				{
					commentDepth++;
					idx++;
				}
				idx++;
			}
			continue;
		}
		if ((c == '#') && (inBody) && (tokens.IsEmpty()))
		{
			// A preprocessor directive
			while ((idx < endIdx) && (src[idx] != '\n'))
				idx++;
			if (idx == endIdx)
				return context;
			continue;
		}
		if ((c == '\'') || (c == '"'))
		{
			while (true)
			{
				if ((idx >= endIdx) || (src[idx] == '\n'))
					return context;
				if (src[idx] == '\\')
					idx++;
				else if (src[idx] == c)
					break;
				idx++;
			}
			idx++;
			token.mKind = TokenKind_Literal;
		}
		else if (c == '\n')
			token.mKind = TokenKind_Newline;
		else if (isspace((uint8)c))
			continue;
		else if (_IsWordChar(c))
		{
			while ((idx < endIdx) && (_IsWordChar(src[idx])))
				idx++;
			token.mKind = (isdigit((uint8)c)) ? TokenKind_Number : TokenKind_Word;
		}
		token.mText = StringView(src + token.mStart, idx - token.mStart);

		if ((!inHeader) && (!inBody))
		{
			if (token.Is('{'))
				inBody = true;
			else if ((token.Is('(')) && (tokens.IsEmpty()))
				inHeader = true;
			else if (token.mKind != TokenKind_Newline)
				return context;
			continue;
		}

		if (inHeader)
		{
			if (token.mKind == TokenKind_Newline)
				continue;
			if ((depth == 0) && (token.Is(')')))
			{
				inHeader = false;
				tokens.Clear();
				continue;
			}
			if ((depth == 0) && (token.Is(',')))
			{
				tokens.Clear();
				continue;
			}
		}
		else if ((token.mKind == TokenKind_Newline) || (token.Is(';')))
		{
			tokens.Clear();
			depth = 0;
			continue;
		}

		if ((token.Is('(')) || (token.Is('[')) || (token.Is('{')))
			depth++;
		else if ((token.Is(')')) || (token.Is(']')) || (token.Is('}')))
		{
			depth--;
			if (depth < 0)
				return context;
		}
		tokens.Add(token);
	}

	// Members are always part of an expression
	bool afterDot = (!tokens.IsEmpty()) && (tokens.back().Is('.'));

	if (inHeader)
	{
		if (tokens.IsEmpty())
		{
			context.mKind = CursorKind_BindingKind;
			return context;
		}
		if (afterDot)
			return context;

		if (tokens[0].mText == "clobbers")
		{
			if ((tokens.size() >= 2) && (tokens[1].Is('(')) && (depth == 1) && ((tokens.back().Is('(')) || (tokens.back().Is(','))))
				context.mKind = CursorKind_Clobber;
		}
		else if ((tokens[0].mText == "in") || (tokens[0].mText == "out") || (tokens[0].mText == "inout"))
		{
			if (tokens.size() == 1)
				context.mKind = CursorKind_BindingName;
			else if ((tokens.size() == 3) && (tokens[2].Is('=')))
				context.mKind = CursorKind_Value;
		}
		return context;
	}
	if (!inBody)
		return context;

	int tokenIdx = 0;
	while ((tokenIdx + 1 < tokens.size()) && (tokens[tokenIdx].mKind == TokenKind_Word) && (tokens[tokenIdx + 1].Is(':')))
		tokenIdx += 2;
	while ((tokenIdx < tokens.size()) && (tokens[tokenIdx].IsWord(BfAsmIsPrefixName)))
	{
		context.mAfterPrefix = true;
		tokenIdx++;
	}

	bool isDirective = (tokenIdx < tokens.size()) && (tokens[tokenIdx].Is('.'));
	if ((isDirective) && (tokenIdx + 1 == tokens.size()) && (tokens[tokenIdx].mStart + 1 == context.mWordStart))
	{
		context.mWordStart--;
		context.mWord.Insert(0, '.');
		tokenIdx++;
	}
	if (tokenIdx == tokens.size())
	{
		context.mKind = CursorKind_Mnemonic;
		return context;
	}
	if (isDirective)
		tokenIdx++;
	if ((tokenIdx == tokens.size()) || (tokens[tokenIdx].mKind != TokenKind_Word))
		return context;
	context.mMnemonic = tokens[tokenIdx++].mText;
	context.mMnemonic = ToLower(context.mMnemonic);
	context.mAfterPrefix = false;

	int parenDepth = 0;
	int bracketDepth = 0;
	int operandStart = tokenIdx;
	for ( ; tokenIdx < tokens.size(); tokenIdx++)
	{
		auto& token = tokens[tokenIdx];
		if (token.Is('('))
			parenDepth++;
		else if (token.Is(')'))
			parenDepth--;
		else if (token.Is('['))
			bracketDepth++;
		else if (token.Is(']'))
			bracketDepth--;
		else if ((token.Is(',')) && (parenDepth == 0) && (bracketDepth == 0))
		{
			context.mOperandIdx++;
			operandStart = tokenIdx + 1;
		}
	}
	if ((afterDot) || (parenDepth != 0))
		return context;

	bool wantsValue = (operandStart == tokens.size()) || ((tokens.back().mKind == TokenKind_Symbol) && (strchr("[+-*/%&|^~", tokens.back().mText[0]) != NULL));
	if (bracketDepth != 0)
	{
		if (wantsValue)
			context.mKind = CursorKind_Address;
		return context;
	}

	int operandTokenIdx = operandStart;
	if ((operandTokenIdx < tokens.size()) && (tokens[operandTokenIdx].IsWord(BfAsmIsSizeName)))
	{
		operandTokenIdx++;
		if (operandTokenIdx == tokens.size())
		{
			context.mKind = CursorKind_Ptr;
			return context;
		}
		if (tokens[operandTokenIdx].IsWord(BfAsmIsPtrName))
		{
			operandTokenIdx++;
			context.mAfterPrefix = true;
		}
	}
	if ((operandTokenIdx + 1 < tokens.size()) && (tokens[operandTokenIdx].IsWord(BfAsmIsSegmentName)) && (tokens[operandTokenIdx + 1].Is(':')))
	{
		operandTokenIdx += 2;
		context.mAfterPrefix = true;
		context.mHasSegment = true;
	}
	if (operandTokenIdx == tokens.size())
		context.mKind = CursorKind_Operand;
	else if (wantsValue)
		context.mKind = CursorKind_Value;
	return context;
}

void BfInlineAsmEvaluator::AddNameEntries(const CursorContext& context, const char* entryType, const char* const* names)
{
	for (int i = 0; names[i] != NULL; i++)
		mAutoComplete->AddEntry(AutoCompleteEntry(entryType, names[i]), context.mWord);
}

// Adds the registers that are accepted by any of the 'operandTypes', or all registers if we don't know
void BfInlineAsmEvaluator::AddRegisterEntries(const CursorContext& context, const Array<BfAsmOperandType>* operandTypes)
{
	bool isGather = (context.mMnemonic.Contains("gather")) || (context.mMnemonic.Contains("scatter"));
	for (auto asmReg : mAsmTarget->GetRegisters())
	{
		bool isAccepted = true;
		switch (asmReg->mClass)
		{
		case BfAsmRegClass_Flags:
		case BfAsmRegClass_Status:
			continue;
		default:
			break;
		}

		if (context.mKind == CursorKind_Operand)
		{
			if (operandTypes != NULL)
			{
				isAccepted = false;
				for (auto& operandType : *operandTypes)
				{
					if (operandType.Accepts(asmReg))
						isAccepted = true;
				}
			}
			else
				isAccepted = asmReg->mClass != BfAsmRegClass_IP;
		}
		else if (context.mKind == CursorKind_Address)
		{
			if ((asmReg->mClass == BfAsmRegClass_XMM) || (asmReg->mClass == BfAsmRegClass_YMM) || (asmReg->mClass == BfAsmRegClass_ZMM))
				isAccepted = isGather;
			else if (asmReg->mClass == BfAsmRegClass_IP)
				isAccepted = mIs64Bit;
			else
				isAccepted = (asmReg->mClass == BfAsmRegClass_GPR) && (asmReg->mBitSize >= 32);
		}
		else if (context.mKind == CursorKind_BindingName)
		{
			isAccepted = ((asmReg->mClass == BfAsmRegClass_GPR) || (asmReg->mClass == BfAsmRegClass_XMM)) && (!asmReg->mIsReserved) &&
				(!IsFramePointer(asmReg));
		}
		else
			isAccepted = (!asmReg->mIsReserved) && (!IsFramePointer(asmReg));
		if (!isAccepted)
			continue;

		auto entry = mAutoComplete->AddEntry(AutoCompleteEntry("value", asmReg->mName), context.mWord);
		if ((entry != NULL) && (mAutoComplete->mDocumentationEntryName == entry->mDisplay))
			mAutoComplete->SetDocumentation(entry, GetRegisterDescription(asmReg));
	}
}

void BfInlineAsmEvaluator::AddBindingEntries(const CursorContext& context, const Array<BfAsmOperandType>* operandTypes)
{
	for (auto& binding : mBindings)
	{
		if (binding.mFixedReg != NULL)
			continue;

		bool isKnown = (!binding.mFailed) && (!binding.mIsUnresolved);
		if ((context.mKind == CursorKind_Address) && (isKnown) &&
			((binding.mRegClass != BfIRInlineAsmRegClass_GPR) || (binding.mBitSize != mRegisterBits)))
			continue;
		if ((operandTypes != NULL) && (isKnown))
		{
			auto wantClass = (binding.mRegClass == BfIRInlineAsmRegClass_GPR) ? BfAsmRegClass_GPR : BfAsmRegClass_XMM;
			bool isAccepted = false;
			for (auto& operandType : *operandTypes)
			{
				if ((operandType.mKind == BfAsmOperandTypeKind_Register) && (operandType.mRegClass == wantClass))
					isAccepted = true;
			}
			if (!isAccepted)
				continue;
		}

		auto entry = mAutoComplete->AddEntry(AutoCompleteEntry("value", binding.mName), context.mWord);
		mAutoComplete->SetDocumentation(entry, GetBindingDescription(binding));
	}
}

// Adds what can be part of a Beef expression
void BfInlineAsmEvaluator::AddValueEntries(const CursorContext& context)
{
	class IdentifierFinder : public BfElementVisitor
	{
	public:
		int mSrcStart;
		BfIdentifierNode* mIdentifier;

		virtual void Visit(BfIdentifierNode* identifierNode) override
		{
			if (identifierNode->GetSrcStart() == mSrcStart)
				mIdentifier = identifierNode;
		}
	};

	if (context.mWord.IsEmpty())
	{
		mAutoComplete->CheckIdentifier(NULL, true);
		return;
	}

	IdentifierFinder identifierFinder;
	identifierFinder.mSrcStart = context.mWordStart;
	identifierFinder.mIdentifier = NULL;
	identifierFinder.VisitChild(mAsmStmt);
	if (identifierFinder.mIdentifier != NULL)
		mAutoComplete->CheckIdentifier(identifierFinder.mIdentifier, true);
}

void BfInlineAsmEvaluator::CheckAutocomplete()
{
	int cursorIdx = mAutoComplete->GetCursorIdx(mAsmStmt);
	if (cursorIdx < mAsmStmt->mAsmToken->GetSrcEnd())
		return;
	if ((mAsmStmt->mCloseBrace != NULL) && (cursorIdx > mAsmStmt->mCloseBrace->GetSrcStart()))
		return;
	auto context = GetCursorContext(cursorIdx);
	if (context.mKind == CursorKind_None)
		return;

	auto identifierKind = BfAutoComplete::IdentifierKind_InlineAsmOperand;
	if (context.mKind == CursorKind_BindingName)
		identifierKind = BfAutoComplete::IdentifierKind_InlineAsmBinding;
	else if (context.mMnemonic.IsEmpty())
		identifierKind = BfAutoComplete::IdentifierKind_Any;
	SetAndRestoreValue<BfAutoComplete::IdentifierKind> prevIdentifierKind(mAutoComplete->mIdentifierKind, identifierKind);

	switch (context.mKind)
	{
	case CursorKind_BindingKind:
		{
			const char* const kindNames[] = { "in", "out", "inout", "clobbers", NULL };
			AddNameEntries(context, "token", kindNames);
		}
		break;
	case CursorKind_BindingName:
		// This can also be a new name
		mAutoComplete->mUncertain = true;
		AddRegisterEntries(context, NULL);
		AddValueEntries(context);
		break;
	case CursorKind_Clobber:
		AddNameEntries(context, "token", gBfAsmClobberNames);
		AddRegisterEntries(context, NULL);
		break;
	case CursorKind_Mnemonic:
		for (auto& mnemonic : mAsmTarget->GetMnemonics())
		{
			// The directives would be the first thing in the list
			if ((context.mWord.IsEmpty()) && (mnemonic[0] == '.'))
				continue;
			auto entry = mAutoComplete->AddEntry(AutoCompleteEntry("method", mnemonic), context.mWord);
			if ((entry != NULL) && (mAutoComplete->mDocumentationEntryName == entry->mDisplay))
			{
				String forms = GetMnemonicForms(mnemonic, "\x04");
				if (!forms.IsEmpty())
					mAutoComplete->SetDocumentation(entry, forms);
			}
		}
		if (!context.mAfterPrefix)
			AddNameEntries(context, "token", gBfAsmPrefixNames);
		break;
	case CursorKind_Ptr:
		{
			const char* const ptrNames[] = { "ptr", NULL };
			AddNameEntries(context, "token", ptrNames);
		}
		break;
	case CursorKind_Operand:
		{
			if ((IsBranchMnemonic(context.mMnemonic)) && (!context.mAfterPrefix))
			{
				for (auto& label : mLabels)
					mAutoComplete->AddEntry(AutoCompleteEntry("label", label.mName), context.mWord);
				break;
			}

			Array<BfAsmOperandType> operandTypes;
			auto mnemonicInfo = mAsmTarget->GetMnemonicInfo(context.mMnemonic);
			bool hasOperandTypes = mnemonicInfo->GetOperandTypes(context.mOperandIdx, operandTypes);
			if ((!hasOperandTypes) && (!mnemonicInfo->mForms.IsEmpty()))
				break; // It doesn't have this many operands

			if (!context.mAfterPrefix)
			{
				AddBindingEntries(context, hasOperandTypes ? &operandTypes : NULL);
				AddRegisterEntries(context, hasOperandTypes ? &operandTypes : NULL);
			}

			bool acceptsMemory = !hasOperandTypes;
			for (auto& operandType : operandTypes)
			{
				if (operandType.mKind == BfAsmOperandTypeKind_Memory)
					acceptsMemory = true;
			}
			if (acceptsMemory)
			{
				if (!context.mAfterPrefix)
					AddNameEntries(context, "token", gBfAsmSizeNames);
				if (!context.mHasSegment)
					AddNameEntries(context, "token", gBfAsmSegmentNames);
			}
			AddValueEntries(context);
		}
		break;
	case CursorKind_Address:
		AddBindingEntries(context, NULL);
		AddRegisterEntries(context, NULL);
		AddValueEntries(context);
		break;
	case CursorKind_Value:
		if (context.mWord.IsEmpty()) // Otherwise the expression gets evaluated
			AddValueEntries(context);
		break;
	default:
		break;
	}

	mAutoComplete->mInsertStartIdx = context.mWordStart;
	mAutoComplete->mInsertEndIdx = context.mWordEnd;
}

//////////////////////////////////////////////////////////////////////////

static void AppendToList(String& list, const StringImpl& str)
{
	if (!list.IsEmpty())
		list += ", ";
	list += str;
}

static void AddStatusNames(String& list, int statusFlags)
{
	if ((statusFlags & BfAsmStatusFlags_EFlags) != 0)
		AppendToList(list, "flags");
	if ((statusFlags & BfAsmStatusFlags_Direction) != 0)
		AppendToList(list, "the direction flag");
	if ((statusFlags & BfAsmStatusFlags_X87) != 0)
		AppendToList(list, "x87 status");
	if ((statusFlags & BfAsmStatusFlags_MXCSR) != 0)
		AppendToList(list, "mxcsr");
}

String BfInlineAsmEvaluator::GetRegisterDescription(const BfAsmRegister* asmReg)
{
	const char* className = "register";
	switch (asmReg->mClass)
	{
	case BfAsmRegClass_GPR:
	case BfAsmRegClass_GPRHigh: className = "general-purpose register"; break;
	case BfAsmRegClass_XMM:
	case BfAsmRegClass_YMM:
	case BfAsmRegClass_ZMM: className = "vector register"; break;
	case BfAsmRegClass_MMX: className = "MMX register"; break;
	case BfAsmRegClass_X87: className = "x87 register"; break;
	case BfAsmRegClass_Mask: className = "mask register"; break;
	case BfAsmRegClass_Segment: className = "segment register"; break;
	case BfAsmRegClass_Control: className = "control register"; break;
	case BfAsmRegClass_Debug: className = "debug register"; break;
	case BfAsmRegClass_Tile: className = "tile register"; break;
	case BfAsmRegClass_IP: className = "instruction pointer"; break;
	default: break;
	}

	String str;
	if (IsStackPointer(asmReg))
		className = "stack pointer";
	if (asmReg->mClass == BfAsmRegClass_Tile)
		str = className;
	else
		str = StrFormat("%d-bit %s", asmReg->mBitSize, className);
	if (asmReg->mFullRegister != asmReg)
		str += StrFormat(", part of %s", asmReg->mFullRegister->mName.c_str());
	return str;
}

String BfInlineAsmEvaluator::GetBindingDescription(const Binding& binding)
{
	String str = (binding.mKind == BfInlineAsmBindingKind_In) ? "in" : (binding.mKind == BfInlineAsmBindingKind_Out) ? "out" : "inout";
	if (binding.mType != NULL)
		str += " " + mModule->TypeToString(binding.mType);
	if (binding.mFixedReg != NULL)
		str += ", " + binding.mFixedReg->mName;
	else if ((binding.mFailed) || (binding.mIsUnresolved))
		str += ", compiler-chosen register";
	else if (binding.mRegClass == BfIRInlineAsmRegClass_XMM)
		str += ", compiler-chosen xmm register";
	else
		str += StrFormat(", compiler-chosen %d-bit register", binding.mBitSize);
	return str;
}

String BfInlineAsmEvaluator::GetMnemonicForms(const StringImpl& mnemonic, const char* separator)
{
	const int maxForms = 12;
	String str;
	auto& forms = mAsmTarget->GetMnemonicInfo(mnemonic)->mForms;
	for (int formIdx = 0; formIdx < forms.size(); formIdx++)
	{
		if (formIdx > 0)
			str += separator;
		if (formIdx == maxForms)
		{
			str += StrFormat("and %d more", (int)forms.size() - maxForms);
			break;
		}
		str += forms[formIdx].ToString(mnemonic);
	}
	return str;
}

// Includes what the register is used for in this statement
String BfInlineAsmEvaluator::GetRegisterInfo(const BfAsmRegister* asmReg)
{
	auto fullReg = asmReg->mFullRegister;
	String str = asmReg->mName + ": " + GetRegisterDescription(asmReg);

	bool hasOutput = false;
	for (auto& binding : mBindings)
	{
		if ((binding.mFixedReg == NULL) || (binding.mFixedReg->mFullRegister != fullReg))
			continue;
		str += StrFormat("; bound by '%s'", binding.mNode->ToString().c_str());
		if (binding.mType != NULL)
			str += StrFormat(" (%s)", mModule->TypeToString(binding.mType).c_str());
		if (binding.HasOutput())
			hasOutput = true;
	}

	bool isRead = false;
	bool isWritten = false;
	bool isIncomplete = false;
	auto _Contains = [&](const Array<const BfAsmRegister*>& registers)
		{
			for (auto checkReg : registers)
			{
				if (checkReg->mFullRegister == fullReg)
					return true;
			}
			return false;
		};
	for (auto inst : mInstructions)
	{
		auto& info = inst->mInfo;
		if ((inst->mFailed) || (inst->mIsUnresolved))
			isIncomplete = true;
		if ((_Contains(info.mExplicitDefs)) || (_Contains(info.mImplicitDefs)))
			isWritten = true;
		if ((_Contains(info.mExplicitUses)) || (_Contains(info.mImplicitUses)) || (_Contains(info.mMemoryUses)))
			isRead = true;
	}

	if (_Contains(mExplicitClobbers))
		str += "; listed in clobbers";
	if (IsStackPointer(asmReg))
		return str; // This always gets restored
	if (isWritten)
		str += hasOutput ? "; written by this block" : "; clobbered by this block";
	else if ((isRead) && (!isIncomplete))
		str += "; only read by this block";
	return str;
}

// What the instruction does besides what its operands show
String BfInlineAsmEvaluator::GetInstructionInfo(Instruction& inst)
{
	String mnemonic = inst.mNode->mMnemonic->ToString();
	String str = mnemonic + ":";
	auto& info = inst.mInfo;
	if (!info.mSuccess)
	{
		if (!mAsmTarget->IsMnemonic(mnemonic))
			return "";
		str += " no information, the operands aren't valid";
	}
	else
	{
		String reads;
		String writes;
		auto _AddRegisters = [&](String& list, const Array<const BfAsmRegister*>& registers)
			{
				for (auto asmReg : registers)
				{
					// Some encodings have an implicit register that still needs to be written in the source, such as in 'shl eax, cl'
					bool isOperand = false;
					for (auto& operandInfo : info.mOperands)
					{
						if ((operandInfo.mRegister == asmReg) && (!info.mExplicitDefs.Contains(asmReg)) && (!info.mExplicitUses.Contains(asmReg)))
							isOperand = true;
					}
					if (isOperand)
						continue;
					// The string instructions are always described with the 32-bit registers
					bool isStringReg = (asmReg->mClass == BfAsmRegClass_GPR) && ((asmReg->mEncoding == 6) || (asmReg->mEncoding == 7));
					AppendToList(list, isStringReg ? asmReg->mFullRegister->mName : asmReg->mName);
				}
			};
		_AddRegisters(reads, info.mImplicitUses);
		_AddRegisters(writes, info.mImplicitDefs);
		AddStatusNames(reads, info.mStatusUses);
		AddStatusNames(writes, info.mStatusDefs);

		bool hasMemory = false;
		for (auto& operandInfo : info.mOperands)
		{
			if (operandInfo.mKind == BfAsmOperandKind_Memory)
				hasMemory = true;
		}
		// The stack for something like a 'push'
		if ((info.mMayLoad) && (!hasMemory))
			AppendToList(reads, "memory");
		if ((info.mMayStore) && (!hasMemory))
			AppendToList(writes, "memory");

		if (!reads.IsEmpty())
			str += " implicitly reads " + reads;
		if (!writes.IsEmpty())
			str += (reads.IsEmpty() ? " implicitly writes " : "; writes ") + writes;
		if ((reads.IsEmpty()) && (writes.IsEmpty()) && (!info.mUnknownEffects))
			str += " no implicit effects";
		if (info.mUnknownEffects)
			str += ((reads.IsEmpty()) && (writes.IsEmpty()) ? " " : "; ") + info.mUnknownReason;
	}

	String forms = GetMnemonicForms(ToLower(mnemonic), "\n");
	if (!forms.IsEmpty())
		str += "\n" + forms;
	return str;
}

// Sorted and with ranges for something like 'xmm0-xmm5'
static String RegistersToString(Array<const BfAsmRegister*>& registers)
{
	std::sort(registers.begin(), registers.end(), [](const BfAsmRegister* lhs, const BfAsmRegister* rhs)
		{
			if (lhs->mClass != rhs->mClass)
				return lhs->mClass < rhs->mClass;
			return lhs->mEncoding < rhs->mEncoding;
		});

	String str;
	for (int startIdx = 0; startIdx < registers.size(); )
	{
		int endIdx = startIdx + 1;
		// The first general-purpose registers don't have numbers
		if ((registers[startIdx]->mClass != BfAsmRegClass_GPR) || (registers[startIdx]->mEncoding >= 8))
		{
			while ((endIdx < registers.size()) && (registers[endIdx]->mClass == registers[startIdx]->mClass) &&
				(registers[endIdx]->mEncoding == registers[endIdx - 1]->mEncoding + 1))
				endIdx++;
		}

		if (endIdx - startIdx >= 3)
			AppendToList(str, registers[startIdx]->mName + "-" + registers[endIdx - 1]->mName);
		else
		{
			for (int regIdx = startIdx; regIdx < endIdx; regIdx++)
				AppendToList(str, registers[regIdx]->mName);
		}
		startIdx = endIdx;
	}
	return str;
}

static bool IsVectorRegister(const BfAsmRegister* asmReg)
{
	return (asmReg->mClass == BfAsmRegClass_XMM) || (asmReg->mClass == BfAsmRegClass_YMM) || (asmReg->mClass == BfAsmRegClass_ZMM);
}

static bool IsX87StackRegister(const BfAsmRegister* asmReg)
{
	return (asmReg->mClass == BfAsmRegClass_X87) || (asmReg->mClass == BfAsmRegClass_MMX);
}

// The clobbers are always full registers, but the zmm registers are only meaningful with AVX-512
const BfAsmRegister* BfInlineAsmEvaluator::GetClobberDisplayRegister(const BfAsmRegister* asmReg)
{
	if (!IsVectorRegister(asmReg))
		return asmReg;
	auto simdSetting = GetMaxSIMDSetting();
	const char* prefix = (simdSetting >= BfSIMDSetting_AVX512) ? "zmm" : (simdSetting >= BfSIMDSetting_AVX) ? "ymm" : "xmm";
	auto displayReg = mAsmTarget->FindRegister(StrFormat("%s%d", prefix, asmReg->mEncoding));
	return (displayReg != NULL) ? displayReg : asmReg;
}

// The result of the inference
String BfInlineAsmEvaluator::GetStatementInfo()
{
	Array<const BfAsmRegister*> clobbers;
	Array<const BfAsmRegister*> outputs;
	auto _AddWritten = [&](const BfAsmRegister* asmReg)
		{
			auto fullReg = asmReg->mFullRegister;
			if ((IsStackPointer(asmReg)) || (IsX87StackRegister(asmReg)))
				return;

			auto registers = &clobbers;
			for (auto& binding : mBindings)
			{
				// Whatever we took for the bindings without a fixed register isn't necessarily what the backend chooses
				if ((binding.mStandInReg != NULL) && (binding.mStandInReg->mFullRegister == fullReg))
					return;
				if ((binding.mFixedReg != NULL) && (binding.mFixedReg->mFullRegister == fullReg) && (binding.HasOutput()))
					registers = &outputs;
			}

			// Use the widest vector register that actually gets written
			auto showReg = IsVectorRegister(asmReg) ? asmReg : fullReg;
			for (auto& checkReg : *registers)
			{
				if (checkReg->mFullRegister == fullReg)
				{
					if (showReg->mBitSize > checkReg->mBitSize)
						checkReg = showReg;
					return;
				}
			}
			registers->Add(showReg);
		};

	int statusDefs = 0;
	int failedCount = 0;
	bool writesMemory = false;
	String writtenVariables;
	for (auto inst : mInstructions)
	{
		if ((inst->mFailed) || (inst->mIsUnresolved))
		{
			failedCount++;
			continue;
		}

		auto& info = inst->mInfo;
		for (auto asmReg : info.mExplicitDefs)
			_AddWritten(asmReg);
		for (auto asmReg : info.mImplicitDefs)
			_AddWritten(asmReg);
		statusDefs |= info.mStatusDefs;
		if (info.mUnknownEffects)
			writesMemory = true;

		bool hasMemory = false;
		bool writesStack = false;
		for (auto asmReg : info.mImplicitDefs)
		{
			if (IsStackPointer(asmReg))
				writesStack = true;
		}
		for (int operandIdx = 0; operandIdx < info.mOperands.size(); operandIdx++)
		{
			auto& operandInfo = info.mOperands[operandIdx];
			if (operandInfo.mKind != BfAsmOperandKind_Memory)
				continue;
			hasMemory = true;
			if (!operandInfo.mIsWritten)
				continue;
			int memoryIdx = (operandIdx < inst->mOperands.size()) ? inst->mOperands[operandIdx].mMemoryIdx : -1;
			if (memoryIdx == -1)
				writesMemory = true;
			else
			{
				String name = StrFormat("'%s'", mMemory[memoryIdx].mExpression->ToString().c_str());
				if (!writtenVariables.Contains(name))
					AppendToList(writtenVariables, name);
			}
		}
		if ((!hasMemory) && (!writesStack) && (info.mMayStore))
			writesMemory = true;
	}

	bool touchesX87Stack = mTouchesX87Stack;
	for (auto asmReg : mExplicitClobbers)
	{
		_AddWritten(GetClobberDisplayRegister(asmReg));
		if (IsX87StackRegister(asmReg))
			touchesX87Stack = true;
	}

	String clobberStr = RegistersToString(clobbers);
	if (touchesX87Stack)
		AppendToList(clobberStr, "the x87/MMX registers");
	AddStatusNames(clobberStr, statusDefs & ~BfAsmStatusFlags_X87);

	String str = "asm block: ";
	if (clobberStr.IsEmpty())
		str += "doesn't clobber anything";
	else
		str += "clobbers " + clobberStr;
	if (!outputs.IsEmpty())
		str += "; outputs " + RegistersToString(outputs);
	if (mUsesStack)
		str += "; uses the stack";
	if (writesMemory)
		str += "; writes memory";
	if (!writtenVariables.IsEmpty())
		str += "; writes " + writtenVariables;
	if ((!writesMemory) && (writtenVariables.IsEmpty()))
		str += "; doesn't write memory";
	if (failedCount > 0)
		str += StrFormat("; incomplete, %d instruction%s couldn't be analyzed", failedCount, (failedCount == 1) ? "" : "s");
	return str;
}

void BfInlineAsmEvaluator::CheckResultString()
{
	auto _SetResult = [&](const StringImpl& result)
		{
			mAutoComplete->mResultString = result.IsEmpty() ? String() : (":" + result);
		};

	if (mAutoComplete->IsAutocompleteNode(mAsmStmt->mAsmToken))
	{
		_SetResult(GetStatementInfo());
		return;
	}

	for (auto& bindingNode : mAsmStmt->mBindings)
	{
		if (bindingNode == NULL)
			continue;
		for (auto& regNode : bindingNode->mRegisters)
		{
			if ((regNode == NULL) || (!BfAsmIsCallerSavedName(regNode->ToStringView())) || (!mAutoComplete->IsAutocompleteNode(regNode)))
				continue;
			Array<const BfAsmRegister*> registers;
			mAsmTarget->GetCallerSavedRegisters(mModule->mCompiler->mOptions.mPlatformType, GetMaxSIMDSetting(), registers);
			Array<const BfAsmRegister*> displayRegisters;
			for (auto asmReg : registers)
			{
				if (!IsX87StackRegister(asmReg))
					displayRegisters.Add(GetClobberDisplayRegister(asmReg));
			}
			_SetResult(regNode->ToString() + ": the registers that a function call can change, " + RegistersToString(displayRegisters) +
				", the x87/MMX registers");
			return;
		}
	}

	for (auto inst : mInstructions)
	{
		if ((inst->mNode != NULL) && (inst->mNode->mMnemonic != NULL) && (mAutoComplete->IsAutocompleteNode(inst->mNode->mMnemonic)))
		{
			_SetResult(GetInstructionInfo(*inst));
			return;
		}
	}

	for (auto& mention : mMentions)
	{
		BfAstNode* node = mention.mNode;
		if (mention.mMemoryIdx != -1)
		{
			// Only the last name is the variable
			if (auto memberRefExpr = BfNodeDynCast<BfMemberReferenceExpression>(node))
				node = memberRefExpr->mMemberName;
			while (auto qualifiedNameNode = BfNodeDynCast<BfQualifiedNameNode>(node))
				node = qualifiedNameNode->mRight;
			if ((node == NULL) || ((!node->IsA<BfIdentifierNode>()) && (!node->IsA<BfThisExpression>())))
				continue;
		}
		if (!mAutoComplete->IsAutocompleteNode(node))
			continue;

		if (mention.mRegister != NULL)
			_SetResult(GetRegisterInfo(mention.mRegister));
		else if (mention.mBindingIdx != -1)
		{
			auto& binding = mBindings[mention.mBindingIdx];
			_SetResult(binding.mName + ": " + GetBindingDescription(binding));
		}
		else if (mention.mLabelIdx != -1)
			_SetResult(mLabels[mention.mLabelIdx].mName + ": label of this asm block");
		else if (mention.mMemoryIdx != -1)
		{
			// Add to what was already found by evaluating the expression
			auto& resultString = mAutoComplete->mResultString;
			if (!resultString.StartsWith(":"))
				return;

			auto inst = mention.mInstruction;
			String usage = "memory operand";
			int bitSize = mMemory[mention.mMemoryIdx].mBitSize;
			if ((mention.mOperandIdx < inst->mOperands.size()) && (inst->mOperands[mention.mOperandIdx].mNode->mSizeNode != NULL))
				bitSize = BfAsmGetSizeBits(inst->mOperands[mention.mOperandIdx].mNode->mSizeNode->ToStringView());
			if (bitSize != 0)
				usage += ", " + SizeToString(bitSize / 8);
			if ((!inst->mFailed) && (!inst->mIsUnresolved) && (mention.mOperandIdx < inst->mInfo.mOperands.size()))
			{
				auto& operandInfo = inst->mInfo.mOperands[mention.mOperandIdx];
				if ((operandInfo.mIsRead) && (operandInfo.mIsWritten))
					usage += ", read and written";
				else if (operandInfo.mIsRead)
					usage += ", read";
				else if (operandInfo.mIsWritten)
					usage += ", written";
				else
					usage += ", only its address is used";
			}

			int lineEnd = (int)resultString.IndexOf('\n');
			if (lineEnd == -1)
				lineEnd = (int)resultString.length();
			resultString.Insert(lineEnd, StrFormat(" (%s)", usage.c_str()));
		}
		return;
	}
}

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
