import re
p='E:/BeefLSP/Beef/IDEHelper/Compiler/BfInlineAsm.cpp'
s=open(p,'rb').read().decode().replace('\r\n','\n')
def r(a,b):
    global s
    assert s.count(a)==1,(s.count(a),a)
    s=s.replace(a,b)
r('''	"enclu", "encls", "enclv", "getsec", "eretu", "erets", "xbegin", "xabort",
''','''	"enclu", "encls", "enclv", "getsec", "eretu", "erets", "xbegin", "xabort", "skinit",
''')
r('''"tileloadconfig", "ldtilecfg",
''','''"ldtilecfg",
	// Repeat over a buffer without LLVM knowing about all of the registers which that updates
	"rdmsrlist", "wrmsrlist", "montmul", "xsha1", "xsha256", "xstore", "xstorerng", "xcryptcbc", "xcryptcfb", "xcryptctr", "xcryptecb",
	"xcryptofb",
''')
r('''			mContext->setObjectFileInfo(mObjectFileInfo.get());
''','''			mContext->setObjectFileInfo(mObjectFileInfo.get());
			// The default handler prints to stderr
			mContext->setDiagnosticHandler([this](const llvm::SMDiagnostic& diag, bool isInlineAsm, const llvm::SourceMgr& sourceMgr,
				std::vector<const llvm::MDNode*>& locInfos)
				{
					DiagHandler(diag, this);
				});
''')
# registers
r('''			std::string name;
			llvm::raw_string_ostream nameStream(name);
			mLLVMState->mInstPrinter->printRegName(nameStream, reg);
			nameStream.flush();

			auto asmReg = mRegisters.Alloc();
			asmReg->mName = FromStringRef(name);
''','''			// These can't be written in the source, and a name such as 'flags' must be free to refer to something else
			bool isStatus = (regClass == BfAsmRegClass_Flags) || (regClass == BfAsmRegClass_Status);

			std::string name;
			if (isStatus)
			{
				name = registerInfo->getName(reg);
			}
			else
			{
				llvm::raw_string_ostream nameStream(name);
				mLLVMState->mInstPrinter->printRegName(nameStream, reg);
				nameStream.flush();
			}

			auto asmReg = mRegisters.Alloc();
			asmReg->mName = FromStringRef(name);
''')
r('''			mRegisterMap[asmReg->mName] = asmReg;
''','''			if (!isStatus)
				mRegisterMap[asmReg->mName] = asmReg;
''')
r('''	for (int i = 0; i < (int)mnemonic.length(); i++)
	{
		char c = mnemonic[i];
		if (!(((c >= 'a') && (c <= 'z')) || ((c >= '0') && (c <= '9') && (i > 0))))
			return false;
	}

	AutoCrit''','''	if (!IsWord(mnemonic))
		return false;

	AutoCrit''')
