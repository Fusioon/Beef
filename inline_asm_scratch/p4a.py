exec(open(__file__.replace('p4a.py','rw.py')).read())
rw('Compiler/BfReducer.cpp',[('''		if ((wantsName) && (!mStmtHasError))
			FailAfter("Expected register name", binding);
''','''		// An empty list is valid, that means that there's nothing to add to what can be inferred
		if ((wantsName) && (!commas.empty()) && (!mStmtHasError))
			FailAfter("Expected register name", binding);
''')])
rw('Compiler/BfInlineAsm.cpp',[('{ "byte", "dword", "qword", "tbyte",','{ "byte", "dword", "fword", "mmword", "qword", "tbyte",')])
rw('Compiler/BfInlineAsmEvaluator.cpp',[
('''		bool isGPR = binding.mRegClass == BfIRInlineAsmRegClass_GPR;
		if (binding.mFixedReg == NULL)
''','''		if (binding.mFailed)
			return true;

		bool isGPR = binding.mRegClass == BfIRInlineAsmRegClass_GPR;
		if (binding.mFixedReg == NULL)
'''),
('''			String error = StrFormat("Type '%s' (%d bytes) cannot be bound to '%s' (%d bytes)", mModule->TypeToString(type).c_str(),
				binding.mBitSize / 8, binding.mFixedReg->mName.c_str(), binding.mFixedReg->mBitSize / 8);
''','''			String error = StrFormat("Type '%s' (%s) cannot be bound to '%s' (%s)", mModule->TypeToString(type).c_str(),
				SizeToString(binding.mBitSize / 8).c_str(), binding.mFixedReg->mName.c_str(), SizeToString(binding.mFixedReg->mBitSize / 8).c_str());
'''),
('''	// Sets the register class and size, and makes sure that a fixed register matches
''','''	static String SizeToString(int size)
	{
		return (size == 1) ? "1 byte" : StrFormat("%d bytes", size);
	}

	// Sets the register class and size, and makes sure that a fixed register matches
'''),
('''				mFailed = true;
				binding.mFailed = true;
			}
			if (binding.mIsUnresolved)
''','''				mFailed = true;
				binding.mFailed = true;
			}
			if (binding.mFailed)
			{
				// It can still be mentioned in the instructions
				binding.mRegClass = BfIRInlineAsmRegClass_GPR;
				binding.mBitSize = 0;
			}
			if (binding.mIsUnresolved)
'''),
('''		int64 value = 0;
		int memoryIdx = -1;
		auto valueKind = EvaluateValue(expr, value, memoryIdx);
		switch (valueKind)
		{
		case ValueKind_Constant:
			operand.mIsConstant = true;
''','''		if (auto initializerExpr = BfNodeDynCastExact<BfInitializerExpression>(expr))
		{
			auto target = GetBareIdentifier(initializerExpr->mTarget);
			if ((target != NULL) && (mAsmTarget->FindRegister(target->ToStringView()) != NULL))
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
'''),
])
rw('Compiler/BfIRCodeGen.cpp',[('''	bool usesStack = (inlineAsm.mFlags & BfIRInlineAsmFlags_UsesStack) != 0;
	if (usesStack)
''','''	bool usesStack = (inlineAsm.mFlags & BfIRInlineAsmFlags_UsesStack) != 0;
	bool usesStackC = usesStack; { const char* e = getenv("BFASM_STACK"); if (e) { if (!(atoi(e) & 1)) usesStackC = false; if (!(atoi(e) & 2)) usesStack = false; } }
	if (usesStackC)
''')])
