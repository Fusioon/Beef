using System;
namespace IDETest
{
	struct Foo { public int32 a, b; public const int cNum = 4; }
	class Program
	{
		static void Main() {}

		static void M0(int value)
		{
			int local = 0;
			//T0
		}

		static void M1(int value)
		{
			int local = 0;
			//T1
		}

		static void M2(int value)
		{
			int local = 0;
			//T2
		}

		static void M3(int value)
		{
			int local = 0;
			//T3
		}

		static void M4(int value)
		{
			int local = 0;
			//T4
		}

		static void M5(int value)
		{
			int local = 0;
			//T5
		}
	}
}
