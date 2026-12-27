using System;
namespace diag;
[Align(64)] struct Aligned { public int[8] v; }
class Holder { public int a, b; public Holder next; public int8 small; }
class Program
{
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

	public static void Main()
	{
		
		Console.WriteLine("res {}", Dyn(5));
	}
}
