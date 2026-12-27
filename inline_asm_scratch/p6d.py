from rw import rw
rw('Compiler/BfInlineAsm.h', [
('''	Dictionary<String, Array<uint32>> mMnemonicOpcodes;
''','''	Dictionary<String, Array<Opcode>> mMnemonicOpcodes;
'''),
('''public:
	struct LLVMState;

''','''public:
	struct LLVMState;

	struct Opcode
	{
		uint32 mOpcode;
		String mFixedOperands; // Operands which are just part of the text for LLVM
	};

'''),
])
rw('Compiler/BfInlineAsm.cpp', [
('''		String mnemonic = FromStringRef(llvm::StringRef(mnemonicPair.first).trim());
		MakeLower(mnemonic);
		mMnemonicOpcodes[mnemonic].Add(opcode);
	}
}

// Whether the name ends in something like '64i32', which has the accumulator as an operand that isn't in the description
static bool HasImplicitAccumulator(const llvm::StringRef& opcodeName)
{
	if ((opcodeName.starts_with("PUSH")) || (opcodeName.starts_with("AA")) || (opcodeName.starts_with("XBEGIN")))
		return false;
	auto prefix = opcodeName.rtrim("0123456789");
	if ((prefix.size() == opcodeName.size()) || (!prefix.consume_back("i")))
		return false;
	return (!prefix.empty()) && (isdigit((uint8)prefix.back()));
}
''','''		auto textPair = llvm::StringRef(mnemonicPair.first).trim().split('\\t');
		String mnemonic = FromStringRef(textPair.first);
		MakeLower(mnemonic);
		Opcode mnemonicOpcode;
		mnemonicOpcode.mOpcode = opcode;
		mnemonicOpcode.mFixedOperands = FromStringRef(textPair.second.trim());
		mMnemonicOpcodes[mnemonic].Add(mnemonicOpcode);
	}
}
'''),
('''	Array<uint32>* opcodes = NULL;
''','''	Array<Opcode>* opcodes = NULL;
'''),
('''	for (auto opcode : *opcodes)
	{
		auto& instrDesc = instrInfo->get(opcode);
		llvm::StringRef opcodeName = instrInfo->getName(opcode);
''','''	for (auto& mnemonicOpcode : *opcodes)
	{
		auto& instrDesc = instrInfo->get(mnemonicOpcode.mOpcode);
		llvm::StringRef opcodeName = instrInfo->getName(mnemonicOpcode.mOpcode);
'''),
('''		if (HasImplicitAccumulator(opcodeName))
			continue;

''',''),
('''		auto _AddFixedRegister = [&](const char* name)
			{
				auto asmReg = FindRegister(name);
				samples.Add(Sample { { BfAsmOperandTypeKind_FixedRegister, asmReg->mClass, asmReg->mBitSize, asmReg }, asmReg->mName });
			};

''','''		auto _AddFixedRegister = [&](const BfAsmRegister* asmReg)
			{
				samples.Add(Sample { { BfAsmOperandTypeKind_FixedRegister, asmReg->mClass, asmReg->mBitSize, asmReg }, asmReg->mName });
			};

		if (!mnemonicOpcode.mFixedOperands.IsEmpty())
		{
			llvm::SmallVector<llvm::StringRef, 4> names;
			ToStringRef(mnemonicOpcode.mFixedOperands).split(names, ',', -1, false);
			for (auto name : names)
			{
				auto asmReg = FindRegister(FromStringRef(name.trim()));
				if (asmReg == NULL)
					isSupported = false;
				else if ((asmReg->mClass == BfAsmRegClass_GPR) && (asmReg->mEncoding == 0) && (baseName != "in") && (baseName != "out"))
					isSupported = false; // The short encodings for the accumulator, which are also available for any register
				else
					_AddFixedRegister(asmReg);
			}
			if (!isSupported)
				continue;
		}

'''),
('''		int operandCount = (int)instrDesc.getNumOperands();
		for (int operandIdx''','''		int operandCount = (int)instrDesc.getNumOperands();
		bool isLEA = (opcodeName.starts_with("LEA")) && (operandCount == X86_MEM_OPERANDS + 1);
		for (int operandIdx'''),
('''			if (operandInfo.OperandType == llvm::MCOI::OPERAND_MEMORY)
			{
				int memOperandCount = 1;
				while ((memOperandCount < X86_MEM_OPERANDS) &&''','''			// The 64-bit 'lea' doesn't describe its operand as memory
			if ((operandInfo.OperandType == llvm::MCOI::OPERAND_MEMORY) || ((isLEA) && (operandIdx == 1)))
			{
				int memOperandCount = isLEA ? X86_MEM_OPERANDS : 1;
				while ((memOperandCount < X86_MEM_OPERANDS) &&'''),
('''			_AddFixedRegister("cl");
		else if ((opcodeName.starts_with("XCHG")) && (opcodeName.ends_with("ar")))
			continue;
		else if ((baseName == "in") || (baseName == "out"))
		{
			bool isPort = samples.IsEmpty();
			samples.Clear();
			const char* accumReg = (opcodeName.contains("8")) ? "al" : (opcodeName.contains("16")) ? "ax" : "eax";
			if (baseName == "in")
				_AddFixedRegister(accumReg);
			if (isPort)
				_AddFixedRegister("dx");
			else
				samples.Add(Sample { { BfAsmOperandTypeKind_Immediate, BfAsmRegClass_None, 0, NULL }, "1" });
			if (baseName == "out")
				_AddFixedRegister(accumReg);
		}
''','''			_AddFixedRegister(FindRegister("cl"));
		else if ((opcodeName.starts_with("XCHG")) && (opcodeName.ends_with("ar")))
			continue;
		else if ((baseName == "out") && (samples.size() == 1))
			_AddFixedRegister(FindRegister(opcodeName.contains("8") ? "al" : opcodeName.contains("16") ? "ax" : "eax"));
'''),
('''		String formKey;
		for (auto& sample : samples)
			formKey += sample''','''		String formKey = "-";
		for (auto& sample : samples)
			formKey += sample'''),
])
rw('Compiler/BfInlineAsmEvaluator.cpp', [
('''	const int maxForms = 8;
''','''	const int maxForms = 12;
'''),
('''	if (asmReg->mClass == BfAsmRegClass_Tile)
		str = className;
''','''	if (IsStackPointer(asmReg))
		className = "stack pointer";
	if (asmReg->mClass == BfAsmRegClass_Tile)
		str = className;
'''),
('''		String reads;
		String writes;
		for (auto asmReg : info.mImplicitUses)
			AppendToList(reads, asmReg->mName);
		for (auto asmReg : info.mImplicitDefs)
			AppendToList(writes, asmReg->mName);
''','''		String reads;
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
'''),
('''// The registers that change, sorted and with ranges for something like 'xmm0-xmm5'
static String RegistersToString(Array<const BfAsmRegister*>& registers)
{
''','''// Sorted and with ranges for something like 'xmm0-xmm5'
static String RegistersToString(Array<const BfAsmRegister*>& registers)
{
'''),
('''// The result of the inference
String BfInlineAsmEvaluator::GetStatementInfo()
{
	Array<const BfAsmRegister*> clobbers;
	Array<const BfAsmRegister*> outputs;
	auto _IsVector = [](const BfAsmRegister* asmReg)
		{
			return (asmReg->mClass == BfAsmRegClass_XMM) || (asmReg->mClass == BfAsmRegClass_YMM) || (asmReg->mClass == BfAsmRegClass_ZMM);
		};
	auto _AddWritten''','''static bool IsVectorRegister(const BfAsmRegister* asmReg)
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
	auto _AddWritten'''),
('''			if ((IsStackPointer(asmReg)) || (asmReg->mClass == BfAsmRegClass_X87) || (asmReg->mClass == BfAsmRegClass_MMX))
				return;
''','''			if ((IsStackPointer(asmReg)) || (IsX87StackRegister(asmReg)))
				return;
'''),
('''			// The full vector registers only exist with AVX-512, so use the widest register that actually gets written
			auto showReg = _IsVector(asmReg) ? asmReg : fullReg;
''','''			// Use the widest vector register that actually gets written
			auto showReg = IsVectorRegister(asmReg) ? asmReg : fullReg;
'''),
('''	auto simdSetting = GetMaxSIMDSetting();
	for (auto asmReg : mExplicitClobbers)
	{
		auto showReg = asmReg;
		if (_IsVector(asmReg))
		{
			// The full register is what the user gets for any size
			const char* prefix = (simdSetting >= BfSIMDSetting_AVX512) ? "zmm" : (simdSetting >= BfSIMDSetting_AVX) ? "ymm" : "xmm";
			showReg = mAsmTarget->FindRegister(StrFormat("%s%d", prefix, asmReg->mEncoding));
			if (showReg == NULL)
				showReg = asmReg;
		}
		_AddWritten(showReg);
	}

	bool touchesX87Stack = mTouchesX87Stack;
	for (auto asmReg : mExplicitClobbers)
	{
		if ((asmReg->mClass == BfAsmRegClass_X87) || (asmReg->mClass == BfAsmRegClass_MMX))
			touchesX87Stack = true;
	}
''','''	bool touchesX87Stack = mTouchesX87Stack;
	for (auto asmReg : mExplicitClobbers)
	{
		_AddWritten(GetClobberDisplayRegister(asmReg));
		if (IsX87StackRegister(asmReg))
			touchesX87Stack = true;
	}
'''),
('''			_SetResult(regNode->ToString() + ": the registers that a function call can change, " + RegistersToString(registers));
''','''			Array<const BfAsmRegister*> displayRegisters;
			for (auto asmReg : registers)
			{
				if (!IsX87StackRegister(asmReg))
					displayRegisters.Add(GetClobberDisplayRegister(asmReg));
			}
			_SetResult(regNode->ToString() + ": the registers that a function call can change, " + RegistersToString(displayRegisters) +
				", the x87/MMX registers");
'''),
('''	String GetStatementInfo();
''','''	const BfAsmRegister* GetClobberDisplayRegister(const BfAsmRegister* asmReg);
	String GetStatementInfo();
'''),
])
