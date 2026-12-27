import sys; sys.path.insert(0,'.')
from rw import rw
rw('Compiler/BfInlineAsm.h',[
("bool BfAsmIsSegmentName(const StringView& name);\n","""bool BfAsmIsSegmentName(const StringView& name);
bool BfAsmIsCallerSavedName(const StringView& name); // Stands for a set of registers inside of 'clobbers'
"""),
("extern const char* const gBfAsmSegmentNames[];\n","extern const char* const gBfAsmSegmentNames[];\nextern const char* const gBfAsmClobberNames[]; // These can be used inside of 'clobbers', besides registers\n"),
("""	const BfAsmRegister* GetSizedRegister(const BfAsmRegister* asmReg, int bitSize);
""","""	const BfAsmRegister* GetSizedRegister(const BfAsmRegister* asmReg, int bitSize);
	// The full registers that a function with the C calling convention is allowed to change. Status registers aren't included.
	//  'simdSetting' is the widest instruction set the compiled code can use. This matters because Win64 functions only preserve the
	//  low 128 bits of xmm6-xmm15, and the registers that only exist with AVX-512 can't hold anything without it.
	void GetCallerSavedRegisters(BfPlatformType platformType, BfSIMDSetting simdSetting, Array<const BfAsmRegister*>& outRegs);
"""),
])
rw('Compiler/BfInlineAsm.cpp',[
('"fs", "gs", "ss", NULL };\n','"fs", "gs", "ss", NULL };\nconst char* const Beefy::gBfAsmClobberNames[] = { "callersaved", NULL };\n'),
("""	return IsInNameList(gBfAsmSegmentNames, name);
}
""","""	return IsInNameList(gBfAsmSegmentNames, name);
}

bool Beefy::BfAsmIsCallerSavedName(const StringView& name)
{
	return EqualsIgnoreCase(name, "callersaved");
}
"""),
("""bool BfAsmTarget::IsMnemonic(const StringView& name)
{""","""void BfAsmTarget::GetCallerSavedRegisters(BfPlatformType platformType, BfSIMDSetting simdSetting, Array<const BfAsmRegister*>& outRegs)
{
	bool isWin64 = (mMachineType == BfMachineType_x64) && (platformType == BfPlatformType_Windows);
	bool isSysV64 = (mMachineType == BfMachineType_x64) && (!isWin64);

	for (auto asmReg : mRegisters)
	{
		if ((asmReg->mFullRegister != asmReg) || (asmReg->mIsReserved))
			continue;

		bool isCallerSaved = false;
		switch (asmReg->mClass)
		{
		case BfAsmRegClass_GPR:
			// Encodings 0-2 are ax, cx, and dx, and 6-7 are si and di
			isCallerSaved = (asmReg->mEncoding <= 2) || ((asmReg->mEncoding >= 8) && (asmReg->mEncoding <= 11)) ||
				((isSysV64) && ((asmReg->mEncoding == 6) || (asmReg->mEncoding == 7)));
			break;
		case BfAsmRegClass_XMM:
		case BfAsmRegClass_YMM:
		case BfAsmRegClass_ZMM:
			if (asmReg->mEncoding >= 16)
				isCallerSaved = simdSetting >= BfSIMDSetting_AVX512;
			else
				isCallerSaved = (!isWin64) || (asmReg->mEncoding <= 5) || (simdSetting >= BfSIMDSetting_AVX);
			break;
		case BfAsmRegClass_Mask:
			isCallerSaved = simdSetting >= BfSIMDSetting_AVX512;
			break;
		case BfAsmRegClass_X87:
		case BfAsmRegClass_MMX:
			isCallerSaved = true;
			break;
		default:
			break;
		}
		if ((isCallerSaved) && (!outRegs.Contains(asmReg)))
			outRegs.Add(asmReg);
	}
}

bool BfAsmTarget::IsMnemonic(const StringView& name)
{"""),
])
rw('Compiler/BfInlineAsmEvaluator.cpp',[
("""	void ResolveClobbers(BfInlineAsmBinding* bindingNode)
	{
		mHasClobbersClause = true;
		for (auto& regNode : bindingNode->mRegisters)
		{
			if (regNode == NULL)
				continue;
""","""	// The widest instruction set that any code in the workspace can use. The options of the current method aren't enough because the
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
"""),
("""				Fail(StrFormat("Cannot infer what '%s' modifies; add a 'clobbers(...)' clause listing the registers it changes",
					inst.mNode->mMnemonic->ToString().c_str()), mnemonicNode);""",
"""				Fail(StrFormat("Cannot infer what '%s' modifies; add a 'clobbers(...)' clause listing the registers it changes, or 'clobbers(callersaved)' for a normal function call",
					inst.mNode->mMnemonic->ToString().c_str()), mnemonicNode);"""),
])
rw('Compiler/BfSourceClassifier.cpp',[
("""			SetElementType(binding->mKindNode, BfSourceElementType_Keyword);
	}
}

void BfSourceClassifier::Visit(BfInlineAsmInstruction""","""			SetElementType(binding->mKindNode, BfSourceElementType_Keyword);
		for (auto& regNode : binding->mRegisters)
		{
			if ((regNode != NULL) && (BfAsmIsCallerSavedName(regNode->ToStringView())))
				SetElementType(regNode, BfSourceElementType_Keyword);
		}
	}
}

void BfSourceClassifier::Visit(BfInlineAsmInstruction"""),
])
