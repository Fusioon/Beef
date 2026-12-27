exec(open('C:/Users/USERNAME/AppData/Local/Temp/claude/s/380795802415/scratchpad/edit1.py').read().split('# ---- BfAst.h')[0])
rep('Compiler/BfElementVisitor.cpp',[('	VisitChild(asmStmt->mCloseBrace);\n	VisitChild(asmStmt->mTrailingSemicolon);\n','	VisitChild(asmStmt->mCloseBrace);\n')])
rep('Compiler/BfPrinter.h',[('	virtual void Visit(BfInlineAsmStatement* asmStmt) override;\n','	virtual void Visit(BfInlineAsmStatement* asmStmt) override;\n	virtual void Visit(BfInlineAsmBinding* asmBinding) override;\n	virtual void Visit(BfInlineAsmInstruction* asmInst) override;\n	virtual void Visit(BfInlineAsmOperand* asmOperand) override;\n	virtual void Visit(BfInlineAsmMemTerm* asmMemTerm) override;\n')])
s=rd('Compiler/BfPrinter.cpp')
i=s.index('void BfPrinter::Visit(BfInlineAsmStatement* asmStmt)')
s=s[:i]+'''void BfPrinter::Visit(BfInlineAsmStatement* asmStmt)
{
	Visit(asmStmt->ToBase());

	VisitChild(asmStmt->mAsmToken);
	if (asmStmt->mOpenParen != NULL)
	{
		ExpectSpace();
		VisitChild(asmStmt->mOpenParen);
		for (int i = 0; i < (int)asmStmt->mBindings.size(); i++)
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
		VisitChild(asmStmt->mCloseParen);
	}

	if (asmStmt->mOpenBrace == NULL)
		return;

	BlockState blockState;
	SetAndRestoreValue<BlockState*> prevBlockState(mCurBlockState, &blockState);
	DoBlockOpen(NULL, asmStmt->mOpenBrace, asmStmt->mCloseBrace, false, blockState);

	int semicolonIdx = 0;
	auto _VisitSemicolons = [&](int endPos)
		{
			while ((semicolonIdx < (int)asmStmt->mSemicolons.size()) && (asmStmt->mSemicolons[semicolonIdx]->GetSrcStart() < endPos))
			{
				VisitChild(asmStmt->mSemicolons[semicolonIdx]);
				semicolonIdx++;
			}
		};

	for (auto& asmInst : asmStmt->mInstructions)
	{
		_VisitSemicolons(asmInst->GetSrcStart());
		SetAndRestoreValue<int> prevVirtualIndent(mNextStateModify.mWantVirtualIndent);
		ExpectNewLine();
		VisitChild(asmInst);
	}
	_VisitSemicolons(asmStmt->GetSrcEnd());

	DoBlockClose(NULL, asmStmt->mOpenBrace, asmStmt->mCloseBrace, false, blockState);
	ExpectNewLine();
}

void BfPrinter::Visit(BfInlineAsmBinding* asmBinding)
{
	Visit(asmBinding->ToBase());

	VisitChild(asmBinding->mKindNode);
	VisitChildWithPrecedingSpace(asmBinding->mNameNode);
	VisitChildWithPrecedingSpace(asmBinding->mEqualsToken);
	VisitChildWithPrecedingSpace(asmBinding->mExpression);
	VisitChild(asmBinding->mOpenParen);
	for (int i = 0; i < (int)asmBinding->mRegisters.size(); i++)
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
	VisitChild(asmBinding->mCloseParen);
}

void BfPrinter::Visit(BfInlineAsmInstruction* asmInst)
{
	if (asmInst->mLabel != NULL)
	{
		// Labels line up with the braces
		ExpectUnindent();
		Visit(asmInst->ToBase());
		VisitChild(asmInst->mLabel);
		VisitChild(asmInst->mColonToken);
		mNextStateModify.mWantVirtualIndent++;
		ExpectSpace();
	}
	else
		Visit(asmInst->ToBase());

	for (auto& prefix : asmInst->mPrefixes)
	{
		VisitChild(prefix);
		ExpectSpace();
	}
	VisitChild(asmInst->mMnemonic);
	for (int i = 0; i < (int)asmInst->mOperands.size(); i++)
	{
		if (i > 0)
			VisitChildNoRef(asmInst->mCommas.GetSafe(i - 1));
		ExpectSpace();
		VisitChild(asmInst->mOperands[i]);
	}
	for (int i = BF_MAX((int)asmInst->mOperands.size() - 1, 0); i < (int)asmInst->mCommas.size(); i++)
		VisitChildNoRef(asmInst->mCommas.GetSafe(i));
}

void BfPrinter::Visit(BfInlineAsmOperand* asmOperand)
{
	Visit(asmOperand->ToBase());

	VisitChildWithProceedingSpace(asmOperand->mSizeNode);
	VisitChildWithProceedingSpace(asmOperand->mPtrNode);
	VisitChild(asmOperand->mSegmentNode);
	VisitChild(asmOperand->mSegColonToken);
	VisitChild(asmOperand->mOpenBracket);
	for (int i = 0; i < (int)asmOperand->mTerms.size(); i++)
	{
		if (i > 0)
			ExpectSpace();
		VisitChild(asmOperand->mTerms[i]);
	}
	VisitChild(asmOperand->mCloseBracket);
	VisitChild(asmOperand->mExpression);
}

void BfPrinter::Visit(BfInlineAsmMemTerm* asmMemTerm)
{
	bool isFirst = !mNextStateModify.mExpectingSpace;

	Visit(asmMemTerm->ToBase());

	VisitChild(asmMemTerm->mSignToken);
	if (!isFirst)
		ExpectSpace();
	VisitChild(asmMemTerm->mExpression);
	VisitChild(asmMemTerm->mMulToken);
	VisitChild(asmMemTerm->mScale);
}
'''.replace('\n','\r\n')
wr('Compiler/BfPrinter.cpp',s)
rep('Compiler/BfSourceClassifier.cpp',[])
