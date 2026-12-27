using System;
namespace e2;

class Program
{
	struct Foo { public int32 mFoo; public int32 mBar; }
	static int sAfter = 1;

	static int Test()
	{
		asm
		{
			mov rax,
			add rax, , 1
			mov , rax
			mov rax rcx
			mov dword [rax], 1
			mov rax, []
			mov rax, [rcx +]
			mov rax, [rcx*8*2]
			123
			, foo
			lock
			mov rax, )
			mov rax, 5 5
			mov rax, gs:
			asm { nop }
			{ nop }
			nop
		}
		return 0;
	}
	static int Test2() { return 1 }

	public static int Main()
	{
		Test();
		return 0;
	}
}
