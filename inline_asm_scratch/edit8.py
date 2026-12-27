exec(open('C:/Users/USERNAME/AppData/Local/Temp/claude/s/380795802415/scratchpad/edit7.py').read().split("rw('BfParser.cpp'")[0])
h=open('E:/BeefLSP/Beef/IDEHelper/Compiler/BfPrinter.h','rb').read().decode()
i=h.index('void VisitChildNextLine'); line=h[h.rfind('\n',0,i)+1:h.index('\n',i)].rstrip('\r')
rw('BfPrinter.h',[(line+'\n',line+'\n	void VisitInlineAsmCommas(const BfSizedArray<ASTREF(BfTokenNode*)>& commas, int& commaIdx, int srcEnd);\n')])
def loop(owner,arr,indent,first):
    pass
rw('BfPrinter.cpp',[
('''void BfPrinter::Visit(BfInlineAsmStatement* asmStmt)
{''','''// Visits the commas before 'srcEnd'. While a list is being edited there can be commas without an element, so the index of a comma
//  doesn't tell us which element it follows.
void BfPrinter::VisitInlineAsmCommas(const BfSizedArray<ASTREF(BfTokenNode*)>& commas, int& commaIdx, int srcEnd)
{
	while (commaIdx < (int)commas.size())
	{
		BfTokenNode* comma = commas[commaIdx];
		if (comma->GetSrcStart() >= srcEnd)
			break;
		VisitChild(comma);
		ExpectSpace();
		commaIdx++;
	}
}

void BfPrinter::Visit(BfInlineAsmStatement* asmStmt)
{'''),
('''		for (int i = 0; i < (int)asmStmt->mBindings.size(); i++)
		{
			if (i > 0)
			{
				VisitChildNoRef(asmStmt->mCommas.GetSafe(i - 1));
				ExpectSpace();
			}
			VisitChild(asmStmt->mBindings[i]);
		}
		for (int i = BF_MAX((int)asmStmt->mBindings.size() - 1, 0); i < (int)asmStmt->mCommas.size(); i++)
			VisitChildNoRef(asmStmt->mCommas.GetSafe(i));
''','''		int commaIdx = 0;
		for (auto& asmBinding : asmStmt->mBindings)
		{
			VisitInlineAsmCommas(asmStmt->mCommas, commaIdx, asmBinding->GetSrcStart());
			VisitChild(asmBinding);
		}
		VisitInlineAsmCommas(asmStmt->mCommas, commaIdx, asmStmt->GetSrcEnd());
'''),
('''	for (int i = 0; i < (int)asmBinding->mRegisters.size(); i++)
	{
		if (i > 0)
		{
			VisitChildNoRef(asmBinding->mCommas.GetSafe(i - 1));
			ExpectSpace();
		}
		VisitChild(asmBinding->mRegisters[i]);
	}
	for (int i = BF_MAX((int)asmBinding->mRegisters.size() - 1, 0); i < (int)asmBinding->mCommas.size(); i++)
		VisitChildNoRef(asmBinding->mCommas.GetSafe(i));
''','''	int commaIdx = 0;
	for (auto& registerNode : asmBinding->mRegisters)
	{
		VisitInlineAsmCommas(asmBinding->mCommas, commaIdx, registerNode->GetSrcStart());
		VisitChild(registerNode);
	}
	VisitInlineAsmCommas(asmBinding->mCommas, commaIdx, asmBinding->GetSrcEnd());
'''),
('''	for (int i = 0; i < (int)asmInst->mOperands.size(); i++)
	{
		if (i > 0)
			VisitChildNoRef(asmInst->mCommas.GetSafe(i - 1));
		ExpectSpace();
		VisitChild(asmInst->mOperands[i]);
	}
	for (int i = BF_MAX((int)asmInst->mOperands.size() - 1, 0); i < (int)asmInst->mCommas.size(); i++)
		VisitChildNoRef(asmInst->mCommas.GetSafe(i));
''','''	int commaIdx = 0;
	for (auto& asmOperand : asmInst->mOperands)
	{
		VisitInlineAsmCommas(asmInst->mCommas, commaIdx, asmOperand->GetSrcStart());
		ExpectSpace();
		VisitChild(asmOperand);
	}
	VisitInlineAsmCommas(asmInst->mCommas, commaIdx, asmInst->GetSrcEnd());
'''),
])
