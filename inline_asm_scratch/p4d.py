exec(open(__file__.replace('p4d.py','rw.py')).read())
rw('Compiler/BfIRCodeGen.cpp',[('''	bool clobbersMemory = (inlineAsm.mFlags & BfIRInlineAsmFlags_ClobbersMemory) != 0;

	// Outputs
''','''	bool clobbersMemory = (inlineAsm.mFlags & BfIRInlineAsmFlags_ClobbersMemory) != 0;

	// A function that needs to realign its stack while the stack pointer can move addresses its locals through one of the normal registers.
	//  LLVM restores that after the code but it doesn't notice when the memory operands depend on it, so we need to put their addresses in
	//  other registers.
	auto basePointerReg = asmTarget->FindRegister(is64Bit ? "rbx" : "esi");
	bool changesBasePointer = false;
	for (auto& clobber : inlineAsm.mClobbers)
	{
		if (clobber == basePointerReg->mName)
			changesBasePointer = true;
	}
	for (auto& operand : operands)
	{
		if ((!operand.mRegister.IsEmpty()) && (asmTarget->FindRegister(operand.mRegister)->mFullRegister == basePointerReg))
			changesBasePointer = true;
	}

	// Outputs
'''),('''			_AddInput(operandIdx, "*m", operand.mAddr, true);
''','''			if (changesBasePointer)
				_AddInput(operandIdx, "r", operand.mAddr, false);
			else
				_AddInput(operandIdx, "*m", operand.mAddr, true);
'''),('''			outStr += StrFormat("$%d", operands[operandIdx].mTextIdx);
''','''			auto& operand = operands[operandIdx];
			if ((operand.mKind == BfIRInlineAsmOperandKind_Mem) && (changesBasePointer))
				outStr += StrFormat("[$%d]", operand.mTextIdx);
			else
				outStr += StrFormat("$%d", operand.mTextIdx);
''')])
