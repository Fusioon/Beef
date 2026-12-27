using System;
namespace e3;

class Program
{
	struct Foo { public int32 mFoo; public int32 mBar; }
	static int sAfter = 1;

	static int Test()
	{
		asm
		{
			mov rax, 1
		int x = 1;
		return x;
	}

	public static int Main()
	{
		Test();
		return 0;
	}
}
