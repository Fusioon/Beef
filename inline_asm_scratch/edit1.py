import io,re,sys
base='E:/BeefLSP/Beef/IDEHelper/'
def rd(p): return io.open(base+p,newline='',encoding='utf-8-sig' if p.endswith('.filters') else 'latin-1').read()
def wr(p,s): io.open(base+p,'w',newline='',encoding='utf-8-sig' if p.endswith('.filters') else 'latin-1').write(s)
def rep(p,pairs):
    s=rd(p)
    for a,b in pairs:
        a=a.replace('\n','\r\n'); b=b.replace('\n','\r\n')
        assert s.count(a)==1,(p,s.count(a),a[:120])
        s=s.replace(a,b)
    wr(p,s)

# ---- BfAst.h
s=rd('Compiler/BfAst.h')
i=s.index('class BfInlineAsmStatement : public BfCompoundStatement')
j=s.index('BF_AST_DECL(BfInlineAsmInstruction, BfAstNode);')+len('BF_AST_DECL(BfInlineAsmInstruction, BfAstNode);')
new='''// The brace body of an 'asm' statement as it comes from the parser, with newlines and ';' as BfToken_AsmNewline tokens.
//  BfReducer converts this into the mInstructions of a BfInlineAsmStatement, so it doesn't occur in a reduced AST
class BfInlineAsmBlock : public BfBlock
{
public:
	BF_AST_TYPE(BfInlineAsmBlock, BfBlock);
};	BF_AST_DECL(BfInlineAsmBlock, BfBlock);

enum BfInlineAsmBindingKind : uint8
{
	BfInlineAsmBindingKind_None, // Incomplete or invalid, the reducer has already reported an error
	BfInlineAsmBindingKind_In,
	BfInlineAsmBindingKind_Out,
	BfInlineAsmBindingKind_InOut,
	BfInlineAsmBindingKind_Clobbers
};

// '(in|out|inout) name [= expression]' or 'clobbers(name, name)'
class BfInlineAsmBinding : public BfAstNode
{
public:
	BF_AST_TYPE(BfInlineAsmBinding, BfAstNode);

	BfAstNode* mKindNode;
	BfIdentifierNode* mNameNode;
	BfTokenNode* mEqualsToken;
	BfExpression* mExpression;

	// Only for 'clobbers'
	BfTokenNode* mOpenParen;
	BfSizedArray<ASTREF(BfIdentifierNode*)> mRegisters;
	BfSizedArray<ASTREF(BfTokenNode*)> mCommas;
	BfTokenNode* mCloseParen;

public:
	BfInlineAsmBindingKind GetKind();
};	BF_AST_DECL(BfInlineAsmBinding, BfAstNode);

// One additive term inside the brackets of a memory operand: '[+|-] expression [* scale]'
class BfInlineAsmMemTerm : public BfAstNode
{
public:
	BF_AST_TYPE(BfInlineAsmMemTerm, BfAstNode);

	BfTokenNode* mSignToken;
	BfExpression* mExpression;
	BfTokenNode* mMulToken;
	BfLiteralExpression* mScale;
};	BF_AST_DECL(BfInlineAsmMemTerm, BfAstNode);

// '[size ptr] [segment:] ([terms] | expression)'
class BfInlineAsmOperand : public BfAstNode
{
public:
	BF_AST_TYPE(BfInlineAsmOperand, BfAstNode);

	BfIdentifierNode* mSizeNode;
	BfIdentifierNode* mPtrNode;
	BfIdentifierNode* mSegmentNode;
	BfTokenNode* mSegColonToken;
	BfTokenNode* mOpenBracket;
	BfSizedArray<ASTREF(BfInlineAsmMemTerm*)> mTerms;
	BfTokenNode* mCloseBracket;
	BfExpression* mExpression; // Only when there are no brackets
};	BF_AST_DECL(BfInlineAsmOperand, BfAstNode);

// '[label:] {prefix} mnemonic [operand {, operand}]'
class BfInlineAsmInstruction : public BfAstNode
{
public:
	BF_AST_TYPE(BfInlineAsmInstruction, BfAstNode);

	BfIdentifierNode* mLabel;
	BfTokenNode* mColonToken;
	BfSizedArray<ASTREF(BfAstNode*)> mPrefixes;
	BfAstNode* mMnemonic; // Not always an identifier, since mnemonics such as 'in' and 'not' are Beef tokens
	BfSizedArray<ASTREF(BfInlineAsmOperand*)> mOperands;
	BfSizedArray<ASTREF(BfTokenNode*)> mCommas;
};	BF_AST_DECL(BfInlineAsmInstruction, BfAstNode);

class BfInlineAsmStatement : public BfCompoundStatement
{
public:
	BF_AST_TYPE(BfInlineAsmStatement, BfCompoundStatement);

	BfTokenNode* mAsmToken;
	BfTokenNode* mOpenParen;
	BfSizedArray<ASTREF(BfInlineAsmBinding*)> mBindings;
	BfSizedArray<ASTREF(BfTokenNode*)> mCommas;
	BfTokenNode* mCloseParen;
	BfTokenNode* mOpenBrace;
	BfSizedArray<ASTREF(BfInlineAsmInstruction*)> mInstructions;
	BfSizedArray<ASTREF(BfTokenNode*)> mSemicolons; // Instruction separators, in source order. Newline separators are kept as trivia
	BfTokenNode* mCloseBrace;
};	BF_AST_DECL(BfInlineAsmStatement, BfCompoundStatement);'''.replace('\n','\r\n')
s=s[:i]+new+s[j:]
wr('Compiler/BfAst.h',s)
rep('Compiler/BfAst.h',[
('class BfInlineAsmStatement;\nclass BfInlineAsmInstruction;\n','class BfInlineAsmBlock;\nclass BfInlineAsmStatement;\nclass BfInlineAsmBinding;\nclass BfInlineAsmInstruction;\nclass BfInlineAsmOperand;\nclass BfInlineAsmMemTerm;\n'),
('	virtual void Visit(BfInlineAsmStatement* asmStmt);\n	virtual void Visit(BfInlineAsmInstruction* asmInst);\n',
 '	virtual void Visit(BfInlineAsmBlock* asmBlock);\n	virtual void Visit(BfInlineAsmStatement* asmStmt);\n	virtual void Visit(BfInlineAsmBinding* asmBinding);\n	virtual void Visit(BfInlineAsmInstruction* asmInst);\n	virtual void Visit(BfInlineAsmOperand* asmOperand);\n	virtual void Visit(BfInlineAsmMemTerm* asmMemTerm);\n'),
])

