exec(open(__file__.replace('p3c.py','rw.py')).read())
rw('Compiler/BfIRCodeGen.cpp',[
('''	bool is64Bit = mPtrSize == 8;
	std::string constraints;
''','''	bool is64Bit = mPtrSize == 8;
	auto asmTarget = BfAsmTarget::Get(mTargetTriple.GetMachineType());
	if (asmTarget == NULL)
	{
		Fail("Inline assembly is not supported for this target");
		return;
	}
	std::string constraints;
'''),
('''			auto lhsReg = BfAsmGetFullRegisterName(lhs.mRegister, is64Bit);
			return lhsReg == BfAsmGetFullRegisterName(rhs.mRegister, is64Bit);
''','''			auto lhsReg = asmTarget->FindRegister(lhs.mRegister);
			auto rhsReg = asmTarget->FindRegister(rhs.mRegister);
			return (lhsReg != NULL) && (rhsReg != NULL) && (lhsReg->mFullRegister == rhsReg->mFullRegister);
'''),
('''			String regName = BfAsmGetSizedRegisterName(operand.mRegister, (int)operand.mType->getIntegerBitWidth());
			return "{" + std::string(regName.c_str()) + "}";
''','''			auto asmReg = asmTarget->FindRegister(operand.mRegister);
			auto sizedReg = asmTarget->GetSizedRegister(asmReg, (int)operand.mType->getIntegerBitWidth());
			return "{" + std::string((sizedReg != NULL) ? sizedReg->mName.c_str() : operand.mRegister.c_str()) + "}";
'''),
('''		// The result can have a different type when this is the input side of an 'in' and 'out' pair
		if ((resultIdx != -1) && (operand.mRegClass == BfIRInlineAsmRegClass_XMM) && (operand.mType != resultTypes[resultIdx]))
			resultIdx = -1;

''',''),
('''#include "BfModule.h"
''','''#include "BfModule.h"
#include "BfInlineAsm.h"
'''),
])
rw('Compiler/BfInlineAsm.h',[('''	const OwnedArray<BfAsmRegister>& GetRegisters() { return mRegisters; }
''','''	const OwnedArray<BfAsmRegister>& GetRegisters() { return mRegisters; }
	// The general-purpose register of the specified size that starts at the lowest bit of the same full register. Can return NULL.
	const BfAsmRegister* GetSizedRegister(const BfAsmRegister* asmReg, int bitSize);
''')])
rw('Compiler/BfInlineAsm.cpp',[('''bool BfAsmTarget::IsMnemonic(''','''const BfAsmRegister* BfAsmTarget::GetSizedRegister(const BfAsmRegister* asmReg, int bitSize)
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

bool BfAsmTarget::IsMnemonic(''')])
