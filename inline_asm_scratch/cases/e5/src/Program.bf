using System;
namespace e5;

class Program
{
	struct Foo { public int32 mFoo; public int32 mBar; }
	static int sAfter = 1;

	static int Test()
	{
		int a = 1;
		asm (in, foo rcx = a, clobbers, clobbers(), clobbers(r10 r11), clobbers(r10, in a b, , in rax =)
		{
			nop
		}
		asm (in rcx = a);
		asm nop;
		asm
		return 1;
	}
	static int Test2() { return 1 }

	public static int Main()
	{
		Test();
		return 0;
	}
}
