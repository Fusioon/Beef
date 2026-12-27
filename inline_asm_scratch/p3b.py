exec(open(__file__.replace('p3b.py','rw.py')).read())
rw('Backend/BeMCContext.cpp',[('''				AllocInst(BeMCInstKind_MFence);
			}
			break;
''','''				AllocInst(BeMCInstKind_MFence);
			}
			break;
			case BeInlineAsmInst::TypeId:
			{
				auto castedInst = (BeInlineAsmInst*)inst;
				SoftFail(StrFormat("Inline assembly is not yet supported by the Beef backend%s", castedInst->mInlineAsm.mLocation.c_str()));
			}
			break;
''')])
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
rw('Compiler/CeMachine.cpp',[('''			case BeFenceInst::TypeId:
				break;
''','''			case BeFenceInst::TypeId:
				break;
			case BeInlineAsmInst::TypeId:
				Emit(CeOp_Error);
				Emit((int32)CeErrorKind_InlineAsm);
				break;
''')])
rw('Compiler/BfIRCodeGen.h',[('''	llvm::LLVMContext* mLLVMContext;
''','''	llvm::LLVMContext* mLLVMContext;
	Array<String> mInlineAsmLocations; // The 'srcloc' metadata of an asm block is the index in here
'''),('''	void HandleNextCmd() override;
''','''	void HandleDiagnostic(const llvm::DiagnosticInfo& diagInfo);
	void CreateInlineAsm();
	void HandleNextCmd() override;
''')])
rw('Compiler/BfIRCodeGen.cpp',[('''#include "llvm/IR/InlineAsm.h"
''','''#include "llvm/IR/InlineAsm.h"
#include "llvm/IR/DiagnosticInfo.h"
#include "llvm/IR/DiagnosticPrinter.h"
'''),('''	mLLVMContext = new llvm::LLVMContext();
''','''	mLLVMContext = new llvm::LLVMContext();
	mLLVMContext->setDiagnosticHandlerCallBack([](const llvm::DiagnosticInfo* diagInfo, void* context)
		{
			((BfIRCodeGen*)context)->HandleDiagnostic(*diagInfo);
		}, this);
'''),('''    // Diagnostic handlers were unified in LLVM change 5de2d189e6ad, so starting
    // with LLVM 13 this function is gone.
	/*struct InlineAsmErrorHook
	{
		static void StaticHandler(const llvm::SMDiagnostic& diag, void *context, unsigned locCookie)
		{
			if (diag.getKind() == llvm::SourceMgr::DK_Error)
			{
				BfIRCodeGen* irCodeGen = (BfIRCodeGen*)context;

				if (!irCodeGen->mErrorMsg.empty())
					irCodeGen->mErrorMsg += "\\n";
				irCodeGen->mErrorMsg += StrFormat("Inline assembly error: \\"%s\\" : %s", diag.getMessage().data(), diag.getLineContents().data());
			}
		}
	};
	mLLVMContext->setInlineAsmDiagnosticHandler(InlineAsmErrorHook::StaticHandler, this);*/

''',''),('''void BfIRCodeGen::HandleNextCmd()
''','''void BfIRCodeGen::HandleDiagnostic(const llvm::DiagnosticInfo& diagInfo)
{
	auto severity = diagInfo.getSeverity();
	if ((severity != llvm::DS_Error) && (severity != llvm::DS_Warning))
		return;

	std::string diagStr;
	uint64 locCookie = 0;
	bool isInlineAsm = false;
	if (diagInfo.getKind() == llvm::DK_InlineAsm)
	{
		// A problem with the constraints, such as running out of registers
		auto& asmDiagInfo = (const llvm::DiagnosticInfoInlineAsm&)diagInfo;
		locCookie = asmDiagInfo.getLocCookie();
		diagStr = asmDiagInfo.getMsgStr().str();
		isInlineAsm = true;
	}
	else if (diagInfo.getKind() == llvm::DK_SrcMgr)
	{
		// A problem with the text
		auto& srcDiagInfo = (const llvm::DiagnosticInfoSrcMgr&)diagInfo;
		if (srcDiagInfo.isInlineAsmDiag())
		{
			locCookie = srcDiagInfo.getLocCookie();
			diagStr = srcDiagInfo.getSMDiag().getMessage().str();
			auto lineStr = srcDiagInfo.getSMDiag().getLineContents().trim();
			if (!lineStr.empty())
				diagStr += " in '" + lineStr.str() + "'";
			isInlineAsm = true;
		}
	}

	if (!isInlineAsm)
	{
		llvm::raw_string_ostream diagStream(diagStr);
		llvm::DiagnosticPrinterRawOStream diagPrinter(diagStream);
		diagInfo.print(diagPrinter);
		diagStream.flush();
	}

	if (severity == llvm::DS_Warning)
	{
		llvm::errs() << "warning: " << diagStr << "\\n";
		return;
	}

	String errorMsg = isInlineAsm ? "Inline assembly error: " : "";
	errorMsg += diagStr.c_str();
	if ((locCookie > 0) && (locCookie <= (uint64)mInlineAsmLocations.size()))
		errorMsg += mInlineAsmLocations[(int)locCookie - 1];

	// Code generation continues after this, so there can be multiple errors
	if (!mErrorMsg.IsEmpty())
		mErrorMsg += "\\n";
	mErrorMsg += errorMsg;
}

void BfIRCodeGen::CreateInlineAsm()
{
	struct Operand : public BfIRInlineAsmOperandBase
	{
		llvm::Value* mValue;
		llvm::Value* mAddr;

		int mTextIdx; // The LLVM operand that replaces the placeholder in the text
		int mResultIdx;
		llvm::Type* mType; // The type of the register, which can be wider than the value for fixed registers
	};

	struct Input
	{
		std::string mConstraint;
		llvm::Value* mValue;
		int mOperandIdx;
		bool mIsMem;
	};

	BfIRInlineAsmBase inlineAsm;
	Array<Operand> operands;
	BfIRReadInlineAsm(*this, inlineAsm, operands);

	bool is64Bit = mPtrSize == 8;
	std::string constraints;
	llvm::SmallVector<llvm::Type*, 8> resultTypes;
	llvm::SmallVector<Input, 8> inputs;

	auto _AddConstraint = [&](const std::string& constraint)
		{
			if (!constraints.empty())
				constraints += ",";
			constraints += constraint;
		};

	auto _GetIntType = [&](int bitSize)
		{
			return (llvm::Type*)llvm::IntegerType::get(*mLLVMContext, bitSize);
		};

	// Converts between the value and the integer in the register
	auto _ToRegister = [&](llvm::Value* value, llvm::Type* type)
		{
			if (value->getType() == type)
				return value;
			if (value->getType()->isPointerTy())
				value = mIRBuilder->CreatePtrToInt(value, _GetIntType(mPtrSize * 8));
			if (type->isIntegerTy())
			{
				if (!value->getType()->isIntegerTy())
					value = mIRBuilder->CreateBitCast(value, _GetIntType((int)value->getType()->getPrimitiveSizeInBits().getFixedValue()));
				return mIRBuilder->CreateZExtOrTrunc(value, type);
			}
			return mIRBuilder->CreateBitCast(value, type);
		};

	auto _AddResult = [&](Operand& operand, const std::string& reg)
		{
			operand.mResultIdx = (int)resultTypes.size();
			operand.mTextIdx = operand.mResultIdx;
			resultTypes.push_back(operand.mType);
			// Without the '&' LLVM assumes that all inputs get read before any output gets written, so an unrelated input could then share
			//  the register
			_AddConstraint("=&" + reg);
		};

	auto _AddInput = [&](int operandIdx, const std::string& constraint, llvm::Value* value, bool isMem)
		{
			Input input;
			input.mConstraint = constraint;
			input.mValue = value;
			input.mOperandIdx = operandIdx;
			input.mIsMem = isMem;
			inputs.push_back(input);
		};

	auto _IsSameRegister = [&](const Operand& lhs, const Operand& rhs)
		{
			if ((lhs.mKind == BfIRInlineAsmOperandKind_Mem) || (rhs.mKind == BfIRInlineAsmOperandKind_Mem) || (lhs.mRegister.IsEmpty()) ||
				(rhs.mRegister.IsEmpty()) || (lhs.mRegClass != rhs.mRegClass))
				return false;
			auto lhsReg = BfAsmGetFullRegisterName(lhs.mRegister, is64Bit);
			return lhsReg == BfAsmGetFullRegisterName(rhs.mRegister, is64Bit);
		};

	for (auto& operand : operands)
	{
		operand.mTextIdx = -1;
		operand.mResultIdx = -1;
		operand.mType = NULL;
		if (operand.mKind == BfIRInlineAsmOperandKind_Mem)
			continue;
		if (operand.mRegClass == BfIRInlineAsmRegClass_XMM)
			operand.mType = (operand.mBitSize == 32) ? llvm::Type::getFloatTy(*mLLVMContext) : llvm::Type::getDoubleTy(*mLLVMContext);
		else
			operand.mType = _GetIntType(operand.mBitSize);
	}

	for (auto& operand : operands)
	{
		if ((operand.mType == NULL) || (operand.mRegister.IsEmpty()))
			continue;
		if (operand.mRegClass == BfIRInlineAsmRegClass_XMM)
		{
			// Both sides of a pair must have the same type
			for (auto& checkOperand : operands)
			{
				if ((_IsSameRegister(operand, checkOperand)) && (checkOperand.mBitSize > operand.mBitSize))
					operand.mType = checkOperand.mType;
			}
			continue;
		}

		// The code can also change the rest of the register. Always binding at least the 32-bit register makes LLVM aware of that.
		int bitSize = BF_MAX(operand.mBitSize, 32);
		for (auto& checkOperand : operands)
		{
			if (_IsSameRegister(operand, checkOperand))
				bitSize = BF_MAX(bitSize, checkOperand.mBitSize);
		}
		operand.mType = _GetIntType(bitSize);
	}

	auto _GetRegConstraint = [&](const Operand& operand) -> std::string
		{
			if (operand.mRegister.IsEmpty())
			{
				if (operand.mRegClass == BfIRInlineAsmRegClass_XMM)
					return "x";
				return ((operand.mFlags & BfIRInlineAsmOperandFlags_NoRex) != 0) ? "Q" : "r";
			}
			if (operand.mRegClass == BfIRInlineAsmRegClass_XMM)
				return "{" + std::string(operand.mRegister.c_str()) + "}";

			String regName = BfAsmGetSizedRegisterName(operand.mRegister, (int)operand.mType->getIntegerBitWidth());
			return "{" + std::string(regName.c_str()) + "}";
		};

	bool clobbersMemory = (inlineAsm.mFlags & BfIRInlineAsmFlags_ClobbersMemory) != 0;

	// Outputs
	for (auto& operand : operands)
	{
		if ((operand.mKind == BfIRInlineAsmOperandKind_Out) || (operand.mKind == BfIRInlineAsmOperandKind_InOut) ||
			((operand.mFlags & BfIRInlineAsmOperandFlags_Modified) != 0))
			_AddResult(operand, _GetRegConstraint(operand));
	}

	// Inputs
	for (int operandIdx = 0; operandIdx < operands.size(); operandIdx++)
	{
		auto& operand = operands[operandIdx];
		if (operand.mKind == BfIRInlineAsmOperandKind_Mem)
		{
			_AddInput(operandIdx, "*m", operand.mAddr, true);
			if ((operand.mFlags & BfIRInlineAsmOperandFlags_MemRead) == 0 || (operand.mFlags & BfIRInlineAsmOperandFlags_MemWritten) != 0)
				clobbersMemory = true;
			continue;
		}
		if (operand.mKind == BfIRInlineAsmOperandKind_Out)
			continue;

		int resultIdx = operand.mResultIdx;
		for (auto& checkOperand : operands)
		{
			if ((resultIdx == -1) && (checkOperand.mResultIdx != -1) && (_IsSameRegister(operand, checkOperand)))
				resultIdx = checkOperand.mResultIdx;
		}

		// The result can have a different type when this is the input side of an 'in' and 'out' pair
		if ((resultIdx != -1) && (operand.mRegClass == BfIRInlineAsmRegClass_XMM) && (operand.mType != resultTypes[resultIdx]))
			resultIdx = -1;

		auto value = operand.mValue;
		if ((operand.mRegClass == BfIRInlineAsmRegClass_XMM) && (operand.mType->isDoubleTy()) && (operand.mBitSize == 32))
		{
			// This just needs the same bits
			value = mIRBuilder->CreateZExt(_ToRegister(value, _GetIntType(32)), _GetIntType(64));
		}
		value = _ToRegister(value, operand.mType);
		_AddInput(operandIdx, (resultIdx != -1) ? std::to_string(resultIdx) : _GetRegConstraint(operand), value, false);
	}

	llvm::SmallVector<llvm::Type*, 8> paramTypes;
	llvm::SmallVector<llvm::Value*, 8> args;
	for (auto& input : inputs)
	{
		auto& operand = operands[input.mOperandIdx];
		if (operand.mTextIdx == -1)
			operand.mTextIdx = (int)resultTypes.size() + (int)args.size();
		_AddConstraint(input.mConstraint);
		paramTypes.push_back(input.mValue->getType());
		args.push_back(input.mValue);
	}

	for (auto& clobber : inlineAsm.mClobbers)
	{
		// LLVM silently ignores registers which the function doesn't have according to its target features. The parts of a vector register
		//  aren't tracked separately, so the narrowest one always works.
		std::string clobberStr = clobber.c_str();
		if ((clobber.StartsWith("zmm")) || (clobber.StartsWith("ymm")))
			clobberStr[0] = 'x';
		_AddConstraint("~{" + clobberStr + "}");
	}

	bool usesStack = (inlineAsm.mFlags & BfIRInlineAsmFlags_UsesStack) != 0;
	if (usesStack)
	{
		// This makes the function use a frame pointer for addressing its locals, so the memory operands stay valid when the stack pointer
		//  gets moved. Setting 'isAlignStack' below additionally keeps the stack pointer aligned and prevents the use of a red zone.
		_AddConstraint(is64Bit ? "~{rsp}" : "~{esp}");
	}
	_AddConstraint("~{dirflag}");
	_AddConstraint("~{fpsr}");
	_AddConstraint("~{flags}");
	if (clobbersMemory)
		_AddConstraint("~{memory}");

	String asmText;
	inlineAsm.ExpandText(asmText, [&](int operandIdx, StringImpl& outStr)
		{
			outStr += StrFormat("$%d", operands[operandIdx].mTextIdx);
		}, [&](int labelIdx, StringImpl& outStr)
		{
			// The 'uid' is different for every copy that the optimizer makes
			outStr += StrFormat("${:private}bfasm_${:uid}_%d", labelIdx);
		}, "$$");

	llvm::Type* resultType = NULL;
	if (resultTypes.empty())
		resultType = llvm::Type::getVoidTy(*mLLVMContext);
	else if (resultTypes.size() == 1)
		resultType = resultTypes[0];
	else
		resultType = llvm::StructType::get(*mLLVMContext, resultTypes);

	auto funcType = llvm::FunctionType::get(resultType, paramTypes, false);
	if (auto error = llvm::InlineAsm::verify(funcType, constraints))
	{
		Fail(StrFormat("Inline assembly error: %s%s", llvm::toString(std::move(error)).c_str(), inlineAsm.mLocation.c_str()));
		return;
	}

	auto llvmAsm = llvm::InlineAsm::get(funcType, llvm::StringRef(asmText.c_str(), asmText.length()), constraints, true, usesStack, llvm::InlineAsm::AD_Intel);
	auto callInst = mIRBuilder->CreateCall(llvmAsm, args);
	callInst->addFnAttr(llvm::Attribute::NoUnwind);
	for (int inputIdx = 0; inputIdx < (int)inputs.size(); inputIdx++)
	{
		if (!inputs[inputIdx].mIsMem)
			continue;
		int bitSize = operands[inputs[inputIdx].mOperandIdx].mBitSize;
		auto elementType = _GetIntType((bitSize != 0) ? bitSize : 8);
		callInst->addParamAttr(inputIdx, llvm::Attribute::get(*mLLVMContext, llvm::Attribute::ElementType, elementType));
	}

	mInlineAsmLocations.Add(inlineAsm.mLocation);
	auto locationIdx = llvm::ConstantInt::get(llvm::Type::getInt64Ty(*mLLVMContext), mInlineAsmLocations.size());
	callInst->setMetadata("srcloc", llvm::MDNode::get(*mLLVMContext, { llvm::ConstantAsMetadata::get(locationIdx) }));

	for (auto& operand : operands)
	{
		if ((operand.mKind != BfIRInlineAsmOperandKind_Out) && (operand.mKind != BfIRInlineAsmOperandKind_InOut))
			continue;

		llvm::Value* value = callInst;
		if (resultTypes.size() > 1)
			value = mIRBuilder->CreateExtractValue(callInst, operand.mResultIdx);
		if (operand.mRegClass == BfIRInlineAsmRegClass_GPR)
			value = mIRBuilder->CreateTrunc(value, _GetIntType(operand.mBitSize));
		else if ((operand.mType->isDoubleTy()) && (operand.mBitSize == 32))
			value = mIRBuilder->CreateTrunc(mIRBuilder->CreateBitCast(value, _GetIntType(64)), _GetIntType(32));
		mIRBuilder->CreateAlignedStore(value, operand.mAddr, llvm::Align(BF_MAX(operand.mAlign, 1)));
	}
}

void BfIRCodeGen::HandleNextCmd()
'''),('''	case BfIRCmd_StackSave:
''','''	case BfIRCmd_InlineAsm:
		CreateInlineAsm();
		break;
	case BfIRCmd_StackSave:
''')])
