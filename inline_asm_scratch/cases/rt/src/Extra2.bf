#if BF_TEST_INLINE_ASM
using System;
namespace Extra;
class E2
{
	static int sN = 5;
	[NoInline]
	static int Dyn(int n)
	{
		Aligned al = default; al.v[1] = n;
		int x = n;
		int* p = scope int[n]*;
		p[n - 1] = 7;
		asm { push x
			mov rbx, 5
			mov rax, al.v[1]
			add x, rax
			pop al.v[2] }
		return x + al.v[2] + p[n - 1];
	}
	[Test] static void TDyn() { Test.Assert(Dyn(sN) == 10 + 5 + 7); }

	[NoInline]
	static int DynOut(int n)
	{
		Aligned al = default; al.v[1] = n;
		int x = n;
		int* p = scope int[n]*;
		p[n - 1] = 7;
		int r = 0; int s = 0;
		asm (in rbx = n, out s) { push x
			add rbx, 5
			mov rax, al.v[1]
			add x, rax
			mov s, rbx
			pop al.v[2] }
		asm (out rbx = r, in q = p[n - 1]) { mov rbx, q
			shl rbx, 1 }
		return x + al.v[2] + p[n - 1] + r * 1000 + s * 10000000;
	}
	[Test] static void TDynOut() { int v = DynOut(sN); Test.Assert(v == 100014022, scope $"got {v}"); }

	[NoInline]
	static int32 Cpu(int n)
	{
		Aligned al = default; al.v[1] = n;
		int* p = scope int[n]*;
		p[n - 1] = 7;
		int32 a = 0, b = 0, c = 0, d = 0;
		asm (in eax = 0) { cpuid
			mov a, eax
			mov b, ebx
			mov c, ecx
			mov d, edx }
		Test.Assert(a > 0);
		int32 b2 = 0;
		asm (in eax = 0, out ebx = b2) { cpuid }
		Test.Assert(b == b2);
		return (.)(al.v[1] + p[n - 1]);
	}
	[Test] static void TCpu() { Test.Assert(Cpu(sN) == 12); }
}
#endif
