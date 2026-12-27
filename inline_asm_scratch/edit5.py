p='E:/BeefLSP/Beef/IDEHelper/Compiler/BfInlineAsm.cpp'
s=open(p,'rb').read().decode().replace('\r\n','\n')
s=s.replace('#include "llvm/Object/ObjectFile.h"\n','')
i=s.index('	auto _FailLLVM = [&]')
s=s[:i]+'''	ELFReader reader(objectData.data(), (int)objectData.size());
	if (!reader.mIsValid)
	{
		outError = "Unable to read the assembled code";
		return false;
	}

	for (auto& section : reader.mSections)
	{
		if (((section.mType == ELF_SHT_REL) || (section.mType == ELF_SHT_RELA)) && (section.mSize != 0))
		{
			String symbolName = reader.GetRelocationSymbolName(section);
			if (symbolName.IsEmpty())
				outError = "Absolute addresses aren't supported";
			else
				outError = StrFormat("Undefined label '%s'", symbolName.c_str());
			return false;
		}

		if (((section.mFlags & ELF_SHF_ALLOC) == 0) || (section.mSize == 0))
			continue;
		if (((section.mFlags & ELF_SHF_EXECINSTR) == 0) || (!outBytes.IsEmpty()))
		{
			outBytes.Clear();
			outError = "Only code is supported";
			return false;
		}
		outBytes.Insert(0, (const uint8*)reader.mData + section.mOffset, (intptr)section.mSize);
	}

	if (outLineOffsets != NULL)
	{
		outLineOffsets->Resize(lineCount);
		reader.ForEachSymbol([&](const char* name, uint64 value)
			{
				int prefixLen = (int)strlen(linePrefix);
				if (strncmp(name, linePrefix, prefixLen) != 0)
					return;
				int lineIdx = atoi(name + prefixLen);
				if ((lineIdx >= 0) && (lineIdx < lineCount))
					(*outLineOffsets)[lineIdx] = (int)value;
			});
	}

	return true;
}
'''
s=s.replace('''//////////////////////////////////////////////////////////////////////////

bool BfAsmTarget::Assemble(''','''//////////////////////////////////////////////////////////////////////////

// Our LLVM dependency package doesn't include the headers for reading object files, but we only need to get the code and the labels
//  out of the object that the assembler just created
#define ELF_SHT_SYMTAB 2
#define ELF_SHT_RELA 4
#define ELF_SHT_REL 9
#define ELF_SHT_NOBITS 8
#define ELF_SHF_ALLOC 2
#define ELF_SHF_EXECINSTR 4

namespace
{
	class ELFReader
	{
	public:
		struct Section
		{
			uint32 mType;
			uint64 mFlags;
			uint64 mOffset;
			uint64 mSize;
			uint32 mLink;
		};

		const char* mData;
		int mSize;
		bool mIsValid;
		bool mIs64Bit;
		Array<Section> mSections;

	public:
		ELFReader(const char* data, int size)
		{
			mData = data;
			mSize = size;
			mIsValid = false;
			if ((size < 0x34) || (memcmp(data, "\\x7F" "ELF", 4) != 0))
				return;
			mIs64Bit = data[4] == 2;

			uint64 sectionsOffset = mIs64Bit ? Read<uint64>(0x28) : Read<uint32>(0x20);
			int sectionSize = Read<uint16>(mIs64Bit ? 0x3A : 0x2E);
			int sectionCount = Read<uint16>(mIs64Bit ? 0x3C : 0x30);
			for (int sectionIdx = 0; sectionIdx < sectionCount; sectionIdx++)
			{
				uint64 offset = sectionsOffset + (uint64)sectionIdx * sectionSize;
				Section section;
				section.mType = Read<uint32>(offset + 4);
				section.mFlags = mIs64Bit ? Read<uint64>(offset + 8) : Read<uint32>(offset + 8);
				section.mOffset = mIs64Bit ? Read<uint64>(offset + 0x18) : Read<uint32>(offset + 0x10);
				section.mSize = mIs64Bit ? Read<uint64>(offset + 0x20) : Read<uint32>(offset + 0x14);
				section.mLink = Read<uint32>(offset + (mIs64Bit ? 0x28 : 0x18));
				if ((section.mType != ELF_SHT_NOBITS) &&
					((section.mOffset > (uint64)mSize) || (section.mSize > (uint64)mSize - section.mOffset)))
					return;
				mSections.Add(section);
			}
			mIsValid = true;
		}

		template <typename T>
		T Read(uint64 offset)
		{
			T value = 0;
			if (offset + sizeof(T) <= (uint64)mSize)
				memcpy(&value, mData + offset, sizeof(T));
			return value;
		}

		// Names are null-terminated by the string table
		const char* GetSymbolName(const Section& symbolTable, uint64 symbolOffset)
		{
			if (symbolTable.mLink >= (uint32)mSections.size())
				return "";
			auto& stringTable = mSections[symbolTable.mLink];
			uint32 nameOffset = Read<uint32>(symbolOffset);
			if (nameOffset >= stringTable.mSize)
				return "";
			return mData + stringTable.mOffset + nameOffset;
		}

		// Returns an empty string for section-relative relocations
		String GetRelocationSymbolName(const Section& relocations)
		{
			if (relocations.mLink >= (uint32)mSections.size())
				return "";
			auto& symbolTable = mSections[relocations.mLink];
			uint64 symbolIdx = mIs64Bit ? (Read<uint64>(relocations.mOffset + 8) >> 32) : (Read<uint32>(relocations.mOffset + 4) >> 8);
			return GetSymbolName(symbolTable, symbolTable.mOffset + symbolIdx * (mIs64Bit ? 24 : 16));
		}

		template <typename TFunc>
		void ForEachSymbol(const TFunc& func)
		{
			for (auto& section : mSections)
			{
				if (section.mType != ELF_SHT_SYMTAB)
					continue;
				int symbolSize = mIs64Bit ? 24 : 16;
				for (uint64 offset = section.mOffset; offset + symbolSize <= section.mOffset + section.mSize; offset += symbolSize)
					func(GetSymbolName(section, offset), mIs64Bit ? Read<uint64>(offset + 8) : Read<uint32>(offset + 4));
			}
		}
	};
}

bool BfAsmTarget::Assemble(''')
open(p,'wb').write(s.replace('\n','\r\n').encode())
