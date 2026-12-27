exec(open(__file__.replace('p3d.py','rw.py')).read())
new('Compiler/BfInlineAsmEvaluator.cpp',open(__file__.replace('p3d.py','eval.cpp')).read())
p='E:/BeefLSP/Beef/IDEHelper/Compiler/BfStmtEvaluator.cpp'
s=open(p,'rb').read().decode('utf8')
i=s.index('void BfModule::Visit(BfInlineAsmStatement* asmStmt)')
s=s[:i].rstrip()+'\r\n'
assert s.count('#include "BfInlineAsm.h"\r\n')==1
s=s.replace('#include "BfInlineAsm.h"\r\n','')
open(p,'wb').write(s.encode('utf8'))
for f in ['IDEHelper.vcxproj','IDEHelper.vcxproj.filters','CMakeLists.txt']:
    p='E:/BeefLSP/Beef/IDEHelper/'+f
    s=open(p,'rb').read().decode('utf8')
    import re
    print([l for l in s.splitlines() if 'BfInlineAsm' in l])
rw('Compiler/BfInlineAsm.cpp',[('''		outInfo.mOperands.Add(operandInfo);
	}

	return true;
''','''		outInfo.mOperands.Add(operandInfo);
	}

	// These access both their operand and the stack
	bool isPop = opcodeName.starts_with("POP");
	if ((isPop) || (opcodeName.starts_with("PUSH")) || (outInfo.mIsCall) || (outInfo.mIsBranch))
	{
		for (auto& operandInfo : outInfo.mOperands)
		{
			if (operandInfo.mKind != BfAsmOperandKind_Memory)
				continue;
			operandInfo.mIsRead = (!isPop) || (opcodeName.starts_with("POPCNT"));
			operandInfo.mIsWritten = (isPop) && (!opcodeName.starts_with("POPCNT"));
		}
	}

	return true;
''')])
