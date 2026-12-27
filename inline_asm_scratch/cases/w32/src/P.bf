using System;
namespace w32;
class Program
{
	int32 mA = 5;
	[NoInline] public int32 Sum(int32 a, ref int32 b)
	{
		int32 r = 0;
		asm (in a, in ecx = 7, out r, clobbers(ebx, esi))
		{
			mov ebx, 1
			mov esi, 2
			mov r, a
			add r, ecx
			add r, mA
			add b, 3
			add r, b
		}
		return r;
	}
#if BF_64_BIT
	[NoInline] public static uint8 High(uint8* p, ref uint8 q)
	{
		uint8 r = 0;
		asm (clobbers(rax))
		{
			mov ah, *p
			mov al, 0
			add ah, q
			mov r, ah
		}
		return r;
	}
#endif
#if BF_64_BIT
	[NoInline] public static int GetIt(int a) => a * 2;
	[NoInline] public int Step(int a, ref int32 b)
	{
		int r = 0;
		int keep = a + 1000;
		function int(int) func = => GetIt;
		int res = 0;
		asm (in a, inout r, out res, in func, clobbers(callersaved))
		{
			mov rcx, a
			sub rsp, 32
			call func
			add rsp, 32
			mov res, rax
			mov r9, 77
			mov r10, 78
			mov r11, 79
			mov rdx, 80
			mov rcx, 81
			mov r8, 82

		done:
			add r, res
			add b, 3
			add mA, 1
		}
		int after = r + keep;
		return after + res;
	}
#endif

	public static int Main()
	{
#if BF_64_BIT
		int32 bb = 1;
		if (scope Program().Step(4, ref bb) != 1020) return 3;
#endif
		int32 b = 10;
		let r = scope Program().Sum(1, ref b);
		uint8 x = 40, y = 2;
#if BF_64_BIT
		if (High(&x, ref y) != 42) return 2;
#endif
		return ((r == 26) && (b == 13)) ? 0 : 1;
	}
}
