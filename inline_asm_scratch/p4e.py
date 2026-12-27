exec(open(__file__.replace('p4e.py','rw.py')).read())
rw('Compiler/BfIRCodeGen.cpp',[('''		int mResultIdx;
		llvm::Type* mType; // The type of the register, which can be wider than the value for fixed registers
''','''		int mResultIdx;
		bool mIsBasePointer; // Gets copied between the fixed register and a compiler-chosen register within the code
		llvm::Type* mType; // The type of the register, which can be wider than the value for fixed registers
'''),
('''		operand.mTextIdx = -1;
		operand.mResultIdx = -1;
''','''		operand.mTextIdx = -1;
		operand.mResultIdx = -1;
		operand.mIsBasePointer = false;
'''),
('''			if (operand.mRegister.IsEmpty())
			{
				if (operand.mRegClass''','''			if ((operand.mRegister.IsEmpty()) || (operand.mIsBasePointer))
			{
				if (operand.mRegClass'''),
('''	// A function that needs to realign its stack while the stack pointer can move addresses its locals through one of the normal registers.
	//  LLVM restores that after the code but it doesn't notice when the memory operands depend on it, so we need to put their addresses in
	//  other registers.
	auto basePointerReg''','''	// A function that needs to realign its stack while the stack pointer can move addresses its locals through one of the normal registers.
	//  LLVM restores that after the code, but it can't deal with memory operands that depend on it and with values that need to go into or
	//  out of that register. We don't know whether it will be used like that, so always do the following when the code changes it:
	//  - Put the addresses of the memory operands in other registers
	//  - Bind another register in place of a fixed one, and copy the value at the start and at the end of the code
	auto basePointerReg'''),
('''	bool changesBasePointer = false;
	for (auto& clobber : inlineAsm.mClobbers)
''','''	bool changesBasePointer = false;
	bool bindsBasePointer = false;
	String startText;
	String endText;
	for (auto& clobber : inlineAsm.mClobbers)
'''),
('''			changesBasePointer = true;
	}

	// Outputs
''','''		{
			changesBasePointer = true;
			bindsBasePointer = true;
			operand.mIsBasePointer = true;
		}
	}

	// Outputs
'''),
('''			((operand.mFlags & BfIRInlineAsmOperandFlags_Modified) != 0))
			_AddResult(operand''','''			(((operand.mFlags & BfIRInlineAsmOperandFlags_Modified) != 0) && (!operand.mIsBasePointer)))
			_AddResult(operand'''),
('''	bool usesStack = (inlineAsm.mFlags & BfIRInlineAsmFlags_UsesStack) != 0;
''','''	if (bindsBasePointer)
	{
		_AddConstraint("~{" + std::string(basePointerReg->mName.c_str()) + "}");
		for (auto& operand : operands)
		{
			if (!operand.mIsBasePointer)
				continue;
			auto sizedReg = asmTarget->GetSizedRegister(basePointerReg, (int)operand.mType->getIntegerBitWidth());
			if (operand.HasValue())
				startText += StrFormat("mov %s, $%d\\n", sizedReg->mName.c_str(), operand.mTextIdx);
			if (operand.HasAddr())
				endText += StrFormat("\\nmov $%d, %s", operand.mTextIdx, sizedReg->mName.c_str());
		}
	}

	bool usesStack = (inlineAsm.mFlags & BfIRInlineAsmFlags_UsesStack) != 0;
'''),
('''	String asmText;
	inlineAsm.ExpandText(''','''	String asmText = startText;
	inlineAsm.ExpandText('''),
('''		}, "$$");

	llvm::Type* resultType''','''		}, "$$");
	asmText += endText;

	llvm::Type* resultType'''),
])
