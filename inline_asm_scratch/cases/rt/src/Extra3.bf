#if BF_TEST_INLINE_ASM
using System;
namespace Extra;
class E3
{
	[ThreadStatic] static int sTls;
	[Test] static void TTls() { sTls = 5; int r = 0; asm { add sTls, 2
		mov rax, sTls
		mov r, rax }
		Test.Assert((sTls == 7) && (r == 7)); }
}
#endif
