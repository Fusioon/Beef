def rw(p,reps):
    p='E:/BeefLSP/Beef/IDEHelper/Compiler/'+p
    s=open(p,'rb').read().decode('utf8').replace('\r\n','\n')
    for a,b in reps:
        assert s.count(a)==1,(s.count(a),a)
        s=s.replace(a,b)
    open(p,'wb').write(s.replace('\n','\r\n').encode('utf8'))
rw('BfParser.cpp',[('''		Fail("Unexpected end of file");

	mTriviaStart = mSrcIdx;
''','''		Fail("Unexpected end of file");

	// The newlines in an 'asm' block are tokens, but they must still be part of the trivia of whatever comes after them
	if ((prevToken != BfToken_AsmNewline) || (mSrc[mTokenStart] != '\\n'))
		mTriviaStart = mSrcIdx;
''')])
rw('BfReducer.cpp',[('''	// The newline tokens don't end up in the AST, so they become part of the trivia of the following node like they are everywhere else
	int newlineTriviaStart = -1;
	auto _HandleTrivia = [&](BfAstNode* node)
		{
			if (newlineTriviaStart != -1)
				node->SetTriviaStart(newlineTriviaStart);
			newlineTriviaStart = -1;
		};

''',''),('''			if (node->Equals(";"))
			{
				_HandleTrivia(node);
''','''			// The newline tokens don't end up in the AST, the parser already made them part of the trivia of the following node
			if (node->Equals(";"))
			{
'''),('''			else if (newlineTriviaStart == -1)
				newlineTriviaStart = node->GetTriviaStart();
			idx++;
			continue;
		}
		_HandleTrivia(node);
''','''			idx++;
			continue;
		}
'''),('''
	if (asmBlock->mCloseBrace != NULL)
		_HandleTrivia(asmBlock->mCloseBrace);
}''','''}''')])
