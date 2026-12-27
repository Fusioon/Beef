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
def show(a,b=''):
    e,r,u=complete(w(a,b)); from collections import Counter
    print(repr(a)[:90],'rng=%r unc=%s n=%d'%(r,u,len(e)),dict(Counter(t for t,d in e.values())))
    return e
if __name__!="__main__": raise SystemExit
t0=time.time()
H='asm (in value, out r = local, in rcx = value) { '
for a in ['asm { | }','asm {\n|\n}','asm { mo| }','asm { l1: | \n }','asm { lock | }','asm { rep mo| }','asm { nop; | }',H+'mov | }',H+'mov rax, | }',H+'mov rax, va| }',H+'mov rax, [| }',H+'mov rax, [| ] }',H+'mov rax, [value + |] }','asm (|','asm (|)','asm (in |','asm (in va|','asm (in rcx = |','asm (in rcx = |) {}','asm (in value, |) {}','asm (clobbers(|','asm (clobbers(rax, |)) {}','asm { a: nop\n jmp | \n b: nop }','asm { a: nop\n jmp b| \n b: nop }','asm { mov eax, dword | }','asm { mov eax, dword ptr | }','asm { mov rax, gs:| }','asm { mov eax, foo.| }','asm { mov eax, Foo.| }','asm { mov eax, offsetof(Foo, |) }','asm { mov eax, offsetof(Foo, a|) }','asm { mov eax, [rcx + offsetof(Foo, |)] }','asm { mov eax, [rcx + Foo.|] }','asm { mov eax, // |\n }','asm { bswap | }','asm { bswap rax, | }','asm { addps xmm0, | }','asm { shl rax, | }','asm { .by| }','asm { mov rax | }','asm { mov eax, sizeof(Fo|) }']:
    e=show(a)
    if len(e)<30: print('    ',list(e.items())[:14])
print(time.time()-t0)
