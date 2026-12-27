using System;
namespace e4;

class Program
{
	struct Foo { public int32 mFoo; public int32 mBar; }
	static int sAfter = 1;

	static int Test()
	{
		int a = 1;
		asm (in rcx = a, out rax
		{
			mov rax, 1
		}
		int x = 1;
		return x;
	}
	static int Test2() { return 1 }

	public static int Main()
	{
		Test();
		return 0;
	}
}
