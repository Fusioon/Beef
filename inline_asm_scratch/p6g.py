import os
p=r'E:\BeefLSP\Beef\IDE\src\ui\SourceEditWidgetContent.bf'
s=open(p,'rb').read().decode('utf-8')
assert s.count('\r\n')==s.count('\n')
s=s.replace('\r\n','\n')
def r(a,b):
    global s
    assert s.count(a)==1,(s.count(a),a)
    s=s.replace(a,b)
r('''		bool IsInTypeDef(int line)
''','''		/// Checks for the 'asm' that starts an inline assembly statement, with 'endIdx' being the position after the keyword and any whitespace
		bool IsInlineAsmKeywordBefore(int endIdx)
		{
			int checkIdx = endIdx - 1;
			while ((checkIdx >= 0) && ((mData.mText[checkIdx].mChar.IsWhiteSpace) || ((SourceElementType)mData.mText[checkIdx].mDisplayTypeId == .Comment)))
				checkIdx--;

			if (checkIdx < 2)
				return false;
			if ((mData.mText[checkIdx - 2].mChar != 'a') || (mData.mText[checkIdx - 1].mChar != 's') || (mData.mText[checkIdx].mChar != 'm'))
				return false;

			// A method or a variable could also be named 'asm'. When this was just typed then it may not be classified yet
			let elementType = (SourceElementType)mData.mText[checkIdx].mDisplayTypeId;
			if ((elementType != .Keyword) && (elementType != .Normal))
				return false;
			if (checkIdx == 2)
				return true;
			char8 prevC = mData.mText[checkIdx - 3].mChar;
			return (!prevC.IsLetterOrDigit) && (prevC != '_') && (prevC != '.') && (prevC != '@');
		}

		/// Checks whether the '{' at the given position opens the body of an inline assembly statement
		bool IsInlineAsmBlockStart(int blockStartIdx)
		{
			int parenDepth = 0;
			for (int checkIdx = blockStartIdx - 1; checkIdx >= 0; checkIdx--)
			{
				char8 c = mData.mText[checkIdx].mChar;
				let elementType = (SourceElementType)mData.mText[checkIdx].mDisplayTypeId;
				if ((c.IsWhiteSpace) || (elementType == .Comment) || (elementType == .Literal))
					continue;

				if (c == ')')
				{
					parenDepth++;
				}
				else if (c == '(')
				{
					parenDepth--;
					if (parenDepth <= 0)
						return (parenDepth == 0) && (IsInlineAsmKeywordBefore(checkIdx));
				}
				else if (parenDepth == 0)
					return IsInlineAsmKeywordBefore(checkIdx + 1);
				else if ((c == ';') || (c == '{') || (c == '}'))
					return false;
			}
			return false;
		}

		/// Checks whether the given position is within the parentheses or the body of an inline assembly statement
		bool IsInInlineAsm(int textPos)
		{
			int parenDepth = 0;
			for (int checkIdx = textPos - 1; checkIdx >= 0; checkIdx--)
			{
				char8 c = mData.mText[checkIdx].mChar;
				let elementType = (SourceElementType)mData.mText[checkIdx].mDisplayTypeId;
				if ((elementType == .Comment) || (elementType == .Literal))
					continue;

				switch (c)
				{
				case ')':
					parenDepth++;
				case '(':
					if (parenDepth > 0)
						parenDepth--;
					else if (IsInlineAsmKeywordBefore(checkIdx))
						return true;
				case '{':
					return IsInlineAsmBlockStart(checkIdx);
				case '}':
					return false;
				}
			}
			return false;
		}

		bool IsInTypeDef(int line)
''')
r('''			if (foundBlockStartIdx == -1)
				return 0;

			int endingPos = lineEnd;
''','''			if (foundBlockStartIdx == -1)
				return 0;

			if (IsInlineAsmBlockStart(foundBlockStartIdx))
			{
				// Every line is a complete instruction or label
				int asmSpaceCount = blockOpenSpaceCount + gApp.mSettings.mEditorSettings.mTabSize;
				if ((!curLineStr.IsEmpty) && (!ignoreLineText) && (!force))
					asmSpaceCount = Math.Max(asmSpaceCount, GetTabbedSpaceCount(curLineStr));
				return asmSpaceCount;
			}

			int endingPos = lineEnd;
''')
r('''				if (keyChar == '\\x7F') /* Ctrl+Backspace */
					doAutocomplete = false;
''','''				if (keyChar == '\\x7F') /* Ctrl+Backspace */
					doAutocomplete = false;

				if ((doAutocomplete) && ((keyChar == '\\r') || (keyChar == '\\n')) &&
					(!mAutoComplete.HasInteracted) && (!mAutoComplete.mIsUserRequested) && (IsInInlineAsm(CurCursorTextPos)))
				{
					// Newlines end instructions, so only complete a name that was started but isn't finished
					String typedText = scope .();
					int insertStartIdx = mAutoComplete.mInsertStartIdx?.Value ?? CurCursorTextPos;
					if (insertStartIdx < CurCursorTextPos)
						ExtractString(insertStartIdx, CurCursorTextPos - insertStartIdx, typedText);
					typedText.Trim();
					if ((typedText.IsEmpty) || (typedText == mAutoComplete.GetInsertText(.. scope .())))
						doAutocomplete = false;
				}
''')
open(p,'wb').write(s.replace('\n','\r\n').encode('utf-8'))
