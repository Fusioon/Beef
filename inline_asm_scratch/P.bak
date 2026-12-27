using System;
namespace ce;
class Program
{
	static int WithAsm(int a)
	{
		int r = 0; int m = 5;
		asm (in a, out r) { mov r, a
			add r, m }
		return r;
	}
	static int WithBranch(int a)
	{
		if (a > 100)
			return WithAsm(a);
		return a;
	}
	[Comptime]
	static int CT(int a) { int r = 0; if (a > 100) asm (out r) { mov r, 5 } return r + a; }

	const int cOk = WithBranch(5);
	const int cOk2 = CT(5);
#if BADCE
	const int cBad = WithAsm(5);
	const int cBad2 = CT(500);
#endif

	public static int Main()
	{
		int x = 5; x += cOk;
#if BADCE
		const int y = WithBranch(500);
		int z = [ConstEval]WithAsm(3);
		x += y + z + cBad + cBad2;
#endif
		return WithAsm(x) + cOk2;
	}
}
