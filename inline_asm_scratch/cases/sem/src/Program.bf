using System;
namespace sem;

class Program
{
	struct Foo { public int32 mFoo; public int32 mBar; }
	static int sAfter = 1;

	static int Test()
	{
		asm
		{
			frobnicate rax, 1
			mov eax, rcx
			mov eax
			lock bogus eax
			vaddps ymm0, ymm1, xmm2
			vaddps ymm0, ymm1, ymm2
			mov zork, 5
		}
		return 0;
	}

	public static int Main()
	{
		Test();
		return 0;
	}
}
