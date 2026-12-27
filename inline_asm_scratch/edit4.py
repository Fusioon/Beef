exec(open('C:/Users/USERNAME/AppData/Local/Temp/claude/s/380795802415/scratchpad/edit1.py').read().split('# ---- BfAst.h')[0])
s=rd('Compiler/BfStmtEvaluator.cpp')
i=s.index('void BfModule::Visit(BfInlineAsmStatement* asmStmt)')
j=s.index('\r\n#endif\r\n}',i)+len('\r\n#endif\r\n}')
print('after:',repr(s[j:j+200]))
new='''void BfModule::Visit(BfInlineAsmStatement* asmStmt)
{
	// This is a placeholder which only validates what doesn't require resolving any names
	if (mCompiler->IsAutocomplete())
		return;

	UpdateSrcPos(asmStmt);

	auto asmTarget = BfAsmTarget::Get(mCompiler->mOptions.mMachineType);
	if (asmTarget == NULL)
	{
		Fail("Inline assembly is not supported for this target", asmStmt->mAsmToken);
		return;
	}

	for (auto& asmInst : asmStmt->mInstructions)
	{
		if (asmInst->mMnemonic == NULL)
			continue;

		String mnemonic = asmInst->mMnemonic->ToString();
		if (!asmTarget->IsMnemonic(mnemonic))
		{
			Fail(StrFormat("Unknown instruction '%s'", mnemonic.c_str()), asmInst->mMnemonic);
			continue;
		}

		String instText;
		for (auto& prefix : asmInst->mPrefixes)
			instText += prefix->ToString() + " ";
		instText += mnemonic;

		bool canAnalyze = asmInst->mCommas.size() == BF_MAX(asmInst->mOperands.size() - 1, 0);
		for (int operandIdx = 0; operandIdx < asmInst->mOperands.size(); operandIdx++)
		{
			BfInlineAsmOperand* operand = asmInst->mOperands[operandIdx];
			bool isSimple = false;
			if ((operand->mExpression != NULL) && (operand->mSizeNode == NULL) && (operand->mSegmentNode == NULL))
			{
				if (operand->mExpression->IsExact<BfIdentifierNode>())
					isSimple = asmTarget->FindRegister(operand->mExpression->ToStringView()) != NULL;
				else if (auto literalExpr = BfNodeDynCast<BfLiteralExpression>(operand->mExpression))
					isSimple = BfIRConstHolder::IsInt(literalExpr->mValue.mTypeCode);
			}
			if (!isSimple)
			{
				canAnalyze = false;
				break;
			}
			instText += (operandIdx == 0) ? " " : ", ";
			instText += operand->mExpression->ToString();
		}

		if (canAnalyze)
		{
			BfAsmInstInfo instInfo;
			if (!asmTarget->AnalyzeInstruction(instText, instInfo))
				Fail(StrFormat("Invalid instruction: %s", instInfo.mError.c_str()), asmInst);
		}
	}

	Fail("Inline assembly code generation is not yet implemented", asmStmt->mAsmToken);
}'''.replace('\n','\r\n')
s=s[:i]+new+s[j:]
wr('Compiler/BfStmtEvaluator.cpp',s)
import re
s=rd('Compiler/BfStmtEvaluator.cpp'); print(s[:900])
rep('IDEHelper.vcxproj',[('    <ClCompile Include="Compiler\\BfIRCodeGen.cpp" />\n','    <ClCompile Include="Compiler\\BfInlineAsm.cpp" />\n    <ClCompile Include="Compiler\\BfIRCodeGen.cpp" />\n'),('    <ClInclude Include="Compiler\\BfIRCodeGen.h" />\n','    <ClInclude Include="Compiler\\BfInlineAsm.h" />\n    <ClInclude Include="Compiler\\BfIRCodeGen.h" />\n')])
rep('IDEHelper.vcxproj.filters',[('    <ClCompile Include="Compiler\\BfIRCodeGen.cpp">\n','    <ClCompile Include="Compiler\\BfInlineAsm.cpp">\n      <Filter>Compiler</Filter>\n    </ClCompile>\n    <ClCompile Include="Compiler\\BfIRCodeGen.cpp">\n'),('    <ClInclude Include="Compiler\\BfIRCodeGen.h">\n','    <ClInclude Include="Compiler\\BfInlineAsm.h">\n      <Filter>Compiler</Filter>\n    </ClInclude>\n    <ClInclude Include="Compiler\\BfIRCodeGen.h">\n')])
rep('CMakeLists.txt',[('    Compiler/BfIRCodeGen.cpp\n','    Compiler/BfInlineAsm.cpp\n    Compiler/BfIRCodeGen.cpp\n')])
# service fixes
rep('Compiler/BfInlineAsm.cpp',[
('''		if (name.Equals(names[i], true))
			return true;
''','''		if (EqualsIgnoreCase(name, names[i]))
			return true;
'''),
('''static bool IsInNameList(''','''static bool EqualsIgnoreCase(const StringView& lhs, const char* rhs)
{
	for (int i = 0; i < (int)lhs.mLength; i++)
	{
		if ((rhs[i] == 0) || (tolower((uint8)lhs[i]) != tolower((uint8)rhs[i])))
			return false;
	}
	return rhs[lhs.mLength] == 0;
}

static bool IsInNameList('''),
('	return name.Equals("ptr", true);','	return EqualsIgnoreCase(name, "ptr");'),
('''// Splits an instruction into the mnemonic and its operands
''','''// Splits an instruction into the mnemonic and its operands, skipping labels and prefixes
'''),
('		if ((idx == len) || (!BfAsmIsPrefixName(outMnemonic)))\n','		if ((idx == len) || ((!BfAsmIsPrefixName(outMnemonic)) && (!outMnemonic.EndsWith(\':\'))))\n'),
('			line = String(".byte") + line.Substring(mnemonicStart + mnemonic.length());\n','			line = line.Substring(0, mnemonicStart) + ".byte" + line.Substring(mnemonicStart + mnemonic.length());\n'),
('#include "BeefySysLib/util/AllocDebug.h"\n','#include "BeefySysLib/util/HashSet.h"\n#include "BeefySysLib/util/AllocDebug.h"\n'),
])