# ---- BfAst.cpp
s=rd('Compiler/BfAst.cpp')
i=s.index('BfInlineAsmInstruction::AsmArg::AsmArg()')
print(repr(s[i-200:i])); 
tail=s[i:]
k=tail.index('BfInlineAsmInstruction::AsmInst::ToString()')
end=tail.index('\r\n}',k)+3
print(repr(tail[end:end+100]))
s=s[:i]+'''BfInlineAsmBindingKind BfInlineAsmBinding::GetKind()
{
	if (mKindNode == NULL)
		return BfInlineAsmBindingKind_None;
	if (auto tokenNode = BfNodeDynCast<BfTokenNode>(mKindNode))
	{
		if (tokenNode->mToken == BfToken_In)
			return BfInlineAsmBindingKind_In;
		if (tokenNode->mToken == BfToken_Out)
			return BfInlineAsmBindingKind_Out;
	}
	else if (mKindNode->Equals("inout"))
		return BfInlineAsmBindingKind_InOut;
	else if (mKindNode->Equals("clobbers"))
		return BfInlineAsmBindingKind_Clobbers;
	return BfInlineAsmBindingKind_None;
}'''.replace('\n','\r\n')+tail[end:]
wr('Compiler/BfAst.cpp',s)
rep('Compiler/BfAst.cpp',[
('''void BfStructuralVisitor::Visit(BfInlineAsmStatement* asmStmt)
{
	Visit(asmStmt->ToBase());
}

void BfStructuralVisitor::Visit(BfInlineAsmInstruction* asmInst)
{
	Visit(asmInst->ToBase());
}
''','''void BfStructuralVisitor::Visit(BfInlineAsmBlock* asmBlock)
{
	Visit(asmBlock->ToBase());
}

void BfStructuralVisitor::Visit(BfInlineAsmStatement* asmStmt)
{
	Visit(asmStmt->ToBase());
}

void BfStructuralVisitor::Visit(BfInlineAsmBinding* asmBinding)
{
	Visit(asmBinding->ToBase());
}

void BfStructuralVisitor::Visit(BfInlineAsmInstruction* asmInst)
{
	Visit(asmInst->ToBase());
}

void BfStructuralVisitor::Visit(BfInlineAsmOperand* asmOperand)
{
	Visit(asmOperand->ToBase());
}

void BfStructuralVisitor::Visit(BfInlineAsmMemTerm* asmMemTerm)
{
	Visit(asmMemTerm->ToBase());
}
'''),
])

