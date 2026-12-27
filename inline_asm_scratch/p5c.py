from rw import rw
rw('Compiler/BfInlineAsmEvaluator.cpp', [("""		auto addr = memory.mResult.mValue;
		if (!addr.IsFake())
		{
""","""		// The address of a 'ref' gets loaded by every mention
		if ((memory.mExprEvaluator->mResultLocalVar != NULL) && (memory.mExpression->GetTypeId() == BfIdentifierNode::TypeId))
		{
			for (int checkIdx = 0; checkIdx < memoryIdx; checkIdx++)
			{
				auto& checkMemory = mMemory[checkIdx];
				if ((checkMemory.mOperandIdx != -1) && (checkMemory.mExpression->GetTypeId() == BfIdentifierNode::TypeId) &&
					(checkMemory.mExprEvaluator->mResultLocalVar == memory.mExprEvaluator->mResultLocalVar) &&
					(checkMemory.mExprEvaluator->mResultLocalVarField == memory.mExprEvaluator->mResultLocalVarField))
				{
					auto& checkOperand = mInlineAsm.mOperands[checkMemory.mOperandIdx];
					checkOperand.mFlags = (BfIRInlineAsmOperandFlags)(checkOperand.mFlags | flags);
					memory.mOperandIdx = checkMemory.mOperandIdx;
					return;
				}
			}
		}

		auto addr = memory.mResult.mValue;
		if (!addr.IsFake())
		{
""")])
