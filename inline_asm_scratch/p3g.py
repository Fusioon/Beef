exec(open(__file__.replace('p3g.py','rw.py')).read())
rw('Compiler/BfIRCodeGen.cpp',[('''BfIRCodeGen::BfIRCodeGen()
''','''// Without this, LLVM prints the errors for inline assembly and then exits the process. Everything else keeps the default behavior.
class InlineAsmDiagnosticHandler : public llvm::DiagnosticHandler
{
public:
	BfIRCodeGen* mIRCodeGen;

public:
	InlineAsmDiagnosticHandler(BfIRCodeGen* irCodeGen)
	{
		mIRCodeGen = irCodeGen;
	}

	virtual bool handleDiagnostics(const llvm::DiagnosticInfo& diagInfo) override
	{
		return mIRCodeGen->HandleInlineAsmDiagnostic(diagInfo);
	}
};

BfIRCodeGen::BfIRCodeGen()
''')])