# ---- element visitor
rep('Compiler/BfElementVisitor.h',[('	virtual void Visit(BfInlineAsmStatement* asmStmt);\n	virtual void Visit(BfInlineAsmInstruction* asmInst);\n',
 '	virtual void Visit(BfInlineAsmBlock* asmBlock);\n	virtual void Visit(BfInlineAsmStatement* asmStmt);\n	virtual void Visit(BfInlineAsmBinding* asmBinding);\n	virtual void Visit(BfInlineAsmInstruction* asmInst);\n	virtual void Visit(BfInlineAsmOperand* asmOperand);\n	virtual void Visit(BfInlineAsmMemTerm* asmMemTerm);\n')])
s=rd('Compiler/BfElementVisitor.cpp')
i=s.index('void BfElementVisitor::Visit(BfInlineAsmStatement* asmStmt)')
s=s[:i]+'''void BfElementVisitor::Visit(BfInlineAsmBlock* asmBlock)
{
	Visit(asmBlock->ToBase());
}

void BfElementVisitor::Visit(BfInlineAsmStatement* asmStmt)
{
	Visit(asmStmt->ToBase());

	VisitChild(asmStmt->mAsmToken);
	VisitChild(asmStmt->mOpenParen);
	for (auto& binding : asmStmt->mBindings)
		VisitChild(binding);
	for (auto& comma : asmStmt->mCommas)
		VisitChild(comma);
	VisitChild(asmStmt->mCloseParen);
	VisitChild(asmStmt->mOpenBrace);
	for (auto& asmInst : asmStmt->mInstructions)
		VisitChild(asmInst);
	for (auto& semicolon : asmStmt->mSemicolons)
		VisitChild(semicolon);
	VisitChild(asmStmt->mCloseBrace);
	VisitChild(asmStmt->mTrailingSemicolon);
}

void BfElementVisitor::Visit(BfInlineAsmBinding* asmBinding)
{
	Visit(asmBinding->ToBase());

	VisitChild(asmBinding->mKindNode);
	VisitChild(asmBinding->mNameNode);
	VisitChild(asmBinding->mEqualsToken);
	VisitChild(asmBinding->mExpression);
	VisitChild(asmBinding->mOpenParen);
	for (auto& reg : asmBinding->mRegisters)
		VisitChild(reg);
	for (auto& comma : asmBinding->mCommas)
		VisitChild(comma);
	VisitChild(asmBinding->mCloseParen);
}

void BfElementVisitor::Visit(BfInlineAsmInstruction* asmInst)
{
	Visit(asmInst->ToBase());

	VisitChild(asmInst->mLabel);
	VisitChild(asmInst->mColonToken);
	for (auto& prefix : asmInst->mPrefixes)
		VisitChild(prefix);
	VisitChild(asmInst->mMnemonic);
	for (auto& operand : asmInst->mOperands)
		VisitChild(operand);
	for (auto& comma : asmInst->mCommas)
		VisitChild(comma);
}

void BfElementVisitor::Visit(BfInlineAsmOperand* asmOperand)
{
	Visit(asmOperand->ToBase());

	VisitChild(asmOperand->mSizeNode);
	VisitChild(asmOperand->mPtrNode);
	VisitChild(asmOperand->mSegmentNode);
	VisitChild(asmOperand->mSegColonToken);
	VisitChild(asmOperand->mOpenBracket);
	for (auto& term : asmOperand->mTerms)
		VisitChild(term);
	VisitChild(asmOperand->mCloseBracket);
	VisitChild(asmOperand->mExpression);
}

void BfElementVisitor::Visit(BfInlineAsmMemTerm* asmMemTerm)
{
	Visit(asmMemTerm->ToBase());

	VisitChild(asmMemTerm->mSignToken);
	VisitChild(asmMemTerm->mExpression);
	VisitChild(asmMemTerm->mMulToken);
	VisitChild(asmMemTerm->mScale);
}
'''.replace('\n','\r\n')
wr('Compiler/BfElementVisitor.cpp',s)

