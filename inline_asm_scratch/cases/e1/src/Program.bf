using System;
namespace e1;

class Program
{
	struct Foo { public int32 mFoo; public int32 mBar; }
	static int sAfter = 1;

	static int Test()
	{
		asm { mov rax, [rcx + 8
			nop
			add rax, 1 }
		int x = 1;
		return x;
	}
	static int Test2() { int unusedSym = zork; return 1; }

	public static int Main()
	{
		Test();
		return 0;
	}
}
