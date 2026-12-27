exec(open('C:/Users/USERNAME/AppData/Local/Temp/claude/s/380795802415/scratchpad/edit1.py').read().split('# ---- BfAst.h')[0])
rep('Compiler/BfAst.cpp',[('	return (token >= BfToken_Abstract) && (token <= BfToken_Yield);','	return (token >= BfToken_Abstract) && (token <= BfToken_Yield) && (token != BfToken_AsmNewline);')])
rep('Compiler/BfReducer.h',[('	BfInlineAsmStatement* CreateInlineAsmStatement(BfAstNode* asmNode);\n','''	void AddInlineAsmErrorNodes(int startIdx, int endIdx, bool reportUnexpected);
	int GetInlineAsmGroupEnd(int idx, int endIdx);
	BfExpression* CreateInlineAsmExpression(int startIdx, int endIdx);
	BfInlineAsmBinding* CreateInlineAsmBinding(int startIdx, int headerEndIdx, int& outEndIdx);
	void CreateInlineAsmHeader(BfInlineAsmStatement* asmStmt, int startIdx, int endIdx);
	void CreateInlineAsmMemTerms(BfInlineAsmOperand* operand, int startIdx, int endIdx);
	BfInlineAsmOperand* CreateInlineAsmOperand(int startIdx, int endIdx);
	BfInlineAsmInstruction* CreateInlineAsmInstruction(int startIdx, int endIdx, int& outEndIdx);
	void CreateInlineAsmBody(BfInlineAsmStatement* asmStmt, BfInlineAsmBlock* asmBlock);
	BfInlineAsmStatement* CreateInlineAsmStatement(BfAstNode* asmNode);
''')])
rep('Compiler/BfReducer.cpp',[('#include "BfUtil.h"\n','#include "BfUtil.h"\n#include "BfInlineAsm.h"\n#include "BfIRBuilder.h"\n')])
s=rd('Compiler/BfReducer.cpp')
i=s.index('static String NodeToString(BfAstNode* node)')
body=r'''static bool IsToken(BfAstNode* node, BfToken token)
{
	auto tokenNode = BfNodeDynCast<BfTokenNode>(node);
	return (tokenNode != NULL) && (tokenNode->mToken == token);
}

// Mnemonics can collide with Beef keywords, so this accepts anything that lexes as a single word
static bool IsInlineAsmWord(BfAstNode* node)
{
	if (node == NULL)
		return false;
	if (node->IsExact<BfIdentifierNode>())
		return true;
	auto tokenNode = BfNodeDynCast<BfTokenNode>(node);
	return (tokenNode != NULL) && (tokenNode->mToken != BfToken_Asm) && (BfTokenIsKeyword(tokenNode->mToken));
}

// Moves nodes that couldn't be used for anything into the error nodes
void BfReducer::AddInlineAsmErrorNodes(int startIdx, int endIdx, bool reportUnexpected)
{
	for (int idx = startIdx; idx < endIdx; idx++)
	{
		auto node = mVisitorPos.Get(idx);
		if (node == NULL)
			break;
		if ((reportUnexpected) && (idx == startIdx))
		{
			if (node->IsA<BfBlock>())
				Fail("Unexpected block", node);
			else
				Fail(StrFormat("Unexpected '%s'", node->ToString().c_str()), node);
		}
		AddErrorNode(node);
	}
}

// If the node at 'idx' opens a paren or bracket group then this returns the index of the matching closing token. For anything else,
//  including groups that aren't closed before 'endIdx', this returns 'idx'
int BfReducer::GetInlineAsmGroupEnd(int idx, int endIdx)
{
	auto openToken = BfNodeDynCast<BfTokenNode>(mVisitorPos.Get(idx));
	if (openToken == NULL)
		return idx;

	BfToken closeKind = BfToken_None;
	if (openToken->mToken == BfToken_LParen)
		closeKind = BfToken_RParen;
	else if (openToken->mToken == BfToken_LBracket)
		closeKind = BfToken_RBracket;
	else
		return idx;

	int depth = 0;
	for (int checkIdx = idx; checkIdx < endIdx; checkIdx++)
	{
		if (auto checkToken = BfNodeDynCast<BfTokenNode>(mVisitorPos.Get(checkIdx)))
		{
			if (checkToken->mToken == openToken->mToken)
				depth++;
			else if (checkToken->mToken == closeKind)
			{
				if (--depth == 0)
					return checkIdx;
			}
		}
	}
	return idx;
}

// Creates an expression from all the nodes in the range
BfExpression* BfReducer::CreateInlineAsmExpression(int startIdx, int endIdx)
{
	SetAndRestoreValue<int> prevTotalSize(mVisitorPos.mTotalSize, BF_MIN(endIdx, mVisitorPos.mTotalSize));
	SetAndRestoreValue<bool> prevStmtHasError(mStmtHasError, false);

	mVisitorPos.mReadPos = startIdx;
	auto startNode = mVisitorPos.GetCurrent();
	auto expr = CreateExpression(startNode, CreateExprFlags_NoAssignment);
	if (expr == NULL)
	{
		if (!mStmtHasError)
			Fail("Expression expected", startNode);
		AddInlineAsmErrorNodes(startIdx, endIdx, false);
	}
	else
		AddInlineAsmErrorNodes(mVisitorPos.mReadPos + 1, endIdx, !mStmtHasError);

	if (mStmtHasError)
		prevStmtHasError.CancelRestore();
	return expr;
}

BfInlineAsmBinding* BfReducer::CreateInlineAsmBinding(int startIdx, int headerEndIdx, int& outEndIdx)
{
	int endIdx = startIdx;
	while (endIdx < headerEndIdx)
	{
		auto node = mVisitorPos.Get(endIdx);
		if ((IsToken(node, BfToken_Comma)) || (IsToken(node, BfToken_RParen)))
			break;
		endIdx = GetInlineAsmGroupEnd(endIdx, headerEndIdx) + 1;
	}
	outEndIdx = endIdx;

	auto kindNode = mVisitorPos.Get(startIdx);
	if (!IsInlineAsmWord(kindNode))
	{
		Fail("Expected 'in', 'out', 'inout', or 'clobbers'", kindNode);
		AddInlineAsmErrorNodes(startIdx, endIdx, false);
		return NULL;
	}

	auto binding = mAlloc->Alloc<BfInlineAsmBinding>();
	ReplaceNode(kindNode, binding);
	MEMBER_SET(binding, mKindNode, kindNode);
	int idx = startIdx + 1;

	auto bindingKind = binding->GetKind();
	if (bindingKind == BfInlineAsmBindingKind_None)
	{
		Fail("Expected 'in', 'out', 'inout', or 'clobbers'", kindNode);
		AddInlineAsmErrorNodes(idx, endIdx, false);
		return binding;
	}

	if (bindingKind == BfInlineAsmBindingKind_Clobbers)
	{
		auto openParen = BfNodeDynCast<BfTokenNode>((idx < endIdx) ? mVisitorPos.Get(idx) : NULL);
		if ((openParen == NULL) || (openParen->mToken != BfToken_LParen))
		{
			FailAfter("Expected '('", binding);
			AddInlineAsmErrorNodes(idx, endIdx, false);
			return binding;
		}
		MEMBER_SET(binding, mOpenParen, openParen);

		int closeIdx = GetInlineAsmGroupEnd(idx, endIdx);
		if (closeIdx == idx)
		{
			// Unterminated, so the commas are most likely ours and not the header's
			endIdx = headerEndIdx;
			outEndIdx = endIdx;
			closeIdx = endIdx;
		}
		idx++;

		BfDeferredAstSizedArray<BfIdentifierNode*> registers(binding->mRegisters, mAlloc);
		BfDeferredAstSizedArray<BfTokenNode*> commas(binding->mCommas, mAlloc);
		bool wantsName = true;
		for ( ; idx < closeIdx; idx++)
		{
			auto node = mVisitorPos.Get(idx);
			if (wantsName)
			{
				if (!node->IsExact<BfIdentifierNode>())
				{
					Fail("Expected register name", node);
					AddErrorNode(node);
					continue;
				}
				MoveNode(node, binding);
				registers.push_back((BfIdentifierNode*)node);
				wantsName = false;
			}
			else
			{
				if (!IsToken(node, BfToken_Comma))
				{
					AddInlineAsmErrorNodes(idx, idx + 1, true);
					continue;
				}
				MoveNode(node, binding);
				commas.push_back((BfTokenNode*)node);
				wantsName = true;
			}
		}

		if ((wantsName) && (!mStmtHasError))
			FailAfter("Expected register name", binding);
		if (closeIdx < endIdx)
		{
			auto closeParen = (BfTokenNode*)mVisitorPos.Get(closeIdx);
			MEMBER_SET(binding, mCloseParen, closeParen);
			AddInlineAsmErrorNodes(closeIdx + 1, endIdx, true);
		}
		else
			FailAfter("Expected ')'", binding);
		return binding;
	}

	auto nameNode = (idx < endIdx) ? mVisitorPos.Get(idx) : NULL;
	if ((nameNode == NULL) || (!nameNode->IsExact<BfIdentifierNode>()))
	{
		FailAfter("Expected register or operand name", binding);
		AddInlineAsmErrorNodes(idx, endIdx, false);
		return binding;
	}
	MEMBER_SET(binding, mNameNode, (BfIdentifierNode*)nameNode);
	idx++;

	if ((idx < endIdx) && (IsToken(mVisitorPos.Get(idx), BfToken_AssignEquals)))
	{
		auto equalsToken = (BfTokenNode*)mVisitorPos.Get(idx);
		MEMBER_SET(binding, mEqualsToken, equalsToken);
		idx++;

		if (idx >= endIdx)
		{
			FailAfter("Expression expected", binding);
			return binding;
		}

		auto expr = CreateInlineAsmExpression(idx, endIdx);
		if (expr != NULL)
			MEMBER_SET(binding, mExpression, expr);
		return binding;
	}

	AddInlineAsmErrorNodes(idx, endIdx, true);
	return binding;
}

void BfReducer::CreateInlineAsmHeader(BfInlineAsmStatement* asmStmt, int startIdx, int endIdx)
{
	SetAndRestoreValue<int> prevTotalSize(mVisitorPos.mTotalSize, endIdx);

	auto openParen = BfNodeDynCast<BfTokenNode>(mVisitorPos.Get(startIdx));
	if ((openParen == NULL) || (openParen->mToken != BfToken_LParen))
	{
		Fail("Expected '(' or '{'", mVisitorPos.Get(startIdx));
		AddInlineAsmErrorNodes(startIdx, endIdx, false);
		return;
	}
	MEMBER_SET(asmStmt, mOpenParen, openParen);

	BfDeferredAstSizedArray<BfInlineAsmBinding*> bindings(asmStmt->mBindings, mAlloc);
	BfDeferredAstSizedArray<BfTokenNode*> commas(asmStmt->mCommas, mAlloc);

	bool wantsBinding = false; // After a comma
	int idx = startIdx + 1;
	while (true)
	{
		auto node = mVisitorPos.Get(idx);
		auto tokenNode = BfNodeDynCast<BfTokenNode>(node);
		if ((node == NULL) || ((tokenNode != NULL) && (tokenNode->mToken == BfToken_RParen)))
		{
			if (wantsBinding)
				FailAfter("Expected 'in', 'out', 'inout', or 'clobbers'", commas.back());
			if (tokenNode != NULL)
			{
				MEMBER_SET(asmStmt, mCloseParen, tokenNode);
				AddInlineAsmErrorNodes(idx + 1, endIdx, true);
			}
			else if (!mStmtHasError)
				FailAfter("Expected ')'", asmStmt);
			break;
		}

		if ((tokenNode != NULL) && (tokenNode->mToken == BfToken_Comma))
		{
			Fail("Expected 'in', 'out', 'inout', or 'clobbers'", tokenNode);
		}
		else
		{
			auto binding = CreateInlineAsmBinding(idx, endIdx, idx);
			if (binding != NULL)
			{
				MoveNode(binding, asmStmt);
				bindings.push_back(binding);
			}
			tokenNode = BfNodeDynCast<BfTokenNode>(mVisitorPos.Get(idx));
		}

		wantsBinding = (tokenNode != NULL) && (tokenNode->mToken == BfToken_Comma);
		if (wantsBinding)
		{
			MoveNode(tokenNode, asmStmt);
			commas.push_back(tokenNode);
			idx++;
		}
	}
}

// Splits the contents of a memory operand's brackets on the top-level '+' and '-' tokens
void BfReducer::CreateInlineAsmMemTerms(BfInlineAsmOperand* operand, int startIdx, int endIdx)
{
	auto _IsSign = [&](int idx)
		{
			auto node = mVisitorPos.Get(idx);
			return (IsToken(node, BfToken_Plus)) || (IsToken(node, BfToken_Minus));
		};

	// Whether a sign after this node is a unary operator that belongs to the term
	auto _WantsValueAfter = [&](int idx)
		{
			auto tokenNode = BfNodeDynCast<BfTokenNode>(mVisitorPos.Get(idx));
			return (tokenNode != NULL) &&
				((tokenNode->mToken == BfToken_Tilde) || (BfTokenToBinaryOp(tokenNode->mToken) != BfBinaryOp_None));
		};

	BfDeferredAstSizedArray<BfInlineAsmMemTerm*> terms(operand->mTerms, mAlloc);
	int idx = startIdx;
	while (idx < endIdx)
	{
		auto term = mAlloc->Alloc<BfInlineAsmMemTerm>();
		ReplaceNode(mVisitorPos.Get(idx), term);
		terms.push_back(term);

		if (_IsSign(idx))
		{
			auto signToken = (BfTokenNode*)mVisitorPos.Get(idx);
			MEMBER_SET(term, mSignToken, signToken);
			idx++;
		}

		int termEnd = idx;
		while (termEnd < endIdx)
		{
			if ((termEnd > idx) && (_IsSign(termEnd)) && (!_WantsValueAfter(termEnd - 1)))
				break;
			termEnd = GetInlineAsmGroupEnd(termEnd, endIdx) + 1;
		}

		int termLen = termEnd - idx;
		if (termLen == 0)
		{
			FailAfter("Expression expected", term);
			MoveNode(term, operand);
			break;
		}

		auto node = mVisitorPos.Get(idx);
		bool isScaled = false;
		if ((termLen >= 2) && (termLen <= 3) && (node->IsExact<BfIdentifierNode>()) && (IsToken(mVisitorPos.Get(idx + 1), BfToken_Star)))
		{
			BfLiteralExpression* scaleLiteral = NULL;
			if (termLen == 3)
				scaleLiteral = BfNodeDynCast<BfLiteralExpression>(mVisitorPos.Get(idx + 2));

			// Anything else that is being multiplied, such as a constant by another constant, is a normal expression
			if ((termLen == 2) || ((scaleLiteral != NULL) && (BfIRConstHolder::IsInt(scaleLiteral->mValue.mTypeCode))))
			{
				isScaled = true;
				auto mulToken = (BfTokenNode*)mVisitorPos.Get(idx + 1);
				MEMBER_SET(term, mExpression, (BfIdentifierNode*)node);
				MEMBER_SET(term, mMulToken, mulToken);
				if (scaleLiteral != NULL)
				{
					MEMBER_SET(term, mScale, scaleLiteral);
				}
				else
					FailAfter("Expected scale", term);
			}
		}

		if (!isScaled)
		{
			auto expr = CreateInlineAsmExpression(idx, termEnd);
			if (expr != NULL)
				MEMBER_SET(term, mExpression, expr);
		}

		MoveNode(term, operand);
		idx = termEnd;
	}
}

BfInlineAsmOperand* BfReducer::CreateInlineAsmOperand(int startIdx, int endIdx)
{
	auto _Get = [&](int idx) -> BfAstNode*
		{
			return (idx < endIdx) ? mVisitorPos.Get(idx) : NULL;
		};

	auto _IsWord = [&](int idx, bool(*checkFunc)(const StringView&))
		{
			auto node = _Get(idx);
			return (node != NULL) && (node->IsExact<BfIdentifierNode>()) && (checkFunc(node->ToStringView()));
		};

	auto _IsSegment = [&](int idx)
		{
			return (_IsWord(idx, BfAsmIsSegmentName)) && (IsToken(_Get(idx + 1), BfToken_Colon));
		};

	auto operand = mAlloc->Alloc<BfInlineAsmOperand>();
	ReplaceNode(mVisitorPos.Get(startIdx), operand);
	int idx = startIdx;

	if (_IsWord(idx, BfAsmIsSizeName))
	{
		// These names are contextual - without the 'ptr' they can refer to something in the Beef code
		if (_IsWord(idx + 1, BfAsmIsPtrName))
		{
			MEMBER_SET(operand, mSizeNode, (BfIdentifierNode*)_Get(idx));
			MEMBER_SET(operand, mPtrNode, (BfIdentifierNode*)_Get(idx + 1));
			idx += 2;
		}
		else if ((IsToken(_Get(idx + 1), BfToken_LBracket)) || (_IsSegment(idx + 1)))
		{
			FailAfter("Expected 'ptr'", _Get(idx));
			MEMBER_SET(operand, mSizeNode, (BfIdentifierNode*)_Get(idx));
			idx++;
		}
	}

	if (_IsSegment(idx))
	{
		MEMBER_SET(operand, mSegmentNode, (BfIdentifierNode*)_Get(idx));
		MEMBER_SET(operand, mSegColonToken, (BfTokenNode*)_Get(idx + 1));
		idx += 2;
	}

	if (idx >= endIdx)
	{
		FailAfter("Expected memory operand", operand);
		return operand;
	}

	if (IsToken(_Get(idx), BfToken_LBracket))
	{
		auto openBracket = (BfTokenNode*)_Get(idx);
		MEMBER_SET(operand, mOpenBracket, openBracket);

		int closeIdx = GetInlineAsmGroupEnd(idx, endIdx);
		bool isClosed = closeIdx != idx;
		if (!isClosed)
			closeIdx = endIdx;

		if (idx + 1 == closeIdx)
			FailAfter("Expression expected", openBracket);
		CreateInlineAsmMemTerms(operand, idx + 1, closeIdx);

		if (isClosed)
		{
			auto closeBracket = (BfTokenNode*)_Get(closeIdx);
			MEMBER_SET(operand, mCloseBracket, closeBracket);
			AddInlineAsmErrorNodes(closeIdx + 1, endIdx, true);
		}
		else
			FailAfter("Expected ']'", operand);
		return operand;
	}

	auto expr = CreateInlineAsmExpression(idx, endIdx);
	if (expr != NULL)
		MEMBER_SET(operand, mExpression, expr);
	return operand;
}

// Creates an instruction from a line. This doesn't use the whole range if there are multiple labels, in which case 'outEndIdx' is the
//  start of the next label
BfInlineAsmInstruction* BfReducer::CreateInlineAsmInstruction(int startIdx, int endIdx, int& outEndIdx)
{
	outEndIdx = endIdx;

	auto asmInst = mAlloc->Alloc<BfInlineAsmInstruction>();
	ReplaceNode(mVisitorPos.Get(startIdx), asmInst);
	int idx = startIdx;

	auto _IsLabel = [&](int checkIdx)
		{
			return (checkIdx + 1 < endIdx) && (mVisitorPos.Get(checkIdx)->IsExact<BfIdentifierNode>()) &&
				(IsToken(mVisitorPos.Get(checkIdx + 1), BfToken_Colon));
		};

	if (_IsLabel(idx))
	{
		MEMBER_SET(asmInst, mLabel, (BfIdentifierNode*)mVisitorPos.Get(idx));
		MEMBER_SET(asmInst, mColonToken, (BfTokenNode*)mVisitorPos.Get(idx + 1));
		idx += 2;

		if ((idx == endIdx) || (_IsLabel(idx)))
		{
			outEndIdx = idx;
			return asmInst;
		}
	}

	{
		BfDeferredAstSizedArray<BfAstNode*> prefixes(asmInst->mPrefixes, mAlloc);
		while ((idx < endIdx) && (IsInlineAsmWord(mVisitorPos.Get(idx))) && (BfAsmIsPrefixName(mVisitorPos.Get(idx)->ToStringView())))
		{
			auto prefix = mVisitorPos.Get(idx);
			MoveNode(prefix, asmInst);
			prefixes.push_back(prefix);
			idx++;
		}
	}

	if (idx == endIdx)
	{
		FailAfter("Expected instruction mnemonic", asmInst);
		return asmInst;
	}

	auto mnemonicNode = mVisitorPos.Get(idx);
	if ((IsToken(mnemonicNode, BfToken_Dot)) && (idx + 1 < endIdx) && (IsInlineAsmWord(mVisitorPos.Get(idx + 1))) &&
		(mVisitorPos.Get(idx + 1)->mSrcStart == mnemonicNode->mSrcEnd))
	{
		// Directives such as '.byte' lex as two nodes
		auto directiveNode = mAlloc->Alloc<BfIdentifierNode>();
		ReplaceNode(mnemonicNode, directiveNode);
		directiveNode->SetTriviaStart(mnemonicNode->GetTriviaStart());
		directiveNode->SetSrcEnd(mVisitorPos.Get(idx + 1)->GetSrcEnd());
		mnemonicNode = directiveNode;
		idx++;
	}
	else if (!IsInlineAsmWord(mnemonicNode))
	{
		if (IsToken(mnemonicNode, BfToken_Asm))
			Fail("Inline assembly blocks cannot be nested", mnemonicNode);
		else
			Fail("Expected instruction mnemonic", mnemonicNode);
		AddInlineAsmErrorNodes(idx, endIdx, false);
		return asmInst;
	}
	MEMBER_SET(asmInst, mMnemonic, mnemonicNode);
	idx++;

	BfDeferredAstSizedArray<BfInlineAsmOperand*> operands(asmInst->mOperands, mAlloc);
	BfDeferredAstSizedArray<BfTokenNode*> commas(asmInst->mCommas, mAlloc);
	while (idx < endIdx)
	{
		int operandEnd = idx;
		while ((operandEnd < endIdx) && (!IsToken(mVisitorPos.Get(operandEnd), BfToken_Comma)))
			operandEnd = GetInlineAsmGroupEnd(operandEnd, endIdx) + 1;

		if (operandEnd > idx)
		{
			auto operand = CreateInlineAsmOperand(idx, operandEnd);
			MoveNode(operand, asmInst);
			operands.push_back(operand);
		}
		else
			FailAfter("Expected operand", asmInst);

		if (operandEnd == endIdx)
			break;

		auto commaToken = (BfTokenNode*)mVisitorPos.Get(operandEnd);
		MoveNode(commaToken, asmInst);
		commas.push_back(commaToken);
		idx = operandEnd + 1;
		if (idx == endIdx)
			FailAfter("Expected operand", commaToken);
	}

	return asmInst;
}

void BfReducer::CreateInlineAsmBody(BfInlineAsmStatement* asmStmt, BfInlineAsmBlock* asmBlock)
{
	SetAndRestoreValue<BfVisitorPos> prevVisitorPos(mVisitorPos, BfVisitorPos(asmBlock));

	BfDeferredAstSizedArray<BfInlineAsmInstruction*> instructions(asmStmt->mInstructions, mAlloc);
	BfDeferredAstSizedArray<BfTokenNode*> semicolons(asmStmt->mSemicolons, mAlloc);

	// The newline tokens don't end up in the AST, so they become part of the trivia of the following node like they are everywhere else
	int newlineTriviaStart = -1;
	auto _HandleTrivia = [&](BfAstNode* node)
		{
			if (newlineTriviaStart != -1)
				node->SetTriviaStart(newlineTriviaStart);
			newlineTriviaStart = -1;
		};

	int nodeCount = asmBlock->GetSize();
	int idx = 0;
	while (idx < nodeCount)
	{
		auto node = mVisitorPos.Get(idx);
		if (IsToken(node, BfToken_AsmNewline))
		{
			if (node->Equals(";"))
			{
				_HandleTrivia(node);
				((BfTokenNode*)node)->SetToken(BfToken_Semicolon);
				MoveNode(node, asmStmt);
				semicolons.push_back((BfTokenNode*)node);
			}
			else if (newlineTriviaStart == -1)
				newlineTriviaStart = node->GetTriviaStart();
			idx++;
			continue;
		}
		_HandleTrivia(node);

		int endIdx = idx + 1;
		while ((endIdx < nodeCount) && (!IsToken(mVisitorPos.Get(endIdx), BfToken_AsmNewline)))
			endIdx++;

		// Don't let anything look past the end of the line
		mVisitorPos.mTotalSize = endIdx;
		while (idx < endIdx)
		{
			mVisitorPos.mReadPos = idx;
			auto asmInst = CreateInlineAsmInstruction(idx, endIdx, idx);
			MoveNode(asmInst, asmStmt);
			instructions.push_back(asmInst);
		}
		mVisitorPos.mTotalSize = nodeCount;
	}

	if (asmBlock->mCloseBrace != NULL)
		_HandleTrivia(asmBlock->mCloseBrace);
}

BfInlineAsmStatement* BfReducer::CreateInlineAsmStatement(BfAstNode* asmNode)
{
	auto asmToken = BfNodeDynCast<BfTokenNode>(asmNode);
	auto asmStmt = mAlloc->Alloc<BfInlineAsmStatement>();
	ReplaceNode(asmToken, asmStmt);
	MEMBER_SET(asmStmt, mAsmToken, asmToken);

	// The parser decides which block is our body, and whatever is before that is the header
	int headerStart = mVisitorPos.mReadPos + 1;
	int headerEnd = headerStart;
	BfInlineAsmBlock* asmBlock = NULL;
	for (int checkIdx = headerStart; true; checkIdx++)
	{
		auto checkNode = mVisitorPos.Get(checkIdx);
		if ((checkNode == NULL) || (IsToken(checkNode, BfToken_Semicolon)) || (IsToken(checkNode, BfToken_Asm)))
			break;
		asmBlock = BfNodeDynCast<BfInlineAsmBlock>(checkNode);
		if (asmBlock != NULL)
		{
			headerEnd = checkIdx;
			break;
		}
	}

	if ((asmBlock == NULL) && (IsToken(mVisitorPos.Get(headerStart), BfToken_LParen)))
	{
		// We don't have a body, but we still want the bindings
		headerEnd = headerStart + 1;
		while ((mVisitorPos.Get(headerEnd) != NULL) && (!IsToken(mVisitorPos.Get(headerEnd), BfToken_Semicolon)))
			headerEnd++;
		int closeIdx = GetInlineAsmGroupEnd(headerStart, headerEnd);
		if (closeIdx != headerStart)
			headerEnd = closeIdx + 1;
	}

	if (headerEnd > headerStart)
	{
		CreateInlineAsmHeader(asmStmt, headerStart, headerEnd);
		mVisitorPos.mReadPos = headerEnd - 1;
		MoveNode(mVisitorPos.GetCurrent(), asmStmt);
	}

	if (asmBlock == NULL)
	{
		if ((asmStmt->mOpenParen == NULL) || (asmStmt->mCloseParen != NULL))
			FailAfter("Expected inline assembly block", asmStmt);
		return asmStmt;
	}

	mVisitorPos.mReadPos = headerEnd;
	MEMBER_SET(asmStmt, mOpenBrace, asmBlock->mOpenBrace);
	CreateInlineAsmBody(asmStmt, asmBlock);
	if (asmBlock->mCloseBrace != NULL)
		MEMBER_SET(asmStmt, mCloseBrace, asmBlock->mCloseBrace);
	MoveNode(asmBlock, asmStmt);

	return asmStmt;
}
'''
s=s[:i]+body.replace('\n','\r\n')
wr('Compiler/BfReducer.cpp',s)
