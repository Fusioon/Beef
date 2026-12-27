exec(open(__file__.replace('p4c.py','rw.py')).read())
rw('Compiler/BfInlineAsmEvaluator.cpp',[('''			auto target = GetBareIdentifier(initializerExpr->mTarget);
			if ((target != NULL) && (mAsmTarget->FindRegister(target->ToStringView()) != NULL))
''','''			// The target gets parsed as a type
			if ((initializerExpr->mTarget != NULL) && (mAsmTarget->FindRegister(initializerExpr->mTarget->ToStringView()) != NULL))
''')])
