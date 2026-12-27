from rw import rw
rw('DebugManager.cpp', [
('''	//TODO:
	//::MessageBoxA(NULL, "Done", "Done", MB_OK);
''','''	//TODO:
	//::MessageBoxA(NULL, "Done", "Done", MB_OK);

	BfAsmTarget::Shutdown();
'''),
])
rw('Compiler/BfAutoComplete.h', [
('''public:
	class MethodMatchEntry
''','''public:
	// Which entries CheckIdentifier adds
	enum IdentifierKind
	{
		IdentifierKind_Any,
		IdentifierKind_InlineAsmOperand, // Anything that can be part of a constant or a variable
		IdentifierKind_InlineAsmBinding // Only values
	};

	class MethodMatchEntry
'''),
('''	bool mForceAllowNonStatic;
''','''	bool mForceAllowNonStatic;
	IdentifierKind mIdentifierKind;
'''),
('''	bool CheckDocumentation(AutoCompleteEntry* entry, BfCommentNode* documentation);
''','''	bool CheckDocumentation(AutoCompleteEntry* entry, BfCommentNode* documentation);
	void SetDocumentation(AutoCompleteEntry* entry, const StringImpl& documentation);
'''),
])
rw('Compiler/BfAutoComplete.cpp', [
('''	mForceAllowNonStatic = false;
	mMethodMatchInfo = NULL;
''','''	mForceAllowNonStatic = false;
	mIdentifierKind = IdentifierKind_Any;
	mMethodMatchInfo = NULL;
'''),
('''	AddTopLevelNamespaces(identifierNode);
	if (isUsingDirective)
		return; // Only do namespaces

	AddTopLevelTypes(identifierNode);
''','''	if (mIdentifierKind != IdentifierKind_InlineAsmBinding)
		AddTopLevelNamespaces(identifierNode);
	if (isUsingDirective)
		return; // Only do namespaces

	if (mIdentifierKind != IdentifierKind_InlineAsmBinding)
		AddTopLevelTypes(identifierNode);
'''),
('''	if (isInExpression)
	{
		const char* tokens [] =
''','''	if (mIdentifierKind != IdentifierKind_Any)
	{
		const char* tokens[] =
		{
			"alignof", "false", "offsetof", "sizeof", "strideof", "true"
		};

		if (mIdentifierKind == IdentifierKind_InlineAsmOperand)
		{
			for (int i = 0; i < sizeof(tokens) / sizeof(char*); i++)
				AddEntry(AutoCompleteEntry("token", tokens[i]), filter);
		}
	}
	else if (isInExpression)
	{
		const char* tokens [] =
'''),
('''void BfAutoComplete::CheckEmptyStart(''','''void BfAutoComplete::SetDocumentation(AutoCompleteEntry* entry, const StringImpl& documentation)
{
	if (entry != NULL)
		entry->mDocumentation = mAlloc.AllocString(documentation);
}

void BfAutoComplete::CheckEmptyStart('''),
])
rw('DebugManager.cpp', [('''#include "Compiler/BfDemangler.h"
''','''#include "Compiler/BfDemangler.h"
#include "Compiler/BfInlineAsm.h"
''')])
rw('Compiler/BfAutoComplete.cpp', [
('''	AddEntry(AutoCompleteEntry("token", "function"), filter);
	AddEntry(AutoCompleteEntry("token", "delegate"), filter);
	AddEntry(AutoCompleteEntry("token", "decltype"), filter);
''','''	if (mIdentifierKind == IdentifierKind_Any)
	{
		AddEntry(AutoCompleteEntry("token", "function"), filter);
		AddEntry(AutoCompleteEntry("token", "delegate"), filter);
		AddEntry(AutoCompleteEntry("token", "decltype"), filter);
	}
'''),
('''BfMethodDeclaration* methodDecl, const StringImpl& methodName, const StringImpl& filter)
{
	int wantPrefixCount = 0;
''','''BfMethodDeclaration* methodDecl, const StringImpl& methodName, const StringImpl& filter)
{
	// An 'asm' statement can't use the result of a call
	if ((mIdentifierKind != IdentifierKind_Any) && (mIsAutoComplete))
		return;

	int wantPrefixCount = 0;
'''),
])
