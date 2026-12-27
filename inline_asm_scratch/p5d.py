from rw import rw
import re
P='/e/BeefLSP/Beef/IDEHelper/Compiler/BfInlineAsmEvaluator.cpp'
P='E:/BeefLSP/Beef/IDEHelper/Compiler/BfInlineAsmEvaluator.cpp'
s=open(P,newline='').read().replace('\r\n','\n')
a=s.index("		// The address of a 'ref' gets loaded by every mention\n"); b=s.index("		auto addr = memory.mResult.mValue;\n		if (!addr.IsFake())\n		{\n")
old=s[a:b]
rw('Compiler/BfInlineAsmEvaluator.cpp',[(old,""),
("""		// Every operand can need a register for its address, so use the same operand when the same variable is mentioned multiple times
		if (!memory.mResult.IsAddr())
		{
			if (memory.mExprEvaluator->mResultLocalVarField == 0)
""","""		// Every operand can need a register for its address, so use the same operand when the same variable is mentioned multiple times.
		//  The addresses can be different values here, because the pointer of a 'ref' or 'this' gets loaded for every mention.
		if (memory.IsSimpleVariable())
		{
			for (int checkIdx = 0; checkIdx < memoryIdx; checkIdx++)
			{
				auto& checkMemory = mMemory[checkIdx];
				if ((checkMemory.mOperandIdx != -1) && (checkMemory.IsSimpleVariable()) &&
					(checkMemory.mExprEvaluator->mResultLocalVar == memory.mExprEvaluator->mResultLocalVar) &&
					(checkMemory.mExprEvaluator->mResultLocalVarField == memory.mExprEvaluator->mResultLocalVarField) &&
					(checkMemory.mExprEvaluator->mResultFieldInstance == memory.mExprEvaluator->mResultFieldInstance) &&
					(checkMemory.mExpression->ToStringView() == memory.mExpression->ToStringView()))
				{
					auto& checkOperand = mInlineAsm.mOperands[checkMemory.mOperandIdx];
					checkOperand.mFlags = (BfIRInlineAsmOperandFlags)(checkOperand.mFlags | flags);
					memory.mOperandIdx = checkMemory.mOperandIdx;
					return;
				}
			}
		}

		if (!memory.mResult.IsAddr())
		{
			if ((memory.mExprEvaluator->mResultLocalVarField == 0) && (memory.mExprEvaluator->mResultFieldInstance == NULL))
"""),
("""		BfLocalVariable* mTempLocal; // The value of this local (without a field) needed to be copied for getting an address
""","""		BfLocalVariable* mTempLocal; // The value of this local (without a field) needed to be copied for getting an address

		// Just the name of a local, or of a field of 'this'
		bool IsSimpleVariable()
		{
			return (mExprEvaluator->mResultLocalVar != NULL) && (BfNodeIsExact<BfIdentifierNode>(mExpression));
		}
""")])
