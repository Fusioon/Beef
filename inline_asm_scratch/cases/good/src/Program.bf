using System;
namespace good;

class Program
{
	struct Foo { public int32 mFoo; public int32 mBar; }
	static int sAfter = 1;

	static int Test()
	{
		int a = 1; int b = 2; int result = 0; int* p = &a; int32 counter = 0;
		asm (in rcx = a, in b, out rax = result, inout p, clobbers(r10, r11))
		{
			mov rax, rcx
			add rax, b
			add rax, qword ptr [p + rdx*8 + offsetof(Foo, mBar)]
		loopTop:
			dec rcx; jnz loopTop
			lock xadd dword ptr [counter], eax
			mov rdx, gs:[0x30]
			mov rdx, qword ptr fs:[rcx - 8 + rdx*4] // comment
			/* block
			   comment */ nop
			rep movsb
			in al, dx
			out dx, al
			and rax, 0xFF
			or rax, 1; xor rax, rax;
			not rax
			.byte 0x90, 0x90
			_emit 0x90
			int 3
			mov rax, (a + b) * 2
			fld st(1)
			lea rax, [rcx]
			foo: bar: nop
			end:
		}
		asm { nop }
		asm
		{
		}
		asm () { cpuid }
		asm {}
		asm { mov eax, 1; ret }
		asm (
			in rcx = a,
			out rax = result
		)
		{
			mov eax, 5
			#if DEBUG
			nop
			#endif
		}
		int after = result + b;
		if (after == 3) { after++; }
		return after;
	}

	public static int Main()
	{
		Test();
		return 0;
	}
}
