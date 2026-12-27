from ide import *
W='''using System;
namespace P
{
	struct Foo { public int32 a; public int64 b; public const int32 cSize = 4; public static int32 sStat; public int M() => 1; }
	class Program
	{
		int32 mField;
		static int32 sCount;
		const int32 cConst = 8;
		public void Inst()
		{
			int64 self = 1;
			%s
		}
		public static void Test(int64 value, int32* ptrVal, ref int32 refVal)
		{
			int32 local = 1; Foo foo = default; float fl = 0; uint8 small = 0;
			%s
		}
		public static void Main() { }
	}
}
'''
w=lambda a,b='': W%(b,a)
setmain(w(''))
