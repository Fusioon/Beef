from rw import rw
rw('Compiler/BfIRBuilder.h',[
("""	// A compiler-chosen register that is used in the same instruction as ah/bh/ch/dh, so its encoding can't need a REX prefix (ie: it
	//  must be the a, b, c, or d register)
""","""	// A compiler-chosen register that is used in the same instruction as ah/bh/ch/dh, so its encoding can't need a REX prefix (ie: it
	//  must be the a, b, c, or d register). For 'Mem' this is about the register that holds the address, where si and di are possible too.
"""),
("""	String mRegister; // Intel name in lower case, or empty if it's the choice of the backend
""","""	String mRegister; // Intel name in lower case, or empty if it's the choice of the backend
	// When mRegister is empty and there's a register: one with the size of the operand that the backend can choose. It isn't used by the
	//  code, by any other operand, or by a clobber.
	String mSuggestedRegister;
"""),
("""	Array<String> mClobbers;
	Array<BfIRInlineAsmLine> mLines;""","""	Array<String> mClobbers;
	// The pointer-sized registers that aren't used in any way (including reads that aren't through an operand), assuming that every
	//  operand is in its mRegister or mSuggestedRegister. The backend can use these for the addresses of 'Mem' operands. The registers
	//  that a function doesn't need to preserve come first.
	Array<String> mFreeRegisters;
	Array<BfIRInlineAsmLine> mLines;"""),
("""		codeGen.Read(operand.mRegister);
""","""		codeGen.Read(operand.mRegister);
		codeGen.Read(operand.mSuggestedRegister);
"""),
("""	int lineCount = 0;
	codeGen.Read(lineCount);
""","""	int freeRegisterCount = 0;
	codeGen.Read(freeRegisterCount);
	for (int regIdx = 0; regIdx < freeRegisterCount; regIdx++)
	{
		String freeRegister;
		codeGen.Read(freeRegister);
		inlineAsm.mFreeRegisters.Add(freeRegister);
	}

	int lineCount = 0;
	codeGen.Read(lineCount);
"""),
])
rw('Compiler/BfIRBuilder.cpp',[
("operand.mBitSize, operand.mAlign, operand.mRegister);","operand.mBitSize, operand.mAlign, operand.mRegister,\n			operand.mSuggestedRegister);"),
("""		Write(clobber);
	Write((int)inlineAsm.mLines.size());""","""		Write(clobber);
	Write((int)inlineAsm.mFreeRegisters.size());
	for (auto& freeRegister : inlineAsm.mFreeRegisters)
		Write(freeRegister);
	Write((int)inlineAsm.mLines.size());"""),
])
rw('Backend/BeModule.h',[
("			hashCtx.MixinStr(operand.mRegister);\n","			hashCtx.MixinStr(operand.mRegister);\n			hashCtx.MixinStr(operand.mSuggestedRegister);\n"),
("""			hashCtx.MixinStr(clobber);
""","""			hashCtx.MixinStr(clobber);
		hashCtx.Mixin((int)mInlineAsm.mFreeRegisters.size());
		for (auto& freeRegister : mInlineAsm.mFreeRegisters)
			hashCtx.MixinStr(freeRegister);
"""),
])
rw('Backend/BeModule.cpp',[
("""								str += " " + operand.mRegister;
""","""								str += " " + operand.mRegister;
							if (!operand.mSuggestedRegister.IsEmpty())
								str += " (" + operand.mSuggestedRegister + ")";
"""),
])
rw('Compiler/BfInlineAsmEvaluator.cpp',[
("""		int mBitSize;
		int mOperandIdx;
		BfLocalVariable* mTempLocal;""","""		int mBitSize;
		int mOperandIdx;
		bool mNoRex; // The register that holds the address can't need a REX prefix
		BfLocalVariable* mTempLocal;"""),
("""							mBindings[part.mIdx].mNoRex = true;
""","""							mBindings[part.mIdx].mNoRex = true;
						else if (part.mKind == PartKind_Memory)
							mMemory[part.mIdx].mNoRex = true;
"""),
("""		// In reverse order of how likely it is that an instruction implicitly uses them
		static const char* const gprNames64[] = { "r15", "r14", "r13", "r12", "r10", "r9", "r8", "r11", "rbx", "rdi", "rsi", "rdx", "rcx", "rax", NULL };
""","""		// Mostly in reverse order of how likely it is that an instruction implicitly uses them. The Beef backend uses these registers, so
		//  the ones that a function doesn't need to preserve go first.
		static const char* const gprNames64[] = { "r10", "r9", "r8", "r11", "r15", "r14", "r13", "r12", "rbx", "rdi", "rsi", "rdx", "rcx", "rax", NULL };
"""),
("""					for (int regIdx = mIs64Bit ? 15 : 7; regIdx >= 0; regIdx--)
					{
						auto asmReg""","""					int regCount = mIs64Bit ? 16 : 8;
					for (int checkIdx = 0; checkIdx < regCount; checkIdx++)
					{
						// Win64 functions must preserve xmm6 and up
						int regIdx = (checkIdx < 6) ? (5 - checkIdx) : (regCount + 5 - checkIdx);
						auto asmReg"""),
("""	bool AnalyzeInstructions()
	{
		Array<const BfAsmRegister*> usedRegs;
""","""	bool AnalyzeInstructions()
	{
		auto& usedRegs = mUsedRegs;
"""),
("""	Array<const BfAsmRegister*> mWrittenRegs;""","""	Array<const BfAsmRegister*> mUsedRegs; // Full registers. Doesn't include what was chosen for bindings without a fixed register.
	Array<const BfAsmRegister*> mWrittenRegs;"""),
("""		auto& memory = mMemory[memoryIdx];

		// Every operand can""","""		auto& memory = mMemory[memoryIdx];
		if (memory.mNoRex)
			flags |= BfIRInlineAsmOperandFlags_NoRex;

		// Every operand can"""),
("""					memory.mOperandIdx = checkMemory.mOperandIdx;
					return;
""","""					auto& checkOperand = mInlineAsm.mOperands[checkMemory.mOperandIdx];
					checkOperand.mFlags = (BfIRInlineAsmOperandFlags)(checkOperand.mFlags | flags);
					memory.mOperandIdx = checkMemory.mOperandIdx;
					return;
"""),
("""				operand.mRegister = binding.mFixedReg->mName;
""","""				operand.mRegister = binding.mFixedReg->mName;
			else if (binding.mStandInReg != NULL)
				operand.mSuggestedRegister = binding.mStandInReg->mName;
"""),
("""			mInlineAsm.mClobbers.Add(asmReg->mName);
		}
""","""			mInlineAsm.mClobbers.Add(asmReg->mName);
		}
		AddFreeRegisters();
"""),
("""	void Emit()
	{
		// The memory""","""	void AddFreeRegisters()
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
		// The memory"""),
])