r('''		if ((mnemonic.IsEmpty()) || (BfAsmIsPrefixName(mnemonic)) || (BfAsmIsSegmentName(mnemonic)))
			continue;

		bool isValid = true;
		for (int i = 0; i < (int)mnemonic.length(); i++)
		{
			char c = mnemonic[i];
			if (!(((c >= 'a') && (c <= 'z')) || ((c >= '0') && (c <= '9') && (i > 0)) || ((c == '_') && (i > 0))))
				isValid = false;
		}
		if (!isValid)
			continue;
''','''		if ((!IsWord(mnemonic)) || (BfAsmIsPrefixName(mnemonic)) || (BfAsmIsSegmentName(mnemonic)))
			continue;
''')
r('''	if ((mnemonic.IsEmpty()) || (BfAsmIsPrefixName(mnemonic)) || (BfAsmIsSegmentName(mnemonic)))
		return false;
''','''	if ((BfAsmIsPrefixName(mnemonic)) || (BfAsmIsSegmentName(mnemonic)))
		return false;
''')
r('''static llvm::StringRef ToStringRef(''','''// Whether a lower case string can be a mnemonic
static bool IsWord(const StringImpl& str)
{
	for (int i = 0; i < (int)str.length(); i++)
	{
		char c = str[i];
		if (!(((c >= 'a') && (c <= 'z')) || ((i > 0) && (((c >= '0') && (c <= '9')) || (c == '_')))))
			return false;
	}
	return !str.IsEmpty();
}

static llvm::StringRef ToStringRef(''')
# corrections
r('''			_AddRegisterByName(outInfo.mImplicitDefs, countReg);
			_AddRegisterByName(outInfo.mImplicitUses, countReg);
		}
	}
''','''			_AddRegisterByName(outInfo.mImplicitDefs, countReg);
			_AddRegisterByName(outInfo.mImplicitUses, countReg);
		}
	}

	llvm::StringRef opcodeName = mLLVMState->mInstrInfo->getName(inst.getOpcode());
	if (opcodeName.starts_with("LOOP"))
	{
		_AddRegisterByName(outInfo.mImplicitDefs, countReg);
		_AddRegisterByName(outInfo.mImplicitUses, countReg);
		if (opcodeName != "LOOP")
			_AddStatus(outInfo.mStatusUses, BfAsmStatusFlags_EFlags);
	}

	const char* stackReg = (mMachineType == BfMachineType_x64) ? "rsp" : "esp";
	const char* frameReg = (mMachineType == BfMachineType_x64) ? "rbp" : "ebp";
	if (opcodeName == "ENTER")
	{
		_AddRegisterByName(outInfo.mImplicitDefs, stackReg);
		_AddRegisterByName(outInfo.mImplicitDefs, frameReg);
		_AddRegisterByName(outInfo.mImplicitUses, stackReg);
		_AddRegisterByName(outInfo.mImplicitUses, frameReg);
		outInfo.mMayLoad = true;
		outInfo.mMayStore = true;
	}

	for (int segIdx = 0; gBfAsmSegmentNames[segIdx] != NULL; segIdx++)
	{
		const char* segName = gBfAsmSegmentNames[segIdx];
		llvm::StringRef checkName = opcodeName;
		if ((checkName.consume_front("PUSH")) && (checkName.consume_front_insensitive(segName)))
		{
			_AddRegisterByName(outInfo.mImplicitDefs, stackReg);
			_AddRegisterByName(outInfo.mImplicitUses, stackReg);
			_AddRegisterByName(outInfo.mImplicitUses, segName);
			outInfo.mMayStore = true;
		}
		else if ((checkName.consume_front("POP")) && (checkName.consume_front_insensitive(segName)))
		{
			_AddRegisterByName(outInfo.mImplicitDefs, stackReg);
			_AddRegisterByName(outInfo.mImplicitUses, stackReg);
			_AddRegisterByName(outInfo.mImplicitDefs, segName);
			outInfo.mMayLoad = true;
		}
		else if ((checkName.consume_front("L")) && (checkName.consume_front_insensitive(segName)) && (checkName.ends_with("rm")))
		{
			// Loads a far pointer
			_AddRegisterByName(outInfo.mImplicitDefs, segName);
			outInfo.mMayLoad = true;
		}
	}

	// Many instructions with unmodeled side effects (including the string instructions) don't specify how they access memory
	if ((hasMemOperand) && (!outInfo.mMayLoad) && (!outInfo.mMayStore) && (instrDesc.hasUnmodeledSideEffects()))
	{
		outInfo.mMayLoad = true;
		outInfo.mMayStore = true;
	}

	if ((opcodeName.starts_with("FARJMP")) || (opcodeName.starts_with("JMPABS")))
	{
		outInfo.mIsBranch = true;
		outInfo.mIsIndirectBranch = true;
	}
''')
# error lines
i=s.index('	for (auto& section : reader.mSections)\n	{\n		if (((section.mType == ELF_SHT_REL)')
j=s.index('	if (outLineOffsets != NULL)\n	{\n		outLineOffsets->Resize(lineCount);')
k=s.index('	return true;\n}',j)
body=s[i:j]
s=s[:i]+'''	Array<int> lineOffsets;
	lineOffsets.Resize(lineCount);
	reader.ForEachSymbol([&](const char* name, uint64 value)
		{
			int prefixLen = (int)strlen(linePrefix);
			if (strncmp(name, linePrefix, prefixLen) != 0)
				return;
			int lineIdx = atoi(name + prefixLen);
			if ((lineIdx >= 0) && (lineIdx < lineCount))
				lineOffsets[lineIdx] = (int)value;
		});

'''+body.replace('''				outError = StrFormat("Undefined label '%s'", symbolName.c_str());
''','''				outError = StrFormat("Undefined label '%s'", symbolName.c_str());

			if (outErrorLine != NULL)
			{
				// The last line that starts at or before the address that needs to be relocated
				int64 relocationOffset = (int64)reader.GetRelocationOffset(section);
				for (int lineIdx = 0; lineIdx < lineCount; lineIdx++)
				{
					if (lineOffsets[lineIdx] <= relocationOffset)
						*outErrorLine = lineIdx;
				}
			}
''')+'''	if (outLineOffsets != NULL)
		*outLineOffsets = lineOffsets;
'''+s[k:]
r('''		// Returns an empty string for section-relative relocations
''','''		uint64 GetRelocationOffset(const Section& relocations)
		{
			return mIs64Bit ? Read<uint64>(relocations.mOffset) : Read<uint32>(relocations.mOffset);
		}

		// Returns an empty string for section-relative relocations
''')
open(p,'wb').write(s.replace('\n','\r\n').encode())
p='E:/BeefLSP/Beef/IDEHelper/Compiler/BfInlineAsm.h'
s=open(p,'rb').read().decode().replace('\r\n','\n')
r('''	BfAsmRegClass_Flags, // eflags
	BfAsmRegClass_Status // mxcsr, fpsw, fpcw
''','''	// These don't have a name in the source, so FindRegister doesn't return them
	BfAsmRegClass_Flags, // eflags
	BfAsmRegClass_Status // mxcsr, fpsw, fpcw
''')
open(p,'wb').write(s.replace('\n','\r\n').encode())
