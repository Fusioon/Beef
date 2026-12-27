from rw import rw
F='Compiler/BfInlineAsmEvaluator.cpp'
rw(F, [
('''#include "BfInlineAsm.h"
#include "BfCompiler.h"
''','''#include "BfInlineAsm.h"
#include "BfAutoComplete.h"
#include "BfCompiler.h"
'''),
('''		String mName;
		const BfAsmRegister* mFixedReg; // NULL if the register is chosen by the backend
''','''		String mName;
		BfType* mType;
		const BfAsmRegister* mFixedReg; // NULL if the register is chosen by the backend
'''),
('''		bool mNoRex;

		Binding()
		{
			mNode = NULL;
			mKind = BfInlineAsmBindingKind_None;
			mFixedReg = NULL;
''','''		bool mNoRex;

		// For the IDE
		bool mIsShorthand; // The name is also the value
		bool mIsReferencedSymbol; // For a shorthand, when we are looking for the references of the value
		int mLocalId;

		Binding()
		{
			mNode = NULL;
			mKind = BfInlineAsmBindingKind_None;
			mType = NULL;
			mFixedReg = NULL;
'''),
('''			mIsUnresolved = false;
			mNoRex = false;
		}

		bool HasInput()''','''			mIsUnresolved = false;
			mNoRex = false;
			mIsShorthand = false;
			mIsReferencedSymbol = false;
			mLocalId = -1;
		}

		bool HasInput()'''),
('''		BfIdentifierNode* mNode;
		String mName;
	};
''','''		BfIdentifierNode* mNode;
		String mName;
		int mLocalId;
	};
'''),
('''	enum ValueKind
	{
''','''	// Something in the source that has a meaning which only exists inside of the statement. Used for showing information about it.
	struct Mention
	{
		BfAstNode* mNode;
		const BfAsmRegister* mRegister;
		int mBindingIdx;
		int mLabelIdx;
		int mMemoryIdx;
		Instruction* mInstruction;
		int mOperandIdx;

		Mention()
		{
			mNode = NULL;
			mRegister = NULL;
			mBindingIdx = -1;
			mLabelIdx = -1;
			mMemoryIdx = -1;
			mInstruction = NULL;
			mOperandIdx = -1;
		}
	};

	// Where the cursor is, for autocomplete
	enum CursorKind
	{
		CursorKind_None, // Either there's nothing to add or the expression takes care of it
		CursorKind_BindingKind,
		CursorKind_BindingName,
		CursorKind_Clobber,
		CursorKind_Mnemonic,
		CursorKind_Operand,
		CursorKind_Ptr,
		CursorKind_Address, // Inside of brackets
		CursorKind_Value
	};

	struct CursorContext
	{
		CursorKind mKind;
		String mWord; // What is already there at the cursor
		int mWordStart;
		int mWordEnd;
		String mMnemonic;
		int mOperandIdx;
		bool mAfterPrefix; // An instruction prefix for CursorKind_Mnemonic, a size or a segment for CursorKind_Operand
		bool mHasSegment;

		CursorContext()
		{
			mKind = CursorKind_None;
			mWordStart = -1;
			mWordEnd = -1;
			mOperandIdx = 0;
			mAfterPrefix = false;
			mHasSegment = false;
		}
	};

	enum ValueKind
	{
'''),
('''	BfIRInlineAsm mInlineAsm;

public:
''','''	BfIRInlineAsm mInlineAsm;

	BfAutoComplete* mAutoComplete;
	Array<Mention> mMentions;

public:
'''),
('''		mFailed = false;
		mIsUnresolved = false;
	}

	void Fail(''','''		mFailed = false;
		mIsUnresolved = false;
		mAutoComplete = module->mCompiler->GetAutoComplete();
	}

	void Fail('''),
('''	bool ResolveBindingType(Binding& binding, BfType* type, BfAstNode* refNode)
	{
''','''	bool ResolveBindingType(Binding& binding, BfType* type, BfAstNode* refNode)
	{
		binding.mType = type;
'''),
('''			auto asmReg = mAsmTarget->FindRegister(regNode->ToStringView());
			if (asmReg == NULL)
			{
''','''			auto asmReg = mAsmTarget->FindRegister(regNode->ToStringView());
			if (asmReg != NULL)
				MentionRegister(regNode, asmReg);
			if (asmReg == NULL)
			{
'''),
('''			binding.mFixedReg = mAsmTarget->FindRegister(binding.mName);
			if (binding.mFixedReg != NULL)
			{
''','''			binding.mFixedReg = mAsmTarget->FindRegister(binding.mName);
			if (binding.mFixedReg != NULL)
			{
				MentionRegister(nameNode, binding.mFixedReg);
'''),
('''				else
					expr = nameNode;
			}

			// Always do this, so there can be errors for both the register and the value
			if ((expr == NULL)''','''				else
				{
					expr = nameNode;
					binding.mIsShorthand = true;
				}
			}

			// The name of a shorthand always refers to the value
			SetAndRestoreValue<BfAutoComplete::IdentifierKind> prevIdentifierKind;
			if ((mAutoComplete != NULL) && (binding.mIsShorthand))
				prevIdentifierKind.Init(mAutoComplete->mIdentifierKind, BfAutoComplete::IdentifierKind_InlineAsmBinding);
			int prevReferenceCount = GetSymbolReferenceLength();

			// Always do this, so there can be errors for both the register and the value
			if ((expr == NULL)'''),
('''			if (binding.mIsUnresolved)
				mIsUnresolved = true;
			mBindings.Add(binding);
''','''			if (binding.mIsUnresolved)
				mIsUnresolved = true;

			if (binding.mFixedReg == NULL)
			{
				if (binding.mIsShorthand)
					binding.mIsReferencedSymbol = GetSymbolReferenceLength() != prevReferenceCount;
				binding.mLocalId = AllocLocalId();

				Mention mention;
				mention.mNode = nameNode;
				mention.mBindingIdx = (int)mBindings.size();
				mMentions.Add(mention);
				if (!binding.mIsShorthand)
				{
					mModule->SetElementType(nameNode, BfSourceElementType_Local);
					CheckNameReference(nameNode, nameNode, binding.mLocalId);
				}
			}
			mBindings.Add(binding);
'''),
('''	void AddRegisterText(Instruction& inst, Operand& operand, const BfAsmRegister* asmReg)
	{
		AddRegister(inst.mMentionedRegs, asmReg);
''','''	void AddRegisterText(Instruction& inst, Operand& operand, const BfAsmRegister* asmReg, BfExpression* expr)
	{
		MentionRegister(expr, asmReg);
		AddRegister(inst.mMentionedRegs, asmReg);
'''),
('''	bool AddBinding(Instruction& inst, Operand& operand, int bindingIdx)
	{
		auto& binding = mBindings[bindingIdx];
''','''	bool AddBinding(Instruction& inst, Operand& operand, int bindingIdx, BfExpression* expr)
	{
		auto& binding = mBindings[bindingIdx];
		if (auto nameNode = GetBareIdentifier(expr))
		{
			Mention mention;
			mention.mNode = nameNode;
			mention.mBindingIdx = bindingIdx;
			mMentions.Add(mention);
			mModule->SetElementType(nameNode, BfSourceElementType_Local);
			if (binding.mIsShorthand)
				CheckShorthandReference(nameNode, binding);
			else
				CheckNameReference(nameNode, binding.mNode->mNameNode, binding.mLocalId);
		}

'''),
('''		auto& memory = mMemory[memoryIdx];
		operand.mMemoryIdx = memoryIdx;
''','''		auto& memory = mMemory[memoryIdx];
		operand.mMemoryIdx = memoryIdx;

		Mention mention;
		mention.mNode = memory.mExpression;
		mention.mMemoryIdx = memoryIdx;
		mention.mInstruction = &inst;
		mention.mOperandIdx = (int)inst.mOperands.size();
		mMentions.Add(mention);

'''),
('''					AddRegisterText(inst, addressOperand, asmReg);
				else if (AddBinding(inst, addressOperand, bindingIdx))
''','''					AddRegisterText(inst, addressOperand, asmReg, expr);
				else if (AddBinding(inst, addressOperand, bindingIdx, expr))
'''),
('''			AddRegisterText(inst, operand, operand.mRegister);
''','''			AddRegisterText(inst, operand, operand.mRegister, expr);
'''),
('''				AddBinding(inst, operand, bindingIdx);
				return;
''','''				AddBinding(inst, operand, bindingIdx, expr);
				return;
'''),
('''				operand.mIsLabel = true;
				AddPart(operand, PartKind_Label, labelIdx);
''','''				operand.mIsLabel = true;
				AddPart(operand, PartKind_Label, labelIdx);
				MentionLabel(identifier, labelIdx);
'''),
('''				inst->mLabelIdx = (int)mLabels.size();
				mLabels.Add(label);
''','''				inst->mLabelIdx = (int)mLabels.size();
				label.mLocalId = AllocLocalId();
				mLabels.Add(label);
				MentionLabel(label.mNode, inst->mLabelIdx);
'''),
('''			label.mName = label.mNode->ToString();
''','''			label.mName = label.mNode->ToString();
			label.mLocalId = -1;
'''),
('''	void ResolveInstructions()
	{
''','''	void ResolveInstructions()
	{
		SetAndRestoreValue<BfAutoComplete::IdentifierKind> prevIdentifierKind;
		if (mAutoComplete != NULL)
			prevIdentifierKind.Init(mAutoComplete->mIdentifierKind, BfAutoComplete::IdentifierKind_InlineAsmOperand);

'''),
('''	void Evaluate()
	{
		ResolveBindings();
		ResolveLabels();
		ResolveInstructions();
		if (AnalyzeInstructions())
			InferEffects();
		FinishValues();
		CheckOutputs();
''','''	//////////////////////////////////////////////////////////////////////////
	// IDE support

	void MentionRegister(BfAstNode* node, const BfAsmRegister* asmReg);
	void MentionLabel(BfIdentifierNode* node, int labelIdx);

	int AllocLocalId();
	int GetSymbolReferenceLength();
	void CheckNameReference(BfIdentifierNode* nameNode, BfIdentifierNode* defNode, int localId);
	void CheckShorthandReference(BfIdentifierNode* nameNode, const Binding& binding);

	CursorContext GetCursorContext(int cursorIdx);
	void CheckAutocomplete();
	void AddRegisterEntries(const CursorContext& context, const Array<BfAsmOperandType>* operandTypes);
	void AddBindingEntries(const CursorContext& context, const Array<BfAsmOperandType>* operandTypes);
	void AddValueEntries(const CursorContext& context);
	void AddNameEntries(const CursorContext& context, const char* entryType, const char* const* names);

	String GetRegisterDescription(const BfAsmRegister* asmReg);
	String GetBindingDescription(const Binding& binding);
	String GetMnemonicForms(const StringImpl& mnemonic, const char* separator);
	String GetRegisterInfo(const BfAsmRegister* asmReg);
	String GetInstructionInfo(const Instruction& inst);
	String GetStatementInfo();
	void CheckResultString();

	//////////////////////////////////////////////////////////////////////////

	void Evaluate()
	{
		if (mModule->mCompiler->mIsResolveOnly)
			mAsmTarget->WarmUp();

		ResolveBindings();
		ResolveLabels();
		if ((mAutoComplete != NULL) && (mAutoComplete->mIsAutoComplete))
			CheckAutocomplete(); // Before the instructions, because these names have priority over what the expressions add
		ResolveInstructions();
		if (AnalyzeInstructions())
			InferEffects();
		FinishValues();
		CheckOutputs();
		if ((mAutoComplete != NULL) && (mAutoComplete->mResolveType == BfResolveType_GetResultString))
			CheckResultString();
'''),
('''	}
};

NS_BF_END

void BfModule::Visit(BfInlineAsmStatement* asmStmt)
''','''	}
};

//////////////////////////////////////////////////////////////////////////

void BfInlineAsmEvaluator::MentionRegister(BfAstNode* node, const BfAsmRegister* asmReg)
{
	if (auto invocationExpr = BfNodeDynCastExact<BfInvocationExpression>(node))
		mModule->SetElementType(invocationExpr->mTarget, BfSourceElementType_PrimitiveType);
	else
		mModule->SetElementType(node, BfSourceElementType_PrimitiveType);

	Mention mention;
	mention.mNode = node;
	mention.mRegister = asmReg;
	mMentions.Add(mention);
}

void BfInlineAsmEvaluator::MentionLabel(BfIdentifierNode* node, int labelIdx)
{
	auto& label = mLabels[labelIdx];
	mModule->SetElementType(node, BfSourceElementType_Namespace);
	CheckNameReference(node, label.mNode, label.mLocalId);

	Mention mention;
	mention.mNode = node;
	mention.mLabelIdx = labelIdx;
	mMentions.Add(mention);
}

// Bindings and labels are treated like local variables for finding their references. The ids need to be the same whenever the method gets
//  processed, so this can't depend on what we are resolving.
int BfInlineAsmEvaluator::AllocLocalId()
{
	auto rootMethodState = mModule->mCurMethodState->GetRootMethodState();
	if (rootMethodState->mCurLocalVarId < 0)
		return -1;
	return rootMethodState->mCurLocalVarId++;
}

int BfInlineAsmEvaluator::GetSymbolReferenceLength()
{
	auto resolvePassData = mModule->mCompiler->mResolvePassData;
	auto parserData = mAsmStmt->GetSourceData()->ToParserData();
	String* references = NULL;
	if ((resolvePassData == NULL) || (parserData == NULL) || (!resolvePassData->mFoundSymbolReferencesParserData.TryGetValue(parserData, &references)))
		return 0;
	return (int)references->length();
}

void BfInlineAsmEvaluator::CheckNameReference(BfIdentifierNode* nameNode, BfIdentifierNode* defNode, int localId)
{
	auto resolvePassData = mModule->mCompiler->mResolvePassData;
	auto methodInstance = mModule->mCurMethodState->GetRootMethodState()->mMethodInstance;
	if ((resolvePassData == NULL) || (methodInstance == NULL) || (localId == -1))
		return;

	auto typeDef = methodInstance->GetOwner()->mTypeDef;
	resolvePassData->HandleLocalReference(nameNode, typeDef, methodInstance->mMethodDef, localId);

	if ((mAutoComplete == NULL) || (!mAutoComplete->mIsGetDefinition) || (!mAutoComplete->IsAutocompleteNode(nameNode)))
		return;
	mAutoComplete->SetDefinitionLocation(defNode, true);
	if (mAutoComplete->mResolveType == BfResolveType_GetSymbolInfo)
	{
		mAutoComplete->mDefType = typeDef;
		mAutoComplete->mDefMethod = methodInstance->mMethodDef;
		mAutoComplete->mReplaceLocalId = localId;
		mAutoComplete->mInsertStartIdx = nameNode->GetSrcStart();
		mAutoComplete->mInsertEndIdx = nameNode->GetSrcEnd();
	}
}

// The name of a shorthand binding such as 'in value' is also the name of the value, so they can only be renamed together
void BfInlineAsmEvaluator::CheckShorthandReference(BfIdentifierNode* nameNode, const Binding& binding)
{
	// The prefixes that select a shadowed variable aren't part of the name
	int prefixCount = 0;
	while ((prefixCount < binding.mName.length()) && (binding.mName[prefixCount] == '@'))
		prefixCount++;

	auto parserData = nameNode->GetSourceData()->ToParserData();
	if ((binding.mIsReferencedSymbol) && (parserData != NULL))
	{
		mModule->mCompiler->mResolvePassData->RecordReplaceNode(parserData, nameNode->GetSrcStart() + prefixCount,
			nameNode->GetSrcLength() - prefixCount);
	}

	if ((mAutoComplete == NULL) || (!mAutoComplete->mIsGetDefinition) || (!mAutoComplete->IsAutocompleteNode(nameNode)))
		return;
	auto headerNameNode = binding.mNode->mNameNode;
	mAutoComplete->SetDefinitionLocation(headerNameNode, true);
	if (mAutoComplete->mResolveType != BfResolveType_GetSymbolInfo)
		return;

	// Find the symbol by pretending that the cursor is in the header
	auto parser = nameNode->GetSourceData()->ToParser();
	{
		SetAndRestoreValue<int> prevCursorIdx(parser->mCursorIdx, headerNameNode->GetSrcEnd());
		SetAndRestoreValue<int> prevCursorCheckIdx(parser->mCursorCheckIdx, headerNameNode->GetSrcEnd());
		SetAndRestoreValue<bool> prevIgnoreErrors(mModule->mIgnoreErrors, true);
		SetAndRestoreValue<bool> prevIgnoreWrites(mModule->mBfIRBuilder->mIgnoreWrites, true);
		BfExprEvaluator exprEvaluator(mModule);
		exprEvaluator.Evaluate(headerNameNode);
	}
	mAutoComplete->mInsertStartIdx = nameNode->GetSrcStart() + prefixCount;
	mAutoComplete->mInsertEndIdx = nameNode->GetSrcEnd();
}

//////////////////////////////////////////////////////////////////////////

// This looks at the text rather than at the nodes, since there usually aren't any nodes yet for what is being typed
BfInlineAsmEvaluator::CursorContext BfInlineAsmEvaluator::GetCursorContext(int cursorIdx)
{
	enum TokenKind
	{
		TokenKind_Word,
		TokenKind_Number,
		TokenKind_Symbol,
		TokenKind_Newline,
		TokenKind_Literal
	};

	struct Token
	{
		TokenKind mKind;
		StringView mText;
		int mStart;

		bool Is(char c) const { return (mKind == TokenKind_Symbol) && (mText[0] == c); }
		bool IsWord(bool(*checkFunc)(const StringView&)) const { return (mKind == TokenKind_Word) && (checkFunc(mText)); }
	};

	CursorContext context;
	auto parserData = mAsmStmt->GetSourceData()->ToParserData();
	if (parserData == NULL)
		return context;
	const char* src = parserData->mSrc;
	int srcLength = parserData->mSrcLength;

	auto _IsWordChar = [](char c)
		{
			return (isalnum((uint8)c)) || (c == '_') || (c == '@') || ((uint8)c >= 128);
		};

	context.mWordStart = cursorIdx;
	while ((context.mWordStart > 0) && (_IsWordChar(src[context.mWordStart - 1])))
		context.mWordStart--;
	context.mWordEnd = cursorIdx;
	while ((context.mWordEnd < srcLength) && (_IsWordChar(src[context.mWordEnd])))
		context.mWordEnd++;
	context.mWord = String(src + context.mWordStart, context.mWordEnd - context.mWordStart);
	if ((!context.mWord.IsEmpty()) && (isdigit((uint8)context.mWord[0])))
		return context;

	// The tokens of the current binding or instruction, up to the word at the cursor
	Array<Token> tokens;
	bool inHeader = false;
	bool inBody = false;
	int depth = 0;
	int idx = mAsmStmt->mAsmToken->GetSrcEnd();
	int endIdx = context.mWordStart;
	while (idx < endIdx)
	{
		Token token;
		token.mKind = TokenKind_Symbol;
		token.mStart = idx;
		char c = src[idx++];
		char nextC = (idx < endIdx) ? src[idx] : 0;
		if ((c == '/') && (nextC == '/'))
		{
			while ((idx < endIdx) && (src[idx] != '\\n'))
				idx++;
			if (idx == endIdx)
				return context;
			continue;
		}
		if ((c == '/') && (nextC == '*'))
		{
			int commentDepth = 1;
			idx++;
			while (commentDepth > 0)
			{
				if (idx + 1 >= endIdx)
					return context;
				if ((src[idx] == '*') && (src[idx + 1] == '/'))
				{
					commentDepth--;
					idx++;
				}
				else if ((src[idx] == '/') && (src[idx + 1] == '*'))
				{
					commentDepth++;
					idx++;
				}
				idx++;
			}
			continue;
		}
		if ((c == '#') && (inBody) && (tokens.IsEmpty()))
		{
			// A preprocessor directive
			while ((idx < endIdx) && (src[idx] != '\\n'))
				idx++;
			if (idx == endIdx)
				return context;
			continue;
		}
		if ((c == '\\'') || (c == '"'))
		{
			while (true)
			{
				if ((idx >= endIdx) || (src[idx] == '\\n'))
					return context;
				if (src[idx] == '\\\\')
					idx++;
				else if (src[idx] == c)
					break;
				idx++;
			}
			idx++;
			token.mKind = TokenKind_Literal;
		}
		else if (c == '\\n')
			token.mKind = TokenKind_Newline;
		else if (isspace((uint8)c))
			continue;
		else if (_IsWordChar(c))
		{
			while ((idx < endIdx) && (_IsWordChar(src[idx])))
				idx++;
			token.mKind = (isdigit((uint8)c)) ? TokenKind_Number : TokenKind_Word;
		}
		token.mText = StringView(src + token.mStart, idx - token.mStart);

		if ((!inHeader) && (!inBody))
		{
			if (token.Is('{'))
				inBody = true;
			else if ((token.Is('(')) && (tokens.IsEmpty()))
				inHeader = true;
			else if (token.mKind != TokenKind_Newline)
				return context;
			continue;
		}

		if (inHeader)
		{
			if (token.mKind == TokenKind_Newline)
				continue;
			if ((depth == 0) && (token.Is(')')))
			{
				inHeader = false;
				tokens.Clear();
				continue;
			}
			if ((depth == 0) && (token.Is(',')))
			{
				tokens.Clear();
				continue;
			}
		}
		else if ((token.mKind == TokenKind_Newline) || (token.Is(';')))
		{
			tokens.Clear();
			depth = 0;
			continue;
		}

		if ((token.Is('(')) || (token.Is('[')) || (token.Is('{')))
			depth++;
		else if ((token.Is(')')) || (token.Is(']')) || (token.Is('}')))
		{
			depth--;
			if (depth < 0)
				return context;
		}
		tokens.Add(token);
	}

	// Members are always part of an expression
	bool afterDot = (!tokens.IsEmpty()) && (tokens.back().Is('.'));

	if (inHeader)
	{
		if (tokens.IsEmpty())
		{
			context.mKind = CursorKind_BindingKind;
			return context;
		}
		if (afterDot)
			return context;

		if (tokens[0].mText == "clobbers")
		{
			if ((tokens.size() >= 2) && (tokens[1].Is('(')) && (depth == 1) && ((tokens.back().Is('(')) || (tokens.back().Is(','))))
				context.mKind = CursorKind_Clobber;
		}
		else if ((tokens[0].mText == "in") || (tokens[0].mText == "out") || (tokens[0].mText == "inout"))
		{
			if (tokens.size() == 1)
				context.mKind = CursorKind_BindingName;
			else if ((tokens.size() == 3) && (tokens[2].Is('=')))
				context.mKind = CursorKind_Value;
		}
		return context;
	}
	if (!inBody)
		return context;

	int tokenIdx = 0;
	while ((tokenIdx + 1 < tokens.size()) && (tokens[tokenIdx].mKind == TokenKind_Word) && (tokens[tokenIdx + 1].Is(':')))
		tokenIdx += 2;
	while ((tokenIdx < tokens.size()) && (tokens[tokenIdx].IsWord(BfAsmIsPrefixName)))
	{
		context.mAfterPrefix = true;
		tokenIdx++;
	}

	bool isDirective = (tokenIdx < tokens.size()) && (tokens[tokenIdx].Is('.'));
	if ((isDirective) && (tokenIdx + 1 == tokens.size()) && (tokens[tokenIdx].mStart + 1 == context.mWordStart))
	{
		context.mWordStart--;
		context.mWord.Insert(0, '.');
		tokenIdx++;
	}
	if (tokenIdx == tokens.size())
	{
		context.mKind = CursorKind_Mnemonic;
		return context;
	}
	if (isDirective)
		tokenIdx++;
	if ((tokenIdx == tokens.size()) || (tokens[tokenIdx].mKind != TokenKind_Word))
		return context;
	context.mMnemonic = tokens[tokenIdx++].mText;
	context.mMnemonic = ToLower(context.mMnemonic);
	context.mAfterPrefix = false;

	int parenDepth = 0;
	int bracketDepth = 0;
	int operandStart = tokenIdx;
	for ( ; tokenIdx < tokens.size(); tokenIdx++)
	{
		auto& token = tokens[tokenIdx];
		if (token.Is('('))
			parenDepth++;
		else if (token.Is(')'))
			parenDepth--;
		else if (token.Is('['))
			bracketDepth++;
		else if (token.Is(']'))
			bracketDepth--;
		else if ((token.Is(',')) && (parenDepth == 0) && (bracketDepth == 0))
		{
			context.mOperandIdx++;
			operandStart = tokenIdx + 1;
		}
	}
	if ((afterDot) || (parenDepth != 0))
		return context;

	bool wantsValue = (operandStart == tokens.size()) || ((tokens.back().mKind == TokenKind_Symbol) && (strchr("[+-*/%&|^~", tokens.back().mText[0]) != NULL));
	if (bracketDepth != 0)
	{
		if (wantsValue)
			context.mKind = CursorKind_Address;
		return context;
	}

	int operandTokenIdx = operandStart;
	if ((operandTokenIdx < tokens.size()) && (tokens[operandTokenIdx].IsWord(BfAsmIsSizeName)))
	{
		operandTokenIdx++;
		if (operandTokenIdx == tokens.size())
		{
			context.mKind = CursorKind_Ptr;
			return context;
		}
		if (tokens[operandTokenIdx].IsWord(BfAsmIsPtrName))
		{
			operandTokenIdx++;
			context.mAfterPrefix = true;
		}
	}
	if ((operandTokenIdx + 1 < tokens.size()) && (tokens[operandTokenIdx].IsWord(BfAsmIsSegmentName)) && (tokens[operandTokenIdx + 1].Is(':')))
	{
		operandTokenIdx += 2;
		context.mAfterPrefix = true;
		context.mHasSegment = true;
	}
	if (operandTokenIdx == tokens.size())
		context.mKind = CursorKind_Operand;
	else if (wantsValue)
		context.mKind = CursorKind_Value;
	return context;
}

void BfInlineAsmEvaluator::AddNameEntries(const CursorContext& context, const char* entryType, const char* const* names)
{
	for (int i = 0; names[i] != NULL; i++)
		mAutoComplete->AddEntry(AutoCompleteEntry(entryType, names[i]), context.mWord);
}

// Adds the registers that are accepted by any of the 'operandTypes', or all registers if we don't know
void BfInlineAsmEvaluator::AddRegisterEntries(const CursorContext& context, const Array<BfAsmOperandType>* operandTypes)
{
	bool isGather = (context.mMnemonic.Contains("gather")) || (context.mMnemonic.Contains("scatter"));
	for (auto asmReg : mAsmTarget->GetRegisters())
	{
		bool isAccepted = true;
		switch (asmReg->mClass)
		{
		case BfAsmRegClass_Flags:
		case BfAsmRegClass_Status:
			continue;
		default:
			break;
		}

		if (context.mKind == CursorKind_Operand)
		{
			if (operandTypes != NULL)
			{
				isAccepted = false;
				for (auto& operandType : *operandTypes)
				{
					if (operandType.Accepts(asmReg))
						isAccepted = true;
				}
			}
			else
				isAccepted = asmReg->mClass != BfAsmRegClass_IP;
		}
		else if (context.mKind == CursorKind_Address)
		{
			if ((asmReg->mClass == BfAsmRegClass_XMM) || (asmReg->mClass == BfAsmRegClass_YMM) || (asmReg->mClass == BfAsmRegClass_ZMM))
				isAccepted = isGather;
			else if (asmReg->mClass == BfAsmRegClass_IP)
				isAccepted = mIs64Bit;
			else
				isAccepted = (asmReg->mClass == BfAsmRegClass_GPR) && (asmReg->mBitSize >= 32);
		}
		else if (context.mKind == CursorKind_BindingName)
		{
			isAccepted = ((asmReg->mClass == BfAsmRegClass_GPR) || (asmReg->mClass == BfAsmRegClass_XMM)) && (!asmReg->mIsReserved) &&
				(!IsFramePointer(asmReg));
		}
		else
			isAccepted = (!asmReg->mIsReserved) && (!IsFramePointer(asmReg));
		if (!isAccepted)
			continue;

		auto entry = mAutoComplete->AddEntry(AutoCompleteEntry("value", asmReg->mName), context.mWord);
		if ((entry != NULL) && (mAutoComplete->mDocumentationEntryName == entry->mDisplay))
			mAutoComplete->SetDocumentation(entry, GetRegisterDescription(asmReg));
	}
}

void BfInlineAsmEvaluator::AddBindingEntries(const CursorContext& context, const Array<BfAsmOperandType>* operandTypes)
{
	for (auto& binding : mBindings)
	{
		if (binding.mFixedReg != NULL)
			continue;

		bool isKnown = (!binding.mFailed) && (!binding.mIsUnresolved);
		if ((context.mKind == CursorKind_Address) && (isKnown) &&
			((binding.mRegClass != BfIRInlineAsmRegClass_GPR) || (binding.mBitSize != mRegisterBits)))
			continue;
		if ((operandTypes != NULL) && (isKnown))
		{
			auto wantClass = (binding.mRegClass == BfIRInlineAsmRegClass_GPR) ? BfAsmRegClass_GPR : BfAsmRegClass_XMM;
			bool isAccepted = false;
			for (auto& operandType : *operandTypes)
			{
				if ((operandType.mKind == BfAsmOperandTypeKind_Register) && (operandType.mRegClass == wantClass))
					isAccepted = true;
			}
			if (!isAccepted)
				continue;
		}

		auto entry = mAutoComplete->AddEntry(AutoCompleteEntry("value", binding.mName), context.mWord);
		mAutoComplete->SetDocumentation(entry, GetBindingDescription(binding));
	}
}

// Adds what can be part of a Beef expression
void BfInlineAsmEvaluator::AddValueEntries(const CursorContext& context)
{
	class IdentifierFinder : public BfElementVisitor
	{
	public:
		int mSrcStart;
		BfIdentifierNode* mIdentifier;

		virtual void Visit(BfIdentifierNode* identifierNode) override
		{
			if (identifierNode->GetSrcStart() == mSrcStart)
				mIdentifier = identifierNode;
		}
	};

	if (context.mWord.IsEmpty())
	{
		mAutoComplete->CheckIdentifier(NULL, true);
		return;
	}

	IdentifierFinder identifierFinder;
	identifierFinder.mSrcStart = context.mWordStart;
	identifierFinder.mIdentifier = NULL;
	identifierFinder.VisitChild(mAsmStmt);
	if (identifierFinder.mIdentifier != NULL)
		mAutoComplete->CheckIdentifier(identifierFinder.mIdentifier, true);
}

void BfInlineAsmEvaluator::CheckAutocomplete()
{
	int cursorIdx = mAutoComplete->GetCursorIdx(mAsmStmt);
	if (cursorIdx < mAsmStmt->mAsmToken->GetSrcEnd())
		return;
	if ((mAsmStmt->mCloseBrace != NULL) && (cursorIdx > mAsmStmt->mCloseBrace->GetSrcStart()))
		return;
	auto context = GetCursorContext(cursorIdx);
	if (context.mKind == CursorKind_None)
		return;

	auto identifierKind = BfAutoComplete::IdentifierKind_InlineAsmOperand;
	if (context.mKind == CursorKind_BindingName)
		identifierKind = BfAutoComplete::IdentifierKind_InlineAsmBinding;
	else if (context.mMnemonic.IsEmpty())
		identifierKind = BfAutoComplete::IdentifierKind_Any;
	SetAndRestoreValue<BfAutoComplete::IdentifierKind> prevIdentifierKind(mAutoComplete->mIdentifierKind, identifierKind);

	switch (context.mKind)
	{
	case CursorKind_BindingKind:
		{
			const char* const kindNames[] = { "in", "out", "inout", "clobbers", NULL };
			AddNameEntries(context, "token", kindNames);
		}
		break;
	case CursorKind_BindingName:
		// This can also be a new name
		mAutoComplete->mUncertain = true;
		AddRegisterEntries(context, NULL);
		AddValueEntries(context);
		break;
	case CursorKind_Clobber:
		AddNameEntries(context, "token", gBfAsmClobberNames);
		AddRegisterEntries(context, NULL);
		break;
	case CursorKind_Mnemonic:
		for (auto& mnemonic : mAsmTarget->GetMnemonics())
		{
			// The directives would be the first thing in the list
			if ((context.mWord.IsEmpty()) && (mnemonic[0] == '.'))
				continue;
			auto entry = mAutoComplete->AddEntry(AutoCompleteEntry("method", mnemonic), context.mWord);
			if ((entry != NULL) && (mAutoComplete->mDocumentationEntryName == entry->mDisplay))
			{
				String forms = GetMnemonicForms(mnemonic, "\\x04");
				if (!forms.IsEmpty())
					mAutoComplete->SetDocumentation(entry, forms);
			}
		}
		if (!context.mAfterPrefix)
			AddNameEntries(context, "token", gBfAsmPrefixNames);
		break;
	case CursorKind_Ptr:
		{
			const char* const ptrNames[] = { "ptr", NULL };
			AddNameEntries(context, "token", ptrNames);
		}
		break;
	case CursorKind_Operand:
		{
			if ((IsBranchMnemonic(context.mMnemonic)) && (!context.mAfterPrefix))
			{
				for (auto& label : mLabels)
					mAutoComplete->AddEntry(AutoCompleteEntry("label", label.mName), context.mWord);
				break;
			}

			Array<BfAsmOperandType> operandTypes;
			auto mnemonicInfo = mAsmTarget->GetMnemonicInfo(context.mMnemonic);
			bool hasOperandTypes = mnemonicInfo->GetOperandTypes(context.mOperandIdx, operandTypes);
			if ((!hasOperandTypes) && (!mnemonicInfo->mForms.IsEmpty()))
				break; // It doesn't have this many operands

			if (!context.mAfterPrefix)
			{
				AddBindingEntries(context, hasOperandTypes ? &operandTypes : NULL);
				AddRegisterEntries(context, hasOperandTypes ? &operandTypes : NULL);
			}

			bool acceptsMemory = !hasOperandTypes;
			for (auto& operandType : operandTypes)
			{
				if (operandType.mKind == BfAsmOperandTypeKind_Memory)
					acceptsMemory = true;
			}
			if (acceptsMemory)
			{
				if (!context.mAfterPrefix)
					AddNameEntries(context, "token", gBfAsmSizeNames);
				if (!context.mHasSegment)
					AddNameEntries(context, "token", gBfAsmSegmentNames);
			}
			AddValueEntries(context);
		}
		break;
	case CursorKind_Address:
		AddBindingEntries(context, NULL);
		AddRegisterEntries(context, NULL);
		AddValueEntries(context);
		break;
	case CursorKind_Value:
		if (context.mWord.IsEmpty()) // Otherwise the expression gets evaluated
			AddValueEntries(context);
		break;
	default:
		break;
	}

	mAutoComplete->mInsertStartIdx = context.mWordStart;
	mAutoComplete->mInsertEndIdx = context.mWordEnd;
}

//////////////////////////////////////////////////////////////////////////

static void AppendToList(String& list, const StringImpl& str)
{
	if (!list.IsEmpty())
		list += ", ";
	list += str;
}

static void AddStatusNames(String& list, int statusFlags)
{
	if ((statusFlags & BfAsmStatusFlags_EFlags) != 0)
		AppendToList(list, "flags");
	if ((statusFlags & BfAsmStatusFlags_Direction) != 0)
		AppendToList(list, "the direction flag");
	if ((statusFlags & BfAsmStatusFlags_X87) != 0)
		AppendToList(list, "x87 status");
	if ((statusFlags & BfAsmStatusFlags_MXCSR) != 0)
		AppendToList(list, "mxcsr");
}

String BfInlineAsmEvaluator::GetRegisterDescription(const BfAsmRegister* asmReg)
{
	const char* className = "register";
	switch (asmReg->mClass)
	{
	case BfAsmRegClass_GPR:
	case BfAsmRegClass_GPRHigh: className = "general-purpose register"; break;
	case BfAsmRegClass_XMM:
	case BfAsmRegClass_YMM:
	case BfAsmRegClass_ZMM: className = "vector register"; break;
	case BfAsmRegClass_MMX: className = "MMX register"; break;
	case BfAsmRegClass_X87: className = "x87 register"; break;
	case BfAsmRegClass_Mask: className = "mask register"; break;
	case BfAsmRegClass_Segment: className = "segment register"; break;
	case BfAsmRegClass_Control: className = "control register"; break;
	case BfAsmRegClass_Debug: className = "debug register"; break;
	case BfAsmRegClass_Tile: className = "tile register"; break;
	case BfAsmRegClass_IP: className = "instruction pointer"; break;
	default: break;
	}

	String str;
	if (asmReg->mClass == BfAsmRegClass_Tile)
		str = className;
	else
		str = StrFormat("%d-bit %s", asmReg->mBitSize, className);
	if (asmReg->mFullRegister != asmReg)
		str += StrFormat(", part of %s", asmReg->mFullRegister->mName.c_str());
	return str;
}

String BfInlineAsmEvaluator::GetBindingDescription(const Binding& binding)
{
	String str = (binding.mKind == BfInlineAsmBindingKind_In) ? "in" : (binding.mKind == BfInlineAsmBindingKind_Out) ? "out" : "inout";
	if (binding.mType != NULL)
		str += " " + mModule->TypeToString(binding.mType);
	if (binding.mFixedReg != NULL)
		str += ", " + binding.mFixedReg->mName;
	else if ((binding.mFailed) || (binding.mIsUnresolved))
		str += ", compiler-chosen register";
	else if (binding.mRegClass == BfIRInlineAsmRegClass_XMM)
		str += ", compiler-chosen xmm register";
	else
		str += StrFormat(", compiler-chosen %d-bit register", binding.mBitSize);
	return str;
}

String BfInlineAsmEvaluator::GetMnemonicForms(const StringImpl& mnemonic, const char* separator)
{
	const int maxForms = 8;
	String str;
	auto& forms = mAsmTarget->GetMnemonicInfo(mnemonic)->mForms;
	for (int formIdx = 0; formIdx < forms.size(); formIdx++)
	{
		if (formIdx > 0)
			str += separator;
		if (formIdx == maxForms)
		{
			str += StrFormat("and %d more", (int)forms.size() - maxForms);
			break;
		}
		str += forms[formIdx].ToString(mnemonic);
	}
	return str;
}

// Includes what the register is used for in this statement
String BfInlineAsmEvaluator::GetRegisterInfo(const BfAsmRegister* asmReg)
{
	auto fullReg = asmReg->mFullRegister;
	String str = asmReg->mName + ": " + GetRegisterDescription(asmReg);

	bool hasOutput = false;
	for (auto& binding : mBindings)
	{
		if ((binding.mFixedReg == NULL) || (binding.mFixedReg->mFullRegister != fullReg))
			continue;
		str += StrFormat("; bound by '%s'", binding.mNode->ToString().c_str());
		if (binding.mType != NULL)
			str += StrFormat(" (%s)", mModule->TypeToString(binding.mType).c_str());
		if (binding.HasOutput())
			hasOutput = true;
	}

	bool isRead = false;
	bool isWritten = false;
	bool isIncomplete = false;
	auto _Contains = [&](const Array<const BfAsmRegister*>& registers)
		{
			for (auto checkReg : registers)
			{
				if (checkReg->mFullRegister == fullReg)
					return true;
			}
			return false;
		};
	for (auto inst : mInstructions)
	{
		auto& info = inst->mInfo;
		if ((inst->mFailed) || (inst->mIsUnresolved))
			isIncomplete = true;
		if ((_Contains(info.mExplicitDefs)) || (_Contains(info.mImplicitDefs)))
			isWritten = true;
		if ((_Contains(info.mExplicitUses)) || (_Contains(info.mImplicitUses)) || (_Contains(info.mMemoryUses)))
			isRead = true;
	}

	if (_Contains(mExplicitClobbers))
		str += "; listed in clobbers";
	if (IsStackPointer(asmReg))
		return str; // This always gets restored
	if (isWritten)
		str += hasOutput ? "; written by this block" : "; clobbered by this block";
	else if ((isRead) && (!isIncomplete))
		str += "; only read by this block";
	return str;
}

// What the instruction does besides what its operands show
String BfInlineAsmEvaluator::GetInstructionInfo(const Instruction& inst)
{
	String mnemonic = inst.mNode->mMnemonic->ToString();
	String str = mnemonic + ":";
	auto& info = inst.mInfo;
	if (!info.mSuccess)
	{
		if (!mAsmTarget->IsMnemonic(mnemonic))
			return "";
		str += " no information, the operands aren't valid";
	}
	else
	{
		String reads;
		String writes;
		for (auto asmReg : info.mImplicitUses)
			AppendToList(reads, asmReg->mName);
		for (auto asmReg : info.mImplicitDefs)
			AppendToList(writes, asmReg->mName);
		AddStatusNames(reads, info.mStatusUses);
		AddStatusNames(writes, info.mStatusDefs);

		bool hasMemory = false;
		for (auto& operandInfo : info.mOperands)
		{
			if (operandInfo.mKind == BfAsmOperandKind_Memory)
				hasMemory = true;
		}
		// The stack for something like a 'push'
		if ((info.mMayLoad) && (!hasMemory))
			AppendToList(reads, "memory");
		if ((info.mMayStore) && (!hasMemory))
			AppendToList(writes, "memory");

		if (!reads.IsEmpty())
			str += " implicitly reads " + reads;
		if (!writes.IsEmpty())
			str += (reads.IsEmpty() ? " implicitly writes " : "; writes ") + writes;
		if ((reads.IsEmpty()) && (writes.IsEmpty()) && (!info.mUnknownEffects))
			str += " no implicit effects";
		if (info.mUnknownEffects)
			str += ((reads.IsEmpty()) && (writes.IsEmpty()) ? " " : "; ") + info.mUnknownReason;
	}

	String forms = GetMnemonicForms(ToLower(mnemonic), "\\n");
	if (!forms.IsEmpty())
		str += "\\n" + forms;
	return str;
}

// The registers that change, sorted and with ranges for something like 'xmm0-xmm5'
static String RegistersToString(Array<const BfAsmRegister*>& registers)
{
	std::sort(registers.begin(), registers.end(), [](const BfAsmRegister* lhs, const BfAsmRegister* rhs)
		{
			if (lhs->mClass != rhs->mClass)
				return lhs->mClass < rhs->mClass;
			return lhs->mEncoding < rhs->mEncoding;
		});

	String str;
	for (int startIdx = 0; startIdx < registers.size(); )
	{
		int endIdx = startIdx + 1;
		// The first general-purpose registers don't have numbers
		if ((registers[startIdx]->mClass != BfAsmRegClass_GPR) || (registers[startIdx]->mEncoding >= 8))
		{
			while ((endIdx < registers.size()) && (registers[endIdx]->mClass == registers[startIdx]->mClass) &&
				(registers[endIdx]->mEncoding == registers[endIdx - 1]->mEncoding + 1))
				endIdx++;
		}

		if (endIdx - startIdx >= 3)
			AppendToList(str, registers[startIdx]->mName + "-" + registers[endIdx - 1]->mName);
		else
		{
			for (int regIdx = startIdx; regIdx < endIdx; regIdx++)
				AppendToList(str, registers[regIdx]->mName);
		}
		startIdx = endIdx;
	}
	return str;
}

// The result of the inference
String BfInlineAsmEvaluator::GetStatementInfo()
{
	Array<const BfAsmRegister*> clobbers;
	Array<const BfAsmRegister*> outputs;
	auto _IsVector = [](const BfAsmRegister* asmReg)
		{
			return (asmReg->mClass == BfAsmRegClass_XMM) || (asmReg->mClass == BfAsmRegClass_YMM) || (asmReg->mClass == BfAsmRegClass_ZMM);
		};
	auto _AddWritten = [&](const BfAsmRegister* asmReg)
		{
			auto fullReg = asmReg->mFullRegister;
			if ((IsStackPointer(asmReg)) || (asmReg->mClass == BfAsmRegClass_X87) || (asmReg->mClass == BfAsmRegClass_MMX))
				return;

			auto registers = &clobbers;
			for (auto& binding : mBindings)
			{
				// Whatever we took for the bindings without a fixed register isn't necessarily what the backend chooses
				if ((binding.mStandInReg != NULL) && (binding.mStandInReg->mFullRegister == fullReg))
					return;
				if ((binding.mFixedReg != NULL) && (binding.mFixedReg->mFullRegister == fullReg) && (binding.HasOutput()))
					registers = &outputs;
			}

			// The full vector registers only exist with AVX-512, so use the widest register that actually gets written
			auto showReg = _IsVector(asmReg) ? asmReg : fullReg;
			for (auto& checkReg : *registers)
			{
				if (checkReg->mFullRegister == fullReg)
				{
					if (showReg->mBitSize > checkReg->mBitSize)
						checkReg = showReg;
					return;
				}
			}
			registers->Add(showReg);
		};

	int statusDefs = 0;
	int failedCount = 0;
	bool writesMemory = false;
	String writtenVariables;
	for (auto inst : mInstructions)
	{
		if ((inst->mFailed) || (inst->mIsUnresolved))
		{
			failedCount++;
			continue;
		}

		auto& info = inst->mInfo;
		for (auto asmReg : info.mExplicitDefs)
			_AddWritten(asmReg);
		for (auto asmReg : info.mImplicitDefs)
			_AddWritten(asmReg);
		statusDefs |= info.mStatusDefs;
		if (info.mUnknownEffects)
			writesMemory = true;

		bool hasMemory = false;
		bool writesStack = false;
		for (auto asmReg : info.mImplicitDefs)
		{
			if (IsStackPointer(asmReg))
				writesStack = true;
		}
		for (int operandIdx = 0; operandIdx < info.mOperands.size(); operandIdx++)
		{
			auto& operandInfo = info.mOperands[operandIdx];
			if (operandInfo.mKind != BfAsmOperandKind_Memory)
				continue;
			hasMemory = true;
			if (!operandInfo.mIsWritten)
				continue;
			int memoryIdx = (operandIdx < inst->mOperands.size()) ? inst->mOperands[operandIdx].mMemoryIdx : -1;
			if (memoryIdx == -1)
				writesMemory = true;
			else
			{
				String name = StrFormat("'%s'", mMemory[memoryIdx].mExpression->ToString().c_str());
				if (!writtenVariables.Contains(name))
					AppendToList(writtenVariables, name);
			}
		}
		if ((!hasMemory) && (!writesStack) && (info.mMayStore))
			writesMemory = true;
	}

	auto simdSetting = GetMaxSIMDSetting();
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

	String clobberStr = RegistersToString(clobbers);
	if (touchesX87Stack)
		AppendToList(clobberStr, "the x87/MMX registers");
	AddStatusNames(clobberStr, statusDefs & ~BfAsmStatusFlags_X87);

	String str = "asm block: ";
	if (clobberStr.IsEmpty())
		str += "doesn't clobber anything";
	else
		str += "clobbers " + clobberStr;
	if (!outputs.IsEmpty())
		str += "; outputs " + RegistersToString(outputs);
	if (mUsesStack)
		str += "; uses the stack";
	if (writesMemory)
		str += "; writes memory";
	if (!writtenVariables.IsEmpty())
		str += "; writes " + writtenVariables;
	if ((!writesMemory) && (writtenVariables.IsEmpty()))
		str += "; doesn't write memory";
	if (failedCount > 0)
		str += StrFormat("; incomplete, %d instruction%s couldn't be analyzed", failedCount, (failedCount == 1) ? "" : "s");
	return str;
}

void BfInlineAsmEvaluator::CheckResultString()
{
	auto _SetResult = [&](const StringImpl& result)
		{
			mAutoComplete->mResultString = result.IsEmpty() ? String() : (":" + result);
		};

	if (mAutoComplete->IsAutocompleteNode(mAsmStmt->mAsmToken))
	{
		_SetResult(GetStatementInfo());
		return;
	}

	for (auto& bindingNode : mAsmStmt->mBindings)
	{
		if (bindingNode == NULL)
			continue;
		for (auto& regNode : bindingNode->mRegisters)
		{
			if ((regNode == NULL) || (!BfAsmIsCallerSavedName(regNode->ToStringView())) || (!mAutoComplete->IsAutocompleteNode(regNode)))
				continue;
			Array<const BfAsmRegister*> registers;
			mAsmTarget->GetCallerSavedRegisters(mModule->mCompiler->mOptions.mPlatformType, GetMaxSIMDSetting(), registers);
			_SetResult(regNode->ToString() + ": the registers that a function call can change, " + RegistersToString(registers));
			return;
		}
	}

	for (auto inst : mInstructions)
	{
		if ((inst->mNode != NULL) && (inst->mNode->mMnemonic != NULL) && (mAutoComplete->IsAutocompleteNode(inst->mNode->mMnemonic)))
		{
			_SetResult(GetInstructionInfo(*inst));
			return;
		}
	}

	for (auto& mention : mMentions)
	{
		BfAstNode* node = mention.mNode;
		if (mention.mMemoryIdx != -1)
		{
			// Only the last name is the variable
			if (auto memberRefExpr = BfNodeDynCast<BfMemberReferenceExpression>(node))
				node = memberRefExpr->mMemberName;
			while (auto qualifiedNameNode = BfNodeDynCast<BfQualifiedNameNode>(node))
				node = qualifiedNameNode->mRight;
			if ((node == NULL) || ((!node->IsA<BfIdentifierNode>()) && (!node->IsA<BfThisExpression>())))
				continue;
		}
		if (!mAutoComplete->IsAutocompleteNode(node))
			continue;

		if (mention.mRegister != NULL)
			_SetResult(GetRegisterInfo(mention.mRegister));
		else if (mention.mBindingIdx != -1)
		{
			auto& binding = mBindings[mention.mBindingIdx];
			_SetResult(binding.mName + ": " + GetBindingDescription(binding));
		}
		else if (mention.mLabelIdx != -1)
			_SetResult(mLabels[mention.mLabelIdx].mName + ": label of this asm block");
		else if (mention.mMemoryIdx != -1)
		{
			// Add to what was already found by evaluating the expression
			auto& resultString = mAutoComplete->mResultString;
			if (!resultString.StartsWith(":"))
				return;

			auto inst = mention.mInstruction;
			String usage = "memory operand";
			int bitSize = mMemory[mention.mMemoryIdx].mBitSize;
			if ((mention.mOperandIdx < inst->mOperands.size()) && (inst->mOperands[mention.mOperandIdx].mNode->mSizeNode != NULL))
				bitSize = BfAsmGetSizeBits(inst->mOperands[mention.mOperandIdx].mNode->mSizeNode->ToStringView());
			if (bitSize != 0)
				usage += ", " + SizeToString(bitSize / 8);
			if ((!inst->mFailed) && (!inst->mIsUnresolved) && (mention.mOperandIdx < inst->mInfo.mOperands.size()))
			{
				auto& operandInfo = inst->mInfo.mOperands[mention.mOperandIdx];
				if ((operandInfo.mIsRead) && (operandInfo.mIsWritten))
					usage += ", read and written";
				else if (operandInfo.mIsRead)
					usage += ", read";
				else if (operandInfo.mIsWritten)
					usage += ", written";
				else
					usage += ", only its address is used";
			}

			int lineEnd = (int)resultString.IndexOf('\\n');
			if (lineEnd == -1)
				lineEnd = (int)resultString.length();
			resultString.Insert(lineEnd, StrFormat(" (%s)", usage.c_str()));
		}
		return;
	}
}

NS_BF_END

void BfModule::Visit(BfInlineAsmStatement* asmStmt)
'''),
])
rw('Compiler/BfInlineAsm.h', [
('''bool BfAsmIsCallerSavedName(const StringView& name); // Stands for a set of registers inside of 'clobbers'
''','''bool BfAsmIsCallerSavedName(const StringView& name); // Stands for a set of registers inside of 'clobbers'
int BfAsmGetSizeBits(const StringView& name); // Zero if this isn't a size name
''')])
rw('Compiler/BfInlineAsm.cpp', [
('''static const BfAsmSizeEntry gMemorySizes[] =
{
	{ "byte", 8 }, { "word", 16 }, { "dword", 32 }, { "fword", 48 }, { "qword", 64 }, { "tbyte", 80 }, { "xmmword", 128 }, { "ymmword", 256 },
	{ "zmmword", 512 }
};
''','''static const BfAsmSizeEntry gMemorySizes[] =
{
	{ "byte", 8 }, { "word", 16 }, { "dword", 32 }, { "fword", 48 }, { "qword", 64 }, { "tbyte", 80 }, { "xmmword", 128 }, { "ymmword", 256 },
	{ "zmmword", 512 }
};

int Beefy::BfAsmGetSizeBits(const StringView& name)
{
	if (EqualsIgnoreCase(name, "mmword"))
		return 64;
	for (auto& memorySize : gMemorySizes)
	{
		if (EqualsIgnoreCase(name, memorySize.mName))
			return memorySize.mBitSize;
	}
	return 0;
}
''')])
rw('Compiler/BfSourceClassifier.cpp', [
('''	SetElementType(asmInst->mMnemonic, BfSourceElementType_Keyword);
''','''	SetElementType(asmInst->mMnemonic, BfSourceElementType_Method);
	// The names of registers depend on the target, so those get their type when the statement gets resolved
	SetElementType(asmInst->mLabel, BfSourceElementType_Namespace);
''')])
