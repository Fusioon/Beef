import shutil,os,re
S=r'C:\Users\USERNAME\AppData\Local\Temp\claude\s\380795802415\scratchpad\idebuild'
R=r'E:\BeefLSP\Beef'
for d in ['src','Resources']:
    shutil.copytree(R+'\\IDE\\'+d,S+'\\'+d,dirs_exist_ok=True)
s=open(R+r'\IDE\BeefSpace.toml',newline='').read().replace('"../','"E:/BeefLSP/Beef/')
i=s.index('[Configs.Debug.Win32]'); a=s.index('[Configs.Debug_NoDeps.Win64]'); b=s.index('[Configs.Debug_NoDeps.Linux64]')
open(S+r'\BeefSpace.toml','w',newline='').write(s[:i]+s[a:b])
p=open(R+r'\IDE\BeefProj.toml',newline='').read()
a=p.index('[Configs.Debug.Win32]'); c=p.index('[Configs.Debug.Win64]'); d=p.index('[Configs.Debug.Linux64]')
blk=p[c:d].replace('$(ProjectDir)/dist','E:/BeefLSP/Beef/IDE/dist').replace('BeefIDE_d','BeefIDE_asm_d')
open(S+r'\BeefProj.toml','w',newline='').write(p[:a]+blk)
print(blk)
p=S+r'\src\ScriptManager.bf'
s=open(p,'rb').read().decode().replace('\r\n','\n')
a='''		[IDECommand]
		public void DeleteText()
'''
assert s.count(a)==1
s=s.replace(a,'''		[IDECommand]
		public void TypeText(String text, bool slow)
		{
			var textPanel = GetActiveTextPanel();
			if (textPanel == null)
				return;
			var curCmd = ScriptManager.sActiveManager.mCurCmd;
			var ewc = textPanel.EditWidget.mEditWidgetContent;
			if ((slow) && ((gApp.mBfResolveCompiler.IsPerformingBackgroundOperation()) || (curCmd.mExecIdx % 8 != 0)))
			{
				curCmd.mHandled = false;
				return;
			}
			char8 c = text[curCmd.mIntParam++];
			if (c == '\\n')
				c = '\\r';
			ewc.mWidgetWindow.SetForeground();
			textPanel.EditWidget.SetFocus();
			if (c == '\\b')
				ewc.KeyDown(.Backspace, false);
			else
				ewc.KeyChar(c);
			if (curCmd.mIntParam < text.Length)
				curCmd.mHandled = false;
		}

		[IDECommand]
		public void DumpText(String path, String header)
		{
			var textPanel = GetActiveTextPanel();
			if (textPanel == null)
				return;
			var ewc = textPanel.EditWidget.mEditWidgetContent;
			String str = scope .();
			ewc.ExtractString(0, ewc.mData.mTextLength, str);
			str.Insert(ewc.CursorTextPos, "|");
			str.Insert(0, scope $"==== {header}\\n");
			var sewc = ewc as SourceEditWidgetContent;
			str.Append("\\n---- colours ");
			for (int i < ewc.mData.mTextLength)
				str.AppendF("{:X}", ewc.mData.mText[i].mDisplayTypeId % 16);
			if (sewc?.mAutoComplete?.mAutoCompleteListWidget != null)
			{
				var list = sewc.mAutoComplete.mAutoCompleteListWidget;
				str.AppendF("\\n---- list {} sel {}: ", list.mEntryList.Count, list.mSelectIdx);
				for (var entry in list.mEntryList)
				{
					if (@entry.Index > 12)
						break;
					str.AppendF("{} ", entry.mEntryDisplay);
				}
				str.AppendF("\\n---- doc {}", list.mEntryList[Math.Max(list.mSelectIdx, 0)].mDocumentation ?? "none");
			}
			str.Append("\\n");
			File.WriteAllText(path, str, true).IgnoreError();
		}

'''+a)
open(p,'wb').write(s.replace('\n','\r\n').encode())