# ---- source classifier
rep('Compiler/BfSourceClassifier.h',[('	virtual void Visit(BfInlineAsmInstruction* asmInst) override;\n','	virtual void Visit(BfInlineAsmInstruction* asmInst) override;\n	virtual void Visit(BfInlineAsmOperand* asmOperand) override;\n')])
s=rd('Compiler/BfSourceClassifier.cpp')
i=s.index('void BfSourceClassifier::Visit(BfInlineAsmStatement* asmStmt)')
s=s[:i]+'''void BfSourceClassifier::Visit(BfInlineAsmStatement* asmStmt)
{
	BfElementVisitor::Visit(asmStmt);

	// 'inout' and 'clobbers' are contextual, so they are identifiers unlike 'in' and 'out'
	for (auto& binding : asmStmt->mBindings)
	{
		if (binding->GetKind() != BfInlineAsmBindingKind_None)
			SetElementType(binding->mKindNode, BfSourceElementType_Keyword);
	}
}

void BfSourceClassifier::Visit(BfInlineAsmInstruction* asmInst)
{
	BfElementVisitor::Visit(asmInst);

	for (auto& prefix : asmInst->mPrefixes)
		SetElementType(prefix, BfSourceElementType_Keyword);
	SetElementType(asmInst->mMnemonic, BfSourceElementType_Keyword);
}

void BfSourceClassifier::Visit(BfInlineAsmOperand* asmOperand)
{
	BfElementVisitor::Visit(asmOperand);

	SetElementType(asmOperand->mSizeNode, BfSourceElementType_Keyword);
	SetElementType(asmOperand->mPtrNode, BfSourceElementType_Keyword);
	SetElementType(asmOperand->mSegmentNode, BfSourceElementType_Keyword);
}
'''.replace('\n','\r\n')
wr('Compiler/BfSourceClassifier.cpp',s)

# ---- collapse
rep('Compiler/BfCompiler.cpp',[('''		virtual void Visit(BfDoStatement* doStatement) override
		{
			Add(doStatement->mDoToken, doStatement->mEmbeddedStatement);
''','''		virtual void Visit(BfInlineAsmStatement* asmStatement) override
		{
			Add(asmStatement->mAsmToken, asmStatement->mCloseBrace);
			BfElementVisitor::Visit(asmStatement);
		}

		virtual void Visit(BfDoStatement* doStatement) override
		{
			Add(doStatement->mDoToken, doStatement->mEmbeddedStatement);
''')])

