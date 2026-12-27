#if BF_TEST_INLINE_ASM
using System;
namespace Extra;
[Align(64)] struct Aligned { public int[8] v; }
class E
{
	static int sN = 5;
	[NoInline] static int Leaf(int a, int b)
	{
		int x = a; int y = b; int r = 0;
		asm { push x
			push y
			inc x
			pop rcx
			pop rax
			add rax, x
			sub rax, rcx
			mov r, rax }
		return r + x;
	}
	[Test] static void TLeaf() { Test.Assert(Leaf(sN, 3) == 5 + 6 - 3 + 6); }

	[NoInline] static int AlignedFn(int n)
	{
		Aligned al = default; al.v[1] = n;
		int x = n;
		asm { push x
			inc x
			mov rax, al.v[1]
			add x, rax
			pop al.v[2] }
		Test.Assert(((int)(void*)&al & 63) == 0);
		return x + al.v[2];
	}
	[Test] static void TAligned() { Test.Assert(AlignedFn(sN) == 16); }

	[NoInline] static int Dyn(int n)
	{
		Aligned al = default; al.v[1] = n;
		int x = n;
		int* p = scope int[n]*;
		p[n - 1] = 7;
		asm { push x
			inc x
			push x
			mov rax, al.v[1]
			add x, rax
			pop rcx
			pop al.v[2] }
		return x + al.v[2] + p[n - 1];
	}
	[Test] static void TDyn() { Test.Assert(Dyn(sN) == 11 + 5 + 7); }
}
#endif
