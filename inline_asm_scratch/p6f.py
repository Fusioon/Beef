from rw import rw
rw('Compiler/BfReducer.cpp', [
('''		int closeIdx = GetInlineAsmGroupEnd(headerStart, headerEnd);
		if (closeIdx != headerStart)
			headerEnd = closeIdx + 1;
	}
''','''		int closeIdx = GetInlineAsmGroupEnd(headerStart, headerEnd);
		if (closeIdx != headerStart)
			headerEnd = closeIdx + 1;
		else
		{
			// This is still being typed, so the following lines are only ours if they continue the list of bindings
			for (int checkIdx = headerStart + 1; checkIdx < headerEnd; checkIdx++)
			{
				auto prevNode = mVisitorPos.Get(checkIdx - 1);
				auto checkNode = mVisitorPos.Get(checkIdx);
				bool isNewLine = false;
				for (int srcIdx = prevNode->GetSrcEnd(); srcIdx < checkNode->GetSrcStart(); srcIdx++)
				{
					if (mSource->mSrc[srcIdx] == '\\n')
						isNewLine = true;
				}
				if (!isNewLine)
					continue;

				bool isBinding = ((IsToken(prevNode, BfToken_LParen)) || (IsToken(prevNode, BfToken_Comma))) &&
					((checkNode->Equals("in")) || (checkNode->Equals("out")) || (checkNode->Equals("inout")) || (checkNode->Equals("clobbers")));
				if ((!isBinding) && (!IsToken(checkNode, BfToken_Comma)))
					headerEnd = checkIdx;
			}
		}
	}
''')])
