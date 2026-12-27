from rw import rw
rw('Compiler/BfInlineAsmEvaluator.cpp', [
('''	String GetInstructionInfo(const Instruction& inst);
''','''	String GetInstructionInfo(Instruction& inst);
'''),
('''String BfInlineAsmEvaluator::GetInstructionInfo(const Instruction& inst)
''','''String BfInlineAsmEvaluator::GetInstructionInfo(Instruction& inst)
''')])