# ---- parser
rep('Compiler/BfParser.cpp',[
('''	int usedLineNum = mLineNum;
	int usedLineStart = mLineStart;

	while (true)
	{
		NextToken(endIdx + 1, false, true);
''','''	int usedLineNum = mLineNum;
	int usedLineStart = mLineStart;

	// Preprocessor directives aren't assembly, even when they occur inside an 'asm' block
	SetAndRestoreValue<bool> prevInAsmBlock(mInAsmBlock, false);

	while (true)
	{
		NextToken(endIdx + 1, false, true);
'''),
('''								newBlock->mOpenBrace = (BfTokenNode*)CreateNode();
								newBlock->Init(this);
								ParseBlock(newBlock, 1, true);
''','''								newBlock->mOpenBrace = (BfTokenNode*)CreateNode();
								newBlock->Init(this);
								SetAndRestoreValue<bool> prevInAsmBlock(mInAsmBlock, false);
								ParseBlock(newBlock, 1, true);
'''),
('''									hasAlignment = true;
								mInAsmBlock = false;
''','''									hasAlignment = true;
								prevInAsmBlock.Restore();
'''),
('''								alignBlock->Init(this);
								ParseBlock(alignBlock, 1, true);
''','''								alignBlock->Init(this);
								SetAndRestoreValue<bool> prevInAsmBlock(mInAsmBlock, false);
								ParseBlock(alignBlock, 1, true);
'''),
('''									mPassInstance->FailAt("Expected ':' or '}'", mSourceData, mTokenStart, 1);
								}
								mInAsmBlock = false;
''','''									mPassInstance->FailAt("Expected ':' or '}'", mSourceData, mTokenStart, 1);
								}
								prevInAsmBlock.Restore();
'''),
('''void BfParser::ParseBlock(BfBlock* astNode, int depth, bool isInterpolate)
{
''','''// An 'asm' body normally follows the closing paren of the bindings. When the bindings aren't terminated (ie: they're still being typed)
//  then we don't want to lex the body as normal Beef code, so we also accept a '{' that starts a line and isn't indented any further
//  than the line with the 'asm' token. Any other '{' inside the parens belongs to a binding expression.
bool BfParser::IsAsmBodyInHeader(int asmStart, int braceStart)
{
	int braceIndent = 0;
	int checkIdx = braceStart - 1;
	for ( ; (checkIdx >= 0) && (mSrc[checkIdx] != '\\n'); checkIdx--)
	{
		if ((mSrc[checkIdx] != ' ') && (mSrc[checkIdx] != '\\t'))
			return false;
		braceIndent++;
	}

	int lineStart = asmStart;
	while ((lineStart > 0) && (mSrc[lineStart - 1] != '\\n'))
		lineStart--;
	int asmIndent = 0;
	while ((mSrc[lineStart + asmIndent] == ' ') || (mSrc[lineStart + asmIndent] == '\\t'))
		asmIndent++;

	return (checkIdx >= lineStart) && (braceIndent <= asmIndent);
}

void BfParser::ParseBlock(BfBlock* astNode, int depth, bool isInterpolate)
{
'''),
('''	bool isAsmBlock = false;
	bool isTernary = false;
''','''	int asmStart = -1; // Set between an 'asm' token and its '{'
	int asmParenDepth = 0;
	bool asmHadParens = false;
	bool isTernary = false;
'''),
('''		if ((mSyntaxToken == BfSyntaxToken_Token) && (mToken == BfToken_Asm))
		{
			if (isAsmBlock || mInAsmBlock)
				mPassInstance->Fail("Already inside an 'asm' block", astNode);
			else
				isAsmBlock = true;
		}

		NextToken(''','''		NextToken('''),
('''			BfInlineAsmStatement* asmBlock = nullptr;
			BfBlock* genBlock = nullptr;
			/*if (isAsmBlock)
			{
			asmBlock = mAlloc->Alloc<BfInlineAsmStatement>();
			asmBlock->mOpenBrace = (BfTokenNode*)CreateNode();
			newBlock = asmBlock;
			mInAsmBlock = true;
			isAsmBlock = false;
			}
			else*/
			{
				genBlock = mAlloc->Alloc<BfBlock>();
				genBlock->mParserBlockId = ++mCurBlockId;
				genBlock->mOpenBrace = (BfTokenNode*)CreateNode();
				newBlock = genBlock;
			}
			newBlock->Init(this);
			ParseBlock(newBlock, depth + 1);
			if (mToken == BfToken_RBrace)
			{
				if (genBlock)
					genBlock->mCloseBrace = (BfTokenNode*)CreateNode();
				else if (asmBlock)
					asmBlock->mCloseBrace = (BfTokenNode*)CreateNode();

				newBlock->SetSrcEnd(mSrcIdx);
''','''			bool isAsmBlock = (asmStart != -1) && ((asmParenDepth == 0) || (IsAsmBodyInHeader(asmStart, mTokenStart)));
			if (isAsmBlock)
			{
				newBlock = mAlloc->Alloc<BfInlineAsmBlock>();
				asmStart = -1;
			}
			else
				newBlock = mAlloc->Alloc<BfBlock>();
			newBlock->mParserBlockId = ++mCurBlockId;
			newBlock->mOpenBrace = (BfTokenNode*)CreateNode();
			newBlock->Init(this);

			SetAndRestoreValue<bool> prevInAsmBlock(mInAsmBlock, mInAsmBlock || isAsmBlock);
			ParseBlock(newBlock, depth + 1);
			prevInAsmBlock.Restore();

			if (mToken == BfToken_RBrace)
			{
				newBlock->mCloseBrace = (BfTokenNode*)CreateNode();
				newBlock->SetSrcEnd(mSrcIdx);
'''),
('''					mPassInstance->FailAfterAt("Expected '}'", mSourceData, newBlock->GetSrcEnd() - 1);
			}
			mInAsmBlock = false;
			astNode->Add(newBlock);
''','''					mPassInstance->FailAfterAt("Expected '}'", mSourceData, newBlock->GetSrcEnd() - 1);
			}
			astNode->Add(newBlock);
'''),
('''			else if (mToken == BfToken_RBracket)
				bracketDepth--;

			if ((isInterpolate)''','''			else if (mToken == BfToken_RBracket)
				bracketDepth--;

			if (mToken == BfToken_Asm)
			{
				if (!mInAsmBlock)
				{
					asmStart = mTokenStart;
					asmParenDepth = 0;
					asmHadParens = false;
				}
			}
			else if (asmStart != -1)
			{
				// Only a single set of parens is allowed between the 'asm' and the '{'
				if ((mToken == BfToken_LParen) && ((asmParenDepth > 0) || (!asmHadParens)))
				{
					asmParenDepth++;
					asmHadParens = true;
				}
				else if ((asmParenDepth == 0) || (mToken == BfToken_Semicolon))
					asmStart = -1;
				else if (mToken == BfToken_RParen)
					asmParenDepth--;
			}

			if ((isInterpolate)'''),
])
s=rd('Compiler/BfParser.h'); m=re.search(r'\tvoid ParseBlock\([^\r]*\r\n',s); s=s.replace(m.group(0),'\tbool IsAsmBodyInHeader(int asmStart, int braceStart);\r\n'+m.group(0)); wr('Compiler/BfParser.h',s)
