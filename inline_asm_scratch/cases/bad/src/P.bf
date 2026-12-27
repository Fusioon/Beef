using System;
namespace bad;
struct Big { public int a, b, c; }
class Program
{
	const int cVal = 5;
	static int Prop => 5;
	static int F(int x) => x;
	static void Infer(int a) { function int(int) fn = null;
		asm (in fn) { call fn }
		asm { syscall }
		asm { int 3 }
		asm { int3 }
		asm { .byte 0x90 }
		asm { _emit 0x90 }
		asm { sysenter }
		asm (clobbers(rcx, r11, rax)) { syscall }
		asm (clobbers()) { .byte 0x90 }
	}
	static void Leave(int a) {
		asm { ret }
		asm (clobbers()) { iretq }
		asm (in a) { jmp a }
		asm (in a, clobbers()) { jmp a }
		asm { jmp a }
		asm { jmp qword ptr [rax] }
		asm (clobbers()) { call fword ptr [rax] }
		asm { jmp 5 }
		asm { jmp nowhere }
		asm { jz nowhere }
		asm (clobbers()) { call 5 }
		asm { x: mov rax, x }
		asm { x: mov rax, [x] }
		asm (clobbers()) { x: call x }
	}
	static void Stack(int a) {
		asm { push rax }
		asm { push rax; pop cx }
		asm { sub rsp, 8 }
		asm { mov rsp, rax }
		asm { mov rbp, rax }
		asm { mov ebp, eax }
		asm { add esp, 8 }
		asm { pop rsp }
		asm { leave }
		asm { enter 8, 0 }
		asm { add rsp, rax }
		asm { push ax; pop bx; pushfq; popfq; push a; add rsp, 8 }
	}
	static void Bind(int32 a, Big big, float f, String str) {
		int32 o = 0; let ro = o; int o64 = 0;
		asm (in rax = a) { nop }
		asm (in xmm0 = a) { nop }
		asm (in eax = f) { nop }
		asm (in big) { nop }
		asm (in x = scope Big()) { nop }
		asm (in a, in a) { nop }
		asm (in eax = a, in eax = a) { nop }
		asm (in eax = a, in ax = (int16)a) { nop }
		asm (out eax = o, out eax = o) { nop }
		asm (in eax) { nop }
		asm (in rsp = o64) { nop }
		asm (in rbp = o64) { nop }
		asm (in ah = (uint8)1) { nop }
		asm (in ymm0 = f) { nop }
		asm (out eax = a + 1) { nop }
		asm (out ro) { nop }
		asm (out a) { nop }
		asm (out x = cVal) { nop }
		asm (inout x = F(1)) { nop }
		asm (out x = Prop) { nop }
		asm (out o) { nop }
		asm (out eax = o) { nop }
		asm (in unknownName) { nop }
		asm (clobbers(foo, memory, rsp, rax)) { nop }
		asm (in al = 300) { nop }
		asm (in x = F) { nop }
		asm (in x = String) { nop }
		asm (in str, in p = &a) { nop }
	}
	static void Operands(int a, int32 b, Big big, float f) {
		int un; int c = 0; let ro = F(1);
		asm { mov rax, a + b }
		asm { mov rax, F(1) }
		asm { mov rax, F }
		asm { mov rax, String }
		asm { mov rax, unknownName }
		asm { mov rax, 1.5f }
		asm { mov rax, Prop }
		asm { mov rax, [a + 8] }
		asm { mov rax, [a + rcx] }
		asm { mov rax, [rax - rcx] }
		asm { mov rax, [rax*3] }
		asm { mov rax, [rax + rcx + rdx] }
		asm (in b) { mov rax, [b] }
		asm (in b) { mov rax, b }
		asm { mov rax, b }
		asm { mov eax, b, 5 }
		asm { mov rax, big }
		asm { mov a, rax }
		asm { mov ro, rax }
		asm { mov rax, un }
		asm { mov gs:[c], rax }
		asm { foo rax }
		asm { addd rax, 1 }
		asm { a: nop; a: nop }
		asm { rax: nop }
		asm (in a) { a: nop }
		asm { vaddps zmm0{k1}, zmm1, zmm2 }
		asm (in a, in vb = a, in vc = a, in vd = a, in ve = a, in vf = a, in vg = a, in vh = a, in vi = a, in vj = a, in vk = a, in vl = a, in vm = a, in vn = a, in vo = a) { nop }
		asm (in a, in vb = a, in vc = a, in vd = a, in ve = a, in vf = a, in vg = a, in vh = a, in vi = a, in vj = a, in vk = a) { cpuid }
		asm (in callersaved = a) { nop }
		asm (in callersaved) { nop }
		asm { mov rax, callersaved }
		asm { mov rax, [callersaved] }
		asm (in v1 = a, in v2 = a, in v3 = a, in v4 = a, in v5 = a, in v6 = a, in v7 = a, in v8 = a, clobbers(callersaved)) { nop }
		asm (in v1 = a, in v2 = a, in v3 = a, in v4 = a, in v5 = a, in v6 = a, in v7 = a, clobbers(callersaved)) { nop }
	}
	public static void Main() { }
}
