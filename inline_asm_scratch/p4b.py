exec(open(__file__.replace('p4b.py','rw.py')).read())
rw('Compiler/BfIRCodeGen.cpp',[('''	bool usesStackC = usesStack; { const char* e = getenv("BFASM_STACK"); if (e) { if (!(atoi(e) & 1)) usesStackC = false; if (!(atoi(e) & 2)) usesStack = false; } }
	if (usesStackC)
''','''	if (usesStack)
''')])
