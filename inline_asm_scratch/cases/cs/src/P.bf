using System;
namespace cs;
class Program
{
	[NoInline] public static void List() { asm (clobbers(callersaved)) { nop } }
	[NoInline] public static int Leaf(int a, int b)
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
	public static int Main() { List(); Leaf(1, 2); return 0; }
}
