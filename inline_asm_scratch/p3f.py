exec(open(__file__.replace('p3f.py','rw.py')).read())
p='E:/BeefLSP/Beef/IDEHelper/Compiler/BfInlineAsmEvaluator.cpp'
s=open(p,'rb').read().decode()
import re
s=re.sub(r'MakeLower\((\w+)\);',r'\1 = ToLower(\1);',s)
s=s.replace('#include "BfParser.h"\r\n','#include "BfParser.h"\r\n#include "CeMachine.h"\r\n')
open(p,'wb').write(s.encode())
rw('Compiler/BfIRCodeGen.cpp',[('''#include "llvm/IR/DiagnosticPrinter.h"
''','''#include "llvm/IR/DiagnosticHandler.h"
'''),('''	mLLVMContext->setDiagnosticHandlerCallBack([](const llvm::DiagnosticInfo* diagInfo, void* context)
		{
			((BfIRCodeGen*)context)->HandleDiagnostic(*diagInfo);
		}, this);
''','''	mLLVMContext->setDiagnosticHandler(std::make_unique<InlineAsmDiagnosticHandler>(this));
'''),('''void BfIRCodeGen::HandleDiagnostic(const llvm::DiagnosticInfo& diagInfo)
{
	auto severity = diagInfo.getSeverity();
	if ((severity != llvm::DS_Error) && (severity != llvm::DS_Warning))
		return;

	std::string diagStr;
	uint64 locCookie = 0;
	bool isInlineAsm = false;
	if''','''bool BfIRCodeGen::HandleInlineAsmDiagnostic(const llvm::DiagnosticInfo& diagInfo)
{
	std::string diagStr;
	uint64 locCookie = 0;
	if'''),('''		diagStr = asmDiagInfo.getMsgStr().str();
		isInlineAsm = true;
''','''		diagStr = asmDiagInfo.getMsgStr().str();
'''),('''		if (srcDiagInfo.isInlineAsmDiag())
		{
			locCookie = srcDiagInfo.getLocCookie();
			diagStr = srcDiagInfo.getSMDiag().getMessage().str();
			auto lineStr = srcDiagInfo.getSMDiag().getLineContents().trim();
			if (!lineStr.empty())
				diagStr += " in '" + lineStr.str() + "'";
			isInlineAsm = true;
		}
	}

	if (!isInlineAsm)
	{
		llvm::raw_string_ostream diagStream(diagStr);
		llvm::DiagnosticPrinterRawOStream diagPrinter(diagStream);
		diagInfo.print(diagPrinter);
		diagStream.flush();
	}

	if (severity == llvm::DS_Warning)
	{
		llvm::errs() << "warning: " << diagStr << "\\n";
		return;
	}

	String errorMsg = isInlineAsm ? "Inline assembly error: " : "";
	errorMsg += diagStr.c_str();
''','''		if (!srcDiagInfo.isInlineAsmDiag())
			return false;
		locCookie = srcDiagInfo.getLocCookie();
		diagStr = srcDiagInfo.getSMDiag().getMessage().str();
		auto lineStr = srcDiagInfo.getSMDiag().getLineContents().trim();
		if (!lineStr.empty())
			diagStr += " in '" + lineStr.str() + "'";
	}
	else
		return false;

	if (diagInfo.getSeverity() != llvm::DS_Error)
		return true;

	String errorMsg = "Inline assembly error: ";
	errorMsg += diagStr.c_str();
'''),('''		mErrorMsg += "\\n";
	mErrorMsg += errorMsg;
}
''','''		mErrorMsg += "\\n";
	mErrorMsg += errorMsg;
	return true;
}
'''),])
rw('Compiler/BfIRCodeGen.h',[('	void HandleDiagnostic(','	bool HandleInlineAsmDiagnostic(')])
