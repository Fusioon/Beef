using System;
namespace Fuzz;
class F
{
	[NoInline] static T Id<T>(T v) => v;
	static void Check(int fn, StringView name, double got, double want) { if (got != want) { Console.WriteLine($"FUZZ {fn} {name} got {got} want {want}"); Test.Assert(false); } }
	[NoInline] static void Fn0(int32 pv0, int64 pv1, int32 pv2)
	{
		int32 v0 = pv0;
		int64 v1 = pv1;
		int32 v2 = pv2;
		bool f3 = v1 < v1;
		asm (in v1, inout r11d = v0, out v2, clobbers(r8, rcx, rdx))
		{
			mov r8, -1
			mov rcx, -1
			mov rdx, -1
			mov v2, r11d
			add r11d, r11d
			add r11d, r11d
			add r11d, r11d
		}
		if (f3)
		{
			asm (out r12 = v1, clobbers(r10, rcx, xmm0, xmm1, xmm10, xmm11, xmm13, xmm14, xmm3, xmm7, xmm9))
			{
				mov r10, -1
				mov rcx, -1
				pcmpeqd xmm0, xmm0
				pcmpeqd xmm1, xmm1
				pcmpeqd xmm10, xmm10
				pcmpeqd xmm11, xmm11
				pcmpeqd xmm13, xmm13
				pcmpeqd xmm14, xmm14
				pcmpeqd xmm3, xmm3
				pcmpeqd xmm7, xmm7
				pcmpeqd xmm9, xmm9
				mov r12, 35
				add r12, r12
				add r12, r12
				add r12, r12
			}
		}
		bool f35 = v0 < v2;
		asm (clobbers(r14, r9, xmm0, xmm13, xmm6, xmm7, xmm9))
		{
			mov r14, -1
			mov r9, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm9, xmm9
		}
		if (f35)
		{
			asm (in v1, clobbers(r14, r15, rdi))
			{
				mov r14, -1
				mov r15, -1
				mov rdi, -1
			}
		}
		asm (out v0, inout r14 = v1, clobbers(r12, r15, r8, rbx))
		{
			mov r12, -1
			mov r15, -1
			mov r8, -1
			mov rbx, -1
			mov v0, v2
			add r14, r14
			add v0, v0
			add v0, v2
		}
		asm (in r11 = v1, clobbers(rdi, xmm13, xmm15, xmm6))
		{
			mov rdi, -1
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm6, xmm6
		}
		asm (inout r9 = v1, in r10d = v2, clobbers(rdx, xmm0, xmm1, xmm11, xmm12, xmm13, xmm2, xmm3))
		{
			mov rdx, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm3, xmm3
		}
		asm (in eax = v2, clobbers(r12, r13, r9, rcx, rdi, rsi))
		{
			mov r12, -1
			mov r13, -1
			mov r9, -1
			mov rcx, -1
			mov rdi, -1
			mov rsi, -1
			add v0, eax
		}
		for (int i94 < 3)
		{
			asm (clobbers(r11, xmm14)) { mov r11, -1; pcmpeqd xmm14, xmm14 }
			v0 += (int32)1;
		}
		Check(0, "v0", (double)v0, 355);
		Check(0, "v1", (double)v1, 56);
		Check(0, "v2", (double)v2, 88);
	}
	[NoInline] static void Fn1(float pv0, int16 pv1, float pv2, int16 pv3, double pv4, float pv5)
	{
		float v0 = pv0;
		int16 v1 = pv1;
		float v2 = pv2;
		int16 v3 = pv3;
		double v4 = pv4;
		float v5 = pv5;
		double v6 = Id<double>(57);
		asm (inout v4, inout r12w = v3, inout xmm3 = v2, inout v0, inout r14w = v1, clobbers(r15, r8, r9, rcx, rdi, rsi))
		{
			mov r15, -1
			mov r8, -1
			mov r9, -1
			mov rcx, -1
			mov rdi, -1
			mov rsi, -1
			addss xmm3, xmm3
		}
		bool f17 = v1 < v3;
		asm (in v4, clobbers(r10, r8, r9, rsi))
		{
			mov r10, -1
			mov r8, -1
			mov r9, -1
			mov rsi, -1
		}
		if (f17)
		{
			asm (in r12w = v1, inout v3, inout xmm13 = v0, clobbers(r14, rcx, rdx, rsi, xmm0, xmm10, xmm11, xmm12, xmm15, xmm6, xmm7, xmm8, xmm9))
			{
				mov r14, -1
				mov rcx, -1
				mov rdx, -1
				mov rsi, -1
				pcmpeqd xmm0, xmm0
				pcmpeqd xmm10, xmm10
				pcmpeqd xmm11, xmm11
				pcmpeqd xmm12, xmm12
				pcmpeqd xmm15, xmm15
				pcmpeqd xmm6, xmm6
				pcmpeqd xmm7, xmm7
				pcmpeqd xmm8, xmm8
				pcmpeqd xmm9, xmm9
				addss xmm13, v2
			}
		}
		Check(1, "v0", (double)v0, 133);
		Check(1, "v1", (double)v1, -12);
		Check(1, "v2", (double)v2, 100);
		Check(1, "v3", (double)v3, 50);
		Check(1, "v4", (double)v4, 19);
		Check(1, "v5", (double)v5, 21);
		Check(1, "v6", (double)v6, 57);
	}
	[NoInline] static void Fn2(float pv0, double pv1, int16 pv2, int64 pv3)
	{
		float v0 = pv0;
		double v1 = pv1;
		int16 v2 = pv2;
		int64 v3 = pv3;
		asm (in v1, in rdx = v3, in v0, in r10w = v2, clobbers(rax, xmm1, xmm13, xmm15, xmm5, xmm6))
		{
			mov rax, -1
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm6, xmm6
		}
		bool f13 = v0 < v0;
		asm (inout v1, inout si = v2, clobbers(r11, r14, rdx, xmm10, xmm12, xmm15, xmm6, xmm9))
		{
			mov r11, -1
			mov r14, -1
			mov rdx, -1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm9, xmm9
			add si, si
			add si, si
			addsd v1, v1
		}
		if (f13)
		{
			asm (in v2, in xmm11 = v0, in rdx = v3, in v1, clobbers(r10, r12, r13, r15, r8))
			{
				mov r10, -1
				mov r12, -1
				mov r13, -1
				mov r15, -1
				mov r8, -1
			}
		}
		Check(2, "v0", (double)v0, 82);
		Check(2, "v1", (double)v1, 38);
		Check(2, "v2", (double)v2, -212);
		Check(2, "v3", (double)v3, 1);
	}
	[NoInline] static void Fn3(float pv0, int16 pv1, float pv2, int64 pv3)
	{
		float v0 = pv0;
		int16 v1 = pv1;
		float v2 = pv2;
		int64 v3 = pv3;
		asm (in di = v1, inout v0, clobbers(r12, rsi, xmm0, xmm1, xmm11, xmm13, xmm15, xmm7))
		{
			mov r12, -1
			mov rsi, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm7, xmm7
			addss v0, v2
			addss v0, v0
			addss v0, v2
			addss v0, v2
		}
		asm (out v3, in v1, clobbers(r10, r15, rax, rbx, rcx, rdi, xmm13))
		{
			mov r10, -1
			mov r15, -1
			mov rax, -1
			mov rbx, -1
			mov rcx, -1
			mov rdi, -1
			pcmpeqd xmm13, xmm13
			mov v3, 14
			add v3, v3
		}
		Check(3, "v0", (double)v0, -418);
		Check(3, "v1", (double)v1, -81);
		Check(3, "v2", (double)v2, -74);
		Check(3, "v3", (double)v3, 28);
	}
	[NoInline] static void Fn4(int16 pv0, int16 pv1, int64 pv2, double pv3, int32 pv4, float pv5)
	{
		int16 v0 = pv0;
		int16 v1 = pv1;
		int64 v2 = pv2;
		double v3 = pv3;
		int32 v4 = pv4;
		float v5 = pv5;
		int64 v6 = Id<int64>(-10);
		int32 v7 = Id<int32>(-17);
		int64 v8 = Id<int64>(68);
		double v9 = Id<double>(40);
		asm (in v1, out v2, inout v0, inout v9, in v3, clobbers(rsi, xmm11, xmm13, xmm9))
		{
			mov rsi, -1
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm9, xmm9
			mov v2, -12
			add v2, v2
			addsd v9, v3
			addsd v9, v3
			add v0, v1
		}
		asm (clobbers(rdx, rsi, xmm0, xmm1, xmm11, xmm13, xmm14, xmm2, xmm4, xmm6, xmm8))
		{
			mov rdx, -1
			mov rsi, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm8, xmm8
		}
		bool f36 = v1 < v1;
		asm (out v1, clobbers(r15, rdi, rsi))
		{
			mov r15, -1
			mov rdi, -1
			mov rsi, -1
			mov v1, 26
			add v1, v1
			add v1, v1
			add v1, v1
			add v1, v1
		}
		if (f36)
		{
			asm (inout v1, in v6, inout rcx = v8, clobbers(r10, rdx, xmm15, xmm6, xmm8))
			{
				mov r10, -1
				mov rdx, -1
				pcmpeqd xmm15, xmm15
				pcmpeqd xmm6, xmm6
				pcmpeqd xmm8, xmm8
				add rcx, v6
				add v1, v1
			}
		}
		bool f61 = v5 < v5;
		asm (inout xmm13 = v3, in r8d = v4, in v7, in xmm12 = v5, clobbers(r11, r13, r9, rax, rdi, xmm0, xmm10, xmm15, xmm2, xmm3, xmm9))
		{
			mov r11, -1
			mov r13, -1
			mov r9, -1
			mov rax, -1
			mov rdi, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm9, xmm9
			addsd xmm13, xmm13
			addsd xmm13, xmm13
			addsd xmm13, xmm13
			addsd xmm13, xmm13
		}
		if (f61)
		{
			asm (in v5, out r10w = v0, in v1, out r8d = v7, in v8, clobbers(rcx, xmm15, xmm2, xmm3, xmm6, xmm7, xmm9))
			{
				mov rcx, -1
				pcmpeqd xmm15, xmm15
				pcmpeqd xmm2, xmm2
				pcmpeqd xmm3, xmm3
				pcmpeqd xmm6, xmm6
				pcmpeqd xmm7, xmm7
				pcmpeqd xmm9, xmm9
				mov r10w, v1
				mov r8d, -35
				add r8d, r8d
				add r10w, r10w
				add r10w, v1
			}
		}
		asm (inout v0, out v9, in v3, in v5, out v6, clobbers(r10, r11, r8, rcx, rdi, xmm10, xmm11, xmm2, xmm5))
		{
			mov r10, -1
			mov r11, -1
			mov r8, -1
			mov rcx, -1
			mov rdi, -1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm5, xmm5
			movsd v9, v3
			mov v6, v2
			add v0, v0
		}
		asm (clobbers(r10, r13, r9, rax, rdi, rsi))
		{
			mov r10, -1
			mov r13, -1
			mov r9, -1
			mov rax, -1
			mov rdi, -1
			mov rsi, -1
		}
		asm (inout r10 = v2, inout rsi = v6, inout v3, in v9, out r11d = v7, clobbers(r14, r8, rax, rbx, rcx, xmm10, xmm13, xmm9))
		{
			mov r14, -1
			mov r8, -1
			mov rax, -1
			mov rbx, -1
			mov rcx, -1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm9, xmm9
			mov r11d, -2
			addsd v3, v3
			add r10, r10
			add rsi, rsi
			addsd v3, v9
		}
		Check(4, "v0", (double)v0, -52);
		Check(4, "v1", (double)v1, 416);
		Check(4, "v2", (double)v2, -48);
		Check(4, "v3", (double)v3, -1056);
		Check(4, "v4", (double)v4, 36);
		Check(4, "v5", (double)v5, 14);
		Check(4, "v6", (double)v6, -48);
		Check(4, "v7", (double)v7, -2);
		Check(4, "v8", (double)v8, 68);
		Check(4, "v9", (double)v9, -352);
	}
	[NoInline] static void Fn5(int16 pv0, float pv1, int64 pv2, int16 pv3, int32 pv4, int64 pv5)
	{
		int16 v0 = pv0;
		float v1 = pv1;
		int64 v2 = pv2;
		int16 v3 = pv3;
		int32 v4 = pv4;
		int64 v5 = pv5;
		int16 v6 = Id<int16>(-60);
		asm (in v3, clobbers(rcx, xmm12))
		{
			mov rcx, -1
			pcmpeqd xmm12, xmm12
		}
		v5 = (int64)(v5 + v5);
		bool f13 = v1 < v1;
		asm (inout si = v6, inout xmm5 = v1, in v4, clobbers(r13, xmm10, xmm8))
		{
			mov r13, -1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm8, xmm8
			add v3, si
		}
		if (f13)
		{
			asm (in v3, inout v0, inout ax = v6, out v1, clobbers(r10, r15, r8, r9, rcx, xmm11, xmm14, xmm2, xmm4))
			{
				mov r10, -1
				mov r15, -1
				mov r8, -1
				mov r9, -1
				mov rcx, -1
				pcmpeqd xmm11, xmm11
				pcmpeqd xmm14, xmm14
				pcmpeqd xmm2, xmm2
				pcmpeqd xmm4, xmm4
				xorps v1, v1
				add ax, v3
			}
		}
		asm (inout v0, in r14w = v6, clobbers(r12, r13, r9, rax, xmm0, xmm1, xmm11, xmm13, xmm14, xmm15, xmm2, xmm4, xmm9))
		{
			mov r12, -1
			mov r13, -1
			mov r9, -1
			mov rax, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm9, xmm9
			add v0, r14w
			add v0, v0
		}
		v6 = (int16)(v6 + v0);
		v1 = (float)(v1 + v1);
		Check(5, "v0", (double)v0, -240);
		Check(5, "v1", (double)v1, 130);
		Check(5, "v2", (double)v2, -75);
		Check(5, "v3", (double)v3, -44);
		Check(5, "v4", (double)v4, -40);
		Check(5, "v5", (double)v5, 26);
		Check(5, "v6", (double)v6, -300);
	}
	[NoInline] static void Fn6(int16 pv0, double pv1, int64 pv2, int32 pv3, int64 pv4, int64 pv5)
	{
		int16 v0 = pv0;
		double v1 = pv1;
		int64 v2 = pv2;
		int32 v3 = pv3;
		int64 v4 = pv4;
		int64 v5 = pv5;
		float v6 = Id<float>(3);
		double v7 = Id<double>(44);
		bool f8 = v4 < v5;
		asm (in rdx = v2, inout xmm9 = v6, in v7, inout v0, clobbers(r10, r12, r15, rax, rdi, rsi, xmm13))
		{
			mov r10, -1
			mov r12, -1
			mov r15, -1
			mov rax, -1
			mov rdi, -1
			mov rsi, -1
			pcmpeqd xmm13, xmm13
			addss xmm9, xmm9
			addss xmm9, xmm9
			addss xmm9, xmm9
			addss xmm9, xmm9
		}
		if (f8)
		{
			asm (inout r8 = v5, clobbers(r10, r14, rbx, xmm10, xmm12, xmm14, xmm5))
			{
				mov r10, -1
				mov r14, -1
				mov rbx, -1
				pcmpeqd xmm10, xmm10
				pcmpeqd xmm12, xmm12
				pcmpeqd xmm14, xmm14
				pcmpeqd xmm5, xmm5
				add r8, r8
				add r8, r8
			}
		}
		asm (inout xmm8 = v1, clobbers(rax, rcx, xmm0, xmm12, xmm13, xmm15, xmm5, xmm7, xmm9))
		{
			mov rax, -1
			mov rcx, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm9, xmm9
			addsd xmm8, v7
			addsd xmm8, xmm8
			addsd xmm8, v7
			addsd xmm8, xmm8
		}
		Check(6, "v0", (double)v0, -49);
		Check(6, "v1", (double)v1, 604);
		Check(6, "v2", (double)v2, 84);
		Check(6, "v3", (double)v3, -85);
		Check(6, "v4", (double)v4, -87);
		Check(6, "v5", (double)v5, -216);
		Check(6, "v6", (double)v6, 48);
		Check(6, "v7", (double)v7, 44);
	}
	[NoInline] static void Fn7(int32 pv0, float pv1, int64 pv2, int32 pv3, int32 pv4, int64 pv5)
	{
		int32 v0 = pv0;
		float v1 = pv1;
		int64 v2 = pv2;
		int32 v3 = pv3;
		int32 v4 = pv4;
		int64 v5 = pv5;
		double v6 = Id<double>(-57);
		int64 v7 = Id<int64>(57);
		int16 v8 = Id<int16>(-5);
		int16 v9 = Id<int16>(78);
		int64 v10 = Id<int64>(8);
		bool f11 = v0 < v0;
		asm (inout xmm9 = v1, inout rdi = v7, clobbers(r10, r12, rax, rcx, rsi))
		{
			mov r10, -1
			mov r12, -1
			mov rax, -1
			mov rcx, -1
			mov rsi, -1
			add rdi, rdi
			add rdi, rdi
			add rdi, rdi
		}
		if (f11)
		{
			asm (out v3, clobbers(r10, r12, r14, r15, r8, rdx, xmm0, xmm1, xmm10, xmm12, xmm14, xmm15, xmm6))
			{
				mov r10, -1
				mov r12, -1
				mov r14, -1
				mov r15, -1
				mov r8, -1
				mov rdx, -1
				pcmpeqd xmm0, xmm0
				pcmpeqd xmm1, xmm1
				pcmpeqd xmm10, xmm10
				pcmpeqd xmm12, xmm12
				pcmpeqd xmm14, xmm14
				pcmpeqd xmm15, xmm15
				pcmpeqd xmm6, xmm6
				mov v3, -27
				add v3, v3
				add v3, v3
			}
		}
		asm (out v10, in rsi = v7, inout v8, clobbers(r10, r11, r13, r14, xmm1, xmm13, xmm15, xmm4, xmm5, xmm7, xmm9))
		{
			mov r10, -1
			mov r11, -1
			mov r13, -1
			mov r14, -1
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm9, xmm9
			mov v10, v2
		}
		Check(7, "v0", (double)v0, 55);
		Check(7, "v1", (double)v1, 46);
		Check(7, "v2", (double)v2, -7);
		Check(7, "v3", (double)v3, 85);
		Check(7, "v4", (double)v4, 59);
		Check(7, "v5", (double)v5, -40);
		Check(7, "v6", (double)v6, -57);
		Check(7, "v7", (double)v7, 456);
		Check(7, "v8", (double)v8, -5);
		Check(7, "v9", (double)v9, 78);
		Check(7, "v10", (double)v10, -7);
	}
	[NoInline] static void Fn8(int16 pv0, float pv1, float pv2, float pv3, int16 pv4, int16 pv5)
	{
		int16 v0 = pv0;
		float v1 = pv1;
		float v2 = pv2;
		float v3 = pv3;
		int16 v4 = pv4;
		int16 v5 = pv5;
		float v6 = Id<float>(27);
		asm (out r15w = v5, clobbers(r10, r12, r9, rax))
		{
			mov r10, -1
			mov r12, -1
			mov r9, -1
			mov rax, -1
			mov r15w, 34
		}
		asm (inout v3, in v4, clobbers(r12, r13, r8, rdi))
		{
			mov r12, -1
			mov r13, -1
			mov r8, -1
			mov rdi, -1
		}
		asm (out r8w = v4, inout v5, out v6, clobbers(r11, r15, rsi, xmm12, xmm13, xmm4, xmm7, xmm8))
		{
			mov r11, -1
			mov r15, -1
			mov rsi, -1
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm8, xmm8
			mov r8w, v0
			xorps v6, v6
			add v0, v5
			add v0, v5
			add v0, v5
		}
		asm (inout v0, out di = v5, inout v1, clobbers(r12, r13, r9, rax, rcx, xmm0, xmm1, xmm13, xmm4, xmm5, xmm6))
		{
			mov r12, -1
			mov r13, -1
			mov r9, -1
			mov rax, -1
			mov rcx, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm6, xmm6
			mov di, 7
			add v0, di
			add di, v0
			add di, di
		}
		asm (inout v5, inout xmm4 = v2, inout v4, inout xmm13 = v1, out v0, clobbers(r12, rax, rdi))
		{
			mov r12, -1
			mov rax, -1
			mov rdi, -1
			mov v0, v5
			addss xmm13, xmm4
			add v0, v0
			addss xmm13, xmm13
			add v5, v0
		}
		bool f67 = v2 < v1;
		asm (inout v1, in v6, inout v3, in xmm11 = v2, clobbers(r11, r8, rcx, rsi, xmm0, xmm10, xmm15, xmm3, xmm6))
		{
			mov r11, -1
			mov r8, -1
			mov rcx, -1
			mov rsi, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm6, xmm6
			addss v1, v1
			addss v1, xmm11
		}
		if (f67)
		{
			asm (out xmm1 = v6, in v1, in v4, inout v0, clobbers(r13, xmm10, xmm11, xmm12, xmm14, xmm2, xmm3, xmm7, xmm8, xmm9))
			{
				mov r13, -1
				pcmpeqd xmm10, xmm10
				pcmpeqd xmm11, xmm11
				pcmpeqd xmm12, xmm12
				pcmpeqd xmm14, xmm14
				pcmpeqd xmm2, xmm2
				pcmpeqd xmm3, xmm3
				pcmpeqd xmm7, xmm7
				pcmpeqd xmm8, xmm8
				pcmpeqd xmm9, xmm9
				movss xmm1, v1
				add v5, v0
				add v5, v0
				addss xmm1, v1
			}
		}
		asm (out v5, in r12w = v0, in xmm11 = v1, in xmm14 = v3, clobbers(rax, xmm1, xmm15, xmm2, xmm3, xmm4, xmm5, xmm6, xmm7, xmm9))
		{
			mov rax, -1
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm9, xmm9
			mov v5, r12w
			add v4, r12w
		}
		Check(8, "v0", (double)v0, 364);
		Check(8, "v1", (double)v1, -371);
		Check(8, "v2", (double)v2, -27);
		Check(8, "v3", (double)v3, -36);
		Check(8, "v4", (double)v4, 339);
		Check(8, "v5", (double)v5, 364);
		Check(8, "v6", (double)v6, 0);
	}
	[NoInline] static void Fn9(int64 pv0, int64 pv1, int64 pv2)
	{
		int64 v0 = pv0;
		int64 v1 = pv1;
		int64 v2 = pv2;
		v1 = (int64)(v1 + v1);
		asm (clobbers(r15, rdx, rsi))
		{
			mov r15, -1
			mov rdx, -1
			mov rsi, -1
		}
		asm (out v1, out v0, in v2, clobbers(r8, rdi, rsi, xmm0, xmm11, xmm12, xmm14, xmm9))
		{
			mov r8, -1
			mov rdi, -1
			mov rsi, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm9, xmm9
			mov v1, v2
			mov v0, v2
			add v0, v1
			add v1, v2
			add v1, v0
			add v0, v2
		}
		v2 = (int64)(v2 + v2);
		asm (inout v2, out rdi = v1, in v0, clobbers(r10, r11, r13, r14, r8, rsi, xmm1, xmm11, xmm12, xmm13, xmm14, xmm15, xmm4, xmm7))
		{
			mov r10, -1
			mov r11, -1
			mov r13, -1
			mov r14, -1
			mov r8, -1
			mov rsi, -1
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm7, xmm7
			mov rdi, -30
			add v2, v2
		}
		Check(9, "v0", (double)v0, -99);
		Check(9, "v1", (double)v1, -30);
		Check(9, "v2", (double)v2, -132);
	}
	[NoInline] static void Fn10(int64 pv0, double pv1, int32 pv2, int64 pv3, int32 pv4, int32 pv5)
	{
		int64 v0 = pv0;
		double v1 = pv1;
		int32 v2 = pv2;
		int64 v3 = pv3;
		int32 v4 = pv4;
		int32 v5 = pv5;
		float v6 = Id<float>(-23);
		int16 v7 = Id<int16>(-14);
		int32 v8 = Id<int32>(54);
		int16 v9 = Id<int16>(17);
		v6 = Id<float>(v6);
		asm (out edi = v4, inout v5, inout v0, inout xmm3 = v1, clobbers(r9, xmm1, xmm10, xmm13, xmm14, xmm5, xmm6, xmm7, xmm8, xmm9))
		{
			mov r9, -1
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm8, xmm8
			pcmpeqd xmm9, xmm9
			mov edi, v5
		}
		asm (inout v0, out esi = v5, in v9, inout r8 = v3, inout edi = v8, clobbers(r13, r15, r9, rax, rbx, rcx))
		{
			mov r13, -1
			mov r15, -1
			mov r9, -1
			mov rax, -1
			mov rbx, -1
			mov rcx, -1
			mov esi, 46
		}
		Check(10, "v0", (double)v0, 8);
		Check(10, "v1", (double)v1, -53);
		Check(10, "v2", (double)v2, -5);
		Check(10, "v3", (double)v3, 17);
		Check(10, "v4", (double)v4, -82);
		Check(10, "v5", (double)v5, 46);
		Check(10, "v6", (double)v6, -23);
		Check(10, "v7", (double)v7, -14);
		Check(10, "v8", (double)v8, 54);
		Check(10, "v9", (double)v9, 17);
	}
	[NoInline] static void Fn11(int32 pv0, int16 pv1, int32 pv2, double pv3)
	{
		int32 v0 = pv0;
		int16 v1 = pv1;
		int32 v2 = pv2;
		double v3 = pv3;
		v0 = (int32)(v0 + v0);
		v2 = Id<int32>(v2);
		v2 = v2 / Id<int32>(3) + (int32)(Id<int32>(1) << Id<int32>(3));
		bool f7 = v2 < v2;
		asm (out v0, out v1, out xmm13 = v3, inout edi = v2, clobbers(r11, r9, xmm6, xmm7))
		{
			mov r11, -1
			mov r9, -1
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm7, xmm7
			mov v0, 18
			mov v1, -2
			xorps xmm13, xmm13
		}
		if (f7)
		{
			asm (inout v2, out eax = v0, in v3, out v1, clobbers(r12, r13, r9, rdx, rsi))
			{
				mov r12, -1
				mov r13, -1
				mov r9, -1
				mov rdx, -1
				mov rsi, -1
				mov eax, 27
				mov v1, 25
				add eax, v2
				add v1, v1
				add v1, v1
			}
		}
		asm (out ebx = v2, inout v3, in r11d = v0, in cx = v1, clobbers(r12, r15, r9, rax, xmm10, xmm11, xmm13, xmm15, xmm2, xmm4, xmm5, xmm6))
		{
			mov r12, -1
			mov r15, -1
			mov r9, -1
			mov rax, -1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm6, xmm6
			mov ebx, 39
		}
		v0 = (int32)(v0 + v0);
		Check(11, "v0", (double)v0, 36);
		Check(11, "v1", (double)v1, -2);
		Check(11, "v2", (double)v2, 39);
		Check(11, "v3", (double)v3, 0);
	}
	[NoInline] static void Fn12(float pv0, int64 pv1, int32 pv2, float pv3, int64 pv4, int16 pv5)
	{
		float v0 = pv0;
		int64 v1 = pv1;
		int32 v2 = pv2;
		float v3 = pv3;
		int64 v4 = pv4;
		int16 v5 = pv5;
		int64 v6 = Id<int64>(-52);
		int64 v7 = Id<int64>(79);
		double v8 = Id<double>(-42);
		int16 v9 = Id<int16>(-31);
		asm (out v0, in v6, inout v8, clobbers(r15, r8, xmm1, xmm10, xmm12, xmm13, xmm6, xmm7, xmm8))
		{
			mov r15, -1
			mov r8, -1
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm8, xmm8
			movss v0, v3
			addss v0, v3
			add v7, v6
		}
		asm (out v5, out v7, in xmm4 = v0, clobbers(r10, r13, r9, xmm1, xmm12, xmm14, xmm5, xmm6, xmm7, xmm8))
		{
			mov r10, -1
			mov r13, -1
			mov r9, -1
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm8, xmm8
			mov v5, -16
			mov v7, v6
			add v5, v5
		}
		v4 = (int64)(v4 + v7);
		asm (in r15 = v6, in r10w = v9, inout xmm3 = v0, clobbers(r11, r14, rax, rdi, xmm1, xmm12, xmm13, xmm14, xmm2, xmm6, xmm7, xmm9))
		{
			mov r11, -1
			mov r14, -1
			mov rax, -1
			mov rdi, -1
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm9, xmm9
			addss xmm3, xmm3
			addss xmm3, xmm3
		}
		asm (clobbers(r11, r8, rdx))
		{
			mov r11, -1
			mov r8, -1
			mov rdx, -1
		}
		Check(12, "v0", (double)v0, 640);
		Check(12, "v1", (double)v1, -42);
		Check(12, "v2", (double)v2, -79);
		Check(12, "v3", (double)v3, 80);
		Check(12, "v4", (double)v4, -53);
		Check(12, "v5", (double)v5, -32);
		Check(12, "v6", (double)v6, -52);
		Check(12, "v7", (double)v7, -52);
		Check(12, "v8", (double)v8, -42);
		Check(12, "v9", (double)v9, -31);
	}
	[NoInline] static void Fn13(float pv0, int32 pv1, int64 pv2, int64 pv3, int32 pv4, int64 pv5)
	{
		float v0 = pv0;
		int32 v1 = pv1;
		int64 v2 = pv2;
		int64 v3 = pv3;
		int32 v4 = pv4;
		int64 v5 = pv5;
		asm (in r9d = v1, out xmm4 = v0, clobbers(r12, rax, xmm0, xmm1, xmm10, xmm12, xmm13, xmm14, xmm7, xmm9))
		{
			mov r12, -1
			mov rax, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm9, xmm9
			xorps xmm4, xmm4
		}
		asm (clobbers(r12, r13, r15, r9))
		{
			mov r12, -1
			mov r13, -1
			mov r15, -1
			mov r9, -1
		}
		v3 = (int64)(v3 + v2);
		asm (in v4, clobbers(r14, rcx, rdi, rdx, rsi))
		{
			mov r14, -1
			mov rcx, -1
			mov rdi, -1
			mov rdx, -1
			mov rsi, -1
		}
		asm (clobbers(r9, xmm1, xmm12, xmm13, xmm14, xmm2, xmm6, xmm7, xmm8, xmm9))
		{
			mov r9, -1
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm8, xmm8
			pcmpeqd xmm9, xmm9
		}
		Check(13, "v0", (double)v0, 0);
		Check(13, "v1", (double)v1, 48);
		Check(13, "v2", (double)v2, 35);
		Check(13, "v3", (double)v3, -32);
		Check(13, "v4", (double)v4, -65);
		Check(13, "v5", (double)v5, 73);
	}
	[NoInline] static void Fn14(double pv0, int16 pv1, int32 pv2, double pv3, int16 pv4)
	{
		double v0 = pv0;
		int16 v1 = pv1;
		int32 v2 = pv2;
		double v3 = pv3;
		int16 v4 = pv4;
		asm (in xmm0 = v0, clobbers(r11, r12, r8, r9, rcx))
		{
			mov r11, -1
			mov r12, -1
			mov r8, -1
			mov r9, -1
			mov rcx, -1
		}
		asm (in si = v1, out v3, out r8d = v2, inout v0, clobbers(r14, xmm0, xmm10, xmm13, xmm2, xmm3, xmm4, xmm7))
		{
			mov r14, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm7, xmm7
			movsd v3, v0
			mov r8d, -39
			addsd v3, v0
			addsd v3, v0
		}
		v1 = Id<int16>(v1);
		asm (out v3, in r10w = v4, inout v1, clobbers(r11, r13, r9, rbx))
		{
			mov r11, -1
			mov r13, -1
			mov r9, -1
			mov rbx, -1
			xorps v3, v3
			add v1, r10w
			add v1, v1
			add v1, r10w
		}
		asm (out xmm3 = v0, inout v3, out r11w = v1, in r10w = v4, out edx = v2, clobbers(r14, r15, r8, rdi, rsi))
		{
			mov r14, -1
			mov r15, -1
			mov r8, -1
			mov rdi, -1
			mov rsi, -1
			movsd xmm3, v3
			mov r11w, -11
			mov edx, -11
			addsd v3, v3
			add r11w, r11w
		}
		bool f53 = v3 < v3;
		asm (out v1, out r13d = v2, in v0, in v4, clobbers(r11, r8, r9, rax, rdi, rsi, xmm1, xmm2, xmm3, xmm5))
		{
			mov r11, -1
			mov r8, -1
			mov r9, -1
			mov rax, -1
			mov rdi, -1
			mov rsi, -1
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm5, xmm5
			mov v1, v4
			mov r13d, 44
			add r13d, r13d
			add v1, v1
		}
		if (f53)
		{
			asm (in bx = v1, out v4, inout xmm1 = v0, out ecx = v2, clobbers(r8, rdx, xmm13, xmm2, xmm3, xmm7))
			{
				mov r8, -1
				mov rdx, -1
				pcmpeqd xmm13, xmm13
				pcmpeqd xmm2, xmm2
				pcmpeqd xmm3, xmm3
				pcmpeqd xmm7, xmm7
				mov v4, bx
				mov ecx, -49
				add ecx, ecx
				add ecx, ecx
				addsd xmm1, v3
				add ecx, ecx
			}
		}
		asm (out v0, inout v4, in v1, in v3, clobbers(r12, r14, r8, xmm6))
		{
			mov r12, -1
			mov r14, -1
			mov r8, -1
			pcmpeqd xmm6, xmm6
			movsd v0, v3
			addsd v0, v3
			add v4, v1
		}
		Check(14, "v0", (double)v0, 0);
		Check(14, "v1", (double)v1, -32);
		Check(14, "v2", (double)v2, 88);
		Check(14, "v3", (double)v3, 0);
		Check(14, "v4", (double)v4, -48);
	}
	[NoInline] static void Fn15(double pv0, double pv1, int16 pv2, int16 pv3)
	{
		double v0 = pv0;
		double v1 = pv1;
		int16 v2 = pv2;
		int16 v3 = pv3;
		v3 = (int16)(v3 + v3);
		asm (out cx = v3, out v0, inout bx = v2, out v1, clobbers(r14, xmm0, xmm12, xmm5, xmm6))
		{
			mov r14, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm6, xmm6
			mov cx, bx
			xorps v0, v0
			movsd v1, v0
			add bx, bx
			add bx, cx
		}
		Check(15, "v0", (double)v0, 0);
		Check(15, "v1", (double)v1, 0);
		Check(15, "v2", (double)v2, 147);
		Check(15, "v3", (double)v3, 49);
	}
	[NoInline] static void Fn16(float pv0, float pv1, int64 pv2, int16 pv3, int64 pv4)
	{
		float v0 = pv0;
		float v1 = pv1;
		int64 v2 = pv2;
		int16 v3 = pv3;
		int64 v4 = pv4;
		asm (clobbers(r11, r12, r14, rax, rdi, rdx))
		{
			mov r11, -1
			mov r12, -1
			mov r14, -1
			mov rax, -1
			mov rdi, -1
			mov rdx, -1
		}
		v1 = (float)(v1 + v1);
		asm (clobbers(r15, r8, r9, rdi))
		{
			mov r15, -1
			mov r8, -1
			mov r9, -1
			mov rdi, -1
		}
		bool f22 = v3 < v3;
		asm (out v4, in v0, inout r11 = v2, inout v1, clobbers(r15, r8, rax, rbx, rcx, xmm1, xmm11, xmm12, xmm13, xmm14, xmm2, xmm5, xmm7))
		{
			mov r15, -1
			mov r8, -1
			mov rax, -1
			mov rbx, -1
			mov rcx, -1
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm7, xmm7
			mov v4, r11
			add v4, v4
		}
		if (f22)
		{
			asm (out xmm7 = v0, in v1, out v4, in v3, inout v2, clobbers(r11, r13, r9, rax, rcx, rdi))
			{
				mov r11, -1
				mov r13, -1
				mov r9, -1
				mov rax, -1
				mov rcx, -1
				mov rdi, -1
				movss xmm7, v1
				mov v4, v2
				add v2, v4
				addss xmm7, v1
			}
		}
		Check(16, "v0", (double)v0, -56);
		Check(16, "v1", (double)v1, -180);
		Check(16, "v2", (double)v2, -69);
		Check(16, "v3", (double)v3, -11);
		Check(16, "v4", (double)v4, -138);
	}
	[NoInline] static void Fn17(int64 pv0, int64 pv1, int32 pv2, int64 pv3, int64 pv4, float pv5)
	{
		int64 v0 = pv0;
		int64 v1 = pv1;
		int32 v2 = pv2;
		int64 v3 = pv3;
		int64 v4 = pv4;
		float v5 = pv5;
		float v6 = Id<float>(74);
		float v7 = Id<float>(-38);
		asm (inout v6, in v3, in v0, clobbers(r12, r13, rdi, xmm10, xmm13, xmm4, xmm6))
		{
			mov r12, -1
			mov r13, -1
			mov rdi, -1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm6, xmm6
			add v4, v0
			add v4, v3
		}
		v0 = (int64)(v0 + v1);
		asm (inout v2, out v4, out v3, clobbers(r13, r14, r15, r8, rbx, rdx))
		{
			mov r13, -1
			mov r14, -1
			mov r15, -1
			mov r8, -1
			mov rbx, -1
			mov rdx, -1
			mov v4, 19
			mov v3, 25
			add v4, v3
			add v3, v3
		}
		asm (inout v0, inout v2, inout xmm2 = v6, clobbers(r13, rax, xmm12, xmm14, xmm4, xmm5, xmm7))
		{
			mov r13, -1
			mov rax, -1
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm7, xmm7
			add v2, v2
			add v2, v2
			add v2, v2
			add v0, v0
		}
		asm (in edi = v2, in v5, in v7, clobbers(r11, r12, r15, rax, xmm0, xmm1, xmm10, xmm3, xmm4, xmm6, xmm8, xmm9))
		{
			mov r11, -1
			mov r12, -1
			mov r15, -1
			mov rax, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm8, xmm8
			pcmpeqd xmm9, xmm9
		}
		asm (inout v1, out xmm14 = v5, in r11 = v0, clobbers(rax, rbx, rdx, rsi, xmm11, xmm12, xmm15, xmm2, xmm4, xmm5, xmm6, xmm7))
		{
			mov rax, -1
			mov rbx, -1
			mov rdx, -1
			mov rsi, -1
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm7, xmm7
			xorps xmm14, xmm14
			addss xmm14, xmm14
			add v1, v1
			add v1, v4
			add v1, r11
		}
		asm (clobbers(r13, r8, rcx, xmm13, xmm3))
		{
			mov r13, -1
			mov r8, -1
			mov rcx, -1
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm3, xmm3
		}
		Check(17, "v0", (double)v0, 28);
		Check(17, "v1", (double)v1, 216);
		Check(17, "v2", (double)v2, 320);
		Check(17, "v3", (double)v3, 50);
		Check(17, "v4", (double)v4, 44);
		Check(17, "v5", (double)v5, 0);
		Check(17, "v6", (double)v6, 74);
		Check(17, "v7", (double)v7, -38);
	}
	[NoInline] static void Fn18(int32 pv0, double pv1, int64 pv2, float pv3)
	{
		int32 v0 = pv0;
		double v1 = pv1;
		int64 v2 = pv2;
		float v3 = pv3;
		asm (inout esi = v0, in v3, in v1, inout r8 = v2, clobbers(rax, rdx, xmm0, xmm1, xmm11, xmm12, xmm2, xmm3, xmm5, xmm9))
		{
			mov rax, -1
			mov rdx, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm9, xmm9
			add r8, r8
		}
		asm (inout v3, out rsi = v2, clobbers(r13, xmm13))
		{
			mov r13, -1
			pcmpeqd xmm13, xmm13
			mov rsi, 3
			add rsi, rsi
			addss v3, v3
			add rsi, rsi
			add rsi, rsi
		}
		asm (clobbers(r10, r13, rbx, xmm0, xmm1, xmm10, xmm9))
		{
			mov r10, -1
			mov r13, -1
			mov rbx, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm9, xmm9
		}
		asm (inout v3, clobbers(r10, r13, r15, rdi))
		{
			mov r10, -1
			mov r13, -1
			mov r15, -1
			mov rdi, -1
			addss v3, v3
			addss v3, v3
			addss v3, v3
			addss v3, v3
		}
		v3 = (float)(v3 + v3);
		asm (inout v2, clobbers(r10, r12, r13, r14))
		{
			mov r10, -1
			mov r12, -1
			mov r13, -1
			mov r14, -1
		}
		bool f57 = v3 < v3;
		asm (out v1, clobbers(r10, r11, r15, r9, rbx, rdx))
		{
			mov r10, -1
			mov r11, -1
			mov r15, -1
			mov r9, -1
			mov rbx, -1
			mov rdx, -1
			xorps v1, v1
			addsd v1, v1
		}
		if (f57)
		{
			asm (in xmm13 = v1, inout v3, in r11 = v2, in v0, clobbers(r10, r8, r9, rsi))
			{
				mov r10, -1
				mov r8, -1
				mov r9, -1
				mov rsi, -1
			}
		}
		Check(18, "v0", (double)v0, -10);
		Check(18, "v1", (double)v1, 0);
		Check(18, "v2", (double)v2, 24);
		Check(18, "v3", (double)v3, -2176);
	}
	[NoInline] static void Fn19(float pv0, int64 pv1, int64 pv2, int16 pv3, int16 pv4, double pv5)
	{
		float v0 = pv0;
		int64 v1 = pv1;
		int64 v2 = pv2;
		int16 v3 = pv3;
		int16 v4 = pv4;
		double v5 = pv5;
		int64 v6 = Id<int64>(-35);
		int32 v7 = Id<int32>(60);
		bool f8 = v1 < v2;
		asm (clobbers(r8, r9, rax, rbx, rdi, rsi))
		{
			mov r8, -1
			mov r9, -1
			mov rax, -1
			mov rbx, -1
			mov rdi, -1
			mov rsi, -1
		}
		if (f8)
		{
			asm (clobbers(r10, r14, rax))
			{
				mov r10, -1
				mov r14, -1
				mov rax, -1
			}
		}
		bool f27 = v4 < v4;
		asm (out xmm13 = v5, out r11w = v3, inout v7, inout v4, out xmm4 = v0, clobbers(r13, r15, xmm1, xmm10, xmm15, xmm6, xmm8))
		{
			mov r13, -1
			mov r15, -1
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm8, xmm8
			xorps xmm13, xmm13
			mov r11w, v4
			xorps xmm4, xmm4
			add v7, v7
			add r11w, r11w
		}
		if (f27)
		{
			asm (in rax = v2, out rbx = v1, out r14w = v4, inout r9d = v7, clobbers(r10, r12, r13, r15, rcx, rsi))
			{
				mov r10, -1
				mov r12, -1
				mov r13, -1
				mov r15, -1
				mov rcx, -1
				mov rsi, -1
				mov rbx, 38
				mov r14w, -42
				add r14w, r14w
				add rbx, rax
			}
		}
		asm (out rax = v1, inout xmm3 = v5, clobbers(r11, r12, r15, rbx, rcx, rdi))
		{
			mov r11, -1
			mov r12, -1
			mov r15, -1
			mov rbx, -1
			mov rcx, -1
			mov rdi, -1
			mov rax, v2
		}
		asm (out v6, clobbers(r13, r14, r15, rbx, rsi, xmm0, xmm1, xmm11, xmm2, xmm8, xmm9))
		{
			mov r13, -1
			mov r14, -1
			mov r15, -1
			mov rbx, -1
			mov rsi, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm8, xmm8
			pcmpeqd xmm9, xmm9
			mov v6, v2
		}
		asm (in xmm14 = v5, inout v7, clobbers(r11, r15, r8, rax, xmm0, xmm12, xmm3, xmm4, xmm9))
		{
			mov r11, -1
			mov r15, -1
			mov r8, -1
			mov rax, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm9, xmm9
		}
		for (int i96 < 3)
		{
			asm (clobbers(rdi, xmm15)) { mov rdi, -1; pcmpeqd xmm15, xmm15 }
			v7 += (int32)1;
		}
		Check(19, "v0", (double)v0, 0);
		Check(19, "v1", (double)v1, 66);
		Check(19, "v2", (double)v2, 66);
		Check(19, "v3", (double)v3, -148);
		Check(19, "v4", (double)v4, -74);
		Check(19, "v5", (double)v5, 0);
		Check(19, "v6", (double)v6, 66);
		Check(19, "v7", (double)v7, 123);
	}
	[NoInline] static void Fn20(int64 pv0, int64 pv1, int64 pv2, int16 pv3, double pv4, int16 pv5)
	{
		int64 v0 = pv0;
		int64 v1 = pv1;
		int64 v2 = pv2;
		int16 v3 = pv3;
		double v4 = pv4;
		int16 v5 = pv5;
		int16 v6 = Id<int16>(43);
		int32 v7 = Id<int32>(19);
		float v8 = Id<float>(75);
		asm (out ax = v6, out v8, out rdx = v2, out r13w = v5, clobbers(r10, r12, r9, rbx))
		{
			mov r10, -1
			mov r12, -1
			mov r9, -1
			mov rbx, -1
			mov ax, -16
			xorps v8, v8
			mov rdx, v1
			mov r13w, ax
			add rdx, rdx
			add v0, rdx
		}
		asm (out v4, inout v1, out v7, in xmm13 = v8, out v0, clobbers(r13, r9, rcx, rdi, rsi))
		{
			mov r13, -1
			mov r9, -1
			mov rcx, -1
			mov rdi, -1
			mov rsi, -1
			xorps v4, v4
			mov v7, -48
			mov v0, v1
			add v0, v2
		}
		Check(20, "v0", (double)v0, 207);
		Check(20, "v1", (double)v1, 69);
		Check(20, "v2", (double)v2, 138);
		Check(20, "v3", (double)v3, 61);
		Check(20, "v4", (double)v4, 0);
		Check(20, "v5", (double)v5, -16);
		Check(20, "v6", (double)v6, -16);
		Check(20, "v7", (double)v7, -48);
		Check(20, "v8", (double)v8, 0);
	}
	[NoInline] static void Fn21(int32 pv0, double pv1, int32 pv2, int32 pv3, int16 pv4, float pv5)
	{
		int32 v0 = pv0;
		double v1 = pv1;
		int32 v2 = pv2;
		int32 v3 = pv3;
		int16 v4 = pv4;
		float v5 = pv5;
		int16 v6 = Id<int16>(67);
		int64 v7 = Id<int64>(-14);
		double v8 = Id<double>(-48);
		float v9 = Id<float>(35);
		bool f10 = v5 < v9;
		asm (in xmm6 = v5, out v8, out r12w = v6, clobbers(r11, r15, r8, rdx, xmm2, xmm4))
		{
			mov r11, -1
			mov r15, -1
			mov r8, -1
			mov rdx, -1
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm4, xmm4
			xorps v8, v8
			mov r12w, -14
			addsd v8, v8
		}
		if (f10)
		{
			asm (inout v1, inout v0, out v6, inout v2, inout v5, clobbers(r10, r12, r9, rdx, rsi, xmm11, xmm13, xmm15, xmm6, xmm7))
			{
				mov r10, -1
				mov r12, -1
				mov r9, -1
				mov rdx, -1
				mov rsi, -1
				pcmpeqd xmm11, xmm11
				pcmpeqd xmm13, xmm13
				pcmpeqd xmm15, xmm15
				pcmpeqd xmm6, xmm6
				pcmpeqd xmm7, xmm7
				mov v6, 48
				add v4, v6
				addss v5, v5
				addsd v1, v1
			}
		}
		asm (clobbers(r10, r14, r8, r9, rbx))
		{
			mov r10, -1
			mov r14, -1
			mov r8, -1
			mov r9, -1
			mov rbx, -1
		}
		bool f51 = v5 < v5;
		asm (inout v8, in v5, out v2, inout r12d = v3, clobbers(xmm0, xmm1, xmm14, xmm2, xmm5, xmm8))
		{
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm8, xmm8
			mov v2, v0
		}
		if (f51)
		{
			asm (out xmm2 = v5, in v3, in v8, out v6, in xmm10 = v9, clobbers(r8, rax, rbx, rdx))
			{
				mov r8, -1
				mov rax, -1
				mov rbx, -1
				mov rdx, -1
				movss xmm2, xmm10
				mov v6, -47
				add v2, v3
				add v2, v3
				addss xmm2, xmm2
			}
		}
		asm (in v3, clobbers(r12, r13, r8, rbx, rdx, xmm14, xmm2, xmm4))
		{
			mov r12, -1
			mov r13, -1
			mov r8, -1
			mov rbx, -1
			mov rdx, -1
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm4, xmm4
		}
		Check(21, "v0", (double)v0, 50);
		Check(21, "v1", (double)v1, 166);
		Check(21, "v2", (double)v2, 50);
		Check(21, "v3", (double)v3, -14);
		Check(21, "v4", (double)v4, -29);
		Check(21, "v5", (double)v5, -132);
		Check(21, "v6", (double)v6, 48);
		Check(21, "v7", (double)v7, -14);
		Check(21, "v8", (double)v8, 0);
		Check(21, "v9", (double)v9, 35);
	}
	[NoInline] static void Fn22(int32 pv0, int64 pv1, int64 pv2)
	{
		int32 v0 = pv0;
		int64 v1 = pv1;
		int64 v2 = pv2;
		bool f3 = v2 < v1;
		asm (inout v2, clobbers(xmm0, xmm10, xmm12, xmm13, xmm14, xmm2, xmm4, xmm7, xmm8))
		{
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm8, xmm8
			add v1, v2
			add v2, v2
		}
		if (f3)
		{
			asm (inout r9d = v0, clobbers(r11, r14, r15, rcx, rdi, rsi, xmm0, xmm2, xmm3, xmm5))
			{
				mov r11, -1
				mov r14, -1
				mov r15, -1
				mov rcx, -1
				mov rdi, -1
				mov rsi, -1
				pcmpeqd xmm0, xmm0
				pcmpeqd xmm2, xmm2
				pcmpeqd xmm3, xmm3
				pcmpeqd xmm5, xmm5
				add r9d, r9d
			}
		}
		asm (inout v0, out r15 = v2, clobbers(r11, r12, r8, rbx, rdx))
		{
			mov r11, -1
			mov r12, -1
			mov r8, -1
			mov rbx, -1
			mov rdx, -1
			mov r15, -29
			add r15, v1
			add r15, v1
			add v1, r15
			add r15, r15
		}
		asm (inout v0, in v1, clobbers(r11, r15, r9, rax, rdx, xmm13, xmm14, xmm8, xmm9))
		{
			mov r11, -1
			mov r15, -1
			mov r9, -1
			mov rax, -1
			mov rdx, -1
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm8, xmm8
			pcmpeqd xmm9, xmm9
			add v0, v0
			add v0, v0
		}
		Check(22, "v0", (double)v0, -168);
		Check(22, "v1", (double)v1, -32);
		Check(22, "v2", (double)v2, -62);
	}
	[NoInline] static void Fn23(float pv0, float pv1, double pv2)
	{
		float v0 = pv0;
		float v1 = pv1;
		double v2 = pv2;
		v0 = (float)(v0 + v0);
		asm (out v2, clobbers(xmm14, xmm2))
		{
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm2, xmm2
			xorps v2, v2
		}
		v2 = (double)(v2 + v2);
		asm (out v1, in xmm1 = v0, inout v2, clobbers(r10, r12, r13, rax, rdi, rsi))
		{
			mov r10, -1
			mov r12, -1
			mov r13, -1
			mov rax, -1
			mov rdi, -1
			mov rsi, -1
			movss v1, xmm1
			addss v1, v1
			addss v1, v1
			addsd v2, v2
			addss v1, xmm1
		}
		Check(23, "v0", (double)v0, -146);
		Check(23, "v1", (double)v1, -730);
		Check(23, "v2", (double)v2, 0);
	}
	[NoInline] static void Fn24(double pv0, float pv1, int64 pv2)
	{
		double v0 = pv0;
		float v1 = pv1;
		int64 v2 = pv2;
		asm (out v2, clobbers(r12, rbx, rcx, rdx, rsi))
		{
			mov r12, -1
			mov rbx, -1
			mov rcx, -1
			mov rdx, -1
			mov rsi, -1
			mov v2, 31
		}
		v1 = (float)(v1 + v1);
		asm (out v1, out xmm6 = v0, out v2, clobbers(r10, r13, r14, rdi, rdx, rsi))
		{
			mov r10, -1
			mov r13, -1
			mov r14, -1
			mov rdi, -1
			mov rdx, -1
			mov rsi, -1
			xorps v1, v1
			xorps xmm6, xmm6
			mov v2, 12
			addsd xmm6, xmm6
			add v2, v2
		}
		v2 = v2 / Id<int64>(10) + (int64)(Id<int32>(1) << Id<int32>(10));
		Check(24, "v0", (double)v0, 0);
		Check(24, "v1", (double)v1, 0);
		Check(24, "v2", (double)v2, 1026);
	}
	[NoInline] static void Fn25(int32 pv0, int64 pv1, int32 pv2, float pv3, int64 pv4, int32 pv5)
	{
		int32 v0 = pv0;
		int64 v1 = pv1;
		int32 v2 = pv2;
		float v3 = pv3;
		int64 v4 = pv4;
		int32 v5 = pv5;
		asm (clobbers(r13, r14, rax, rcx, xmm11))
		{
			mov r13, -1
			mov r14, -1
			mov rax, -1
			mov rcx, -1
			pcmpeqd xmm11, xmm11
		}
		asm (out rdx = v4, inout v5, clobbers(r8, r9, rax, rbx, rsi))
		{
			mov r8, -1
			mov r9, -1
			mov rax, -1
			mov rbx, -1
			mov rsi, -1
			mov rdx, 1
			add v5, v5
			add v5, v5
		}
		for (int i25 < 3)
		{
			asm (clobbers(rdx, xmm5)) { mov rdx, -1; pcmpeqd xmm5, xmm5 }
			v0 += (int32)1;
		}
		asm (clobbers(rdx, xmm1, xmm11, xmm3, xmm4))
		{
			mov rdx, -1
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm4, xmm4
		}
		Check(25, "v0", (double)v0, -2);
		Check(25, "v1", (double)v1, 46);
		Check(25, "v2", (double)v2, -63);
		Check(25, "v3", (double)v3, -32);
		Check(25, "v4", (double)v4, 1);
		Check(25, "v5", (double)v5, 80);
	}
	[NoInline] static void Fn26(int16 pv0, int64 pv1, int32 pv2, int16 pv3, int64 pv4, double pv5)
	{
		int16 v0 = pv0;
		int64 v1 = pv1;
		int32 v2 = pv2;
		int16 v3 = pv3;
		int64 v4 = pv4;
		double v5 = pv5;
		int16 v6 = Id<int16>(-45);
		int64 v7 = Id<int64>(80);
		asm (in v2, inout r12w = v0, in v1, inout v4, out v5, clobbers(r10, r11, r13, r14, r9, rbx, xmm15))
		{
			mov r10, -1
			mov r11, -1
			mov r13, -1
			mov r14, -1
			mov r9, -1
			mov rbx, -1
			pcmpeqd xmm15, xmm15
			xorps v5, v5
			add r12w, r12w
			add v4, v1
		}
		asm (inout v6, out rax = v7, out v3, out r15d = v2, inout v1, clobbers(r8, rbx, rdx, rsi, xmm0, xmm1, xmm12, xmm13, xmm2, xmm6, xmm7))
		{
			mov r8, -1
			mov rbx, -1
			mov rdx, -1
			mov rsi, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm7, xmm7
			mov rax, v1
			mov v3, 48
			mov r15d, 17
			add v0, v6
		}
		asm (clobbers(r15, rdi, xmm14))
		{
			mov r15, -1
			mov rdi, -1
			pcmpeqd xmm14, xmm14
		}
		v1 = (int64)(v1 + v1);
		asm (in v1, inout v0, in r10 = v7, inout v2, clobbers(r11, rbx, rcx))
		{
			mov r11, -1
			mov rbx, -1
			mov rcx, -1
			add v2, v2
			add v2, v2
			add v0, v0
			add v0, v0
		}
		Check(26, "v0", (double)v0, -708);
		Check(26, "v1", (double)v1, -78);
		Check(26, "v2", (double)v2, 68);
		Check(26, "v3", (double)v3, 48);
		Check(26, "v4", (double)v4, 36);
		Check(26, "v5", (double)v5, 0);
		Check(26, "v6", (double)v6, -45);
		Check(26, "v7", (double)v7, -39);
	}
	[NoInline] static void Fn27(int32 pv0, int32 pv1, int64 pv2, int16 pv3, int64 pv4, double pv5)
	{
		int32 v0 = pv0;
		int32 v1 = pv1;
		int64 v2 = pv2;
		int16 v3 = pv3;
		int64 v4 = pv4;
		double v5 = pv5;
		int32 v6 = Id<int32>(81);
		int16 v7 = Id<int16>(-51);
		asm (out v0, out ebx = v6, in v5, out v1, clobbers(r10, r11, r12, r14, r8, rax))
		{
			mov r10, -1
			mov r11, -1
			mov r12, -1
			mov r14, -1
			mov r8, -1
			mov rax, -1
			mov v0, -24
			mov ebx, v0
			mov v1, v0
		}
		v2 = (int64)(v2 + v2);
		bool f21 = v7 < v7;
		asm (in r8w = v3, inout v6, out v0, out esi = v1, in v2, clobbers(r11, r14, r9, rax, rdi, rdx))
		{
			mov r11, -1
			mov r14, -1
			mov r9, -1
			mov rax, -1
			mov rdi, -1
			mov rdx, -1
			mov v0, v6
			mov esi, v6
			add esi, v0
			add v0, v6
			add v0, v0
			add v0, v0
		}
		if (f21)
		{
			asm (inout eax = v6, clobbers(r10, r13, r14, rsi))
			{
				mov r10, -1
				mov r13, -1
				mov r14, -1
				mov rsi, -1
				add eax, eax
				add eax, v1
				add eax, v1
			}
		}
		for (int i50 < 3)
		{
			asm (clobbers(r14, xmm11)) { mov r14, -1; pcmpeqd xmm11, xmm11 }
			v0 += (int32)1;
		}
		asm (out edx = v1, inout v3, in v4, clobbers(xmm11, xmm2, xmm4, xmm5))
		{
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm5, xmm5
			mov edx, -44
			add v3, v3
			add v2, v4
		}
		Check(27, "v0", (double)v0, -189);
		Check(27, "v1", (double)v1, -44);
		Check(27, "v2", (double)v2, 43);
		Check(27, "v3", (double)v3, -104);
		Check(27, "v4", (double)v4, 31);
		Check(27, "v5", (double)v5, -67);
		Check(27, "v6", (double)v6, -24);
		Check(27, "v7", (double)v7, -51);
	}
	[NoInline] static void Fn28(int32 pv0, int32 pv1, double pv2, int32 pv3, int16 pv4, int32 pv5)
	{
		int32 v0 = pv0;
		int32 v1 = pv1;
		double v2 = pv2;
		int32 v3 = pv3;
		int16 v4 = pv4;
		int32 v5 = pv5;
		int16 v6 = Id<int16>(-24);
		int16 v7 = Id<int16>(-29);
		int16 v8 = Id<int16>(82);
		v6 = (int16)(v6 + v8);
		asm (in xmm8 = v2, out r15w = v6, out si = v4, clobbers(r11, r14, r8, r9, rdi, rdx, xmm0, xmm12, xmm13, xmm4, xmm9))
		{
			mov r11, -1
			mov r14, -1
			mov r8, -1
			mov r9, -1
			mov rdi, -1
			mov rdx, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm9, xmm9
			mov r15w, -22
			mov si, r15w
			add r15w, v8
			add v8, r15w
		}
		asm (in v2, inout v4, out v7, out ecx = v1, out v8, clobbers(r11, r14, r8, r9, rbx, rsi, xmm10, xmm11, xmm12, xmm3, xmm4, xmm5, xmm8, xmm9))
		{
			mov r11, -1
			mov r14, -1
			mov r8, -1
			mov r9, -1
			mov rbx, -1
			mov rsi, -1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm8, xmm8
			pcmpeqd xmm9, xmm9
			mov v7, 41
			mov ecx, v0
			mov v8, v7
			add v7, v6
		}
		v1 = v1 / Id<int32>(3) + (int32)(Id<int32>(1) << Id<int32>(3));
		bool f50 = v5 < v5;
		asm (out v5, clobbers(r11, r13, r15))
		{
			mov r11, -1
			mov r13, -1
			mov r15, -1
			mov v5, v0
			add v3, v5
			add v3, v5
			add v5, v5
		}
		if (f50)
		{
			asm (inout r10w = v6, out bx = v8, out dx = v7, out r15d = v5, inout r14d = v3, clobbers(r12, r13, r9, rdi, xmm1, xmm10, xmm11, xmm12, xmm4, xmm5, xmm7, xmm8, xmm9))
			{
				mov r12, -1
				mov r13, -1
				mov r9, -1
				mov rdi, -1
				pcmpeqd xmm1, xmm1
				pcmpeqd xmm10, xmm10
				pcmpeqd xmm11, xmm11
				pcmpeqd xmm12, xmm12
				pcmpeqd xmm4, xmm4
				pcmpeqd xmm5, xmm5
				pcmpeqd xmm7, xmm7
				pcmpeqd xmm8, xmm8
				pcmpeqd xmm9, xmm9
				mov bx, -35
				mov dx, bx
				mov r15d, v0
			}
		}
		bool f83 = v0 < v5;
		asm (in ecx = v1, clobbers(r11, r13, r14, r15, rdi))
		{
			mov r11, -1
			mov r13, -1
			mov r14, -1
			mov r15, -1
			mov rdi, -1
			add v0, ecx
			add v0, ecx
		}
		if (f83)
		{
			asm (inout v0, inout v8, clobbers(r15, rbx, rdx, rsi))
			{
				mov r15, -1
				mov rbx, -1
				mov rdx, -1
				mov rsi, -1
				add v6, v8
				add v6, v8
				add v8, v6
				add v7, v8
			}
		}
		Check(28, "v0", (double)v0, 162);
		Check(28, "v1", (double)v1, 37);
		Check(28, "v2", (double)v2, -68);
		Check(28, "v3", (double)v3, 188);
		Check(28, "v4", (double)v4, -22);
		Check(28, "v5", (double)v5, 176);
		Check(28, "v6", (double)v6, 142);
		Check(28, "v7", (double)v7, 284);
		Check(28, "v8", (double)v8, 183);
	}
	[NoInline] static void Fn29(float pv0, double pv1, double pv2, int64 pv3)
	{
		float v0 = pv0;
		double v1 = pv1;
		double v2 = pv2;
		int64 v3 = pv3;
		asm (in v0, out xmm3 = v1, inout v3, clobbers(r15, r9, rdi, xmm1, xmm10, xmm11, xmm12, xmm14, xmm15, xmm2, xmm6, xmm9))
		{
			mov r15, -1
			mov r9, -1
			mov rdi, -1
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm9, xmm9
			xorps xmm3, xmm3
		}
		asm (inout xmm6 = v1, in xmm2 = v2, in xmm8 = v0, in r14 = v3, clobbers(xmm10, xmm13))
		{
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm13, xmm13
			addsd xmm6, xmm6
			addsd xmm6, xmm2
			addsd xmm6, xmm6
		}
		asm (inout xmm10 = v0, inout v3, clobbers(r10, r14, rdi, rdx, xmm0))
		{
			mov r10, -1
			mov r14, -1
			mov rdi, -1
			mov rdx, -1
			pcmpeqd xmm0, xmm0
			addss xmm10, xmm10
		}
		asm (out v2, out r8 = v3, in v1, clobbers(r9, xmm1, xmm12, xmm13, xmm2, xmm3, xmm6, xmm7, xmm8, xmm9))
		{
			mov r9, -1
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm8, xmm8
			pcmpeqd xmm9, xmm9
			movsd v2, v1
			mov r8, 37
			add r8, r8
			addsd v2, v2
			addsd v2, v1
			addsd v2, v2
		}
		Check(29, "v0", (double)v0, -134);
		Check(29, "v1", (double)v1, 50);
		Check(29, "v2", (double)v2, 300);
		Check(29, "v3", (double)v3, 74);
	}
	[NoInline] static void Fn30(int32 pv0, double pv1, int64 pv2, int64 pv3, float pv4, int16 pv5)
	{
		int32 v0 = pv0;
		double v1 = pv1;
		int64 v2 = pv2;
		int64 v3 = pv3;
		float v4 = pv4;
		int16 v5 = pv5;
		int16 v6 = Id<int16>(-24);
		v6 = (int16)(v6 + v5);
		asm (out v1, in v0, out r13 = v3, inout r10w = v6, out v5, clobbers(r12, r15, r8, r9, rdi, xmm0, xmm1, xmm11, xmm15, xmm3, xmm5, xmm8, xmm9))
		{
			mov r12, -1
			mov r15, -1
			mov r8, -1
			mov r9, -1
			mov rdi, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm8, xmm8
			pcmpeqd xmm9, xmm9
			xorps v1, v1
			mov r13, -19
			mov v5, r10w
			addsd v1, v1
		}
		asm (in v6, in di = v5, inout ebx = v0, clobbers(r8, rax, xmm1, xmm11, xmm12, xmm13, xmm2, xmm9))
		{
			mov r8, -1
			mov rax, -1
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm9, xmm9
		}
		Check(30, "v0", (double)v0, 16);
		Check(30, "v1", (double)v1, 0);
		Check(30, "v2", (double)v2, -43);
		Check(30, "v3", (double)v3, -19);
		Check(30, "v4", (double)v4, 89);
		Check(30, "v5", (double)v5, -97);
		Check(30, "v6", (double)v6, -97);
	}
	[NoInline] static void Fn31(int32 pv0, int64 pv1, int32 pv2, double pv3, int64 pv4, int16 pv5)
	{
		int32 v0 = pv0;
		int64 v1 = pv1;
		int32 v2 = pv2;
		double v3 = pv3;
		int64 v4 = pv4;
		int16 v5 = pv5;
		int32 v6 = Id<int32>(-63);
		int16 v7 = Id<int16>(54);
		float v8 = Id<float>(-81);
		int16 v9 = Id<int16>(2);
		int64 v10 = Id<int64>(-70);
		asm (out v10, inout v6, in r11d = v2, inout xmm0 = v8, clobbers(r14, r8, rax, rbx, rsi, xmm1, xmm10, xmm11, xmm15, xmm3, xmm4, xmm5))
		{
			mov r14, -1
			mov r8, -1
			mov rax, -1
			mov rbx, -1
			mov rsi, -1
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm5, xmm5
			mov v10, -37
			addss xmm0, xmm0
			add v10, v10
			add v10, v10
			add v6, v6
		}
		asm (inout v2, inout v8, out r12w = v9, inout v3, clobbers(r10, r13, r9, rax, rdx, rsi))
		{
			mov r10, -1
			mov r13, -1
			mov r9, -1
			mov rax, -1
			mov rdx, -1
			mov rsi, -1
			mov r12w, 42
			add r12w, r12w
			add v2, v2
			addsd v3, v3
			add v2, v2
		}
		asm (inout esi = v6, clobbers(r15, r8, rdi))
		{
			mov r15, -1
			mov r8, -1
			mov rdi, -1
		}
		v10 = (int64)(v10 + v4);
		bool f52 = v4 < v10;
		asm (clobbers(r11, r12, r13, r14, rbx))
		{
			mov r11, -1
			mov r12, -1
			mov r13, -1
			mov r14, -1
			mov rbx, -1
		}
		if (f52)
		{
			asm (clobbers(r11, r13, r15, rax, rsi))
			{
				mov r11, -1
				mov r13, -1
				mov r15, -1
				mov rax, -1
				mov rsi, -1
			}
		}
		v2 = Id<int32>(v2);
		Check(31, "v0", (double)v0, -47);
		Check(31, "v1", (double)v1, -34);
		Check(31, "v2", (double)v2, 140);
		Check(31, "v3", (double)v3, -106);
		Check(31, "v4", (double)v4, -36);
		Check(31, "v5", (double)v5, -30);
		Check(31, "v6", (double)v6, -126);
		Check(31, "v7", (double)v7, 54);
		Check(31, "v8", (double)v8, -162);
		Check(31, "v9", (double)v9, 84);
		Check(31, "v10", (double)v10, -184);
	}
	[NoInline] static void Fn32(float pv0, int32 pv1, int16 pv2, int16 pv3, int16 pv4, float pv5)
	{
		float v0 = pv0;
		int32 v1 = pv1;
		int16 v2 = pv2;
		int16 v3 = pv3;
		int16 v4 = pv4;
		float v5 = pv5;
		int64 v6 = Id<int64>(63);
		asm (out rsi = v6, inout ecx = v1, clobbers(r10, r11, r8, xmm0, xmm12, xmm14, xmm15, xmm3))
		{
			mov r10, -1
			mov r11, -1
			mov r8, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm3, xmm3
			mov rsi, 33
		}
		asm (out bx = v4, inout v6, in r9w = v2, in r13w = v3, in v5, clobbers(rax, xmm1, xmm12, xmm5, xmm6, xmm7))
		{
			mov rax, -1
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm7, xmm7
			mov bx, r13w
			add bx, r9w
			add v6, v6
		}
		asm (clobbers(r10, r11, r12, r14, r15, rsi))
		{
			mov r10, -1
			mov r11, -1
			mov r12, -1
			mov r14, -1
			mov r15, -1
			mov rsi, -1
		}
		bool f40 = v2 < v4;
		asm (in v5, out v6, clobbers(r10, r14, r15, rax, rdx))
		{
			mov r10, -1
			mov r14, -1
			mov r15, -1
			mov rax, -1
			mov rdx, -1
			mov v6, -18
			add v6, v6
			add v6, v6
		}
		if (f40)
		{
			asm (in v3, inout xmm0 = v5, out r10w = v4, in v0, clobbers(r14, r8, xmm1, xmm10, xmm11, xmm15, xmm4, xmm5, xmm7, xmm8))
			{
				mov r14, -1
				mov r8, -1
				pcmpeqd xmm1, xmm1
				pcmpeqd xmm10, xmm10
				pcmpeqd xmm11, xmm11
				pcmpeqd xmm15, xmm15
				pcmpeqd xmm4, xmm4
				pcmpeqd xmm5, xmm5
				pcmpeqd xmm7, xmm7
				pcmpeqd xmm8, xmm8
				mov r10w, v3
				addss xmm0, v0
				addss xmm0, v0
			}
		}
		v6 = (int64)(v6 + v6);
		Check(32, "v0", (double)v0, 38);
		Check(32, "v1", (double)v1, -56);
		Check(32, "v2", (double)v2, -86);
		Check(32, "v3", (double)v3, -40);
		Check(32, "v4", (double)v4, -126);
		Check(32, "v5", (double)v5, 34);
		Check(32, "v6", (double)v6, -144);
	}
	[NoInline] static void Fn33(float pv0, int64 pv1, double pv2, int16 pv3, int16 pv4, int16 pv5)
	{
		float v0 = pv0;
		int64 v1 = pv1;
		double v2 = pv2;
		int16 v3 = pv3;
		int16 v4 = pv4;
		int16 v5 = pv5;
		int32 v6 = Id<int32>(-78);
		bool f7 = v0 < v0;
		asm (clobbers(xmm15))
		{
			pcmpeqd xmm15, xmm15
		}
		if (f7)
		{
			asm (out v5, inout v4, out xmm11 = v0, inout xmm14 = v2, out v1, clobbers(r12, r14, rdx, xmm1, xmm15, xmm2, xmm5))
			{
				mov r12, -1
				mov r14, -1
				mov rdx, -1
				pcmpeqd xmm1, xmm1
				pcmpeqd xmm15, xmm15
				pcmpeqd xmm2, xmm2
				pcmpeqd xmm5, xmm5
				mov v5, v4
				xorps xmm11, xmm11
				mov v1, 45
				add v4, v4
			}
		}
		asm (out rbx = v1, clobbers(r12, rax, rcx, rdi, rdx, xmm0, xmm12, xmm3, xmm4, xmm6, xmm7, xmm9))
		{
			mov r12, -1
			mov rax, -1
			mov rcx, -1
			mov rdi, -1
			mov rdx, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm9, xmm9
			mov rbx, -18
			add rbx, rbx
			add rbx, rbx
		}
		bool f47 = v1 < v1;
		asm (out r13 = v1, inout r12w = v4, inout v2, inout v3, in v6, clobbers(r8, rbx, xmm11, xmm13, xmm14, xmm5, xmm6, xmm8))
		{
			mov r8, -1
			mov rbx, -1
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm8, xmm8
			mov r13, 3
			addsd v2, v2
			add v3, v5
			add v3, r12w
			add v5, r12w
		}
		if (f47)
		{
			asm (in xmm8 = v2, clobbers(r12, r15, r8, rax, rcx, rdx))
			{
				mov r12, -1
				mov r15, -1
				mov r8, -1
				mov rax, -1
				mov rcx, -1
				mov rdx, -1
			}
		}
		v4 = Id<int16>(v4);
		Check(33, "v0", (double)v0, -60);
		Check(33, "v1", (double)v1, 3);
		Check(33, "v2", (double)v2, -40);
		Check(33, "v3", (double)v3, -76);
		Check(33, "v4", (double)v4, -36);
		Check(33, "v5", (double)v5, -19);
		Check(33, "v6", (double)v6, -78);
	}
	[NoInline] static void Fn34(double pv0, double pv1, double pv2, double pv3, int64 pv4, int16 pv5)
	{
		double v0 = pv0;
		double v1 = pv1;
		double v2 = pv2;
		double v3 = pv3;
		int64 v4 = pv4;
		int16 v5 = pv5;
		int32 v6 = Id<int32>(13);
		int64 v7 = Id<int64>(-81);
		asm (out v3, in v7, in v1, out v4, inout v6, clobbers(r12, xmm2))
		{
			mov r12, -1
			pcmpeqd xmm2, xmm2
			movsd v3, v1
			mov v4, v7
			addsd v3, v1
		}
		bool f16 = v1 < v1;
		asm (out v4, inout xmm14 = v2, clobbers(r10, r11, r13, rbx, rcx, rdi, xmm0, xmm15, xmm2, xmm5, xmm6, xmm8, xmm9))
		{
			mov r10, -1
			mov r11, -1
			mov r13, -1
			mov rbx, -1
			mov rcx, -1
			mov rdi, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm8, xmm8
			pcmpeqd xmm9, xmm9
			mov v4, -42
			add v4, v4
			addsd xmm14, v0
			add v4, v4
			add v4, v4
		}
		if (f16)
		{
			asm (out v3, in v0, out bx = v5, out v7, clobbers(r11, r14, r9, rax))
			{
				mov r11, -1
				mov r14, -1
				mov r9, -1
				mov rax, -1
				movsd v3, v0
				mov bx, -44
				mov v7, 10
				addsd v3, v0
				add bx, bx
				addsd v3, v0
			}
		}
		v6 = v6 / Id<int32>(10) + (int32)(Id<int32>(1) << Id<int32>(10));
		asm (clobbers(r11, r8, rax))
		{
			mov r11, -1
			mov r8, -1
			mov rax, -1
		}
		v4 = (int64)(v4 + v4);
		bool f62 = v1 < v3;
		asm (inout v0, out xmm6 = v2, out esi = v6, clobbers(r15, r8, r9, rdx))
		{
			mov r15, -1
			mov r8, -1
			mov r9, -1
			mov rdx, -1
			movsd xmm6, v1
			mov esi, 11
			addsd xmm6, v0
		}
		if (f62)
		{
			asm (inout v2, out xmm1 = v0, clobbers(r10, r11, r14, r15, rdi, rsi, xmm0, xmm3, xmm8))
			{
				mov r10, -1
				mov r11, -1
				mov r14, -1
				mov r15, -1
				mov rdi, -1
				mov rsi, -1
				pcmpeqd xmm0, xmm0
				pcmpeqd xmm3, xmm3
				pcmpeqd xmm8, xmm8
				movsd xmm1, v2
				addsd xmm1, v2
				addsd v2, v2
				addsd xmm1, v2
				addsd v2, xmm1
			}
		}
		v1 = (double)(v1 + v2);
		Check(34, "v0", (double)v0, 220);
		Check(34, "v1", (double)v1, 341);
		Check(34, "v2", (double)v2, 330);
		Check(34, "v3", (double)v3, 22);
		Check(34, "v4", (double)v4, -672);
		Check(34, "v5", (double)v5, 2);
		Check(34, "v6", (double)v6, 11);
		Check(34, "v7", (double)v7, -81);
	}
	[NoInline] static void Fn35(int16 pv0, int64 pv1, double pv2, int16 pv3, int32 pv4, int16 pv5)
	{
		int16 v0 = pv0;
		int64 v1 = pv1;
		double v2 = pv2;
		int16 v3 = pv3;
		int32 v4 = pv4;
		int16 v5 = pv5;
		asm (in r13 = v1, inout v3, out xmm1 = v2, clobbers(r12, r9, rdx))
		{
			mov r12, -1
			mov r9, -1
			mov rdx, -1
			xorps xmm1, xmm1
			addsd xmm1, xmm1
			add v3, v3
			add v0, v3
		}
		asm (in r14d = v4, in r13w = v3, out xmm6 = v2, out rax = v1, inout cx = v5, clobbers(r8))
		{
			mov r8, -1
			xorps xmm6, xmm6
			mov rax, -7
			add v0, cx
			add v0, r13w
		}
		asm (in v0, clobbers(r15, xmm1, xmm11, xmm13, xmm14, xmm2, xmm3))
		{
			mov r15, -1
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm3, xmm3
		}
		asm (out r9 = v1, clobbers(r11, r12, rax, rcx, rdx, xmm0, xmm1, xmm10, xmm4, xmm5, xmm6, xmm9))
		{
			mov r11, -1
			mov r12, -1
			mov rax, -1
			mov rcx, -1
			mov rdx, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm9, xmm9
			mov r9, 19
			add r9, r9
			add r9, r9
		}
		asm (inout xmm3 = v2, out r11d = v4, out v0, clobbers(r12, r9, rdi, rdx))
		{
			mov r12, -1
			mov r9, -1
			mov rdi, -1
			mov rdx, -1
			mov r11d, -33
			mov v0, -29
			add r11d, r11d
			add v0, v0
			addsd xmm3, xmm3
			add r11d, r11d
		}
		Check(35, "v0", (double)v0, -58);
		Check(35, "v1", (double)v1, 76);
		Check(35, "v2", (double)v2, 0);
		Check(35, "v3", (double)v3, -8);
		Check(35, "v4", (double)v4, -132);
		Check(35, "v5", (double)v5, 18);
	}
	[NoInline] static void Fn36(int64 pv0, int16 pv1, int16 pv2, int16 pv3)
	{
		int64 v0 = pv0;
		int16 v1 = pv1;
		int16 v2 = pv2;
		int16 v3 = pv3;
		asm (in v1, inout r8w = v2, inout v3, in v0, clobbers(r12, rbx, rsi))
		{
			mov r12, -1
			mov rbx, -1
			mov rsi, -1
			add v3, v3
			add r8w, r8w
			add r8w, r8w
			add v3, r8w
		}
		asm (clobbers(r11, r8, rbx, xmm10, xmm11, xmm14, xmm3, xmm5, xmm7, xmm8, xmm9))
		{
			mov r11, -1
			mov r8, -1
			mov rbx, -1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm8, xmm8
			pcmpeqd xmm9, xmm9
		}
		asm (inout v3, out v2, clobbers(r12, r9, rdi))
		{
			mov r12, -1
			mov r9, -1
			mov rdi, -1
			mov v2, 15
			add v2, v3
			add v3, v3
			add v3, v2
		}
		Check(36, "v0", (double)v0, -61);
		Check(36, "v1", (double)v1, 4);
		Check(36, "v2", (double)v2, -443);
		Check(36, "v3", (double)v3, -1359);
	}
	[NoInline] static void Fn37(int64 pv0, int64 pv1, int32 pv2, int64 pv3)
	{
		int64 v0 = pv0;
		int64 v1 = pv1;
		int32 v2 = pv2;
		int64 v3 = pv3;
		v2 = v2 / Id<int32>(3) + (int32)(Id<int32>(1) << Id<int32>(3));
		for (int i5 < 3)
		{
			asm (clobbers(r13, xmm9)) { mov r13, -1; pcmpeqd xmm9, xmm9 }
			v2 += (int32)1;
		}
		v0 = (int64)(v0 + v3);
		asm (in v1, clobbers(r11, r14, r9, xmm10, xmm12, xmm14, xmm15, xmm4, xmm5, xmm7, xmm8))
		{
			mov r11, -1
			mov r14, -1
			mov r9, -1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm8, xmm8
			add v3, v1
			add v3, v1
		}
		asm (clobbers(r10, r11, r13, r14, r15, r9, xmm14, xmm3, xmm4, xmm7, xmm9))
		{
			mov r10, -1
			mov r11, -1
			mov r13, -1
			mov r14, -1
			mov r15, -1
			mov r9, -1
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm9, xmm9
		}
		Check(37, "v0", (double)v0, -85);
		Check(37, "v1", (double)v1, 19);
		Check(37, "v2", (double)v2, 35);
		Check(37, "v3", (double)v3, 24);
	}
	[NoInline] static void Fn38(int32 pv0, int64 pv1, int32 pv2, int16 pv3, float pv4, double pv5)
	{
		int32 v0 = pv0;
		int64 v1 = pv1;
		int32 v2 = pv2;
		int16 v3 = pv3;
		float v4 = pv4;
		double v5 = pv5;
		int32 v6 = Id<int32>(49);
		int64 v7 = Id<int64>(-80);
		float v8 = Id<float>(65);
		int32 v9 = Id<int32>(21);
		asm (clobbers(r10, r15, rdi))
		{
			mov r10, -1
			mov r15, -1
			mov rdi, -1
		}
		asm (in xmm4 = v8, inout xmm1 = v5, inout xmm13 = v4, clobbers(rdi, xmm11, xmm12, xmm2))
		{
			mov rdi, -1
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm2, xmm2
			addsd xmm1, xmm1
			addsd xmm1, xmm1
		}
		asm (in v3, inout v7, out v2, clobbers(r10, rbx, xmm1, xmm10, xmm14, xmm15, xmm2, xmm5, xmm6, xmm8, xmm9))
		{
			mov r10, -1
			mov rbx, -1
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm8, xmm8
			pcmpeqd xmm9, xmm9
			mov v2, -15
			add v2, v2
			add v2, v2
			add v2, v2
		}
		asm (in xmm14 = v4, in v5, inout v9, clobbers(r13))
		{
			mov r13, -1
			add v0, v9
			add v9, v6
			add v9, v0
			add v9, v6
		}
		v9 = v9 / Id<int32>(3) + (int32)(Id<int32>(1) << Id<int32>(3));
		Check(38, "v0", (double)v0, 47);
		Check(38, "v1", (double)v1, 0);
		Check(38, "v2", (double)v2, -120);
		Check(38, "v3", (double)v3, -22);
		Check(38, "v4", (double)v4, 82);
		Check(38, "v5", (double)v5, 104);
		Check(38, "v6", (double)v6, 49);
		Check(38, "v7", (double)v7, -80);
		Check(38, "v8", (double)v8, 65);
		Check(38, "v9", (double)v9, 63);
	}
	[NoInline] static void Fn39(int64 pv0, int64 pv1, int16 pv2, int64 pv3, double pv4, int32 pv5)
	{
		int64 v0 = pv0;
		int64 v1 = pv1;
		int16 v2 = pv2;
		int64 v3 = pv3;
		double v4 = pv4;
		int32 v5 = pv5;
		int16 v6 = Id<int16>(-9);
		bool f7 = v4 < v4;
		asm (clobbers(r8, rbx, xmm0, xmm1, xmm10, xmm13, xmm15, xmm7, xmm9))
		{
			mov r8, -1
			mov rbx, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm9, xmm9
		}
		if (f7)
		{
			asm (clobbers(r12, r8, rcx, rdi, rsi))
			{
				mov r12, -1
				mov r8, -1
				mov rcx, -1
				mov rdi, -1
				mov rsi, -1
			}
		}
		bool f31 = v4 < v4;
		asm (clobbers(r12, rdi, rsi, xmm0, xmm11, xmm5, xmm6))
		{
			mov r12, -1
			mov rdi, -1
			mov rsi, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm6, xmm6
		}
		if (f31)
		{
			asm (inout xmm12 = v4, clobbers(xmm1, xmm10, xmm11, xmm13, xmm14, xmm15, xmm3))
			{
				pcmpeqd xmm1, xmm1
				pcmpeqd xmm10, xmm10
				pcmpeqd xmm11, xmm11
				pcmpeqd xmm13, xmm13
				pcmpeqd xmm14, xmm14
				pcmpeqd xmm15, xmm15
				pcmpeqd xmm3, xmm3
				addsd xmm12, xmm12
				addsd xmm12, xmm12
			}
		}
		asm (in rcx = v0, inout v5, inout v4, inout v3, clobbers(r11, r15, rbx, rdi, rdx))
		{
			mov r11, -1
			mov r15, -1
			mov rbx, -1
			mov rdi, -1
			mov rdx, -1
			add v1, rcx
			add v3, v1
			add v3, v3
			addsd v4, v4
		}
		v1 = (int64)(v1 + v1);
		Check(39, "v0", (double)v0, -9);
		Check(39, "v1", (double)v1, 130);
		Check(39, "v2", (double)v2, -72);
		Check(39, "v3", (double)v3, 34);
		Check(39, "v4", (double)v4, 106);
		Check(39, "v5", (double)v5, 3);
		Check(39, "v6", (double)v6, -9);
	}
	[NoInline] static void Fn40(float pv0, float pv1, int16 pv2, int32 pv3, int64 pv4, float pv5)
	{
		float v0 = pv0;
		float v1 = pv1;
		int16 v2 = pv2;
		int32 v3 = pv3;
		int64 v4 = pv4;
		float v5 = pv5;
		float v6 = Id<float>(87);
		float v7 = Id<float>(48);
		double v8 = Id<double>(82);
		int64 v9 = Id<int64>(80);
		bool f10 = v0 < v0;
		asm (in v3, inout v5, clobbers(r10, r13, r14, rbx, rcx, xmm10, xmm4))
		{
			mov r10, -1
			mov r13, -1
			mov r14, -1
			mov rbx, -1
			mov rcx, -1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm4, xmm4
			addss v5, v5
			addss v5, v6
		}
		if (f10)
		{
			asm (out v4, out v8, inout v7, in v5, in rdx = v9, clobbers(r11, r14, r8, rbx, rdi, xmm2, xmm6))
			{
				mov r11, -1
				mov r14, -1
				mov r8, -1
				mov rbx, -1
				mov rdi, -1
				pcmpeqd xmm2, xmm2
				pcmpeqd xmm6, xmm6
				mov v4, rdx
				xorps v8, v8
				addsd v8, v8
			}
		}
		asm (in ebx = v3, inout v7, inout r13 = v9, out v0, clobbers(r10, r8, rcx, rdi))
		{
			mov r10, -1
			mov r8, -1
			mov rcx, -1
			mov rdi, -1
			movss v0, v7
			add r13, r13
			add r13, r13
			addss v0, v0
		}
		for (int i50 < 3)
		{
			asm (clobbers(r15, xmm0)) { mov r15, -1; pcmpeqd xmm0, xmm0 }
			v2 += (int16)1;
		}
		asm (out cx = v2, out v3, inout xmm4 = v5, inout rdx = v4, inout v7, clobbers(r10, r11, r15, r8, r9, rbx))
		{
			mov r10, -1
			mov r11, -1
			mov r15, -1
			mov r8, -1
			mov r9, -1
			mov rbx, -1
			mov cx, -33
			mov v3, 35
			add cx, cx
			addss xmm4, xmm4
			addss xmm4, v0
		}
		v1 = (float)(v1 + v6);
		v0 = (float)(v0 + v0);
		Check(40, "v0", (double)v0, 192);
		Check(40, "v1", (double)v1, 98);
		Check(40, "v2", (double)v2, -66);
		Check(40, "v3", (double)v3, 35);
		Check(40, "v4", (double)v4, -72);
		Check(40, "v5", (double)v5, 214);
		Check(40, "v6", (double)v6, 87);
		Check(40, "v7", (double)v7, 48);
		Check(40, "v8", (double)v8, 82);
		Check(40, "v9", (double)v9, 320);
	}
	[NoInline] static void Fn41(int64 pv0, float pv1, double pv2, float pv3, int64 pv4, float pv5)
	{
		int64 v0 = pv0;
		float v1 = pv1;
		double v2 = pv2;
		float v3 = pv3;
		int64 v4 = pv4;
		float v5 = pv5;
		int64 v6 = Id<int64>(23);
		int16 v7 = Id<int16>(-39);
		int16 v8 = Id<int16>(-67);
		int16 v9 = Id<int16>(-63);
		int32 v10 = Id<int32>(-41);
		int64 v11 = Id<int64>(-56);
		int16 v12 = Id<int16>(-71);
		asm (out v11, in v12, inout xmm4 = v1, clobbers(r10, r15, rdi, rdx))
		{
			mov r10, -1
			mov r15, -1
			mov rdi, -1
			mov rdx, -1
			mov v11, 5
			addss xmm4, v3
		}
		bool f22 = v12 < v9;
		asm (inout v2, out bx = v7, inout rcx = v0, clobbers(r13, r9, rax, rdi, xmm15, xmm5, xmm8))
		{
			mov r13, -1
			mov r9, -1
			mov rax, -1
			mov rdi, -1
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm8, xmm8
			mov bx, -2
			add bx, bx
		}
		if (f22)
		{
			asm (clobbers(r12, r8, r9, rsi, xmm10))
			{
				mov r12, -1
				mov r8, -1
				mov r9, -1
				mov rsi, -1
				pcmpeqd xmm10, xmm10
			}
		}
		Check(41, "v0", (double)v0, -24);
		Check(41, "v1", (double)v1, 81);
		Check(41, "v2", (double)v2, 87);
		Check(41, "v3", (double)v3, 1);
		Check(41, "v4", (double)v4, 72);
		Check(41, "v5", (double)v5, -40);
		Check(41, "v6", (double)v6, 23);
		Check(41, "v7", (double)v7, -4);
		Check(41, "v8", (double)v8, -67);
		Check(41, "v9", (double)v9, -63);
		Check(41, "v10", (double)v10, -41);
		Check(41, "v11", (double)v11, 5);
		Check(41, "v12", (double)v12, -71);
	}
	[NoInline] static void Fn42(int16 pv0, int16 pv1, float pv2, float pv3)
	{
		int16 v0 = pv0;
		int16 v1 = pv1;
		float v2 = pv2;
		float v3 = pv3;
		for (int i4 < 3)
		{
			asm (clobbers(r10, xmm5)) { mov r10, -1; pcmpeqd xmm5, xmm5 }
			v0 += (int16)1;
		}
		asm (clobbers(r13, r8, xmm0, xmm14, xmm15, xmm5, xmm7))
		{
			mov r13, -1
			mov r8, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm7, xmm7
		}
		v1 = (int16)(v1 + v1);
		v0 = (int16)(v0 + v0);
		asm (clobbers(r10, r15, rbx, rcx, rdx, rsi, xmm11, xmm13, xmm4, xmm9))
		{
			mov r10, -1
			mov r15, -1
			mov rbx, -1
			mov rcx, -1
			mov rdx, -1
			mov rsi, -1
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm9, xmm9
		}
		Check(42, "v0", (double)v0, 2);
		Check(42, "v1", (double)v1, 34);
		Check(42, "v2", (double)v2, 14);
		Check(42, "v3", (double)v3, 70);
	}
	[NoInline] static void Fn43(double pv0, int64 pv1, int16 pv2, double pv3, double pv4, int16 pv5)
	{
		double v0 = pv0;
		int64 v1 = pv1;
		int16 v2 = pv2;
		double v3 = pv3;
		double v4 = pv4;
		int16 v5 = pv5;
		int64 v6 = Id<int64>(6);
		int64 v7 = Id<int64>(4);
		int64 v8 = Id<int64>(90);
		int64 v9 = Id<int64>(72);
		double v10 = Id<double>(24);
		float v11 = Id<float>(39);
		asm (clobbers(r11, rbx, rdi))
		{
			mov r11, -1
			mov rbx, -1
			mov rdi, -1
		}
		asm (inout xmm1 = v10, in v3, out v2, out v4, clobbers(r14, r9, rax, xmm5, xmm8))
		{
			mov r14, -1
			mov r9, -1
			mov rax, -1
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm8, xmm8
			mov v2, -18
			movsd v4, v3
			addsd v4, xmm1
			addsd v4, v4
			addsd v4, v4
			addsd v4, v4
		}
		asm (out v0, in dx = v5, out v6, clobbers(r8, rax, rsi))
		{
			mov r8, -1
			mov rax, -1
			mov rsi, -1
			movsd v0, v4
			mov v6, 20
			add v2, dx
			add v6, v6
			add v2, dx
		}
		bool f43 = v6 < v7;
		asm (out r10w = v5, clobbers(xmm11, xmm2, xmm6, xmm9))
		{
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm9, xmm9
			mov r10w, v2
			add r10w, v2
		}
		if (f43)
		{
			asm (out r11w = v5, out v0, clobbers(r10, r12, r13, r9, rbx, rsi))
			{
				mov r10, -1
				mov r12, -1
				mov r13, -1
				mov r9, -1
				mov rbx, -1
				mov rsi, -1
				mov r11w, 8
				movsd v0, v10
				add r11w, r11w
			}
		}
		Check(43, "v0", (double)v0, 120);
		Check(43, "v1", (double)v1, -74);
		Check(43, "v2", (double)v2, 48);
		Check(43, "v3", (double)v3, -9);
		Check(43, "v4", (double)v4, 120);
		Check(43, "v5", (double)v5, 96);
		Check(43, "v6", (double)v6, 40);
		Check(43, "v7", (double)v7, 4);
		Check(43, "v8", (double)v8, 90);
		Check(43, "v9", (double)v9, 72);
		Check(43, "v10", (double)v10, 24);
		Check(43, "v11", (double)v11, 39);
	}
	[NoInline] static void Fn44(int64 pv0, double pv1, double pv2)
	{
		int64 v0 = pv0;
		double v1 = pv1;
		double v2 = pv2;
		asm (out v1, out rdi = v0, clobbers(rdx, xmm11, xmm13, xmm14, xmm2, xmm4, xmm6, xmm8, xmm9))
		{
			mov rdx, -1
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm8, xmm8
			pcmpeqd xmm9, xmm9
			movsd v1, v2
			mov rdi, 46
		}
		asm (inout v1, out xmm9 = v2, in r12 = v0, clobbers(r15, r9, xmm1, xmm12, xmm14, xmm15, xmm2, xmm3, xmm5, xmm6, xmm8))
		{
			mov r15, -1
			mov r9, -1
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm8, xmm8
			movsd xmm9, v1
			addsd xmm9, xmm9
		}
		asm (in v2, clobbers(r11, xmm0, xmm1, xmm10, xmm6, xmm7, xmm8, xmm9))
		{
			mov r11, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm8, xmm8
			pcmpeqd xmm9, xmm9
		}
		Check(44, "v0", (double)v0, 46);
		Check(44, "v1", (double)v1, 6);
		Check(44, "v2", (double)v2, 12);
	}
	[NoInline] static void Fn45(int64 pv0, double pv1, int64 pv2, float pv3, int16 pv4, float pv5)
	{
		int64 v0 = pv0;
		double v1 = pv1;
		int64 v2 = pv2;
		float v3 = pv3;
		int16 v4 = pv4;
		float v5 = pv5;
		int64 v6 = Id<int64>(49);
		int16 v7 = Id<int16>(-35);
		v3 = (float)(v3 + v5);
		asm (out v5, inout v4, in v2, clobbers(r11, r12, xmm10, xmm11, xmm12, xmm15, xmm3, xmm5, xmm6, xmm7, xmm9))
		{
			mov r11, -1
			mov r12, -1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm9, xmm9
			movss v5, v3
			addss v5, v3
			add v6, v2
			addss v5, v3
			add v6, v2
		}
		Check(45, "v0", (double)v0, -21);
		Check(45, "v1", (double)v1, -30);
		Check(45, "v2", (double)v2, -84);
		Check(45, "v3", (double)v3, 39);
		Check(45, "v4", (double)v4, -4);
		Check(45, "v5", (double)v5, 117);
		Check(45, "v6", (double)v6, -119);
		Check(45, "v7", (double)v7, -35);
	}
	[NoInline] static void Fn46(int16 pv0, int64 pv1, float pv2, int16 pv3, int64 pv4, float pv5)
	{
		int16 v0 = pv0;
		int64 v1 = pv1;
		float v2 = pv2;
		int16 v3 = pv3;
		int64 v4 = pv4;
		float v5 = pv5;
		int32 v6 = Id<int32>(-53);
		int32 v7 = Id<int32>(-1);
		int16 v8 = Id<int16>(-65);
		asm (out v3, out v0, in r14w = v8, in v7, out v2, clobbers(r10, r12, r13, r15, rax, rbx, xmm1, xmm11, xmm12, xmm13, xmm14, xmm2, xmm4, xmm5, xmm9))
		{
			mov r10, -1
			mov r12, -1
			mov r13, -1
			mov r15, -1
			mov rax, -1
			mov rbx, -1
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm9, xmm9
			mov v3, -19
			mov v0, 9
			xorps v2, v2
			add v3, r14w
			add v3, v3
		}
		asm (inout ecx = v7, in r11d = v6, in v8, inout xmm15 = v5, inout v1, clobbers(r15, r8, r9, rax, xmm10, xmm11, xmm3, xmm7, xmm8))
		{
			mov r15, -1
			mov r8, -1
			mov r9, -1
			mov rax, -1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm8, xmm8
			add ecx, r11d
		}
		Check(46, "v0", (double)v0, 9);
		Check(46, "v1", (double)v1, 79);
		Check(46, "v2", (double)v2, 0);
		Check(46, "v3", (double)v3, -168);
		Check(46, "v4", (double)v4, -65);
		Check(46, "v5", (double)v5, 71);
		Check(46, "v6", (double)v6, -53);
		Check(46, "v7", (double)v7, -54);
		Check(46, "v8", (double)v8, -65);
	}
	[NoInline] static void Fn47(double pv0, int16 pv1, double pv2, int16 pv3, int64 pv4, int32 pv5)
	{
		double v0 = pv0;
		int16 v1 = pv1;
		double v2 = pv2;
		int16 v3 = pv3;
		int64 v4 = pv4;
		int32 v5 = pv5;
		float v6 = Id<float>(-28);
		int64 v7 = Id<int64>(-15);
		int32 v8 = Id<int32>(55);
		asm (out r14 = v7, clobbers(r11, rdx, xmm12, xmm2, xmm3, xmm5, xmm6, xmm8))
		{
			mov r11, -1
			mov rdx, -1
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm8, xmm8
			mov r14, -18
			add r14, r14
			add r14, r14
			add r14, r14
			add r14, r14
		}
		asm (inout v0, clobbers(r13, xmm11, xmm12, xmm13, xmm14, xmm15, xmm7))
		{
			mov r13, -1
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm7, xmm7
			addsd v0, v0
			addsd v0, v0
			addsd v0, v0
		}
		bool f38 = v7 < v4;
		asm (out v6, in v1, out xmm7 = v0, inout v4, in v7, clobbers(r10, r9, rax, rbx, rcx, rsi))
		{
			mov r10, -1
			mov r9, -1
			mov rax, -1
			mov rbx, -1
			mov rcx, -1
			mov rsi, -1
			xorps v6, v6
			movsd xmm7, v2
			add v4, v4
			addsd xmm7, v2
			add v4, v7
			addsd xmm7, xmm7
		}
		if (f38)
		{
			asm (inout v5, in v4, clobbers(r9, rax, rdi, rdx, xmm0, xmm13, xmm15, xmm7))
			{
				mov r9, -1
				mov rax, -1
				mov rdi, -1
				mov rdx, -1
				pcmpeqd xmm0, xmm0
				pcmpeqd xmm13, xmm13
				pcmpeqd xmm15, xmm15
				pcmpeqd xmm7, xmm7
				add v5, v5
			}
		}
		asm (out v4, inout r11d = v8, clobbers(rdi))
		{
			mov rdi, -1
			mov v4, -27
			add r11d, v5
			add v4, v4
		}
		bool f76 = v1 < v1;
		asm (inout v3, in v8, inout v1, clobbers(r13, rdx, xmm4))
		{
			mov r13, -1
			mov rdx, -1
			pcmpeqd xmm4, xmm4
			add v1, v3
			add v1, v3
			add v3, v3
			add v1, v3
		}
		if (f76)
		{
			asm (out r9 = v7, in r12w = v1, inout v3, out r15d = v5, clobbers(rcx, rdx, rsi))
			{
				mov rcx, -1
				mov rdx, -1
				mov rsi, -1
				mov r9, v4
				mov r15d, v8
				add r9, r9
			}
		}
		asm (in r11w = v1, clobbers(xmm6, xmm8, xmm9))
		{
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm8, xmm8
			pcmpeqd xmm9, xmm9
		}
		Check(47, "v0", (double)v0, 288);
		Check(47, "v1", (double)v1, 131);
		Check(47, "v2", (double)v2, 72);
		Check(47, "v3", (double)v3, 74);
		Check(47, "v4", (double)v4, -54);
		Check(47, "v5", (double)v5, 136);
		Check(47, "v6", (double)v6, 0);
		Check(47, "v7", (double)v7, -288);
		Check(47, "v8", (double)v8, 191);
	}
	[NoInline] static void Fn48(int32 pv0, double pv1, int32 pv2, int32 pv3, int16 pv4, int32 pv5)
	{
		int32 v0 = pv0;
		double v1 = pv1;
		int32 v2 = pv2;
		int32 v3 = pv3;
		int16 v4 = pv4;
		int32 v5 = pv5;
		int64 v6 = Id<int64>(65);
		int16 v7 = Id<int16>(-45);
		bool f8 = v0 < v5;
		asm (inout v0, in v5, clobbers(r12, r15, rsi))
		{
			mov r12, -1
			mov r15, -1
			mov rsi, -1
			add v3, v5
			add v0, v3
		}
		if (f8)
		{
			asm (out v7, inout v2, inout v4, in rdi = v6, clobbers(r12, r13, r8, r9, rax, rcx, xmm6, xmm7))
			{
				mov r12, -1
				mov r13, -1
				mov r8, -1
				mov r9, -1
				mov rax, -1
				mov rcx, -1
				pcmpeqd xmm6, xmm6
				pcmpeqd xmm7, xmm7
				mov v7, 49
				add v2, v2
				add v7, v4
				add v7, v4
				add v7, v7
			}
		}
		bool f36 = v7 < v7;
		asm (clobbers(r12, r14, r8, rsi))
		{
			mov r12, -1
			mov r14, -1
			mov r8, -1
			mov rsi, -1
		}
		if (f36)
		{
			asm (in r10 = v6, inout v0, out v4, in v5, clobbers(r12, r14, r8, rdx, rsi, xmm13, xmm4))
			{
				mov r12, -1
				mov r14, -1
				mov r8, -1
				mov rdx, -1
				mov rsi, -1
				pcmpeqd xmm13, xmm13
				pcmpeqd xmm4, xmm4
				mov v4, -15
				add v0, v0
				add v0, v0
				add v0, v5
			}
		}
		Check(48, "v0", (double)v0, 3);
		Check(48, "v1", (double)v1, 43);
		Check(48, "v2", (double)v2, 45);
		Check(48, "v3", (double)v3, -48);
		Check(48, "v4", (double)v4, 75);
		Check(48, "v5", (double)v5, 31);
		Check(48, "v6", (double)v6, 65);
		Check(48, "v7", (double)v7, -45);
	}
	[NoInline] static void Fn49(float pv0, double pv1, float pv2, int64 pv3, int32 pv4, int64 pv5)
	{
		float v0 = pv0;
		double v1 = pv1;
		float v2 = pv2;
		int64 v3 = pv3;
		int32 v4 = pv4;
		int64 v5 = pv5;
		int32 v6 = Id<int32>(-17);
		float v7 = Id<float>(-1);
		double v8 = Id<double>(-14);
		int64 v9 = Id<int64>(54);
		int16 v10 = Id<int16>(-65);
		asm (inout v7, in edi = v6, clobbers(r14, r8, rdx))
		{
			mov r14, -1
			mov r8, -1
			mov rdx, -1
			addss v7, v7
			addss v7, v7
			addss v7, v7
			addss v7, v7
		}
		asm (out v6, out v1, out rdx = v5, clobbers(xmm0, xmm12, xmm13, xmm14, xmm3, xmm5, xmm7, xmm9))
		{
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm9, xmm9
			mov v6, 15
			xorps v1, v1
			mov rdx, -48
			add v6, v6
			add v6, v6
			add rdx, rdx
		}
		v8 = (double)(v8 + v8);
		asm (inout v0, out r12d = v6, clobbers(r13, r14, r9, rdi, rdx, rsi, xmm7))
		{
			mov r13, -1
			mov r14, -1
			mov r9, -1
			mov rdi, -1
			mov rdx, -1
			mov rsi, -1
			pcmpeqd xmm7, xmm7
			mov r12d, 38
			addss v0, v0
			add r12d, r12d
			addss v0, v7
		}
		bool f53 = v4 < v6;
		asm (in xmm6 = v8, clobbers(r13, rax, rdx))
		{
			mov r13, -1
			mov rax, -1
			mov rdx, -1
		}
		if (f53)
		{
			asm (clobbers(rbx, rdi, rsi))
			{
				mov rbx, -1
				mov rdi, -1
				mov rsi, -1
			}
		}
		v4 = v4 / Id<int32>(7) + (int32)(Id<int32>(1) << Id<int32>(7));
		asm (out v8, out xmm10 = v1, clobbers(r10, rbx, rcx))
		{
			mov r10, -1
			mov rbx, -1
			mov rcx, -1
			xorps v8, v8
			movsd xmm10, v8
			addsd v8, xmm10
			addsd v8, xmm10
			addsd xmm10, xmm10
			addsd xmm10, xmm10
		}
		Check(49, "v0", (double)v0, 8);
		Check(49, "v1", (double)v1, 0);
		Check(49, "v2", (double)v2, 25);
		Check(49, "v3", (double)v3, -64);
		Check(49, "v4", (double)v4, 137);
		Check(49, "v5", (double)v5, -96);
		Check(49, "v6", (double)v6, 76);
		Check(49, "v7", (double)v7, -16);
		Check(49, "v8", (double)v8, 0);
		Check(49, "v9", (double)v9, 54);
		Check(49, "v10", (double)v10, -65);
	}
	[NoInline] static void Fn50(float pv0, int64 pv1, int64 pv2, int64 pv3, int16 pv4, int64 pv5)
	{
		float v0 = pv0;
		int64 v1 = pv1;
		int64 v2 = pv2;
		int64 v3 = pv3;
		int16 v4 = pv4;
		int64 v5 = pv5;
		float v6 = Id<float>(-35);
		int16 v7 = Id<int16>(0);
		int16 v8 = Id<int16>(-26);
		int64 v9 = Id<int64>(-89);
		asm (inout v0, out r11w = v7, clobbers(xmm11, xmm4))
		{
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm4, xmm4
			mov r11w, 1
			add r11w, r11w
			addss v0, v0
		}
		v3 = v3 / Id<int64>(10) + (int64)(Id<int32>(1) << Id<int32>(10));
		Check(50, "v0", (double)v0, -16);
		Check(50, "v1", (double)v1, 12);
		Check(50, "v2", (double)v2, 62);
		Check(50, "v3", (double)v3, 1023);
		Check(50, "v4", (double)v4, -38);
		Check(50, "v5", (double)v5, -1);
		Check(50, "v6", (double)v6, -35);
		Check(50, "v7", (double)v7, 2);
		Check(50, "v8", (double)v8, -26);
		Check(50, "v9", (double)v9, -89);
	}
	[NoInline] static void Fn51(int16 pv0, int16 pv1, int16 pv2, float pv3, int64 pv4, int64 pv5)
	{
		int16 v0 = pv0;
		int16 v1 = pv1;
		int16 v2 = pv2;
		float v3 = pv3;
		int64 v4 = pv4;
		int64 v5 = pv5;
		float v6 = Id<float>(-32);
		bool f7 = v1 < v2;
		asm (out xmm6 = v6, in di = v2, clobbers(r10, r11, r15, r8, rbx, rsi, xmm0, xmm5))
		{
			mov r10, -1
			mov r11, -1
			mov r15, -1
			mov r8, -1
			mov rbx, -1
			mov rsi, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm5, xmm5
			movss xmm6, v3
			add v0, di
			add v0, di
			addss xmm6, v3
		}
		if (f7)
		{
			asm (in ax = v2, inout rdx = v4, inout bx = v0, out xmm0 = v3, clobbers(r10, xmm1, xmm10, xmm13, xmm15, xmm2, xmm3, xmm7))
			{
				mov r10, -1
				pcmpeqd xmm1, xmm1
				pcmpeqd xmm10, xmm10
				pcmpeqd xmm13, xmm13
				pcmpeqd xmm15, xmm15
				pcmpeqd xmm2, xmm2
				pcmpeqd xmm3, xmm3
				pcmpeqd xmm7, xmm7
				xorps xmm0, xmm0
				add v1, ax
				add v1, ax
				add rdx, rdx
				addss xmm0, xmm0
			}
		}
		asm (inout r11 = v4, in di = v0, clobbers(r12, r13, r8, r9, rbx, rcx, xmm13, xmm14, xmm3, xmm4, xmm7, xmm8))
		{
			mov r12, -1
			mov r13, -1
			mov r8, -1
			mov r9, -1
			mov rbx, -1
			mov rcx, -1
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm8, xmm8
			add r11, v5
		}
		asm (in v0, out v1, in r14w = v2, clobbers(r13, xmm10, xmm15, xmm2, xmm4, xmm5, xmm6, xmm9))
		{
			mov r13, -1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm9, xmm9
			mov v1, v0
			add v1, r14w
			add v1, r14w
			add v1, v0
			add v1, v1
		}
		asm (in v2, in v3, out r11w = v0, in v5, clobbers(r12, rcx, xmm2, xmm7, xmm9))
		{
			mov r12, -1
			mov rcx, -1
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm9, xmm9
			mov r11w, v2
			add v1, v2
			add v1, r11w
			add r11w, r11w
			add v4, v5
		}
		bool f87 = v0 < v1;
		asm (in r15w = v2, inout v3, out v6, in v0, clobbers(r10, rax, rcx))
		{
			mov r10, -1
			mov rax, -1
			mov rcx, -1
			movss v6, v3
			addss v3, v3
			addss v3, v3
		}
		if (f87)
		{
			asm (clobbers(r15, xmm7))
			{
				mov r15, -1
				pcmpeqd xmm7, xmm7
			}
		}
		asm (in r8w = v2, out di = v0, out v3, inout v4, clobbers(rax, xmm10, xmm12, xmm15, xmm2, xmm3, xmm6, xmm8, xmm9))
		{
			mov rax, -1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm8, xmm8
			pcmpeqd xmm9, xmm9
			mov di, r8w
			xorps v3, v3
			addss v3, v3
			addss v3, v3
			add v4, v4
			add di, di
		}
		bool f123 = v2 < v1;
		asm (in v5, in v1, out r11w = v2, clobbers(r14, rbx, rdx, xmm10, xmm13, xmm3, xmm5, xmm7))
		{
			mov r14, -1
			mov rbx, -1
			mov rdx, -1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm7, xmm7
			mov r11w, v1
			add r11w, v1
			add r11w, r11w
		}
		if (f123)
		{
			asm (out r8w = v0, inout v3, in v1, inout v6, clobbers(r11, r12, r9, xmm11, xmm4))
			{
				mov r11, -1
				mov r12, -1
				mov r9, -1
				pcmpeqd xmm11, xmm11
				pcmpeqd xmm4, xmm4
				mov r8w, v1
			}
		}
		Check(51, "v0", (double)v0, 104);
		Check(51, "v1", (double)v1, 104);
		Check(51, "v2", (double)v2, 416);
		Check(51, "v3", (double)v3, 0);
		Check(51, "v4", (double)v4, -60);
		Check(51, "v5", (double)v5, -1);
		Check(51, "v6", (double)v6, -28);
	}
	[NoInline] static void Fn52(int64 pv0, int16 pv1, int32 pv2, int16 pv3, int32 pv4, int64 pv5)
	{
		int64 v0 = pv0;
		int16 v1 = pv1;
		int32 v2 = pv2;
		int16 v3 = pv3;
		int32 v4 = pv4;
		int64 v5 = pv5;
		int64 v6 = Id<int64>(78);
		asm (inout v5, clobbers(r12, r13, r15, r9, rdi))
		{
			mov r12, -1
			mov r13, -1
			mov r15, -1
			mov r9, -1
			mov rdi, -1
			add v5, v5
		}
		asm (clobbers(r11, r13, r14, rcx, xmm1, xmm11, xmm8))
		{
			mov r11, -1
			mov r13, -1
			mov r14, -1
			mov rcx, -1
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm8, xmm8
		}
		Check(52, "v0", (double)v0, 47);
		Check(52, "v1", (double)v1, -87);
		Check(52, "v2", (double)v2, 68);
		Check(52, "v3", (double)v3, -31);
		Check(52, "v4", (double)v4, -14);
		Check(52, "v5", (double)v5, -36);
		Check(52, "v6", (double)v6, 78);
	}
	[NoInline] static void Fn53(int32 pv0, float pv1, float pv2, float pv3, double pv4, int64 pv5)
	{
		int32 v0 = pv0;
		float v1 = pv1;
		float v2 = pv2;
		float v3 = pv3;
		double v4 = pv4;
		int64 v5 = pv5;
		double v6 = Id<double>(21);
		int64 v7 = Id<int64>(9);
		asm (clobbers(r14, r8, r9, rbx))
		{
			mov r14, -1
			mov r8, -1
			mov r9, -1
			mov rbx, -1
		}
		asm (out v3, inout v6, in v5, clobbers(rcx, xmm0, xmm10, xmm13, xmm14, xmm2, xmm4))
		{
			mov rcx, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm4, xmm4
			movss v3, v2
			addsd v6, v4
			addss v3, v3
		}
		asm (in xmm13 = v3, inout rax = v5, out v7, out xmm1 = v4, inout xmm2 = v6, clobbers(rcx, xmm11, xmm15, xmm4, xmm5, xmm6, xmm7, xmm8))
		{
			mov rcx, -1
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm8, xmm8
			mov v7, rax
			movsd xmm1, xmm2
			add v7, v7
			addsd xmm2, xmm1
			addsd xmm1, xmm2
		}
		v1 = (float)(v1 + v1);
		asm (in v3, clobbers(r8, r9, rax, rcx, rdx))
		{
			mov r8, -1
			mov r9, -1
			mov rax, -1
			mov rcx, -1
			mov rdx, -1
		}
		Check(53, "v0", (double)v0, -40);
		Check(53, "v1", (double)v1, 18);
		Check(53, "v2", (double)v2, -44);
		Check(53, "v3", (double)v3, -88);
		Check(53, "v4", (double)v4, 123);
		Check(53, "v5", (double)v5, -42);
		Check(53, "v6", (double)v6, 82);
		Check(53, "v7", (double)v7, -84);
	}
	[NoInline] static void Fn54(int64 pv0, float pv1, double pv2, int64 pv3, int32 pv4, double pv5)
	{
		int64 v0 = pv0;
		float v1 = pv1;
		double v2 = pv2;
		int64 v3 = pv3;
		int32 v4 = pv4;
		double v5 = pv5;
		int64 v6 = Id<int64>(-41);
		float v7 = Id<float>(-25);
		int32 v8 = Id<int32>(-84);
		float v9 = Id<float>(-16);
		double v10 = Id<double>(-77);
		double v11 = Id<double>(85);
		int32 v12 = Id<int32>(-89);
		asm (clobbers(r11, r14, r8, r9, rbx, rcx, xmm10, xmm11, xmm12, xmm14, xmm5))
		{
			mov r11, -1
			mov r14, -1
			mov r8, -1
			mov r9, -1
			mov rbx, -1
			mov rcx, -1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm5, xmm5
		}
		v6 = v6 / Id<int64>(3) + (int64)(Id<int32>(1) << Id<int32>(3));
		asm (out xmm2 = v11, out v5, out xmm4 = v9, out rax = v6, clobbers(r11, r12, rbx, rdi, rdx))
		{
			mov r11, -1
			mov r12, -1
			mov rbx, -1
			mov rdi, -1
			mov rdx, -1
			xorps xmm2, xmm2
			movsd v5, xmm2
			xorps xmm4, xmm4
			mov rax, 35
			add rax, rax
		}
		Check(54, "v0", (double)v0, 45);
		Check(54, "v1", (double)v1, 86);
		Check(54, "v2", (double)v2, -17);
		Check(54, "v3", (double)v3, 81);
		Check(54, "v4", (double)v4, 41);
		Check(54, "v5", (double)v5, 0);
		Check(54, "v6", (double)v6, 70);
		Check(54, "v7", (double)v7, -25);
		Check(54, "v8", (double)v8, -84);
		Check(54, "v9", (double)v9, 0);
		Check(54, "v10", (double)v10, -77);
		Check(54, "v11", (double)v11, 0);
		Check(54, "v12", (double)v12, -89);
	}
	[NoInline] static void Fn55(int64 pv0, int64 pv1, int64 pv2, int32 pv3)
	{
		int64 v0 = pv0;
		int64 v1 = pv1;
		int64 v2 = pv2;
		int32 v3 = pv3;
		asm (inout v2, in rax = v0, inout rdx = v1, in v3, clobbers(rbx, rcx, xmm0, xmm10, xmm11, xmm14, xmm15, xmm4, xmm7, xmm9))
		{
			mov rbx, -1
			mov rcx, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm9, xmm9
			add rdx, rax
			add rdx, rax
			add rdx, rax
		}
		asm (clobbers(r14, rax, rdx))
		{
			mov r14, -1
			mov rax, -1
			mov rdx, -1
		}
		bool f26 = v1 < v0;
		asm (clobbers(r10, r11, r13, rcx, rdx, xmm0, xmm1, xmm10, xmm11, xmm14, xmm2, xmm4, xmm6, xmm8))
		{
			mov r10, -1
			mov r11, -1
			mov r13, -1
			mov rcx, -1
			mov rdx, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm8, xmm8
		}
		if (f26)
		{
			asm (in r13 = v2, inout r15d = v3, clobbers(r10, r12, r14, rax, rdi, rdx))
			{
				mov r10, -1
				mov r12, -1
				mov r14, -1
				mov rax, -1
				mov rdi, -1
				mov rdx, -1
			}
		}
		asm (inout v0, clobbers(r12, r8, rax, rbx, xmm1, xmm2, xmm8))
		{
			mov r12, -1
			mov r8, -1
			mov rax, -1
			mov rbx, -1
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm8, xmm8
			add v0, v2
			add v2, v0
			add v0, v2
		}
		Check(55, "v0", (double)v0, 25);
		Check(55, "v1", (double)v1, 129);
		Check(55, "v2", (double)v2, 2);
		Check(55, "v3", (double)v3, -15);
	}
	[NoInline] static void Fn56(float pv0, float pv1, int64 pv2, float pv3)
	{
		float v0 = pv0;
		float v1 = pv1;
		int64 v2 = pv2;
		float v3 = pv3;
		asm (in v1, in v2, inout xmm9 = v0, clobbers(r10, rbx, rdx))
		{
			mov r10, -1
			mov rbx, -1
			mov rdx, -1
			addss xmm9, v1
			addss xmm9, v1
			addss xmm9, v1
			addss xmm9, v3
		}
		asm (clobbers(r10, r12, r13, rdx, xmm10, xmm2, xmm3, xmm4, xmm5, xmm8))
		{
			mov r10, -1
			mov r12, -1
			mov r13, -1
			mov rdx, -1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm8, xmm8
		}
		v1 = (float)(v1 + v1);
		bool f28 = v3 < v3;
		asm (inout v0, clobbers(xmm13, xmm3, xmm4, xmm5))
		{
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm5, xmm5
		}
		if (f28)
		{
			asm (clobbers(r10, r11, rcx, rdi, rsi, xmm0, xmm10, xmm12, xmm13, xmm14, xmm2, xmm3, xmm4, xmm5))
			{
				mov r10, -1
				mov r11, -1
				mov rcx, -1
				mov rdi, -1
				mov rsi, -1
				pcmpeqd xmm0, xmm0
				pcmpeqd xmm10, xmm10
				pcmpeqd xmm12, xmm12
				pcmpeqd xmm13, xmm13
				pcmpeqd xmm14, xmm14
				pcmpeqd xmm2, xmm2
				pcmpeqd xmm3, xmm3
				pcmpeqd xmm4, xmm4
				pcmpeqd xmm5, xmm5
			}
		}
		asm (in xmm0 = v1, inout xmm13 = v3, inout v2, clobbers(r11, r13, r14, r9, rsi))
		{
			mov r11, -1
			mov r13, -1
			mov r14, -1
			mov r9, -1
			mov rsi, -1
		}
		asm (in xmm1 = v3, clobbers(xmm0, xmm10, xmm11, xmm12, xmm2, xmm6, xmm8))
		{
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm8, xmm8
		}
		Check(56, "v0", (double)v0, 70);
		Check(56, "v1", (double)v1, 12);
		Check(56, "v2", (double)v2, -15);
		Check(56, "v3", (double)v3, 6);
	}
	[NoInline] static void Fn57(float pv0, double pv1, float pv2, double pv3, float pv4, int64 pv5)
	{
		float v0 = pv0;
		double v1 = pv1;
		float v2 = pv2;
		double v3 = pv3;
		float v4 = pv4;
		int64 v5 = pv5;
		float v6 = Id<float>(58);
		float v7 = Id<float>(-16);
		int64 v8 = Id<int64>(-60);
		v4 = (float)(v4 + v2);
		v5 = v5 / Id<int64>(3) + (int64)(Id<int32>(1) << Id<int32>(3));
		asm (in xmm15 = v2, in xmm7 = v3, out v6, out v8, out xmm9 = v1, clobbers(r15, rax, rdi, rsi, xmm0, xmm10, xmm2, xmm3, xmm4, xmm6))
		{
			mov r15, -1
			mov rax, -1
			mov rdi, -1
			mov rsi, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm6, xmm6
			movss v6, xmm15
			mov v8, v5
			movsd xmm9, xmm7
		}
		v5 = v5 / Id<int64>(3) + (int64)(Id<int32>(1) << Id<int32>(3));
		v7 = (float)(v7 + v7);
		bool f29 = v0 < v2;
		asm (in v4, clobbers(xmm10, xmm11, xmm12, xmm13, xmm2, xmm4, xmm5, xmm6, xmm9))
		{
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm9, xmm9
		}
		if (f29)
		{
			asm (inout xmm1 = v7, out v3, inout v8, clobbers(r11, r12, r13, r8, xmm13, xmm14, xmm4, xmm5))
			{
				mov r11, -1
				mov r12, -1
				mov r13, -1
				mov r8, -1
				pcmpeqd xmm13, xmm13
				pcmpeqd xmm14, xmm14
				pcmpeqd xmm4, xmm4
				pcmpeqd xmm5, xmm5
				xorps v3, v3
			}
		}
		Check(57, "v0", (double)v0, -29);
		Check(57, "v1", (double)v1, -14);
		Check(57, "v2", (double)v2, 2);
		Check(57, "v3", (double)v3, 0);
		Check(57, "v4", (double)v4, 60);
		Check(57, "v5", (double)v5, 14);
		Check(57, "v6", (double)v6, 2);
		Check(57, "v7", (double)v7, -32);
		Check(57, "v8", (double)v8, 18);
	}
	[NoInline] static void Fn58(int32 pv0, int64 pv1, int16 pv2, float pv3, int16 pv4, int64 pv5)
	{
		int32 v0 = pv0;
		int64 v1 = pv1;
		int16 v2 = pv2;
		float v3 = pv3;
		int16 v4 = pv4;
		int64 v5 = pv5;
		int32 v6 = Id<int32>(-4);
		double v7 = Id<double>(44);
		v5 = v5 / Id<int64>(3) + (int64)(Id<int32>(1) << Id<int32>(3));
		asm (in v7, inout v4, inout v3, out v5, clobbers(r10, r11))
		{
			mov r10, -1
			mov r11, -1
			mov v5, -15
			add v2, v4
			add v4, v2
			add v5, v5
		}
		v4 = (int16)(v4 + v4);
		v0 = v0 / Id<int32>(7) + (int32)(Id<int32>(1) << Id<int32>(7));
		asm (inout v0, in v7, inout v2, inout r12 = v1, inout v5, clobbers(xmm5))
		{
			pcmpeqd xmm5, xmm5
			add v2, v2
			add v0, v0
		}
		v4 = (int16)(v4 + v4);
		asm (in si = v4, in v1, out v6, in eax = v0, clobbers(r10, r12, r13, rcx, xmm0, xmm11, xmm4, xmm7))
		{
			mov r10, -1
			mov r12, -1
			mov r13, -1
			mov rcx, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm7, xmm7
			mov v6, -22
			add v6, eax
		}
		Check(58, "v0", (double)v0, 256);
		Check(58, "v1", (double)v1, 50);
		Check(58, "v2", (double)v2, 132);
		Check(58, "v3", (double)v3, -43);
		Check(58, "v4", (double)v4, 404);
		Check(58, "v5", (double)v5, -30);
		Check(58, "v6", (double)v6, 234);
		Check(58, "v7", (double)v7, 44);
	}
	[NoInline] static void Fn59(float pv0, int16 pv1, int16 pv2, int64 pv3, float pv4)
	{
		float v0 = pv0;
		int16 v1 = pv1;
		int16 v2 = pv2;
		int64 v3 = pv3;
		float v4 = pv4;
		asm (in v1, in si = v2, inout xmm8 = v4, out v0, in v3, clobbers(r13, xmm10, xmm15))
		{
			mov r13, -1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm15, xmm15
			movss v0, xmm8
			addss xmm8, xmm8
			addss v0, v0
			addss xmm8, v0
		}
		v1 = (int16)(v1 + v1);
		asm (in v4, inout r9 = v3, inout xmm14 = v0, inout v1, in v2, clobbers(rdi, xmm1, xmm3, xmm6, xmm8))
		{
			mov rdi, -1
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm8, xmm8
			add v1, v2
		}
		asm (in v1, out v4, clobbers(r10, r14, r8, r9, rdi, rsi))
		{
			mov r10, -1
			mov r14, -1
			mov r8, -1
			mov r9, -1
			mov rdi, -1
			mov rsi, -1
			movss v4, v0
			addss v4, v0
			addss v4, v4
			add v2, v1
			addss v4, v4
		}
		asm (in v2, clobbers(r14, r8, r9))
		{
			mov r14, -1
			mov r8, -1
			mov r9, -1
			add v1, v2
			add v1, v2
		}
		Check(59, "v0", (double)v0, 132);
		Check(59, "v1", (double)v1, -120);
		Check(59, "v2", (double)v2, -58);
		Check(59, "v3", (double)v3, 30);
		Check(59, "v4", (double)v4, 1056);
	}
	[NoInline] static void Fn60(int16 pv0, int16 pv1, int64 pv2, int64 pv3, int64 pv4, float pv5)
	{
		int16 v0 = pv0;
		int16 v1 = pv1;
		int64 v2 = pv2;
		int64 v3 = pv3;
		int64 v4 = pv4;
		float v5 = pv5;
		int16 v6 = Id<int16>(-35);
		asm (in v2, clobbers(r10, r13, r15, rax, rdi))
		{
			mov r10, -1
			mov r13, -1
			mov r15, -1
			mov rax, -1
			mov rdi, -1
		}
		v2 = (int64)(v2 + v2);
		asm (out v3, out v2, clobbers(r13, r15, r8, rdx))
		{
			mov r13, -1
			mov r15, -1
			mov r8, -1
			mov rdx, -1
			mov v3, -50
			mov v2, v4
			add v4, v3
			add v2, v4
			add v2, v3
		}
		bool f28 = v2 < v4;
		asm (in v4, out v6, in rdx = v2, out v5, in v1, clobbers(xmm13, xmm5))
		{
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm5, xmm5
			mov v6, v1
			xorps v5, v5
			addss v5, v5
			add v6, v6
			add v6, v6
		}
		if (f28)
		{
			asm (in v4, inout v1, clobbers(r15, r9, xmm0))
			{
				mov r15, -1
				mov r9, -1
				pcmpeqd xmm0, xmm0
				add v0, v1
			}
		}
		v6 = (int16)(v6 + v0);
		v2 = (int64)(v2 + v3);
		Check(60, "v0", (double)v0, 57);
		Check(60, "v1", (double)v1, 24);
		Check(60, "v2", (double)v2, -66);
		Check(60, "v3", (double)v3, -50);
		Check(60, "v4", (double)v4, -8);
		Check(60, "v5", (double)v5, 0);
		Check(60, "v6", (double)v6, 153);
	}
	[NoInline] static void Fn61(float pv0, int64 pv1, int32 pv2, int32 pv3, double pv4)
	{
		float v0 = pv0;
		int64 v1 = pv1;
		int32 v2 = pv2;
		int32 v3 = pv3;
		double v4 = pv4;
		asm (in xmm3 = v0, inout v1, inout edi = v2, inout ecx = v3, clobbers(r10, r13, rbx, rdx, rsi, xmm12, xmm5))
		{
			mov r10, -1
			mov r13, -1
			mov rbx, -1
			mov rdx, -1
			mov rsi, -1
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm5, xmm5
			add v1, v1
		}
		bool f16 = v4 < v4;
		asm (in r9 = v1, out xmm15 = v4, in r14d = v2, clobbers(r11, r8, rcx, rdi, xmm0, xmm1, xmm11, xmm12, xmm3, xmm4, xmm7))
		{
			mov r11, -1
			mov r8, -1
			mov rcx, -1
			mov rdi, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm7, xmm7
			xorps xmm15, xmm15
			add v3, r14d
			addsd xmm15, xmm15
			add v3, r14d
			addsd xmm15, xmm15
		}
		if (f16)
		{
			asm (inout esi = v2, in v1, out xmm14 = v0, clobbers(r13, r15, r8, rdi, rdx, xmm0, xmm10, xmm12, xmm13, xmm3, xmm5, xmm6, xmm8))
			{
				mov r13, -1
				mov r15, -1
				mov r8, -1
				mov rdi, -1
				mov rdx, -1
				pcmpeqd xmm0, xmm0
				pcmpeqd xmm10, xmm10
				pcmpeqd xmm12, xmm12
				pcmpeqd xmm13, xmm13
				pcmpeqd xmm3, xmm3
				pcmpeqd xmm5, xmm5
				pcmpeqd xmm6, xmm6
				pcmpeqd xmm8, xmm8
				xorps xmm14, xmm14
				add v3, esi
				add esi, v3
				add v3, esi
				add esi, v3
			}
		}
		Check(61, "v0", (double)v0, 72);
		Check(61, "v1", (double)v1, 56);
		Check(61, "v2", (double)v2, -51);
		Check(61, "v3", (double)v3, -115);
		Check(61, "v4", (double)v4, 0);
	}
	[NoInline] static void Fn62(int32 pv0, int64 pv1, float pv2, float pv3, int16 pv4, int16 pv5)
	{
		int32 v0 = pv0;
		int64 v1 = pv1;
		float v2 = pv2;
		float v3 = pv3;
		int16 v4 = pv4;
		int16 v5 = pv5;
		int32 v6 = Id<int32>(89);
		float v7 = Id<float>(-17);
		int32 v8 = Id<int32>(-39);
		int64 v9 = Id<int64>(-14);
		bool f10 = v1 < v1;
		asm (clobbers(r14, rcx, xmm0, xmm10, xmm11, xmm13, xmm5, xmm7, xmm9))
		{
			mov r14, -1
			mov rcx, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm9, xmm9
		}
		if (f10)
		{
			asm (out v9, out r15w = v5, out rbx = v1, in v8, in xmm4 = v2, clobbers(r10, r12, rax, rdx))
			{
				mov r10, -1
				mov r12, -1
				mov rax, -1
				mov rdx, -1
				mov v9, 32
				mov r15w, v4
				mov rbx, v9
				add rbx, v9
				add r15w, r15w
				add v4, r15w
			}
		}
		for (int i39 < 3)
		{
			asm (clobbers(rbx, xmm9)) { mov rbx, -1; pcmpeqd xmm9, xmm9 }
			v2 += (float)1;
		}
		v5 = (int16)(v5 + v5);
		asm (in v4, clobbers(r9, rax, rbx, rcx))
		{
			mov r9, -1
			mov rax, -1
			mov rbx, -1
			mov rcx, -1
		}
		asm (out xmm11 = v7, in rdi = v1, in esi = v6, out v8, inout v9, clobbers(r12, r14, r15, r8, r9, xmm0, xmm10, xmm12, xmm3, xmm4, xmm5, xmm6))
		{
			mov r12, -1
			mov r14, -1
			mov r15, -1
			mov r8, -1
			mov r9, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm6, xmm6
			xorps xmm11, xmm11
			mov v8, -7
			add v9, rdi
			add v8, esi
			addss xmm11, xmm11
		}
		asm (clobbers(rbx, xmm2))
		{
			mov rbx, -1
			pcmpeqd xmm2, xmm2
		}
		bool f77 = v0 < v0;
		asm (out eax = v0, in xmm10 = v2, inout v1, inout r9w = v5, in edx = v8, clobbers(r10, rdi))
		{
			mov r10, -1
			mov rdi, -1
			mov eax, edx
			add eax, edx
			add eax, edx
			add eax, edx
		}
		if (f77)
		{
			asm (inout v2, in xmm7 = v7, clobbers(r13, r8, xmm13, xmm4))
			{
				mov r13, -1
				mov r8, -1
				pcmpeqd xmm13, xmm13
				pcmpeqd xmm4, xmm4
				addss v2, v2
			}
		}
		Check(62, "v0", (double)v0, 328);
		Check(62, "v1", (double)v1, -44);
		Check(62, "v2", (double)v2, -13);
		Check(62, "v3", (double)v3, 25);
		Check(62, "v4", (double)v4, -80);
		Check(62, "v5", (double)v5, -20);
		Check(62, "v6", (double)v6, 89);
		Check(62, "v7", (double)v7, 0);
		Check(62, "v8", (double)v8, 82);
		Check(62, "v9", (double)v9, -58);
	}
	[NoInline] static void Fn63(int32 pv0, int32 pv1, double pv2, int64 pv3, int64 pv4, int64 pv5)
	{
		int32 v0 = pv0;
		int32 v1 = pv1;
		double v2 = pv2;
		int64 v3 = pv3;
		int64 v4 = pv4;
		int64 v5 = pv5;
		asm (inout v1, inout v4, out v3, inout r8d = v0, out r13 = v5, clobbers(r11, r14, r15, xmm0, xmm1, xmm13, xmm2, xmm3, xmm4, xmm5, xmm6, xmm9))
		{
			mov r11, -1
			mov r14, -1
			mov r15, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm9, xmm9
			mov v3, v4
			mov r13, v4
			add v4, r13
			add v1, v1
			add v3, v4
		}
		for (int i26 < 3)
		{
			asm (clobbers(r14, xmm10)) { mov r14, -1; pcmpeqd xmm10, xmm10 }
			v3 += (int64)1;
		}
		v5 = v5 / Id<int64>(7) + (int64)(Id<int32>(1) << Id<int32>(7));
		asm (in v0, out xmm6 = v2, inout v1, out v5, clobbers(r10, r15, xmm5, xmm9))
		{
			mov r10, -1
			mov r15, -1
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm9, xmm9
			xorps xmm6, xmm6
			mov v5, -33
			add v5, v3
			add v5, v3
		}
		v1 = (int32)(v1 + v1);
		Check(63, "v0", (double)v0, 84);
		Check(63, "v1", (double)v1, -120);
		Check(63, "v2", (double)v2, 0);
		Check(63, "v3", (double)v3, -36);
		Check(63, "v4", (double)v4, -26);
		Check(63, "v5", (double)v5, -105);
	}
	[NoInline] static void Fn64(float pv0, float pv1, double pv2)
	{
		float v0 = pv0;
		float v1 = pv1;
		double v2 = pv2;
		asm (out xmm4 = v2, clobbers(r14, rbx, xmm11, xmm12))
		{
			mov r14, -1
			mov rbx, -1
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm12, xmm12
			xorps xmm4, xmm4
			addsd xmm4, xmm4
			addsd xmm4, xmm4
			addsd xmm4, xmm4
		}
		asm (clobbers(r11, r13, r14, r9, rbx, rsi))
		{
			mov r11, -1
			mov r13, -1
			mov r14, -1
			mov r9, -1
			mov rbx, -1
			mov rsi, -1
		}
		asm (inout v1, clobbers(r13, r15, r8, r9, rdx, xmm14, xmm2, xmm4, xmm6))
		{
			mov r13, -1
			mov r15, -1
			mov r8, -1
			mov r9, -1
			mov rdx, -1
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm6, xmm6
			addss v1, v0
		}
		Check(64, "v0", (double)v0, 69);
		Check(64, "v1", (double)v1, 150);
		Check(64, "v2", (double)v2, 0);
	}
	[NoInline] static void Fn65(double pv0, int64 pv1, int16 pv2, int64 pv3, int64 pv4, int16 pv5)
	{
		double v0 = pv0;
		int64 v1 = pv1;
		int16 v2 = pv2;
		int64 v3 = pv3;
		int64 v4 = pv4;
		int16 v5 = pv5;
		asm (inout v0, clobbers(r11, r15, xmm10, xmm11, xmm2, xmm7, xmm8))
		{
			mov r11, -1
			mov r15, -1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm8, xmm8
			addsd v0, v0
			addsd v0, v0
			addsd v0, v0
			addsd v0, v0
		}
		bool f20 = v5 < v5;
		asm (in r14 = v4, out cx = v2, inout v1, out v3, out r13w = v5, clobbers(r15, r8, r9, rax, xmm1, xmm12, xmm14, xmm6, xmm7, xmm9))
		{
			mov r15, -1
			mov r8, -1
			mov r9, -1
			mov rax, -1
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm9, xmm9
			mov cx, 31
			mov v3, v1
			mov r13w, cx
			add cx, cx
		}
		if (f20)
		{
			asm (in r9w = v2, out rdi = v3, clobbers(rcx, rsi, xmm13, xmm14, xmm15, xmm3, xmm6, xmm7, xmm8))
			{
				mov rcx, -1
				mov rsi, -1
				pcmpeqd xmm13, xmm13
				pcmpeqd xmm14, xmm14
				pcmpeqd xmm15, xmm15
				pcmpeqd xmm3, xmm3
				pcmpeqd xmm6, xmm6
				pcmpeqd xmm7, xmm7
				pcmpeqd xmm8, xmm8
				mov rdi, v1
				add rdi, v4
				add rdi, v4
				add v5, r9w
				add rdi, rdi
			}
		}
		asm (in v3, in v4, clobbers(r13, r14, rdx, rsi, xmm0, xmm1, xmm10, xmm11, xmm15, xmm8))
		{
			mov r13, -1
			mov r14, -1
			mov rdx, -1
			mov rsi, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm8, xmm8
			add v1, v4
			add v1, v3
		}
		asm (inout v0, inout r9w = v5, inout r11 = v3, clobbers(r13, r14, rcx, rsi))
		{
			mov r13, -1
			mov r14, -1
			mov rcx, -1
			mov rsi, -1
			addsd v0, v0
			addsd v0, v0
			add r11, r11
		}
		Check(65, "v0", (double)v0, 64);
		Check(65, "v1", (double)v1, -49);
		Check(65, "v2", (double)v2, 62);
		Check(65, "v3", (double)v3, -84);
		Check(65, "v4", (double)v4, 35);
		Check(65, "v5", (double)v5, 31);
	}
	[NoInline] static void Fn66(int32 pv0, int32 pv1, double pv2, float pv3)
	{
		int32 v0 = pv0;
		int32 v1 = pv1;
		double v2 = pv2;
		float v3 = pv3;
		asm (clobbers(r8, xmm1))
		{
			mov r8, -1
			pcmpeqd xmm1, xmm1
		}
		asm (out edx = v1, out v3, inout xmm10 = v2, inout r15d = v0, clobbers(r8, rcx, rsi))
		{
			mov r8, -1
			mov rcx, -1
			mov rsi, -1
			mov edx, r15d
			xorps v3, v3
			add edx, edx
			add r15d, edx
			add edx, edx
		}
		asm (clobbers(r11, xmm13, xmm14, xmm3, xmm4, xmm5, xmm6, xmm7, xmm8, xmm9))
		{
			mov r11, -1
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm8, xmm8
			pcmpeqd xmm9, xmm9
		}
		asm (in v1, inout v0, clobbers(r13, r15, r8, r9, rbx, rdx, xmm11, xmm13, xmm4))
		{
			mov r13, -1
			mov r15, -1
			mov r8, -1
			mov r9, -1
			mov rbx, -1
			mov rdx, -1
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm4, xmm4
			add v0, v0
			add v0, v1
		}
		asm (clobbers(r10, r15, r9))
		{
			mov r10, -1
			mov r15, -1
			mov r9, -1
		}
		Check(66, "v0", (double)v0, 120);
		Check(66, "v1", (double)v1, 48);
		Check(66, "v2", (double)v2, 60);
		Check(66, "v3", (double)v3, 0);
	}
	[NoInline] static void Fn67(float pv0, int16 pv1, int16 pv2)
	{
		float v0 = pv0;
		int16 v1 = pv1;
		int16 v2 = pv2;
		bool f3 = v1 < v2;
		asm (out si = v1, inout v2, inout v0, clobbers(r10, r13, r15, r8, rbx, rdi))
		{
			mov r10, -1
			mov r13, -1
			mov r15, -1
			mov r8, -1
			mov rbx, -1
			mov rdi, -1
			mov si, v2
		}
		if (f3)
		{
			asm (in v0, in ax = v2, clobbers(r13, r14, rbx, rdx, rsi))
			{
				mov r13, -1
				mov r14, -1
				mov rbx, -1
				mov rdx, -1
				mov rsi, -1
			}
		}
		asm (out v2, clobbers(xmm15, xmm3, xmm5, xmm8))
		{
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm8, xmm8
			mov v2, v1
		}
		asm (inout v2, clobbers(r11, r8, xmm1, xmm11, xmm15))
		{
			mov r11, -1
			mov r8, -1
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm15, xmm15
			add v1, v2
			add v2, v2
			add v1, v2
			add v2, v2
		}
		v1 = (int16)(v1 + v2);
		asm (in v0, clobbers(r13, r15, r9, rax, rsi, xmm12))
		{
			mov r13, -1
			mov r15, -1
			mov r9, -1
			mov rax, -1
			mov rsi, -1
			pcmpeqd xmm12, xmm12
		}
		Check(67, "v0", (double)v0, 55);
		Check(67, "v1", (double)v1, -480);
		Check(67, "v2", (double)v2, -240);
	}
	[NoInline] static void Fn68(int64 pv0, double pv1, double pv2, int32 pv3, int16 pv4, int32 pv5)
	{
		int64 v0 = pv0;
		double v1 = pv1;
		double v2 = pv2;
		int32 v3 = pv3;
		int16 v4 = pv4;
		int32 v5 = pv5;
		double v6 = Id<double>(38);
		int64 v7 = Id<int64>(-56);
		v3 = v3 / Id<int32>(3) + (int32)(Id<int32>(1) << Id<int32>(3));
		bool f9 = v4 < v4;
		asm (in v4, inout xmm11 = v2, out v6, out v0, clobbers(xmm12, xmm13, xmm14, xmm2, xmm3, xmm5))
		{
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm5, xmm5
			movsd v6, xmm11
			mov v0, -28
			add v0, v0
		}
		if (f9)
		{
			asm (in v7, out xmm13 = v2, clobbers(r15, r8, r9, rsi))
			{
				mov r15, -1
				mov r8, -1
				mov r9, -1
				mov rsi, -1
				xorps xmm13, xmm13
				addsd xmm13, xmm13
				addsd xmm13, xmm13
			}
		}
		asm (out v5, clobbers(r10, r12, r15, rdi, rdx))
		{
			mov r10, -1
			mov r12, -1
			mov r15, -1
			mov rdi, -1
			mov rdx, -1
			mov v5, -9
			add v5, v5
			add v5, v5
			add v5, v5
		}
		asm (inout v0, in r13d = v5)
		{
			add v0, v0
			add v0, v7
			add v0, v0
		}
		asm (clobbers(r8, rax, rcx))
		{
			mov r8, -1
			mov rax, -1
			mov rcx, -1
		}
		v4 = (int16)(v4 + v4);
		Check(68, "v0", (double)v0, -336);
		Check(68, "v1", (double)v1, -23);
		Check(68, "v2", (double)v2, 74);
		Check(68, "v3", (double)v3, 33);
		Check(68, "v4", (double)v4, -40);
		Check(68, "v5", (double)v5, -72);
		Check(68, "v6", (double)v6, 74);
		Check(68, "v7", (double)v7, -56);
	}
	[NoInline] static void Fn69(double pv0, int64 pv1, int16 pv2, int32 pv3, float pv4, float pv5)
	{
		double v0 = pv0;
		int64 v1 = pv1;
		int16 v2 = pv2;
		int32 v3 = pv3;
		float v4 = pv4;
		float v5 = pv5;
		int32 v6 = Id<int32>(4);
		int32 v7 = Id<int32>(-24);
		double v8 = Id<double>(72);
		asm (out v2, in v4, in v7, clobbers(r12, r15, r8, rcx, xmm3))
		{
			mov r12, -1
			mov r15, -1
			mov r8, -1
			mov rcx, -1
			pcmpeqd xmm3, xmm3
			mov v2, 17
			add v2, v2
			add v6, v7
		}
		asm (inout rdx = v1, clobbers(r11, r13, r14, r15, rax, rcx))
		{
			mov r11, -1
			mov r13, -1
			mov r14, -1
			mov r15, -1
			mov rax, -1
			mov rcx, -1
			add rdx, rdx
			add rdx, rdx
		}
		Check(69, "v0", (double)v0, 14);
		Check(69, "v1", (double)v1, -320);
		Check(69, "v2", (double)v2, 34);
		Check(69, "v3", (double)v3, 17);
		Check(69, "v4", (double)v4, 11);
		Check(69, "v5", (double)v5, -45);
		Check(69, "v6", (double)v6, -20);
		Check(69, "v7", (double)v7, -24);
		Check(69, "v8", (double)v8, 72);
	}
	[NoInline] static void Fn70(int16 pv0, int64 pv1, int16 pv2, float pv3, int64 pv4, int64 pv5)
	{
		int16 v0 = pv0;
		int64 v1 = pv1;
		int16 v2 = pv2;
		float v3 = pv3;
		int64 v4 = pv4;
		int64 v5 = pv5;
		asm (in v0, in v2, inout v5, clobbers(r12, r8, r9, rax, rcx, xmm10, xmm13, xmm15, xmm3, xmm4, xmm5, xmm6, xmm7, xmm8))
		{
			mov r12, -1
			mov r8, -1
			mov r9, -1
			mov rax, -1
			mov rcx, -1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm8, xmm8
			add v5, v1
		}
		asm (in r8w = v0, out v5, clobbers(r11, xmm10, xmm11, xmm14, xmm6))
		{
			mov r11, -1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm6, xmm6
			mov v5, 31
			add v2, r8w
		}
		asm (out r12 = v5, clobbers(r9, rcx, rdx, rsi, xmm10, xmm13, xmm8))
		{
			mov r9, -1
			mov rcx, -1
			mov rdx, -1
			mov rsi, -1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm8, xmm8
			mov r12, 15
		}
		asm (out v0, clobbers(xmm9))
		{
			pcmpeqd xmm9, xmm9
			mov v0, -16
			add v0, v0
			add v0, v0
			add v0, v0
			add v0, v0
		}
		for (int i54 < 3)
		{
			asm (clobbers(rcx, xmm11)) { mov rcx, -1; pcmpeqd xmm11, xmm11 }
			v0 += (int16)1;
		}
		bool f59 = v3 < v3;
		asm (in xmm14 = v3, out v4, inout r15w = v0, clobbers(r11, r13, rax, rdi, rsi, xmm13, xmm2, xmm3))
		{
			mov r11, -1
			mov r13, -1
			mov rax, -1
			mov rdi, -1
			mov rsi, -1
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm3, xmm3
			mov v4, v1
			add r15w, v2
			add r15w, r15w
		}
		if (f59)
		{
			asm (out v3, inout v5, inout v1, clobbers(rax))
			{
				mov rax, -1
				xorps v3, v3
				addss v3, v3
				add v5, v5
				addss v3, v3
				add v1, v5
			}
		}
		Check(70, "v0", (double)v0, -504);
		Check(70, "v1", (double)v1, -12);
		Check(70, "v2", (double)v2, 1);
		Check(70, "v3", (double)v3, -7);
		Check(70, "v4", (double)v4, -12);
		Check(70, "v5", (double)v5, 15);
	}
	[NoInline] static void Fn71(int64 pv0, int16 pv1, float pv2, int32 pv3, int64 pv4, int16 pv5)
	{
		int64 v0 = pv0;
		int16 v1 = pv1;
		float v2 = pv2;
		int32 v3 = pv3;
		int64 v4 = pv4;
		int16 v5 = pv5;
		int16 v6 = Id<int16>(77);
		float v7 = Id<float>(43);
		int16 v8 = Id<int16>(-13);
		v3 = (int32)(v3 + v3);
		asm (clobbers(r9, xmm0, xmm1, xmm12, xmm13, xmm14, xmm2, xmm3, xmm5, xmm6))
		{
			mov r9, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm6, xmm6
		}
		asm (out v1, out r10 = v4, inout cx = v8, inout v7, in v6, clobbers(r9, xmm0, xmm11, xmm13, xmm15, xmm2, xmm4, xmm7, xmm9))
		{
			mov r9, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm9, xmm9
			mov v1, 28
			mov r10, v0
			add cx, v1
			add cx, v5
			add v5, v1
			add v5, cx
		}
		v2 = Id<float>(v2);
		bool f42 = v7 < v7;
		asm (out xmm3 = v2, clobbers(r13, r8, rbx))
		{
			mov r13, -1
			mov r8, -1
			mov rbx, -1
			movss xmm3, v7
			addss xmm3, v7
			addss xmm3, v7
			addss xmm3, xmm3
		}
		if (f42)
		{
			asm (inout v4, out v0, clobbers(r13, rax, rsi))
			{
				mov r13, -1
				mov rax, -1
				mov rsi, -1
				mov v0, v4
				add v4, v4
				add v0, v0
				add v0, v4
				add v0, v0
			}
		}
		bool f67 = v2 < v2;
		asm (clobbers(r10, r8, rbx, rcx, rdx, xmm12, xmm15, xmm2, xmm9))
		{
			mov r10, -1
			mov r8, -1
			mov rbx, -1
			mov rcx, -1
			mov rdx, -1
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm9, xmm9
		}
		if (f67)
		{
			asm (inout r14 = v4, in rax = v0, in r12w = v6, out r11w = v5, inout v1, clobbers(rbx, rcx, rdx))
			{
				mov rbx, -1
				mov rcx, -1
				mov rdx, -1
				mov r11w, r12w
				add r11w, r11w
				add r11w, r11w
			}
		}
		Check(71, "v0", (double)v0, 7);
		Check(71, "v1", (double)v1, 28);
		Check(71, "v2", (double)v2, 258);
		Check(71, "v3", (double)v3, 54);
		Check(71, "v4", (double)v4, 7);
		Check(71, "v5", (double)v5, 161);
		Check(71, "v6", (double)v6, 77);
		Check(71, "v7", (double)v7, 43);
		Check(71, "v8", (double)v8, 74);
	}
	[NoInline] static void Fn72(float pv0, int64 pv1, int64 pv2, int64 pv3, float pv4, int32 pv5)
	{
		float v0 = pv0;
		int64 v1 = pv1;
		int64 v2 = pv2;
		int64 v3 = pv3;
		float v4 = pv4;
		int32 v5 = pv5;
		asm (in v3, inout r14d = v5, clobbers(r10, r11, r13, xmm12, xmm14, xmm2, xmm4, xmm5, xmm6, xmm9))
		{
			mov r10, -1
			mov r11, -1
			mov r13, -1
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm9, xmm9
			add r14d, r14d
			add r14d, r14d
			add r14d, r14d
			add r14d, r14d
		}
		v2 = v2 / Id<int64>(10) + (int64)(Id<int32>(1) << Id<int32>(10));
		v1 = (int64)(v1 + v2);
		Check(72, "v0", (double)v0, -32);
		Check(72, "v1", (double)v1, 1041);
		Check(72, "v2", (double)v2, 1022);
		Check(72, "v3", (double)v3, -11);
		Check(72, "v4", (double)v4, 64);
		Check(72, "v5", (double)v5, 768);
	}
	[NoInline] static void Fn73(int64 pv0, int64 pv1, int16 pv2, int64 pv3, float pv4)
	{
		int64 v0 = pv0;
		int64 v1 = pv1;
		int16 v2 = pv2;
		int64 v3 = pv3;
		float v4 = pv4;
		asm (in v0, in r12w = v2, in v4, clobbers(r10, r13, r14, rdi, rsi, xmm5))
		{
			mov r10, -1
			mov r13, -1
			mov r14, -1
			mov rdi, -1
			mov rsi, -1
			pcmpeqd xmm5, xmm5
			add v1, v0
		}
		bool f15 = v2 < v2;
		asm (inout v4, inout v2, in v0, clobbers(r14, rbx, rcx))
		{
			mov r14, -1
			mov rbx, -1
			mov rcx, -1
			add v1, v0
			addss v4, v4
			addss v4, v4
			add v1, v0
		}
		if (f15)
		{
			asm (clobbers(r11, r12, r14, r15, rdx, rsi, xmm0, xmm10, xmm12, xmm13, xmm14, xmm2, xmm5, xmm8, xmm9))
			{
				mov r11, -1
				mov r12, -1
				mov r14, -1
				mov r15, -1
				mov rdx, -1
				mov rsi, -1
				pcmpeqd xmm0, xmm0
				pcmpeqd xmm10, xmm10
				pcmpeqd xmm12, xmm12
				pcmpeqd xmm13, xmm13
				pcmpeqd xmm14, xmm14
				pcmpeqd xmm2, xmm2
				pcmpeqd xmm5, xmm5
				pcmpeqd xmm8, xmm8
				pcmpeqd xmm9, xmm9
			}
		}
		Check(73, "v0", (double)v0, -8);
		Check(73, "v1", (double)v1, 42);
		Check(73, "v2", (double)v2, 57);
		Check(73, "v3", (double)v3, -29);
		Check(73, "v4", (double)v4, -264);
	}
	[NoInline] static void Fn74(float pv0, int64 pv1, double pv2, int64 pv3, double pv4, int16 pv5)
	{
		float v0 = pv0;
		int64 v1 = pv1;
		double v2 = pv2;
		int64 v3 = pv3;
		double v4 = pv4;
		int16 v5 = pv5;
		float v6 = Id<float>(85);
		int16 v7 = Id<int16>(33);
		int64 v8 = Id<int64>(0);
		v5 = (int16)(v5 + v7);
		v8 = v8 / Id<int64>(7) + (int64)(Id<int32>(1) << Id<int32>(7));
		v1 = v1 / Id<int64>(3) + (int64)(Id<int32>(1) << Id<int32>(3));
		v5 = (int16)(v5 + v5);
		bool f13 = v1 < v8;
		asm (clobbers(r11, r13, r14, r8, rax, rdx, xmm0, xmm13, xmm15, xmm2, xmm8))
		{
			mov r11, -1
			mov r13, -1
			mov r14, -1
			mov r8, -1
			mov rax, -1
			mov rdx, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm8, xmm8
		}
		if (f13)
		{
			asm (clobbers(r11, r8, r9, rdx, rsi))
			{
				mov r11, -1
				mov r8, -1
				mov r9, -1
				mov rdx, -1
				mov rsi, -1
			}
		}
		Check(74, "v0", (double)v0, -90);
		Check(74, "v1", (double)v1, 9);
		Check(74, "v2", (double)v2, 0);
		Check(74, "v3", (double)v3, -14);
		Check(74, "v4", (double)v4, 66);
		Check(74, "v5", (double)v5, 146);
		Check(74, "v6", (double)v6, 85);
		Check(74, "v7", (double)v7, 33);
		Check(74, "v8", (double)v8, 128);
	}
	[NoInline] static void Fn75(int64 pv0, float pv1, int32 pv2, int64 pv3, int64 pv4, int16 pv5)
	{
		int64 v0 = pv0;
		float v1 = pv1;
		int32 v2 = pv2;
		int64 v3 = pv3;
		int64 v4 = pv4;
		int16 v5 = pv5;
		double v6 = Id<double>(-81);
		float v7 = Id<float>(-57);
		int64 v8 = Id<int64>(-35);
		asm (in r9 = v0, out xmm11 = v1, clobbers(xmm10, xmm5))
		{
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm5, xmm5
			xorps xmm11, xmm11
			addss xmm11, xmm11
			addss xmm11, xmm11
			addss xmm11, xmm11
		}
		bool f18 = v0 < v0;
		asm (in dx = v5, in v8, inout r14 = v0, out v3, clobbers(r13, xmm5))
		{
			mov r13, -1
			pcmpeqd xmm5, xmm5
			mov v3, r14
		}
		if (f18)
		{
			asm (inout r12w = v5, clobbers(xmm14, xmm6, xmm7))
			{
				pcmpeqd xmm14, xmm14
				pcmpeqd xmm6, xmm6
				pcmpeqd xmm7, xmm7
				add r12w, r12w
				add r12w, r12w
				add r12w, r12w
			}
		}
		asm (inout v6, out v8, in v3, in v0, clobbers(r10, r14, rbx, rcx, rdx))
		{
			mov r10, -1
			mov r14, -1
			mov rbx, -1
			mov rcx, -1
			mov rdx, -1
			mov v8, 49
		}
		Check(75, "v0", (double)v0, -37);
		Check(75, "v1", (double)v1, 0);
		Check(75, "v2", (double)v2, 21);
		Check(75, "v3", (double)v3, -37);
		Check(75, "v4", (double)v4, -16);
		Check(75, "v5", (double)v5, 38);
		Check(75, "v6", (double)v6, -81);
		Check(75, "v7", (double)v7, -57);
		Check(75, "v8", (double)v8, 49);
	}
	[NoInline] static void Fn76(double pv0, float pv1, int16 pv2, float pv3, float pv4, int32 pv5)
	{
		double v0 = pv0;
		float v1 = pv1;
		int16 v2 = pv2;
		float v3 = pv3;
		float v4 = pv4;
		int32 v5 = pv5;
		int32 v6 = Id<int32>(87);
		int16 v7 = Id<int16>(-29);
		int16 v8 = Id<int16>(40);
		v1 = Id<float>(v1);
		v0 = (double)(v0 + v0);
		asm (out xmm11 = v1, clobbers(r11, r12, r9))
		{
			mov r11, -1
			mov r12, -1
			mov r9, -1
			movss xmm11, v3
			addss xmm11, v3
		}
		asm (in esi = v5, in v2, out v7, clobbers(r10, r11, r12, r14, r9, rbx, xmm12, xmm6, xmm8, xmm9))
		{
			mov r10, -1
			mov r11, -1
			mov r12, -1
			mov r14, -1
			mov r9, -1
			mov rbx, -1
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm8, xmm8
			pcmpeqd xmm9, xmm9
			mov v7, v2
			add v7, v7
			add v7, v7
			add v7, v7
			add v7, v2
		}
		asm (inout v4, inout v7, out v8, clobbers(r10, r13, r8, rcx, rdx, xmm10, xmm7))
		{
			mov r10, -1
			mov r13, -1
			mov r8, -1
			mov rcx, -1
			mov rdx, -1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm7, xmm7
			mov v8, v7
			addss v4, v4
		}
		asm (in xmm11 = v4, in xmm0 = v3, out eax = v6, out r15w = v8, clobbers(rdi, xmm15, xmm3))
		{
			mov rdi, -1
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm3, xmm3
			mov eax, 18
			mov r15w, -27
		}
		Check(76, "v0", (double)v0, 38);
		Check(76, "v1", (double)v1, -34);
		Check(76, "v2", (double)v2, -52);
		Check(76, "v3", (double)v3, -17);
		Check(76, "v4", (double)v4, 16);
		Check(76, "v5", (double)v5, 49);
		Check(76, "v6", (double)v6, 18);
		Check(76, "v7", (double)v7, -468);
		Check(76, "v8", (double)v8, -27);
	}
	[NoInline] static void Fn77(double pv0, double pv1, int16 pv2, int64 pv3, int64 pv4, int64 pv5)
	{
		double v0 = pv0;
		double v1 = pv1;
		int16 v2 = pv2;
		int64 v3 = pv3;
		int64 v4 = pv4;
		int64 v5 = pv5;
		int32 v6 = Id<int32>(-10);
		float v7 = Id<float>(-78);
		float v8 = Id<float>(-25);
		int64 v9 = Id<int64>(-34);
		int32 v10 = Id<int32>(-56);
		int16 v11 = Id<int16>(82);
		int64 v12 = Id<int64>(-70);
		asm (inout rdi = v12, in v6, in v1, inout v11, inout v5, clobbers(r12, r13, r14, rcx, rsi, xmm10, xmm12, xmm13, xmm14, xmm4))
		{
			mov r12, -1
			mov r13, -1
			mov r14, -1
			mov rcx, -1
			mov rsi, -1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm4, xmm4
			add v5, rdi
		}
		asm (inout xmm9 = v0, inout v6, out xmm6 = v8, out v5, clobbers(r12, r15, rbx, rdi, xmm11))
		{
			mov r12, -1
			mov r15, -1
			mov rbx, -1
			mov rdi, -1
			pcmpeqd xmm11, xmm11
			xorps xmm6, xmm6
			mov v5, 27
		}
		asm (in v2, out xmm0 = v7, clobbers(r14, r15, rcx))
		{
			mov r14, -1
			mov r15, -1
			mov rcx, -1
			xorps xmm0, xmm0
			addss xmm0, xmm0
		}
		for (int i45 < 3)
		{
			asm (clobbers(r9, xmm11)) { mov r9, -1; pcmpeqd xmm11, xmm11 }
			v11 += (int16)1;
		}
		asm (clobbers(r9, xmm13, xmm15, xmm2, xmm5, xmm7, xmm8))
		{
			mov r9, -1
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm8, xmm8
		}
		asm (in v9, in v11, out v3, in v2, clobbers(r14, r9, rax, rcx, rdx, rsi, xmm12))
		{
			mov r14, -1
			mov r9, -1
			mov rax, -1
			mov rcx, -1
			mov rdx, -1
			mov rsi, -1
			pcmpeqd xmm12, xmm12
			mov v3, v5
			add v12, v9
			add v3, v12
			add v3, v5
			add v3, v9
		}
		bool f75 = v3 < v5;
		asm (inout v9, inout v4, in ecx = v10, inout v11, out v6, clobbers(r11, r12, r15, r8))
		{
			mov r11, -1
			mov r12, -1
			mov r15, -1
			mov r8, -1
			mov v6, ecx
		}
		if (f75)
		{
			asm (clobbers(r14, rdx, xmm0, xmm11, xmm12, xmm13, xmm14, xmm5, xmm6, xmm9))
			{
				mov r14, -1
				mov rdx, -1
				pcmpeqd xmm0, xmm0
				pcmpeqd xmm11, xmm11
				pcmpeqd xmm12, xmm12
				pcmpeqd xmm13, xmm13
				pcmpeqd xmm14, xmm14
				pcmpeqd xmm5, xmm5
				pcmpeqd xmm6, xmm6
				pcmpeqd xmm9, xmm9
			}
		}
		Check(77, "v0", (double)v0, -36);
		Check(77, "v1", (double)v1, -5);
		Check(77, "v2", (double)v2, -31);
		Check(77, "v3", (double)v3, -84);
		Check(77, "v4", (double)v4, 40);
		Check(77, "v5", (double)v5, 27);
		Check(77, "v6", (double)v6, -56);
		Check(77, "v7", (double)v7, 0);
		Check(77, "v8", (double)v8, 0);
		Check(77, "v9", (double)v9, -34);
		Check(77, "v10", (double)v10, -56);
		Check(77, "v11", (double)v11, 85);
		Check(77, "v12", (double)v12, -104);
	}
	[NoInline] static void Fn78(double pv0, int32 pv1, int64 pv2, float pv3, int64 pv4, int32 pv5)
	{
		double v0 = pv0;
		int32 v1 = pv1;
		int64 v2 = pv2;
		float v3 = pv3;
		int64 v4 = pv4;
		int32 v5 = pv5;
		float v6 = Id<float>(58);
		double v7 = Id<double>(45);
		bool f8 = v7 < v7;
		asm (inout v0, in xmm10 = v6, out v7, out r9 = v4, out r8d = v1, clobbers(r11, r12, rbx, rdx, rsi))
		{
			mov r11, -1
			mov r12, -1
			mov rbx, -1
			mov rdx, -1
			mov rsi, -1
			movsd v7, v0
			mov r9, v2
			mov r8d, -13
		}
		if (f8)
		{
			asm (inout xmm7 = v6, in v7, out v3, out v1, clobbers(rax, xmm11, xmm15, xmm2))
			{
				mov rax, -1
				pcmpeqd xmm11, xmm11
				pcmpeqd xmm15, xmm15
				pcmpeqd xmm2, xmm2
				movss v3, xmm7
				mov v1, 9
				add v1, v1
				add v1, v1
				addss v3, v3
				addss xmm7, v3
			}
		}
		asm (clobbers(r13, r15, rax, rdx))
		{
			mov r13, -1
			mov r15, -1
			mov rax, -1
			mov rdx, -1
		}
		asm (inout xmm13 = v3, inout v1, clobbers(r10, r12, xmm10, xmm14, xmm15, xmm2, xmm4, xmm5, xmm7, xmm9))
		{
			mov r10, -1
			mov r12, -1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm9, xmm9
			addss xmm13, xmm13
			addss xmm13, xmm13
			add v1, v1
			addss xmm13, xmm13
		}
		bool f60 = v6 < v6;
		asm (in xmm9 = v6, in v7, out v1, clobbers(r10, r13, rcx, rdi, xmm10, xmm11, xmm12, xmm5, xmm7, xmm8))
		{
			mov r10, -1
			mov r13, -1
			mov rcx, -1
			mov rdi, -1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm8, xmm8
			mov v1, -43
			add v1, v1
		}
		if (f60)
		{
			asm (clobbers(r11, r12, r13, rbx, xmm0, xmm10, xmm12, xmm3, xmm4, xmm5, xmm6, xmm7))
			{
				mov r11, -1
				mov r12, -1
				mov r13, -1
				mov rbx, -1
				pcmpeqd xmm0, xmm0
				pcmpeqd xmm10, xmm10
				pcmpeqd xmm12, xmm12
				pcmpeqd xmm3, xmm3
				pcmpeqd xmm4, xmm4
				pcmpeqd xmm5, xmm5
				pcmpeqd xmm6, xmm6
				pcmpeqd xmm7, xmm7
			}
		}
		asm (inout v1, inout v4, out v7, inout v0, clobbers(r10, r11, r13, r8, rdi, xmm10, xmm13, xmm14))
		{
			mov r10, -1
			mov r11, -1
			mov r13, -1
			mov r8, -1
			mov rdi, -1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm14, xmm14
			movsd v7, v0
			add v1, v1
		}
		asm (out v7, out xmm0 = v6, clobbers(r11, r12, r13, r9, xmm11, xmm12, xmm13, xmm14, xmm15))
		{
			mov r11, -1
			mov r12, -1
			mov r13, -1
			mov r9, -1
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm15, xmm15
			xorps v7, v7
			xorps xmm0, xmm0
			addsd v7, v7
			addss xmm0, xmm0
		}
		Check(78, "v0", (double)v0, -11);
		Check(78, "v1", (double)v1, -172);
		Check(78, "v2", (double)v2, -12);
		Check(78, "v3", (double)v3, -144);
		Check(78, "v4", (double)v4, -12);
		Check(78, "v5", (double)v5, -62);
		Check(78, "v6", (double)v6, 0);
		Check(78, "v7", (double)v7, 0);
	}
	[NoInline] static void Fn79(int64 pv0, int64 pv1, int32 pv2, double pv3, int32 pv4, float pv5)
	{
		int64 v0 = pv0;
		int64 v1 = pv1;
		int32 v2 = pv2;
		double v3 = pv3;
		int32 v4 = pv4;
		float v5 = pv5;
		asm (in v1, out v0, inout v3, inout v5, inout r8d = v4, clobbers(r10, r13, r15, rdx, xmm13, xmm6))
		{
			mov r10, -1
			mov r13, -1
			mov r15, -1
			mov rdx, -1
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm6, xmm6
			mov v0, v1
			add v0, v0
			add v0, v1
			add r8d, r8d
			add v0, v0
		}
		v2 = (int32)(v2 + v4);
		bool f21 = v5 < v5;
		asm (in v4, clobbers(xmm5))
		{
			pcmpeqd xmm5, xmm5
		}
		if (f21)
		{
			asm (inout v1, clobbers(r11, r13, r14, r9, rbx, rcx))
			{
				mov r11, -1
				mov r13, -1
				mov r14, -1
				mov r9, -1
				mov rbx, -1
				mov rcx, -1
				add v1, v0
				add v1, v1
			}
		}
		v1 = (int64)(v1 + v0);
		Check(79, "v0", (double)v0, -438);
		Check(79, "v1", (double)v1, -511);
		Check(79, "v2", (double)v2, -34);
		Check(79, "v3", (double)v3, 82);
		Check(79, "v4", (double)v4, 24);
		Check(79, "v5", (double)v5, 74);
	}
	[NoInline] static void Fn80(int64 pv0, double pv1, int32 pv2, int32 pv3, int16 pv4, float pv5)
	{
		int64 v0 = pv0;
		double v1 = pv1;
		int32 v2 = pv2;
		int32 v3 = pv3;
		int16 v4 = pv4;
		float v5 = pv5;
		float v6 = Id<float>(55);
		int64 v7 = Id<int64>(-21);
		asm (inout cx = v4, out v0, clobbers(r11, r12, r9, xmm14, xmm15))
		{
			mov r11, -1
			mov r12, -1
			mov r9, -1
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm15, xmm15
			mov v0, -31
		}
		asm (in v0, in v7, in v2, clobbers(r10, r14, r15, rbx, rcx, rsi, xmm10, xmm4))
		{
			mov r10, -1
			mov r14, -1
			mov r15, -1
			mov rbx, -1
			mov rcx, -1
			mov rsi, -1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm4, xmm4
			add v3, v2
			add v3, v2
			add v3, v2
		}
		Check(80, "v0", (double)v0, -31);
		Check(80, "v1", (double)v1, -52);
		Check(80, "v2", (double)v2, -67);
		Check(80, "v3", (double)v3, -243);
		Check(80, "v4", (double)v4, 56);
		Check(80, "v5", (double)v5, 43);
		Check(80, "v6", (double)v6, 55);
		Check(80, "v7", (double)v7, -21);
	}
	[NoInline] static void Fn81(float pv0, int32 pv1, double pv2, int16 pv3, float pv4, double pv5)
	{
		float v0 = pv0;
		int32 v1 = pv1;
		double v2 = pv2;
		int16 v3 = pv3;
		float v4 = pv4;
		double v5 = pv5;
		asm (clobbers(xmm0, xmm10, xmm15, xmm2, xmm3, xmm6, xmm7, xmm8))
		{
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm8, xmm8
		}
		v1 = (int32)(v1 + v1);
		asm (in xmm7 = v0, out v3, out v4, inout xmm2 = v5, out v2, clobbers(rdx, xmm0, xmm1, xmm8, xmm9))
		{
			mov rdx, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm8, xmm8
			pcmpeqd xmm9, xmm9
			mov v3, -27
			movss v4, xmm7
			movsd v2, xmm2
			add v3, v3
		}
		asm (clobbers(r11, r8, r9, rbx, rsi, xmm0, xmm1, xmm10, xmm11, xmm12, xmm6, xmm7, xmm8, xmm9))
		{
			mov r11, -1
			mov r8, -1
			mov r9, -1
			mov rbx, -1
			mov rsi, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm8, xmm8
			pcmpeqd xmm9, xmm9
		}
		Check(81, "v0", (double)v0, -14);
		Check(81, "v1", (double)v1, 24);
		Check(81, "v2", (double)v2, -61);
		Check(81, "v3", (double)v3, -54);
		Check(81, "v4", (double)v4, -14);
		Check(81, "v5", (double)v5, -61);
	}
	[NoInline] static void Fn82(int16 pv0, int16 pv1, int16 pv2)
	{
		int16 v0 = pv0;
		int16 v1 = pv1;
		int16 v2 = pv2;
		for (int i3 < 3)
		{
			asm (clobbers(rsi, xmm7)) { mov rsi, -1; pcmpeqd xmm7, xmm7 }
			v0 += (int16)1;
		}
		asm (out r14w = v2, out v1, clobbers(r12, r8, r9, rax, xmm13, xmm15, xmm6))
		{
			mov r12, -1
			mov r8, -1
			mov r9, -1
			mov rax, -1
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm6, xmm6
			mov r14w, 6
			mov v1, -31
			add r14w, r14w
			add v1, r14w
			add v1, v1
			add v1, r14w
		}
		asm (inout v1, clobbers(r13, r14, rdx, rsi))
		{
			mov r13, -1
			mov r14, -1
			mov rdx, -1
			mov rsi, -1
			add v2, v1
			add v1, v2
			add v2, v1
		}
		asm (clobbers(r10, r13, r15, rax, rdi))
		{
			mov r10, -1
			mov r13, -1
			mov r15, -1
			mov rax, -1
			mov rdi, -1
		}
		for (int i42 < 3)
		{
			asm (clobbers(r9, xmm3)) { mov r9, -1; pcmpeqd xmm3, xmm3 }
			v2 += (int16)1;
		}
		Check(82, "v0", (double)v0, -32);
		Check(82, "v1", (double)v1, -40);
		Check(82, "v2", (double)v2, -51);
	}
	[NoInline] static void Fn83(int64 pv0, int32 pv1, int16 pv2, int32 pv3, int64 pv4, int16 pv5)
	{
		int64 v0 = pv0;
		int32 v1 = pv1;
		int16 v2 = pv2;
		int32 v3 = pv3;
		int64 v4 = pv4;
		int16 v5 = pv5;
		double v6 = Id<double>(80);
		int32 v7 = Id<int32>(-13);
		bool f8 = v7 < v1;
		asm (in dx = v2, clobbers(r13, r14, r8, rcx, rsi))
		{
			mov r13, -1
			mov r14, -1
			mov r8, -1
			mov rcx, -1
			mov rsi, -1
		}
		if (f8)
		{
			asm (in xmm11 = v6, clobbers(r13, r14, r15, r9, xmm0, xmm10, xmm12, xmm15, xmm5, xmm7))
			{
				mov r13, -1
				mov r14, -1
				mov r15, -1
				mov r9, -1
				pcmpeqd xmm0, xmm0
				pcmpeqd xmm10, xmm10
				pcmpeqd xmm12, xmm12
				pcmpeqd xmm15, xmm15
				pcmpeqd xmm5, xmm5
				pcmpeqd xmm7, xmm7
			}
		}
		asm (inout r8d = v3, out cx = v2, inout v4, clobbers(r10, rbx, rdx))
		{
			mov r10, -1
			mov rbx, -1
			mov rdx, -1
			mov cx, -22
			add v4, v4
			add v4, v4
		}
		asm (inout v4, out v7, in r8 = v0, out xmm3 = v6, in r9d = v3, clobbers(r10, r13, rax, rbx, rcx, rdx))
		{
			mov r10, -1
			mov r13, -1
			mov rax, -1
			mov rbx, -1
			mov rcx, -1
			mov rdx, -1
			mov v7, 23
			xorps xmm3, xmm3
		}
		asm (out v2, out ecx = v7, out xmm12 = v6, clobbers(r10, r13, rbx, xmm4, xmm5))
		{
			mov r10, -1
			mov r13, -1
			mov rbx, -1
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm5, xmm5
			mov v2, -47
			mov ecx, -1
			xorps xmm12, xmm12
		}
		for (int i64 < 3)
		{
			asm (clobbers(r9, xmm6)) { mov r9, -1; pcmpeqd xmm6, xmm6 }
			v3 += (int32)1;
		}
		asm (in r15d = v3, in v2, inout v4, clobbers(r10, r14, r9, rax, rdi, rsi))
		{
			mov r10, -1
			mov r14, -1
			mov r9, -1
			mov rax, -1
			mov rdi, -1
			mov rsi, -1
			add v5, v2
			add v5, v2
			add v4, v4
			add v5, v2
		}
		asm (in v7, out v4, in rbx = v0, clobbers(xmm0, xmm1, xmm10, xmm11, xmm13, xmm3, xmm4, xmm8, xmm9))
		{
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm8, xmm8
			pcmpeqd xmm9, xmm9
			mov v4, rbx
			add v4, rbx
			add v4, rbx
		}
		Check(83, "v0", (double)v0, 60);
		Check(83, "v1", (double)v1, 61);
		Check(83, "v2", (double)v2, -47);
		Check(83, "v3", (double)v3, -11);
		Check(83, "v4", (double)v4, 180);
		Check(83, "v5", (double)v5, -212);
		Check(83, "v6", (double)v6, 0);
		Check(83, "v7", (double)v7, -1);
	}
	[NoInline] static void Fn84(float pv0, float pv1, int64 pv2)
	{
		float v0 = pv0;
		float v1 = pv1;
		int64 v2 = pv2;
		v1 = (float)(v1 + v1);
		bool f4 = v2 < v2;
		asm (out v0, clobbers(r14, r8, r9, rsi))
		{
			mov r14, -1
			mov r8, -1
			mov r9, -1
			mov rsi, -1
			movss v0, v1
		}
		if (f4)
		{
			asm (clobbers(r15, r8, r9, rbx, rsi, xmm15, xmm4))
			{
				mov r15, -1
				mov r8, -1
				mov r9, -1
				mov rbx, -1
				mov rsi, -1
				pcmpeqd xmm15, xmm15
				pcmpeqd xmm4, xmm4
			}
		}
		v2 = Id<int64>(v2);
		asm (clobbers(r12, r13, r15, rax, rsi))
		{
			mov r12, -1
			mov r13, -1
			mov r15, -1
			mov rax, -1
			mov rsi, -1
		}
		asm (clobbers(r13, rax, xmm4, xmm5, xmm6, xmm8))
		{
			mov r13, -1
			mov rax, -1
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm8, xmm8
		}
		Check(84, "v0", (double)v0, -2);
		Check(84, "v1", (double)v1, -2);
		Check(84, "v2", (double)v2, -68);
	}
	[NoInline] static void Fn85(float pv0, int16 pv1, float pv2, int64 pv3, int64 pv4, int64 pv5)
	{
		float v0 = pv0;
		int16 v1 = pv1;
		float v2 = pv2;
		int64 v3 = pv3;
		int64 v4 = pv4;
		int64 v5 = pv5;
		asm (inout r8 = v5, out v0, clobbers(r12, r13, rcx))
		{
			mov r12, -1
			mov r13, -1
			mov rcx, -1
			xorps v0, v0
			add v3, r8
			add v3, r8
		}
		asm (inout v5, inout v1, inout v0, out v3, clobbers(rdi, xmm0, xmm1, xmm11, xmm13, xmm15, xmm3))
		{
			mov rdi, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm3, xmm3
			mov v3, v4
		}
		v3 = Id<int64>(v3);
		v2 = (float)(v2 + v0);
		asm (clobbers(r14, r8, r9, rbx, rcx, rdx))
		{
			mov r14, -1
			mov r8, -1
			mov r9, -1
			mov rbx, -1
			mov rcx, -1
			mov rdx, -1
		}
		Check(85, "v0", (double)v0, 0);
		Check(85, "v1", (double)v1, 64);
		Check(85, "v2", (double)v2, 86);
		Check(85, "v3", (double)v3, 75);
		Check(85, "v4", (double)v4, 75);
		Check(85, "v5", (double)v5, -36);
	}
	[NoInline] static void Fn86(float pv0, int16 pv1, int32 pv2, double pv3, int32 pv4, int64 pv5)
	{
		float v0 = pv0;
		int16 v1 = pv1;
		int32 v2 = pv2;
		double v3 = pv3;
		int32 v4 = pv4;
		int64 v5 = pv5;
		int16 v6 = Id<int16>(0);
		int32 v7 = Id<int32>(11);
		int64 v8 = Id<int64>(-47);
		double v9 = Id<double>(9);
		asm (in r8 = v8)
		{
			nop
		}
		asm (out v4, out v6, in v8, out ecx = v7, clobbers(r9, rax, rbx))
		{
			mov r9, -1
			mov rax, -1
			mov rbx, -1
			mov v4, v2
			mov v6, 19
			mov ecx, v2
			add v6, v6
		}
		asm (clobbers(r11, r12, r13))
		{
			mov r11, -1
			mov r12, -1
			mov r13, -1
		}
		asm (out v4, out r14d = v2, out v5, out xmm0 = v9, clobbers(r12, rbx, xmm1, xmm10, xmm11, xmm5, xmm7))
		{
			mov r12, -1
			mov rbx, -1
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm7, xmm7
			mov v4, v7
			mov r14d, -50
			mov v5, -37
			movsd xmm0, v3
			add v4, r14d
		}
		v9 = (double)(v9 + v3);
		asm (in ax = v1, clobbers(r11, r13, r8, rdi, rdx, xmm14, xmm5))
		{
			mov r11, -1
			mov r13, -1
			mov r8, -1
			mov rdi, -1
			mov rdx, -1
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm5, xmm5
		}
		bool f56 = v2 < v2;
		asm (out v0, in v7, clobbers(rax, rdx, xmm1, xmm10, xmm14, xmm3, xmm4, xmm7, xmm8, xmm9))
		{
			mov rax, -1
			mov rdx, -1
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm8, xmm8
			pcmpeqd xmm9, xmm9
			xorps v0, v0
			add v2, v7
			add v2, v7
		}
		if (f56)
		{
			asm (clobbers(r12, r14, rbx, rdx, rsi))
			{
				mov r12, -1
				mov r14, -1
				mov rbx, -1
				mov rdx, -1
				mov rsi, -1
			}
		}
		Check(86, "v0", (double)v0, 0);
		Check(86, "v1", (double)v1, 0);
		Check(86, "v2", (double)v2, 106);
		Check(86, "v3", (double)v3, 17);
		Check(86, "v4", (double)v4, 28);
		Check(86, "v5", (double)v5, -37);
		Check(86, "v6", (double)v6, 38);
		Check(86, "v7", (double)v7, 78);
		Check(86, "v8", (double)v8, -47);
		Check(86, "v9", (double)v9, 34);
	}
	[NoInline] static void Fn87(double pv0, int32 pv1, int64 pv2)
	{
		double v0 = pv0;
		int32 v1 = pv1;
		int64 v2 = pv2;
		for (int i3 < 3)
		{
			asm (clobbers(r10, xmm15)) { mov r10, -1; pcmpeqd xmm15, xmm15 }
			v0 += (double)1;
		}
		asm (out v0, inout v1, out rsi = v2, clobbers(r13, r8, rcx))
		{
			mov r13, -1
			mov r8, -1
			mov rcx, -1
			xorps v0, v0
			mov rsi, -36
			addsd v0, v0
			addsd v0, v0
		}
		asm (inout v0, inout r14 = v2, inout v1, clobbers(r10, r15, r9, rbx, rcx, xmm2))
		{
			mov r10, -1
			mov r15, -1
			mov r9, -1
			mov rbx, -1
			mov rcx, -1
			pcmpeqd xmm2, xmm2
			add v1, v1
			add v1, v1
			add v1, v1
			add v1, v1
		}
		Check(87, "v0", (double)v0, 0);
		Check(87, "v1", (double)v1, 384);
		Check(87, "v2", (double)v2, -36);
	}
	[NoInline] static void Fn88(double pv0, double pv1, int32 pv2, int64 pv3, int64 pv4, int32 pv5)
	{
		double v0 = pv0;
		double v1 = pv1;
		int32 v2 = pv2;
		int64 v3 = pv3;
		int64 v4 = pv4;
		int32 v5 = pv5;
		double v6 = Id<double>(-4);
		asm (out xmm2 = v6, inout xmm12 = v1, in r10 = v3, clobbers(rcx, xmm11, xmm6, xmm7, xmm9))
		{
			mov rcx, -1
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm9, xmm9
			movsd xmm2, xmm12
			addsd xmm2, xmm2
			addsd xmm12, xmm2
		}
		asm (inout r11d = v2, clobbers(r10, r12, rbx, xmm1))
		{
			mov r10, -1
			mov r12, -1
			mov rbx, -1
			pcmpeqd xmm1, xmm1
			add r11d, r11d
			add r11d, r11d
		}
		asm (inout r11 = v3, clobbers(r13, r14, r8, rcx, rdx, rsi, xmm0, xmm14, xmm15))
		{
			mov r13, -1
			mov r14, -1
			mov r8, -1
			mov rcx, -1
			mov rdx, -1
			mov rsi, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm15, xmm15
			add r11, r11
			add r11, r11
			add r11, r11
			add r11, r11
		}
		bool f43 = v4 < v3;
		asm (in v0, in xmm11 = v6, in v4, in r13 = v3, inout v1, clobbers(rbx, rdi, rsi))
		{
			mov rbx, -1
			mov rdi, -1
			mov rsi, -1
			addsd v1, xmm11
			addsd v1, xmm11
			addsd v1, v1
			addsd v1, v0
		}
		if (f43)
		{
			asm (in xmm12 = v0, inout r15d = v5, clobbers(r11, r9, rbx, rdi, rdx))
			{
				mov r11, -1
				mov r9, -1
				mov rbx, -1
				mov rdi, -1
				mov rdx, -1
				add r15d, r15d
				add r15d, r15d
				add r15d, r15d
			}
		}
		asm (out xmm0 = v6, out xmm8 = v1, in r8d = v2, inout v4, out v0, clobbers(xmm15, xmm3))
		{
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm3, xmm3
			xorps xmm0, xmm0
			movsd xmm8, xmm0
			movsd v0, xmm8
			add v5, r8d
			add v4, v4
			addsd xmm0, xmm8
		}
		asm (out r11 = v4, in v3, in r14d = v2, out v1, clobbers(r10, r12, r15, rax, rbx, rdi))
		{
			mov r10, -1
			mov r12, -1
			mov r15, -1
			mov rax, -1
			mov rbx, -1
			mov rdi, -1
			mov r11, 48
			xorps v1, v1
			add v5, r14d
			add v5, r14d
			add r11, v3
			add r11, r11
		}
		Check(88, "v0", (double)v0, 0);
		Check(88, "v1", (double)v1, 0);
		Check(88, "v2", (double)v2, 216);
		Check(88, "v3", (double)v3, -1056);
		Check(88, "v4", (double)v4, -2016);
		Check(88, "v5", (double)v5, 687);
		Check(88, "v6", (double)v6, 0);
	}
	[NoInline] static void Fn89(int64 pv0, int64 pv1, int64 pv2, int32 pv3, int16 pv4, int16 pv5)
	{
		int64 v0 = pv0;
		int64 v1 = pv1;
		int64 v2 = pv2;
		int32 v3 = pv3;
		int16 v4 = pv4;
		int16 v5 = pv5;
		int32 v6 = Id<int32>(-5);
		int32 v7 = Id<int32>(12);
		int64 v8 = Id<int64>(27);
		int64 v9 = Id<int64>(24);
		int32 v10 = Id<int32>(87);
		int64 v11 = Id<int64>(43);
		v8 = (int64)(v8 + v1);
		asm (inout r15 = v8, inout v0, inout rcx = v11, clobbers(r10, r8, rdi, rdx, xmm14, xmm15, xmm3, xmm5))
		{
			mov r10, -1
			mov r8, -1
			mov rdi, -1
			mov rdx, -1
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm5, xmm5
			add v0, v0
			add v0, v0
			add v0, v0
		}
		bool f27 = v11 < v11;
		asm (in v8, inout v4, in rdx = v1, clobbers(r11, r13, r14, rax, rdi, rsi))
		{
			mov r11, -1
			mov r13, -1
			mov r14, -1
			mov rax, -1
			mov rdi, -1
			mov rsi, -1
			add v4, v4
			add v4, v4
			add v9, rdx
			add v9, v8
		}
		if (f27)
		{
			asm (clobbers(r10, r11, r13, r15, rcx, rsi, xmm6))
			{
				mov r10, -1
				mov r11, -1
				mov r13, -1
				mov r15, -1
				mov rcx, -1
				mov rsi, -1
				pcmpeqd xmm6, xmm6
			}
		}
		for (int i54 < 3)
		{
			asm (clobbers(r12, xmm13)) { mov r12, -1; pcmpeqd xmm13, xmm13 }
			v9 += (int64)1;
		}
		bool f59 = v11 < v2;
		asm (out v10, inout r10d = v7, in v2, inout v4, in v8, clobbers(r13, r8, rax, xmm12, xmm13))
		{
			mov r13, -1
			mov r8, -1
			mov rax, -1
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm13, xmm13
			mov v10, -28
			add r10d, v10
			add v10, r10d
			add r10d, v10
			add v4, v4
		}
		if (f59)
		{
			asm (inout r8 = v8, out v6, inout v4, clobbers(r10, r13, r14, r15, rax))
			{
				mov r10, -1
				mov r13, -1
				mov r14, -1
				mov r15, -1
				mov rax, -1
				mov v6, 40
			}
		}
		bool f85 = v3 < v3;
		asm (in r8 = v9, clobbers(r14, r9, rcx, rdi, rsi, xmm0, xmm12, xmm15, xmm4, xmm5, xmm6, xmm7, xmm8))
		{
			mov r14, -1
			mov r9, -1
			mov rcx, -1
			mov rdi, -1
			mov rsi, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm8, xmm8
			add v8, r8
			add v0, r8
			add v8, r8
			add v0, r8
		}
		if (f85)
		{
			asm (out r14 = v0, out v10, clobbers(r15, r8, rdx))
			{
				mov r15, -1
				mov r8, -1
				mov rdx, -1
				mov r14, -41
				mov v10, v6
			}
		}
		Check(89, "v0", (double)v0, 420);
		Check(89, "v1", (double)v1, 80);
		Check(89, "v2", (double)v2, 30);
		Check(89, "v3", (double)v3, -13);
		Check(89, "v4", (double)v4, 96);
		Check(89, "v5", (double)v5, -3);
		Check(89, "v6", (double)v6, -5);
		Check(89, "v7", (double)v7, -60);
		Check(89, "v8", (double)v8, 535);
		Check(89, "v9", (double)v9, 214);
		Check(89, "v10", (double)v10, -44);
		Check(89, "v11", (double)v11, 43);
	}
	[NoInline] static void Fn90(float pv0, int64 pv1, double pv2, int16 pv3, int32 pv4, int64 pv5)
	{
		float v0 = pv0;
		int64 v1 = pv1;
		double v2 = pv2;
		int16 v3 = pv3;
		int32 v4 = pv4;
		int64 v5 = pv5;
		int64 v6 = Id<int64>(33);
		float v7 = Id<float>(13);
		double v8 = Id<double>(15);
		asm (in v7, clobbers(xmm11, xmm3))
		{
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm3, xmm3
		}
		bool f14 = v8 < v8;
		asm (in r11w = v3, in r15 = v6, in v7, out v2, clobbers(r13, r8, rdi))
		{
			mov r13, -1
			mov r8, -1
			mov rdi, -1
			xorps v2, v2
			add v5, r15
			add v5, r15
			addsd v2, v2
		}
		if (f14)
		{
			asm (clobbers(r14, r15, rdi, rsi))
			{
				mov r14, -1
				mov r15, -1
				mov rdi, -1
				mov rsi, -1
			}
		}
		asm (in v8, in v4, out v5, inout xmm8 = v2, in cx = v3, clobbers(r11, r9, rax, rdx, xmm11, xmm12, xmm14, xmm3, xmm4, xmm6, xmm7, xmm9))
		{
			mov r11, -1
			mov r9, -1
			mov rax, -1
			mov rdx, -1
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm9, xmm9
			mov v5, -3
			add v6, v5
			addsd xmm8, v8
			add v6, v5
			add v5, v6
		}
		v4 = v4 / Id<int32>(3) + (int32)(Id<int32>(1) << Id<int32>(3));
		Check(90, "v0", (double)v0, -12);
		Check(90, "v1", (double)v1, 22);
		Check(90, "v2", (double)v2, 15);
		Check(90, "v3", (double)v3, -76);
		Check(90, "v4", (double)v4, 21);
		Check(90, "v5", (double)v5, 24);
		Check(90, "v6", (double)v6, 27);
		Check(90, "v7", (double)v7, 13);
		Check(90, "v8", (double)v8, 15);
	}
	[NoInline] static void Fn91(int32 pv0, float pv1, int64 pv2, int64 pv3, int16 pv4, double pv5)
	{
		int32 v0 = pv0;
		float v1 = pv1;
		int64 v2 = pv2;
		int64 v3 = pv3;
		int16 v4 = pv4;
		double v5 = pv5;
		double v6 = Id<double>(-69);
		int16 v7 = Id<int16>(43);
		bool f8 = v6 < v6;
		asm (in r11 = v2, in rbx = v3, clobbers(xmm0, xmm10, xmm6, xmm9))
		{
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm9, xmm9
		}
		if (f8)
		{
			asm (inout r10w = v4, out v2, in r14w = v7, inout v6, out v0, clobbers(r15))
			{
				mov r15, -1
				mov v2, 15
				mov v0, -6
			}
		}
		bool f25 = v7 < v7;
		asm (out v7, in v6, clobbers(r12, r15, rcx))
		{
			mov r12, -1
			mov r15, -1
			mov rcx, -1
			mov v7, v4
			add v7, v7
		}
		if (f25)
		{
			asm (in r11w = v4, inout r15 = v3, inout v1, clobbers(r10, r13, rax, rcx))
			{
				mov r10, -1
				mov r13, -1
				mov rax, -1
				mov rcx, -1
				add r15, r15
				add r15, r15
				addss v1, v1
				add r15, r15
			}
		}
		asm (inout xmm11 = v1, clobbers(r12, r14, r15, rdi, rdx))
		{
			mov r12, -1
			mov r14, -1
			mov r15, -1
			mov rdi, -1
			mov rdx, -1
			addss xmm11, xmm11
			addss xmm11, xmm11
			addss xmm11, xmm11
		}
		asm (out v2, out v3, out xmm11 = v1, clobbers(xmm0, xmm14))
		{
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm14, xmm14
			mov v2, -44
			mov v3, 46
			xorps xmm11, xmm11
			addss xmm11, xmm11
			add v3, v2
			add v2, v3
		}
		asm (out v4, inout xmm3 = v5, in v2, clobbers(r10, r12, r13, rsi, xmm10, xmm14, xmm4, xmm7))
		{
			mov r10, -1
			mov r12, -1
			mov r13, -1
			mov rsi, -1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm7, xmm7
			mov v4, 48
			add v4, v4
			add v4, v4
		}
		bool f84 = v5 < v6;
		asm (in r15w = v4, out v7, in rsi = v2, out r9d = v0, clobbers(r11, xmm0, xmm11, xmm14, xmm15, xmm8))
		{
			mov r11, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm8, xmm8
			mov v7, r15w
			mov r9d, 0
			add v7, r15w
			add r9d, r9d
		}
		if (f84)
		{
			asm (out xmm12 = v1, inout v6, out rcx = v2, inout r14 = v3, clobbers(r12, r15, r8, rdi, xmm0, xmm10, xmm4, xmm8))
			{
				mov r12, -1
				mov r15, -1
				mov r8, -1
				mov rdi, -1
				pcmpeqd xmm0, xmm0
				pcmpeqd xmm10, xmm10
				pcmpeqd xmm4, xmm4
				pcmpeqd xmm8, xmm8
				xorps xmm12, xmm12
				mov rcx, r14
				add r14, r14
				add rcx, rcx
				add rcx, r14
				addss xmm12, xmm12
			}
		}
		asm (out v1, inout bx = v4, inout r15 = v3, inout v5, clobbers(r13, rax, rcx))
		{
			mov r13, -1
			mov rax, -1
			mov rcx, -1
			xorps v1, v1
			addss v1, v1
			add bx, bx
		}
		Check(91, "v0", (double)v0, 0);
		Check(91, "v1", (double)v1, 0);
		Check(91, "v2", (double)v2, -42);
		Check(91, "v3", (double)v3, 2);
		Check(91, "v4", (double)v4, 384);
		Check(91, "v5", (double)v5, -3);
		Check(91, "v6", (double)v6, -69);
		Check(91, "v7", (double)v7, 384);
	}
	[NoInline] static void Fn92(float pv0, double pv1, double pv2, float pv3, float pv4, int64 pv5)
	{
		float v0 = pv0;
		double v1 = pv1;
		double v2 = pv2;
		float v3 = pv3;
		float v4 = pv4;
		int64 v5 = pv5;
		double v6 = Id<double>(55);
		double v7 = Id<double>(-17);
		int64 v8 = Id<int64>(20);
		int32 v9 = Id<int32>(61);
		int64 v10 = Id<int64>(87);
		int16 v11 = Id<int16>(-16);
		asm (inout v9, out r10w = v11, clobbers(r11, r15, r9, rcx, rdi))
		{
			mov r11, -1
			mov r15, -1
			mov r9, -1
			mov rcx, -1
			mov rdi, -1
			mov r10w, -16
			add v9, v9
		}
		asm (inout v8, out xmm12 = v4, out v10, clobbers(r15, r8, rcx))
		{
			mov r15, -1
			mov r8, -1
			mov rcx, -1
			movss xmm12, v0
			mov v10, v8
			add v8, v8
		}
		asm (out v8, in v4, in v0, in v10, out v1, clobbers(r15, rsi, xmm1, xmm10, xmm12, xmm15, xmm3, xmm5))
		{
			mov r15, -1
			mov rsi, -1
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm5, xmm5
			mov v8, v10
			xorps v1, v1
			add v8, v8
			add v8, v10
			addsd v1, v1
			add v8, v10
		}
		asm (in v10, out v3, out v6, out rdi = v8, out v7, clobbers(r14, r15, rcx, rsi, xmm1, xmm2, xmm4, xmm8, xmm9))
		{
			mov r14, -1
			mov r15, -1
			mov rcx, -1
			mov rsi, -1
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm8, xmm8
			pcmpeqd xmm9, xmm9
			xorps v3, v3
			xorps v6, v6
			mov rdi, 41
			movsd v7, v6
		}
		asm (inout xmm5 = v6, out v7, clobbers(r12, r13, r15, rbx, rdi, rdx))
		{
			mov r12, -1
			mov r13, -1
			mov r15, -1
			mov rbx, -1
			mov rdi, -1
			mov rdx, -1
			movsd v7, xmm5
			addsd v7, v7
			addsd xmm5, v7
		}
		asm (in v11, out xmm4 = v0, out v2, inout v4, in v7, clobbers(r12, r13, xmm0, xmm14))
		{
			mov r12, -1
			mov r13, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm14, xmm14
			movss xmm4, v3
			movsd v2, v7
			addss xmm4, v4
		}
		Check(92, "v0", (double)v0, 32);
		Check(92, "v1", (double)v1, 0);
		Check(92, "v2", (double)v2, 0);
		Check(92, "v3", (double)v3, 0);
		Check(92, "v4", (double)v4, 32);
		Check(92, "v5", (double)v5, 25);
		Check(92, "v6", (double)v6, 0);
		Check(92, "v7", (double)v7, 0);
		Check(92, "v8", (double)v8, 41);
		Check(92, "v9", (double)v9, 122);
		Check(92, "v10", (double)v10, 20);
		Check(92, "v11", (double)v11, -16);
	}
	[NoInline] static void Fn93(double pv0, int64 pv1, int16 pv2, int64 pv3, int64 pv4, int64 pv5)
	{
		double v0 = pv0;
		int64 v1 = pv1;
		int16 v2 = pv2;
		int64 v3 = pv3;
		int64 v4 = pv4;
		int64 v5 = pv5;
		int64 v6 = Id<int64>(77);
		int32 v7 = Id<int32>(18);
		int64 v8 = Id<int64>(-66);
		bool f9 = v0 < v0;
		asm (out v7, out v2, inout r10 = v1, in r13 = v6, clobbers(r15, r8, rsi, xmm10, xmm12, xmm14, xmm15, xmm3, xmm5, xmm6, xmm8))
		{
			mov r15, -1
			mov r8, -1
			mov rsi, -1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm8, xmm8
			mov v7, -50
			mov v2, -13
			add v5, r10
			add r10, v5
		}
		if (f9)
		{
			asm (in v2, out rax = v1, inout v7, inout v3, inout v8, clobbers(r8, r9, xmm3))
			{
				mov r8, -1
				mov r9, -1
				pcmpeqd xmm3, xmm3
				mov rax, v8
				add v3, rax
				add v3, v3
				add rax, v6
				add rax, v8
			}
		}
		asm (inout rdi = v5, in r14 = v8, out v6, clobbers(r8, r9, rdx))
		{
			mov r8, -1
			mov r9, -1
			mov rdx, -1
			mov v6, -19
			add rdi, v6
			add rdi, rdi
			add v6, rdi
		}
		v1 = v1 / Id<int64>(10) + (int64)(Id<int32>(1) << Id<int32>(10));
		asm (out v7, inout r14 = v8, inout v6, in v0, out rbx = v5, clobbers(r8, r9, rdi))
		{
			mov r8, -1
			mov r9, -1
			mov rdi, -1
			mov v7, 43
			mov rbx, r14
			add r14, rbx
		}
		Check(93, "v0", (double)v0, 54);
		Check(93, "v1", (double)v1, 1031);
		Check(93, "v2", (double)v2, -13);
		Check(93, "v3", (double)v3, -56);
		Check(93, "v4", (double)v4, -80);
		Check(93, "v5", (double)v5, -66);
		Check(93, "v6", (double)v6, -37);
		Check(93, "v7", (double)v7, 43);
		Check(93, "v8", (double)v8, -132);
	}
	[NoInline] static void Fn94(int32 pv0, int16 pv1, double pv2, int16 pv3, int32 pv4, int64 pv5)
	{
		int32 v0 = pv0;
		int16 v1 = pv1;
		double v2 = pv2;
		int16 v3 = pv3;
		int32 v4 = pv4;
		int64 v5 = pv5;
		int64 v6 = Id<int64>(37);
		float v7 = Id<float>(-29);
		double v8 = Id<double>(12);
		int16 v9 = Id<int16>(4);
		double v10 = Id<double>(42);
		asm (out rdx = v6, inout v3, out v4, out v1, in r15w = v9, clobbers(r10, r11, r12, rbx, rcx, rsi, xmm3, xmm6))
		{
			mov r10, -1
			mov r11, -1
			mov r12, -1
			mov rbx, -1
			mov rcx, -1
			mov rsi, -1
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm6, xmm6
			mov rdx, -37
			mov v4, v0
			mov v1, 27
			add v1, v1
		}
		asm (in xmm8 = v10, clobbers(r12, r15, r8, rax, xmm12, xmm2, xmm4))
		{
			mov r12, -1
			mov r15, -1
			mov r8, -1
			mov rax, -1
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm4, xmm4
		}
		Check(94, "v0", (double)v0, -24);
		Check(94, "v1", (double)v1, 54);
		Check(94, "v2", (double)v2, -79);
		Check(94, "v3", (double)v3, 27);
		Check(94, "v4", (double)v4, -24);
		Check(94, "v5", (double)v5, -34);
		Check(94, "v6", (double)v6, -37);
		Check(94, "v7", (double)v7, -29);
		Check(94, "v8", (double)v8, 12);
		Check(94, "v9", (double)v9, 4);
		Check(94, "v10", (double)v10, 42);
	}
	[NoInline] static void Fn95(int64 pv0, int64 pv1, int16 pv2, float pv3, float pv4, int64 pv5)
	{
		int64 v0 = pv0;
		int64 v1 = pv1;
		int16 v2 = pv2;
		float v3 = pv3;
		float v4 = pv4;
		int64 v5 = pv5;
		int64 v6 = Id<int64>(70);
		float v7 = Id<float>(72);
		bool f8 = v4 < v7;
		asm (clobbers(r10, rdx, rsi))
		{
			mov r10, -1
			mov rdx, -1
			mov rsi, -1
		}
		if (f8)
		{
			asm (inout rsi = v6, in v4, in v2, clobbers(r12, r13, r14, r9, rcx))
			{
				mov r12, -1
				mov r13, -1
				mov r14, -1
				mov r9, -1
				mov rcx, -1
				add v0, rsi
				add rsi, v0
			}
		}
		v3 = (float)(v3 + v4);
		v3 = (float)(v3 + v7);
		asm (inout v6, clobbers(r10, r8, xmm2, xmm3, xmm9))
		{
			mov r10, -1
			mov r8, -1
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm9, xmm9
			add v1, v6
		}
		v2 = (int16)(v2 + v2);
		v5 = Id<int64>(v5);
		asm (out r11 = v5, out v7, inout v1, out v0, inout v6, clobbers(rcx, rdi, xmm1, xmm11, xmm13, xmm4))
		{
			mov rcx, -1
			mov rdi, -1
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm4, xmm4
			mov r11, v6
			xorps v7, v7
			mov v0, v6
		}
		Check(95, "v0", (double)v0, 137);
		Check(95, "v1", (double)v1, 91);
		Check(95, "v2", (double)v2, -166);
		Check(95, "v3", (double)v3, -52);
		Check(95, "v4", (double)v4, -77);
		Check(95, "v5", (double)v5, 137);
		Check(95, "v6", (double)v6, 137);
		Check(95, "v7", (double)v7, 0);
	}
	[NoInline] static void Fn96(float pv0, double pv1, double pv2, int64 pv3, double pv4, int64 pv5)
	{
		float v0 = pv0;
		double v1 = pv1;
		double v2 = pv2;
		int64 v3 = pv3;
		double v4 = pv4;
		int64 v5 = pv5;
		asm (clobbers(r9, rax, rdx, xmm0, xmm14, xmm15, xmm3, xmm4, xmm5, xmm7))
		{
			mov r9, -1
			mov rax, -1
			mov rdx, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm7, xmm7
		}
		v1 = (double)(v1 + v4);
		asm (in v5, inout v3, clobbers(r11, r12, rdi, rdx, xmm11, xmm12, xmm14, xmm15, xmm2, xmm5, xmm8, xmm9))
		{
			mov r11, -1
			mov r12, -1
			mov rdi, -1
			mov rdx, -1
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm8, xmm8
			pcmpeqd xmm9, xmm9
			add v3, v3
			add v3, v5
			add v3, v3
			add v3, v3
		}
		Check(96, "v0", (double)v0, -37);
		Check(96, "v1", (double)v1, -89);
		Check(96, "v2", (double)v2, -44);
		Check(96, "v3", (double)v3, -12);
		Check(96, "v4", (double)v4, 0);
		Check(96, "v5", (double)v5, -73);
	}
	[NoInline] static void Fn97(int32 pv0, int32 pv1, int32 pv2, int64 pv3, int64 pv4, float pv5)
	{
		int32 v0 = pv0;
		int32 v1 = pv1;
		int32 v2 = pv2;
		int64 v3 = pv3;
		int64 v4 = pv4;
		float v5 = pv5;
		int64 v6 = Id<int64>(67);
		float v7 = Id<float>(33);
		int32 v8 = Id<int32>(-58);
		float v9 = Id<float>(-30);
		int32 v10 = Id<int32>(-72);
		int64 v11 = Id<int64>(2);
		double v12 = Id<double>(29);
		v11 = (int64)(v11 + v11);
		v7 = (float)(v7 + v9);
		v8 = (int32)(v8 + v0);
		asm (out v2, inout xmm15 = v5, out v7, clobbers(rdi, xmm12, xmm5, xmm8))
		{
			mov rdi, -1
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm8, xmm8
			mov v2, 32
			movss v7, xmm15
			addss xmm15, v7
			addss xmm15, xmm15
		}
		Check(97, "v0", (double)v0, -90);
		Check(97, "v1", (double)v1, 26);
		Check(97, "v2", (double)v2, 32);
		Check(97, "v3", (double)v3, -1);
		Check(97, "v4", (double)v4, 74);
		Check(97, "v5", (double)v5, -100);
		Check(97, "v6", (double)v6, 67);
		Check(97, "v7", (double)v7, -25);
		Check(97, "v8", (double)v8, -148);
		Check(97, "v9", (double)v9, -30);
		Check(97, "v10", (double)v10, -72);
		Check(97, "v11", (double)v11, 4);
		Check(97, "v12", (double)v12, 29);
	}
	[NoInline] static void Fn98(int64 pv0, double pv1, int32 pv2, int64 pv3, int64 pv4, int64 pv5)
	{
		int64 v0 = pv0;
		double v1 = pv1;
		int32 v2 = pv2;
		int64 v3 = pv3;
		int64 v4 = pv4;
		int64 v5 = pv5;
		int32 v6 = Id<int32>(-72);
		int64 v7 = Id<int64>(-44);
		int16 v8 = Id<int16>(28);
		float v9 = Id<float>(69);
		int16 v10 = Id<int16>(8);
		int16 v11 = Id<int16>(28);
		int64 v12 = Id<int64>(-27);
		asm (out r14 = v5, in v3, in v9, clobbers(r10, r11, r15, r8, rdi, rdx))
		{
			mov r10, -1
			mov r11, -1
			mov r15, -1
			mov r8, -1
			mov rdi, -1
			mov rdx, -1
			mov r14, v3
			add r14, v3
		}
		for (int i24 < 3)
		{
			asm (clobbers(r9, xmm12)) { mov r9, -1; pcmpeqd xmm12, xmm12 }
			v7 += (int64)1;
		}
		asm (clobbers(r12, r8, rax))
		{
			mov r12, -1
			mov r8, -1
			mov rax, -1
		}
		asm (in rsi = v7, out v3, in v10, in v12, inout v8, clobbers(r10, r11, r14, r15, rax, rdx, xmm1, xmm14, xmm6))
		{
			mov r10, -1
			mov r11, -1
			mov r14, -1
			mov r15, -1
			mov rax, -1
			mov rdx, -1
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm6, xmm6
			mov v3, v12
			add v5, v12
			add v3, v5
		}
		asm (out v2, out v4, inout v10, out v6, in v11)
		{
			mov v2, -13
			mov v4, v12
			mov v6, 10
			add v4, v4
			add v4, v4
			add v2, v6
			add v6, v6
		}
		Check(98, "v0", (double)v0, 88);
		Check(98, "v1", (double)v1, 81);
		Check(98, "v2", (double)v2, -3);
		Check(98, "v3", (double)v3, 72);
		Check(98, "v4", (double)v4, -108);
		Check(98, "v5", (double)v5, 99);
		Check(98, "v6", (double)v6, 20);
		Check(98, "v7", (double)v7, -41);
		Check(98, "v8", (double)v8, 28);
		Check(98, "v9", (double)v9, 69);
		Check(98, "v10", (double)v10, 8);
		Check(98, "v11", (double)v11, 28);
		Check(98, "v12", (double)v12, -27);
	}
	[NoInline] static void Fn99(float pv0, int64 pv1, int64 pv2, int16 pv3, int64 pv4, int64 pv5)
	{
		float v0 = pv0;
		int64 v1 = pv1;
		int64 v2 = pv2;
		int16 v3 = pv3;
		int64 v4 = pv4;
		int64 v5 = pv5;
		float v6 = Id<float>(79);
		double v7 = Id<double>(58);
		int64 v8 = Id<int64>(25);
		int16 v9 = Id<int16>(-66);
		int64 v10 = Id<int64>(15);
		int64 v11 = Id<int64>(77);
		asm (out xmm8 = v0, clobbers(rbx, xmm0, xmm1, xmm11, xmm15, xmm3, xmm5, xmm7))
		{
			mov rbx, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm7, xmm7
			xorps xmm8, xmm8
			addss xmm8, xmm8
		}
		bool f25 = v8 < v8;
		asm (out ax = v3, inout rsi = v11, out v6, clobbers(xmm10, xmm11, xmm12, xmm15, xmm8, xmm9))
		{
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm8, xmm8
			pcmpeqd xmm9, xmm9
			mov ax, -46
			xorps v6, v6
		}
		if (f25)
		{
			asm (out xmm15 = v6, out v4, inout v0, inout r8 = v2, in rdx = v5, clobbers(r12, r13, r14, r15, rdi, rsi))
			{
				mov r12, -1
				mov r13, -1
				mov r14, -1
				mov r15, -1
				mov rdi, -1
				mov rsi, -1
				movss xmm15, v0
				mov v4, -21
				add r8, v4
				addss xmm15, v0
				add r8, rdx
			}
		}
		Check(99, "v0", (double)v0, 0);
		Check(99, "v1", (double)v1, -17);
		Check(99, "v2", (double)v2, -47);
		Check(99, "v3", (double)v3, -46);
		Check(99, "v4", (double)v4, 3);
		Check(99, "v5", (double)v5, 84);
		Check(99, "v6", (double)v6, 0);
		Check(99, "v7", (double)v7, 58);
		Check(99, "v8", (double)v8, 25);
		Check(99, "v9", (double)v9, -66);
		Check(99, "v10", (double)v10, 15);
		Check(99, "v11", (double)v11, 77);
	}
	[NoInline] static void Fn100(int64 pv0, int64 pv1, int16 pv2)
	{
		int64 v0 = pv0;
		int64 v1 = pv1;
		int16 v2 = pv2;
		asm (clobbers(r10, r12, r13, rax, rbx, rcx))
		{
			mov r10, -1
			mov r12, -1
			mov r13, -1
			mov rax, -1
			mov rbx, -1
			mov rcx, -1
		}
		asm (inout r13 = v1, clobbers(r10, r11, r12, rcx, rdi))
		{
			mov r10, -1
			mov r11, -1
			mov r12, -1
			mov rcx, -1
			mov rdi, -1
		}
		v1 = v1 / Id<int64>(3) + (int64)(Id<int32>(1) << Id<int32>(3));
		Check(100, "v0", (double)v0, -65);
		Check(100, "v1", (double)v1, 6);
		Check(100, "v2", (double)v2, 87);
	}
	[NoInline] static void Fn101(int64 pv0, int64 pv1, int64 pv2, double pv3, int64 pv4, double pv5)
	{
		int64 v0 = pv0;
		int64 v1 = pv1;
		int64 v2 = pv2;
		double v3 = pv3;
		int64 v4 = pv4;
		double v5 = pv5;
		float v6 = Id<float>(-52);
		float v7 = Id<float>(-64);
		int32 v8 = Id<int32>(-8);
		v8 = v8 / Id<int32>(10) + (int32)(Id<int32>(1) << Id<int32>(10));
		asm (clobbers(r8, rbx, rcx))
		{
			mov r8, -1
			mov rbx, -1
			mov rcx, -1
		}
		Check(101, "v0", (double)v0, -81);
		Check(101, "v1", (double)v1, -78);
		Check(101, "v2", (double)v2, -24);
		Check(101, "v3", (double)v3, 26);
		Check(101, "v4", (double)v4, -59);
		Check(101, "v5", (double)v5, -88);
		Check(101, "v6", (double)v6, -52);
		Check(101, "v7", (double)v7, -64);
		Check(101, "v8", (double)v8, 1024);
	}
	[NoInline] static void Fn102(int16 pv0, float pv1, int32 pv2, double pv3, int16 pv4, double pv5)
	{
		int16 v0 = pv0;
		float v1 = pv1;
		int32 v2 = pv2;
		double v3 = pv3;
		int16 v4 = pv4;
		double v5 = pv5;
		int64 v6 = Id<int64>(-60);
		float v7 = Id<float>(59);
		int64 v8 = Id<int64>(-6);
		int64 v9 = Id<int64>(38);
		int16 v10 = Id<int16>(59);
		asm (in v2, out v0, inout xmm12 = v3, out v10, in r15 = v6, clobbers(r13, r8, rcx, rdi, rdx))
		{
			mov r13, -1
			mov r8, -1
			mov rcx, -1
			mov rdi, -1
			mov rdx, -1
			mov v0, -13
			mov v10, v0
			add v0, v10
			add v10, v10
			addsd xmm12, xmm12
			add v0, v0
		}
		asm (inout v1, inout xmm12 = v3, out v0, in v5, clobbers(r11, r12, r14, r9, rax, rdx))
		{
			mov r11, -1
			mov r12, -1
			mov r14, -1
			mov r9, -1
			mov rax, -1
			mov rdx, -1
			mov v0, 41
			add v0, v0
		}
		asm (in xmm15 = v1, inout cx = v4, inout v6, inout v8, clobbers(r11, rax, rbx, rdi, rsi, xmm2))
		{
			mov r11, -1
			mov rax, -1
			mov rbx, -1
			mov rdi, -1
			mov rsi, -1
			pcmpeqd xmm2, xmm2
			add v8, v6
		}
		asm (inout xmm6 = v1, inout v8, clobbers(r13, r14, r9, rax, rbx, rdx))
		{
			mov r13, -1
			mov r14, -1
			mov r9, -1
			mov rax, -1
			mov rbx, -1
			mov rdx, -1
		}
		Check(102, "v0", (double)v0, 82);
		Check(102, "v1", (double)v1, 49);
		Check(102, "v2", (double)v2, -68);
		Check(102, "v3", (double)v3, 28);
		Check(102, "v4", (double)v4, -20);
		Check(102, "v5", (double)v5, -24);
		Check(102, "v6", (double)v6, -60);
		Check(102, "v7", (double)v7, 59);
		Check(102, "v8", (double)v8, -66);
		Check(102, "v9", (double)v9, 38);
		Check(102, "v10", (double)v10, -26);
	}
	[NoInline] static void Fn103(int64 pv0, int32 pv1, double pv2, int64 pv3, double pv4, double pv5)
	{
		int64 v0 = pv0;
		int32 v1 = pv1;
		double v2 = pv2;
		int64 v3 = pv3;
		double v4 = pv4;
		double v5 = pv5;
		int32 v6 = Id<int32>(-17);
		int16 v7 = Id<int16>(30);
		asm (clobbers(r10, r12, r13, r15, rdx, xmm1, xmm11, xmm14, xmm7))
		{
			mov r10, -1
			mov r12, -1
			mov r13, -1
			mov r15, -1
			mov rdx, -1
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm7, xmm7
		}
		bool f20 = v0 < v0;
		asm (inout v1, in xmm11 = v5, clobbers(r11, r14, r15, rcx, rdx, xmm12, xmm15, xmm5, xmm6, xmm7, xmm8))
		{
			mov r11, -1
			mov r14, -1
			mov r15, -1
			mov rcx, -1
			mov rdx, -1
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm8, xmm8
			add v1, v1
			add v1, v1
		}
		if (f20)
		{
			asm (in v3, out xmm0 = v5, in v1, in v0, clobbers(r10, r11, r9, rcx, rdi, rdx, xmm1, xmm11))
			{
				mov r10, -1
				mov r11, -1
				mov r9, -1
				mov rcx, -1
				mov rdi, -1
				mov rdx, -1
				pcmpeqd xmm1, xmm1
				pcmpeqd xmm11, xmm11
				xorps xmm0, xmm0
				addsd xmm0, xmm0
			}
		}
		asm (clobbers(r10, r13, r14, rbx, rdi, xmm12, xmm13, xmm8))
		{
			mov r10, -1
			mov r13, -1
			mov r14, -1
			mov rbx, -1
			mov rdi, -1
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm8, xmm8
		}
		Check(103, "v0", (double)v0, -17);
		Check(103, "v1", (double)v1, 112);
		Check(103, "v2", (double)v2, 40);
		Check(103, "v3", (double)v3, -35);
		Check(103, "v4", (double)v4, 57);
		Check(103, "v5", (double)v5, -44);
		Check(103, "v6", (double)v6, -17);
		Check(103, "v7", (double)v7, 30);
	}
	[NoInline] static void Fn104(double pv0, int64 pv1, double pv2, int64 pv3, int32 pv4, int32 pv5)
	{
		double v0 = pv0;
		int64 v1 = pv1;
		double v2 = pv2;
		int64 v3 = pv3;
		int32 v4 = pv4;
		int32 v5 = pv5;
		float v6 = Id<float>(-21);
		int64 v7 = Id<int64>(-8);
		int32 v8 = Id<int32>(-81);
		int64 v9 = Id<int64>(-85);
		int32 v10 = Id<int32>(69);
		int16 v11 = Id<int16>(6);
		float v12 = Id<float>(85);
		asm (out v9, inout r8 = v7, clobbers(r12, rax, rbx, rdx))
		{
			mov r12, -1
			mov rax, -1
			mov rbx, -1
			mov rdx, -1
			mov v9, r8
			add v9, v9
		}
		asm (in xmm15 = v2)
		{
			nop
		}
		Check(104, "v0", (double)v0, -62);
		Check(104, "v1", (double)v1, -12);
		Check(104, "v2", (double)v2, -89);
		Check(104, "v3", (double)v3, -20);
		Check(104, "v4", (double)v4, -51);
		Check(104, "v5", (double)v5, -62);
		Check(104, "v6", (double)v6, -21);
		Check(104, "v7", (double)v7, -8);
		Check(104, "v8", (double)v8, -81);
		Check(104, "v9", (double)v9, -16);
		Check(104, "v10", (double)v10, 69);
		Check(104, "v11", (double)v11, 6);
		Check(104, "v12", (double)v12, 85);
	}
	[NoInline] static void Fn105(double pv0, int32 pv1, int64 pv2, int64 pv3, float pv4, int32 pv5)
	{
		double v0 = pv0;
		int32 v1 = pv1;
		int64 v2 = pv2;
		int64 v3 = pv3;
		float v4 = pv4;
		int32 v5 = pv5;
		int16 v6 = Id<int16>(50);
		int16 v7 = Id<int16>(-39);
		int16 v8 = Id<int16>(-55);
		int64 v9 = Id<int64>(56);
		int64 v10 = Id<int64>(-28);
		double v11 = Id<double>(17);
		int64 v12 = Id<int64>(59);
		asm (inout v11, in v8, inout r12 = v12, in v3, in r11d = v5, clobbers(r13, xmm0, xmm1, xmm14, xmm2, xmm8))
		{
			mov r13, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm8, xmm8
			addsd v11, v11
			addsd v11, v11
			add r12, r12
			add r12, r12
		}
		asm (out rax = v9, out r12w = v7, inout v4)
		{
			mov rax, 23
			mov r12w, 12
			add r12w, r12w
			add r12w, r12w
			addss v4, v4
			addss v4, v4
		}
		asm (in v5, out r14 = v12, inout v8, out v1, clobbers(r10, r8, rax))
		{
			mov r10, -1
			mov r8, -1
			mov rax, -1
			mov r14, 18
			mov v1, v5
			add v8, v8
			add r14, r14
			add v8, v8
		}
		asm (clobbers(r10, r11, r15, r8, rdi, rdx))
		{
			mov r10, -1
			mov r11, -1
			mov r15, -1
			mov r8, -1
			mov rdi, -1
			mov rdx, -1
		}
		Check(105, "v0", (double)v0, -14);
		Check(105, "v1", (double)v1, 19);
		Check(105, "v2", (double)v2, 89);
		Check(105, "v3", (double)v3, -15);
		Check(105, "v4", (double)v4, -104);
		Check(105, "v5", (double)v5, 19);
		Check(105, "v6", (double)v6, 50);
		Check(105, "v7", (double)v7, 48);
		Check(105, "v8", (double)v8, -220);
		Check(105, "v9", (double)v9, 23);
		Check(105, "v10", (double)v10, -28);
		Check(105, "v11", (double)v11, 68);
		Check(105, "v12", (double)v12, 36);
	}
	[NoInline] static void Fn106(int32 pv0, int64 pv1, int16 pv2, int64 pv3, int16 pv4, float pv5)
	{
		int32 v0 = pv0;
		int64 v1 = pv1;
		int16 v2 = pv2;
		int64 v3 = pv3;
		int16 v4 = pv4;
		float v5 = pv5;
		double v6 = Id<double>(-48);
		int16 v7 = Id<int16>(87);
		int16 v8 = Id<int16>(0);
		int64 v9 = Id<int64>(-66);
		int64 v10 = Id<int64>(81);
		int16 v11 = Id<int16>(-80);
		int64 v12 = Id<int64>(19);
		asm (in ax = v4, out v2, in r13w = v8, out v5, clobbers(r11, r14, r15, r8, rcx, rsi))
		{
			mov r11, -1
			mov r14, -1
			mov r15, -1
			mov r8, -1
			mov rcx, -1
			mov rsi, -1
			mov v2, 47
			xorps v5, v5
			add v2, r13w
		}
		asm (inout v12, in v7, out r12 = v3, inout v10, in v5, clobbers(r10, r14, r15, r9, rbx, rdi, xmm0, xmm1, xmm10, xmm13, xmm14, xmm3, xmm5, xmm6))
		{
			mov r10, -1
			mov r14, -1
			mov r15, -1
			mov r9, -1
			mov rbx, -1
			mov rdi, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm6, xmm6
			mov r12, v12
			add v10, r12
		}
		Check(106, "v0", (double)v0, -40);
		Check(106, "v1", (double)v1, 41);
		Check(106, "v2", (double)v2, 47);
		Check(106, "v3", (double)v3, 19);
		Check(106, "v4", (double)v4, -65);
		Check(106, "v5", (double)v5, 0);
		Check(106, "v6", (double)v6, -48);
		Check(106, "v7", (double)v7, 87);
		Check(106, "v8", (double)v8, 0);
		Check(106, "v9", (double)v9, -66);
		Check(106, "v10", (double)v10, 100);
		Check(106, "v11", (double)v11, -80);
		Check(106, "v12", (double)v12, 19);
	}
	[NoInline] static void Fn107(int16 pv0, int64 pv1, double pv2, int16 pv3, int64 pv4, int64 pv5)
	{
		int16 v0 = pv0;
		int64 v1 = pv1;
		double v2 = pv2;
		int16 v3 = pv3;
		int64 v4 = pv4;
		int64 v5 = pv5;
		int64 v6 = Id<int64>(-74);
		int64 v7 = Id<int64>(-79);
		double v8 = Id<double>(-56);
		float v9 = Id<float>(-56);
		int64 v10 = Id<int64>(-49);
		int64 v11 = Id<int64>(21);
		for (int i12 < 3)
		{
			asm (clobbers(rax, xmm10)) { mov rax, -1; pcmpeqd xmm10, xmm10 }
			v3 += (int16)1;
		}
		bool f17 = v1 < v10;
		asm (clobbers(r10, r12, rdx))
		{
			mov r10, -1
			mov r12, -1
			mov rdx, -1
		}
		if (f17)
		{
			asm (in v7, clobbers(r14, r8, r9, rax))
			{
				mov r14, -1
				mov r8, -1
				mov r9, -1
				mov rax, -1
			}
		}
		asm (in xmm5 = v8, inout v3, out v7, clobbers(r10, r12, r15))
		{
			mov r10, -1
			mov r12, -1
			mov r15, -1
			mov v7, 7
			add v3, v3
			add v3, v3
			add v3, v3
		}
		asm (inout v5, in rcx = v6, out v3, clobbers(r13, rbx, xmm10, xmm15, xmm2, xmm4, xmm6))
		{
			mov r13, -1
			mov rbx, -1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm6, xmm6
			mov v3, 46
			add v5, v7
		}
		asm (out r14w = v0, clobbers(rsi, xmm1, xmm10, xmm13, xmm3, xmm4, xmm5, xmm7, xmm8, xmm9))
		{
			mov rsi, -1
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm8, xmm8
			pcmpeqd xmm9, xmm9
			mov r14w, -25
			add r14w, r14w
		}
		asm
		{
			nop
		}
		Check(107, "v0", (double)v0, -50);
		Check(107, "v1", (double)v1, -60);
		Check(107, "v2", (double)v2, 55);
		Check(107, "v3", (double)v3, 46);
		Check(107, "v4", (double)v4, -17);
		Check(107, "v5", (double)v5, -11);
		Check(107, "v6", (double)v6, -74);
		Check(107, "v7", (double)v7, 7);
		Check(107, "v8", (double)v8, -56);
		Check(107, "v9", (double)v9, -56);
		Check(107, "v10", (double)v10, -49);
		Check(107, "v11", (double)v11, 21);
	}
	[NoInline] static void Fn108(int64 pv0, float pv1, double pv2, int16 pv3, float pv4, int32 pv5)
	{
		int64 v0 = pv0;
		float v1 = pv1;
		double v2 = pv2;
		int16 v3 = pv3;
		float v4 = pv4;
		int32 v5 = pv5;
		asm (out v1, clobbers(r11, r9, rdx))
		{
			mov r11, -1
			mov r9, -1
			mov rdx, -1
			xorps v1, v1
			addss v1, v1
		}
		v3 = (int16)(v3 + v3);
		asm (inout v4, in xmm0 = v1, inout v2, inout v3, out v5, clobbers(r13, rcx, rdx, rsi))
		{
			mov r13, -1
			mov rcx, -1
			mov rdx, -1
			mov rsi, -1
			mov v5, -47
			addsd v2, v2
			addss v4, xmm0
			addss v4, xmm0
			add v5, v5
		}
		asm (inout v5, in xmm7 = v2, inout v4, inout v3, out v1, clobbers(xmm13, xmm14, xmm15, xmm2, xmm3, xmm4, xmm6))
		{
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm6, xmm6
			movss v1, v4
			addss v4, v4
			addss v4, v1
		}
		bool f40 = v5 < v5;
		asm (out xmm1 = v2, clobbers(r11, r15, r8, rdi, rdx, xmm0, xmm10, xmm12, xmm13, xmm4, xmm5))
		{
			mov r11, -1
			mov r15, -1
			mov r8, -1
			mov rdi, -1
			mov rdx, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm5, xmm5
			xorps xmm1, xmm1
			addsd xmm1, xmm1
			addsd xmm1, xmm1
			addsd xmm1, xmm1
			addsd xmm1, xmm1
		}
		if (f40)
		{
			asm (in v0, out v5, in xmm4 = v2, in v4, inout v3, clobbers(r8, rbx, rdx, xmm0, xmm11, xmm13, xmm2, xmm7, xmm9))
			{
				mov r8, -1
				mov rbx, -1
				mov rdx, -1
				pcmpeqd xmm0, xmm0
				pcmpeqd xmm11, xmm11
				pcmpeqd xmm13, xmm13
				pcmpeqd xmm2, xmm2
				pcmpeqd xmm7, xmm7
				pcmpeqd xmm9, xmm9
				mov v5, -15
				add v3, v3
			}
		}
		bool f77 = v2 < v2;
		asm (inout xmm0 = v2, in v0, in r8d = v5, in si = v3, clobbers(xmm1, xmm14))
		{
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm14, xmm14
			addsd xmm0, xmm0
		}
		if (f77)
		{
			asm (out r13d = v5, inout xmm11 = v1, clobbers(r12, r8, rax, rsi))
			{
				mov r12, -1
				mov r8, -1
				mov rax, -1
				mov rsi, -1
				mov r13d, -22
				add r13d, r13d
				add r13d, r13d
			}
		}
		asm (inout v5, in r9w = v3, inout xmm13 = v4, in v0, in xmm15 = v2, clobbers(r10, r12, r13, r8))
		{
			mov r10, -1
			mov r12, -1
			mov r13, -1
			mov r8, -1
			add v5, v5
			add v5, v5
			addss xmm13, xmm13
			add v5, v5
		}
		Check(108, "v0", (double)v0, 54);
		Check(108, "v1", (double)v1, -28);
		Check(108, "v2", (double)v2, 0);
		Check(108, "v3", (double)v3, -82);
		Check(108, "v4", (double)v4, -168);
		Check(108, "v5", (double)v5, -752);
	}
	[NoInline] static void Fn109(float pv0, int64 pv1, int32 pv2, float pv3, double pv4, int32 pv5)
	{
		float v0 = pv0;
		int64 v1 = pv1;
		int32 v2 = pv2;
		float v3 = pv3;
		double v4 = pv4;
		int32 v5 = pv5;
		int64 v6 = Id<int64>(-64);
		int32 v7 = Id<int32>(-63);
		v6 = (int64)(v6 + v1);
		asm (out v7, out v6, out r8d = v2, inout v5, out xmm14 = v3, clobbers(xmm0, xmm1, xmm13, xmm15, xmm3, xmm4, xmm9))
		{
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm9, xmm9
			mov v7, v5
			mov v6, 42
			mov r8d, v7
			movss xmm14, v0
			add v7, r8d
			add v7, v5
			add v6, v6
		}
		v3 = (float)(v3 + v0);
		Check(109, "v0", (double)v0, 34);
		Check(109, "v1", (double)v1, -76);
		Check(109, "v2", (double)v2, 20);
		Check(109, "v3", (double)v3, 68);
		Check(109, "v4", (double)v4, -56);
		Check(109, "v5", (double)v5, 20);
		Check(109, "v6", (double)v6, 84);
		Check(109, "v7", (double)v7, 60);
	}
	[NoInline] static void Fn110(float pv0, int64 pv1, float pv2, int64 pv3, int64 pv4, int64 pv5)
	{
		float v0 = pv0;
		int64 v1 = pv1;
		float v2 = pv2;
		int64 v3 = pv3;
		int64 v4 = pv4;
		int64 v5 = pv5;
		int32 v6 = Id<int32>(50);
		int16 v7 = Id<int16>(-41);
		asm (in v1, out v6, out v7, in r15 = v5, clobbers(rcx, rdx, rsi, xmm14, xmm4))
		{
			mov rcx, -1
			mov rdx, -1
			mov rsi, -1
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm4, xmm4
			mov v6, -43
			mov v7, 24
			add v6, v6
			add v6, v6
		}
		v2 = (float)(v2 + v0);
		bool f21 = v6 < v6;
		asm (out v4, in r9 = v1, clobbers(r13, r15, rax, rbx))
		{
			mov r13, -1
			mov r15, -1
			mov rax, -1
			mov rbx, -1
			mov v4, r9
			add v5, r9
			add v3, r9
			add v5, r9
		}
		if (f21)
		{
			asm (in v3, in rsi = v5, clobbers(r10, r13, r14, r8, rax, rcx))
			{
				mov r10, -1
				mov r13, -1
				mov r14, -1
				mov r8, -1
				mov rax, -1
				mov rcx, -1
			}
		}
		Check(110, "v0", (double)v0, 19);
		Check(110, "v1", (double)v1, 66);
		Check(110, "v2", (double)v2, -7);
		Check(110, "v3", (double)v3, 32);
		Check(110, "v4", (double)v4, 66);
		Check(110, "v5", (double)v5, 185);
		Check(110, "v6", (double)v6, -172);
		Check(110, "v7", (double)v7, 24);
	}
	[NoInline] static void Fn111(int64 pv0, double pv1, float pv2)
	{
		int64 v0 = pv0;
		double v1 = pv1;
		float v2 = pv2;
		v0 = v0 / Id<int64>(10) + (int64)(Id<int32>(1) << Id<int32>(10));
		for (int i4 < 3)
		{
			asm (clobbers(r8, xmm11)) { mov r8, -1; pcmpeqd xmm11, xmm11 }
			v2 += (float)1;
		}
		asm (inout v2, inout v1, clobbers(xmm1, xmm10, xmm12, xmm15, xmm2, xmm6, xmm7, xmm8, xmm9))
		{
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm8, xmm8
			pcmpeqd xmm9, xmm9
			addss v2, v2
			addsd v1, v1
			addsd v1, v1
		}
		asm (inout xmm9 = v2, clobbers(r12, rdx, rsi))
		{
			mov r12, -1
			mov rdx, -1
			mov rsi, -1
		}
		v1 = (double)(v1 + v1);
		asm (in v1, out v0, clobbers(r14, xmm15))
		{
			mov r14, -1
			pcmpeqd xmm15, xmm15
			mov v0, -49
			add v0, v0
		}
		Check(111, "v0", (double)v0, -98);
		Check(111, "v1", (double)v1, -368);
		Check(111, "v2", (double)v2, -4);
	}
	[NoInline] static void Fn112(int16 pv0, int64 pv1, int64 pv2, int32 pv3, int16 pv4)
	{
		int16 v0 = pv0;
		int64 v1 = pv1;
		int64 v2 = pv2;
		int32 v3 = pv3;
		int16 v4 = pv4;
		asm (inout r11d = v3, clobbers(r12, r13, r8, rax, rbx, rdi, xmm2, xmm8))
		{
			mov r12, -1
			mov r13, -1
			mov r8, -1
			mov rax, -1
			mov rbx, -1
			mov rdi, -1
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm8, xmm8
		}
		asm (out r11 = v1, in r15 = v2, clobbers(r12, r13, r14, r9, rcx))
		{
			mov r12, -1
			mov r13, -1
			mov r14, -1
			mov r9, -1
			mov rcx, -1
			mov r11, 31
			add r11, r11
			add r11, r15
		}
		asm (out r8w = v0, in dx = v4, out v1, out v2, out v3, clobbers(r11, r14, r15, r9, rax, rdi))
		{
			mov r11, -1
			mov r14, -1
			mov r15, -1
			mov r9, -1
			mov rax, -1
			mov rdi, -1
			mov r8w, -15
			mov v1, 6
			mov v2, v1
			mov v3, -37
		}
		asm (out v2, in v4, inout v0, out v1, clobbers(r12, r15, r8, r9, rsi, xmm0, xmm13, xmm7, xmm8))
		{
			mov r12, -1
			mov r15, -1
			mov r8, -1
			mov r9, -1
			mov rsi, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm8, xmm8
			mov v2, -2
			mov v1, -48
		}
		asm (inout r10 = v1, in r9d = v3, in ax = v4, out rdx = v2, out v0, clobbers(rbx, rcx, rdi, rsi, xmm12, xmm13, xmm3, xmm6, xmm9))
		{
			mov rbx, -1
			mov rcx, -1
			mov rdi, -1
			mov rsi, -1
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm9, xmm9
			mov rdx, -6
			mov v0, ax
			add r10, rdx
			add rdx, r10
			add r10, r10
		}
		Check(112, "v0", (double)v0, -47);
		Check(112, "v1", (double)v1, -108);
		Check(112, "v2", (double)v2, -60);
		Check(112, "v3", (double)v3, -37);
		Check(112, "v4", (double)v4, -47);
	}
	[NoInline] static void Fn113(int16 pv0, int32 pv1, int64 pv2)
	{
		int16 v0 = pv0;
		int32 v1 = pv1;
		int64 v2 = pv2;
		v2 = v2 / Id<int64>(10) + (int64)(Id<int32>(1) << Id<int32>(10));
		v0 = (int16)(v0 + v0);
		v2 = (int64)(v2 + v2);
		asm (out edi = v1, inout r13 = v2, out v0, clobbers(r10, r12, r15, rcx, xmm0, xmm13, xmm14, xmm9))
		{
			mov r10, -1
			mov r12, -1
			mov r15, -1
			mov rcx, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm9, xmm9
			mov edi, -48
			mov v0, -14
			add edi, edi
			add r13, r13
			add v0, v0
			add r13, r13
		}
		asm (in r10w = v0, in v2, clobbers(r15, r9, xmm10, xmm11, xmm12, xmm13, xmm14, xmm15, xmm3, xmm4, xmm5))
		{
			mov r15, -1
			mov r9, -1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm5, xmm5
		}
		Check(113, "v0", (double)v0, -28);
		Check(113, "v1", (double)v1, -96);
		Check(113, "v2", (double)v2, 8256);
	}
	[NoInline] static void Fn114(int16 pv0, int32 pv1, double pv2, int64 pv3, int32 pv4, int64 pv5)
	{
		int16 v0 = pv0;
		int32 v1 = pv1;
		double v2 = pv2;
		int64 v3 = pv3;
		int32 v4 = pv4;
		int64 v5 = pv5;
		int16 v6 = Id<int16>(-82);
		double v7 = Id<double>(67);
		int16 v8 = Id<int16>(-13);
		int64 v9 = Id<int64>(88);
		int64 v10 = Id<int64>(-7);
		int32 v11 = Id<int32>(85);
		asm (in rsi = v5, clobbers(r14, r15, rax))
		{
			mov r14, -1
			mov r15, -1
			mov rax, -1
		}
		bool f18 = v7 < v7;
		asm (in r8d = v11, out v5, inout v2, out v6, inout r13w = v0, clobbers(r12, r14, rdx, xmm0, xmm10, xmm5, xmm7))
		{
			mov r12, -1
			mov r14, -1
			mov rdx, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm7, xmm7
			mov v5, v10
			mov v6, r13w
			add v5, v5
		}
		if (f18)
		{
			asm (out r9 = v10, clobbers(xmm0, xmm15, xmm3, xmm6, xmm7))
			{
				pcmpeqd xmm0, xmm0
				pcmpeqd xmm15, xmm15
				pcmpeqd xmm3, xmm3
				pcmpeqd xmm6, xmm6
				pcmpeqd xmm7, xmm7
				mov r9, -31
			}
		}
		asm (clobbers(rcx, rdx, xmm10, xmm11, xmm12, xmm14, xmm2, xmm5, xmm7, xmm9))
		{
			mov rcx, -1
			mov rdx, -1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm9, xmm9
		}
		asm (clobbers(r10, xmm1, xmm3))
		{
			mov r10, -1
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm3, xmm3
		}
		v8 = (int16)(v8 + v6);
		asm (out ecx = v11, in v5, out v4, clobbers(r10, r13, r14, r9, xmm13, xmm14, xmm15, xmm7, xmm8))
		{
			mov r10, -1
			mov r13, -1
			mov r14, -1
			mov r9, -1
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm8, xmm8
			mov ecx, 48
			mov v4, 13
			add v4, v4
			add v4, ecx
			add v4, v4
		}
		Check(114, "v0", (double)v0, 57);
		Check(114, "v1", (double)v1, 80);
		Check(114, "v2", (double)v2, -18);
		Check(114, "v3", (double)v3, -53);
		Check(114, "v4", (double)v4, 148);
		Check(114, "v5", (double)v5, -14);
		Check(114, "v6", (double)v6, 57);
		Check(114, "v7", (double)v7, 67);
		Check(114, "v8", (double)v8, 44);
		Check(114, "v9", (double)v9, 88);
		Check(114, "v10", (double)v10, -7);
		Check(114, "v11", (double)v11, 48);
	}
	[NoInline] static void Fn115(int16 pv0, int64 pv1, double pv2, int32 pv3, int64 pv4, int64 pv5)
	{
		int16 v0 = pv0;
		int64 v1 = pv1;
		double v2 = pv2;
		int32 v3 = pv3;
		int64 v4 = pv4;
		int64 v5 = pv5;
		int32 v6 = Id<int32>(53);
		int16 v7 = Id<int16>(-80);
		double v8 = Id<double>(-69);
		int64 v9 = Id<int64>(38);
		int16 v10 = Id<int16>(-26);
		int64 v11 = Id<int64>(40);
		int16 v12 = Id<int16>(-90);
		bool f13 = v3 < v6;
		asm (in v0, in v3, in xmm3 = v8, in rsi = v11, clobbers(r11, r15, rcx))
		{
			mov r11, -1
			mov r15, -1
			mov rcx, -1
		}
		if (f13)
		{
			asm (clobbers(r12, rax, rbx, rsi, xmm3, xmm9))
			{
				mov r12, -1
				mov rax, -1
				mov rbx, -1
				mov rsi, -1
				pcmpeqd xmm3, xmm3
				pcmpeqd xmm9, xmm9
			}
		}
		asm (inout bx = v0, inout r11w = v12, inout v9, clobbers(r14, r8, rax))
		{
			mov r14, -1
			mov r8, -1
			mov rax, -1
			add r11w, bx
			add bx, v10
			add r11w, r11w
		}
		Check(115, "v0", (double)v0, -58);
		Check(115, "v1", (double)v1, -52);
		Check(115, "v2", (double)v2, 78);
		Check(115, "v3", (double)v3, -11);
		Check(115, "v4", (double)v4, -63);
		Check(115, "v5", (double)v5, -41);
		Check(115, "v6", (double)v6, 53);
		Check(115, "v7", (double)v7, -80);
		Check(115, "v8", (double)v8, -69);
		Check(115, "v9", (double)v9, 38);
		Check(115, "v10", (double)v10, -26);
		Check(115, "v11", (double)v11, 40);
		Check(115, "v12", (double)v12, -244);
	}
	[NoInline] static void Fn116(double pv0, int64 pv1, int16 pv2, float pv3, int32 pv4, int64 pv5)
	{
		double v0 = pv0;
		int64 v1 = pv1;
		int16 v2 = pv2;
		float v3 = pv3;
		int32 v4 = pv4;
		int64 v5 = pv5;
		int64 v6 = Id<int64>(18);
		float v7 = Id<float>(-66);
		int64 v8 = Id<int64>(-10);
		int32 v9 = Id<int32>(44);
		int16 v10 = Id<int16>(53);
		int32 v11 = Id<int32>(-66);
		asm (out xmm10 = v3, out r8 = v5, in v11, out v9, out xmm11 = v7, clobbers(rax))
		{
			mov rax, -1
			xorps xmm10, xmm10
			mov r8, v8
			mov v9, -35
			movss xmm11, xmm10
		}
		asm (inout v11, out xmm5 = v7, inout v5, clobbers(r12, r13, r15, r8, r9, rdi))
		{
			mov r12, -1
			mov r13, -1
			mov r15, -1
			mov r8, -1
			mov r9, -1
			mov rdi, -1
			xorps xmm5, xmm5
			addss xmm5, xmm5
			add v5, v5
			add v5, v5
		}
		Check(116, "v0", (double)v0, 23);
		Check(116, "v1", (double)v1, -56);
		Check(116, "v2", (double)v2, 2);
		Check(116, "v3", (double)v3, 0);
		Check(116, "v4", (double)v4, -31);
		Check(116, "v5", (double)v5, -40);
		Check(116, "v6", (double)v6, 18);
		Check(116, "v7", (double)v7, 0);
		Check(116, "v8", (double)v8, -10);
		Check(116, "v9", (double)v9, -35);
		Check(116, "v10", (double)v10, 53);
		Check(116, "v11", (double)v11, -66);
	}
	[NoInline] static void Fn117(float pv0, int32 pv1, double pv2, int64 pv3, int32 pv4)
	{
		float v0 = pv0;
		int32 v1 = pv1;
		double v2 = pv2;
		int64 v3 = pv3;
		int32 v4 = pv4;
		asm (out r8d = v1, in v2, clobbers(r14, r15, rsi, xmm0, xmm10, xmm13, xmm14, xmm15, xmm3, xmm8, xmm9))
		{
			mov r14, -1
			mov r15, -1
			mov rsi, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm8, xmm8
			pcmpeqd xmm9, xmm9
			mov r8d, v4
			add v4, r8d
		}
		asm (clobbers(r10, r11, r8, rcx, rsi))
		{
			mov r10, -1
			mov r11, -1
			mov r8, -1
			mov rcx, -1
			mov rsi, -1
		}
		asm (in v3, in v4, clobbers(xmm0, xmm4))
		{
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm4, xmm4
		}
		Check(117, "v0", (double)v0, -11);
		Check(117, "v1", (double)v1, -45);
		Check(117, "v2", (double)v2, -20);
		Check(117, "v3", (double)v3, -4);
		Check(117, "v4", (double)v4, -90);
	}
	[NoInline] static void Fn118(float pv0, double pv1, double pv2, float pv3, int64 pv4, int32 pv5)
	{
		float v0 = pv0;
		double v1 = pv1;
		double v2 = pv2;
		float v3 = pv3;
		int64 v4 = pv4;
		int32 v5 = pv5;
		int32 v6 = Id<int32>(16);
		int64 v7 = Id<int64>(49);
		int64 v8 = Id<int64>(-14);
		double v9 = Id<double>(-9);
		asm (in xmm11 = v9, clobbers(r10, r8, rdx, rsi))
		{
			mov r10, -1
			mov r8, -1
			mov rdx, -1
			mov rsi, -1
		}
		asm (in v1, in v3, out v2, in rdx = v7, clobbers(r12, r14, rdi))
		{
			mov r12, -1
			mov r14, -1
			mov rdi, -1
			movsd v2, v9
			addsd v2, v9
			add v4, rdx
			add v4, rdx
		}
		asm (in xmm3 = v2, clobbers(r10, r11, r12, r14, r8, rcx, xmm11, xmm12, xmm2, xmm4, xmm7))
		{
			mov r10, -1
			mov r11, -1
			mov r12, -1
			mov r14, -1
			mov r8, -1
			mov rcx, -1
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm7, xmm7
		}
		asm (clobbers(r10, rax, xmm1, xmm10, xmm15, xmm3, xmm9))
		{
			mov r10, -1
			mov rax, -1
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm9, xmm9
		}
		asm (inout v3, out rax = v8, in v1)
		{
			mov rax, v7
			addss v3, v3
			add rax, rax
		}
		bool f57 = v7 < v8;
		asm (clobbers(r9, rax, rcx, rdi, rsi, xmm0, xmm10, xmm14, xmm2))
		{
			mov r9, -1
			mov rax, -1
			mov rcx, -1
			mov rdi, -1
			mov rsi, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm2, xmm2
		}
		if (f57)
		{
			asm (out r8 = v8, in v5, out xmm6 = v3, clobbers(r10, r11, r15, r9, rbx, rsi, xmm14))
			{
				mov r10, -1
				mov r11, -1
				mov r15, -1
				mov r9, -1
				mov rbx, -1
				mov rsi, -1
				pcmpeqd xmm14, xmm14
				mov r8, -27
				xorps xmm6, xmm6
				addss xmm6, xmm6
				add r8, r8
				addss xmm6, xmm6
				add r8, r8
			}
		}
		asm (out xmm7 = v1, clobbers(r13, r14, r9, rcx))
		{
			mov r13, -1
			mov r14, -1
			mov r9, -1
			mov rcx, -1
			xorps xmm7, xmm7
			addsd xmm7, xmm7
			addsd xmm7, xmm7
			addsd xmm7, xmm7
			addsd xmm7, xmm7
		}
		Check(118, "v0", (double)v0, -76);
		Check(118, "v1", (double)v1, 0);
		Check(118, "v2", (double)v2, -18);
		Check(118, "v3", (double)v3, 0);
		Check(118, "v4", (double)v4, 86);
		Check(118, "v5", (double)v5, -55);
		Check(118, "v6", (double)v6, 16);
		Check(118, "v7", (double)v7, 49);
		Check(118, "v8", (double)v8, -108);
		Check(118, "v9", (double)v9, -9);
	}
	[NoInline] static void Fn119(int32 pv0, int64 pv1, int64 pv2, int32 pv3, int64 pv4)
	{
		int32 v0 = pv0;
		int64 v1 = pv1;
		int64 v2 = pv2;
		int32 v3 = pv3;
		int64 v4 = pv4;
		bool f5 = v3 < v0;
		asm (in v2, inout eax = v3, inout rcx = v4, in v0, clobbers(r8, xmm0, xmm1, xmm11, xmm12, xmm14, xmm2, xmm5, xmm6, xmm7))
		{
			mov r8, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm7, xmm7
			add rcx, v2
		}
		if (f5)
		{
			asm (in v2, in v1, inout r13d = v3, clobbers(r12, r15, rdx))
			{
				mov r12, -1
				mov r15, -1
				mov rdx, -1
				add v4, v2
				add v0, r13d
			}
		}
		v1 = Id<int64>(v1);
		Check(119, "v0", (double)v0, -58);
		Check(119, "v1", (double)v1, 29);
		Check(119, "v2", (double)v2, -89);
		Check(119, "v3", (double)v3, 11);
		Check(119, "v4", (double)v4, -134);
	}
	[NoInline] static void Fn120(float pv0, int64 pv1, float pv2, int16 pv3)
	{
		float v0 = pv0;
		int64 v1 = pv1;
		float v2 = pv2;
		int16 v3 = pv3;
		asm (out v3, out v1, clobbers(r13, r8, rbx, xmm1, xmm6))
		{
			mov r13, -1
			mov r8, -1
			mov rbx, -1
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm6, xmm6
			mov v3, 21
			mov v1, 28
			add v3, v3
			add v3, v3
			add v1, v1
		}
		v1 = v1 / Id<int64>(10) + (int64)(Id<int32>(1) << Id<int32>(10));
		asm (out r11w = v3, in v1, clobbers(r10, rdi))
		{
			mov r10, -1
			mov rdi, -1
			mov r11w, 37
		}
		bool f24 = v2 < v2;
		asm (in v1, inout v2, clobbers(r10, r11, r14, rdx))
		{
			mov r10, -1
			mov r11, -1
			mov r14, -1
			mov rdx, -1
			addss v2, v0
			addss v2, v2
		}
		if (f24)
		{
			asm (inout xmm9 = v2, out v1, out ax = v3, inout v0, clobbers(r10, r12, r8, r9, rcx, rsi))
			{
				mov r10, -1
				mov r12, -1
				mov r8, -1
				mov r9, -1
				mov rcx, -1
				mov rsi, -1
				mov v1, -36
				mov ax, 26
				add v1, v1
				add ax, ax
			}
		}
		v2 = (float)(v2 + v2);
		asm (in v1, in v2, clobbers(r13, rbx, rsi, xmm1, xmm10, xmm13, xmm14, xmm15, xmm7, xmm9))
		{
			mov r13, -1
			mov rbx, -1
			mov rsi, -1
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm9, xmm9
		}
		asm (inout v0, out v2, clobbers(r10, r12, r14, rax, rcx, rdi))
		{
			mov r10, -1
			mov r12, -1
			mov r14, -1
			mov rax, -1
			mov rcx, -1
			mov rdi, -1
			movss v2, v0
			addss v0, v2
			addss v0, v0
			addss v2, v0
		}
		Check(120, "v0", (double)v0, 164);
		Check(120, "v1", (double)v1, 1029);
		Check(120, "v2", (double)v2, 205);
		Check(120, "v3", (double)v3, 37);
	}
	[NoInline] static void Fn121(float pv0, int64 pv1, int16 pv2, int64 pv3, double pv4, int16 pv5)
	{
		float v0 = pv0;
		int64 v1 = pv1;
		int16 v2 = pv2;
		int64 v3 = pv3;
		double v4 = pv4;
		int16 v5 = pv5;
		int64 v6 = Id<int64>(13);
		int32 v7 = Id<int32>(-75);
		int64 v8 = Id<int64>(13);
		asm (clobbers(r13, r14, r9, rax, rbx, rcx, xmm0, xmm10, xmm13, xmm6, xmm9))
		{
			mov r13, -1
			mov r14, -1
			mov r9, -1
			mov rax, -1
			mov rbx, -1
			mov rcx, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm9, xmm9
		}
		asm (in xmm12 = v0, inout v2, inout v7, clobbers(r10, r12, r15, r8, rdi, rdx))
		{
			mov r10, -1
			mov r12, -1
			mov r15, -1
			mov r8, -1
			mov rdi, -1
			mov rdx, -1
		}
		for (int i32 < 3)
		{
			asm (clobbers(rcx, xmm11)) { mov rcx, -1; pcmpeqd xmm11, xmm11 }
			v6 += (int64)1;
		}
		asm (out v0, in v4, out r14w = v5, clobbers(r11, r12, r15, rdx))
		{
			mov r11, -1
			mov r12, -1
			mov r15, -1
			mov rdx, -1
			xorps v0, v0
			mov r14w, v2
		}
		asm (in r13d = v7, in v4, out v1, in r14w = v5, clobbers(xmm8))
		{
			pcmpeqd xmm8, xmm8
			mov v1, -50
			add v2, r14w
			add v2, r14w
			add v1, v1
		}
		asm (inout r12 = v8, clobbers(xmm10))
		{
			pcmpeqd xmm10, xmm10
			add v1, r12
			add v1, r12
			add r12, v1
			add v1, r12
		}
		Check(121, "v0", (double)v0, 0);
		Check(121, "v1", (double)v1, -135);
		Check(121, "v2", (double)v2, -165);
		Check(121, "v3", (double)v3, 57);
		Check(121, "v4", (double)v4, 7);
		Check(121, "v5", (double)v5, -55);
		Check(121, "v6", (double)v6, 16);
		Check(121, "v7", (double)v7, -75);
		Check(121, "v8", (double)v8, -61);
	}
	[NoInline] static void Fn122(int64 pv0, float pv1, double pv2, double pv3, int32 pv4, int16 pv5)
	{
		int64 v0 = pv0;
		float v1 = pv1;
		double v2 = pv2;
		double v3 = pv3;
		int32 v4 = pv4;
		int16 v5 = pv5;
		int32 v6 = Id<int32>(-80);
		int64 v7 = Id<int64>(2);
		int16 v8 = Id<int16>(-73);
		int16 v9 = Id<int16>(-39);
		float v10 = Id<float>(81);
		double v11 = Id<double>(-64);
		int32 v12 = Id<int32>(45);
		v2 = (double)(v2 + v2);
		bool f14 = v9 < v9;
		asm (out v11, out v4, inout v1, clobbers(r10, r12, r15, r8, rbx, rdi, xmm10, xmm2, xmm9))
		{
			mov r10, -1
			mov r12, -1
			mov r15, -1
			mov r8, -1
			mov rbx, -1
			mov rdi, -1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm9, xmm9
			xorps v11, v11
			mov v4, v6
			addss v1, v1
			addss v1, v10
		}
		if (f14)
		{
			asm (out v9, out r15d = v4, out v10, inout v11, clobbers(r9, rbx, xmm2))
			{
				mov r9, -1
				mov rbx, -1
				pcmpeqd xmm2, xmm2
				mov v9, 11
				mov r15d, 7
				xorps v10, v10
				addss v10, v10
				add v9, v9
				add v9, v9
				add r15d, r15d
			}
		}
		asm (inout v10, inout r13w = v5, in r14w = v9, in v12, inout v4, clobbers(r10, r15, r8, r9, rbx, xmm15, xmm3))
		{
			mov r10, -1
			mov r15, -1
			mov r8, -1
			mov r9, -1
			mov rbx, -1
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm3, xmm3
		}
		Check(122, "v0", (double)v0, -41);
		Check(122, "v1", (double)v1, 33);
		Check(122, "v2", (double)v2, -38);
		Check(122, "v3", (double)v3, -15);
		Check(122, "v4", (double)v4, -80);
		Check(122, "v5", (double)v5, -58);
		Check(122, "v6", (double)v6, -80);
		Check(122, "v7", (double)v7, 2);
		Check(122, "v8", (double)v8, -73);
		Check(122, "v9", (double)v9, -39);
		Check(122, "v10", (double)v10, 81);
		Check(122, "v11", (double)v11, 0);
		Check(122, "v12", (double)v12, 45);
	}
	[NoInline] static void Fn123(float pv0, int16 pv1, int16 pv2, int32 pv3, double pv4, int64 pv5)
	{
		float v0 = pv0;
		int16 v1 = pv1;
		int16 v2 = pv2;
		int32 v3 = pv3;
		double v4 = pv4;
		int64 v5 = pv5;
		double v6 = Id<double>(-2);
		int16 v7 = Id<int16>(-23);
		int16 v8 = Id<int16>(31);
		double v9 = Id<double>(81);
		int64 v10 = Id<int64>(-42);
		float v11 = Id<float>(-44);
		asm (out xmm0 = v9, inout bx = v1, in v0, in r9 = v5, inout v11, clobbers(rax, rcx, rdx))
		{
			mov rax, -1
			mov rcx, -1
			mov rdx, -1
			xorps xmm0, xmm0
		}
		v9 = (double)(v9 + v6);
		Check(123, "v0", (double)v0, -9);
		Check(123, "v1", (double)v1, 77);
		Check(123, "v2", (double)v2, -75);
		Check(123, "v3", (double)v3, -27);
		Check(123, "v4", (double)v4, 74);
		Check(123, "v5", (double)v5, 0);
		Check(123, "v6", (double)v6, -2);
		Check(123, "v7", (double)v7, -23);
		Check(123, "v8", (double)v8, 31);
		Check(123, "v9", (double)v9, -2);
		Check(123, "v10", (double)v10, -42);
		Check(123, "v11", (double)v11, -44);
	}
	[NoInline] static void Fn124(float pv0, int64 pv1, double pv2, double pv3, int64 pv4, int64 pv5)
	{
		float v0 = pv0;
		int64 v1 = pv1;
		double v2 = pv2;
		double v3 = pv3;
		int64 v4 = pv4;
		int64 v5 = pv5;
		int64 v6 = Id<int64>(-10);
		int64 v7 = Id<int64>(2);
		int64 v8 = Id<int64>(-76);
		int16 v9 = Id<int16>(71);
		int64 v10 = Id<int64>(-56);
		int64 v11 = Id<int64>(29);
		int16 v12 = Id<int16>(-1);
		asm (in v9, out v5, inout rax = v7, out xmm5 = v0)
		{
			mov v5, rax
			xorps xmm5, xmm5
			add v5, v11
			add rax, rax
			add v11, v5
		}
		asm (inout v7, in v2, in v0, clobbers(r13, xmm1, xmm2, xmm4, xmm9))
		{
			mov r13, -1
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm9, xmm9
			add v5, v7
			add v7, v7
			add v7, v7
			add v7, v7
		}
		bool f33 = v9 < v12;
		asm (inout r9 = v10, in v7, in v4, in rax = v8, clobbers(r13, r8, rcx, rdi, rsi, xmm0, xmm11, xmm12, xmm13, xmm7, xmm8, xmm9))
		{
			mov r13, -1
			mov r8, -1
			mov rcx, -1
			mov rdi, -1
			mov rsi, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm8, xmm8
			pcmpeqd xmm9, xmm9
			add r9, rax
			add r9, rax
			add r9, r9
		}
		if (f33)
		{
			asm (clobbers(r11, r12, r14, r9, rcx, xmm1, xmm13, xmm3, xmm4, xmm9))
			{
				mov r11, -1
				mov r12, -1
				mov r14, -1
				mov r9, -1
				mov rcx, -1
				pcmpeqd xmm1, xmm1
				pcmpeqd xmm13, xmm13
				pcmpeqd xmm3, xmm3
				pcmpeqd xmm4, xmm4
				pcmpeqd xmm9, xmm9
			}
		}
		asm (inout xmm9 = v2, clobbers(r12, rdi, xmm0, xmm12, xmm13, xmm15))
		{
			mov r12, -1
			mov rdi, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm15, xmm15
			addsd xmm9, xmm9
		}
		asm (clobbers(r12, r13, rax, rdi, rdx, xmm12, xmm3, xmm7))
		{
			mov r12, -1
			mov r13, -1
			mov rax, -1
			mov rdi, -1
			mov rdx, -1
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm7, xmm7
		}
		v5 = (int64)(v5 + v4);
		v11 = v11 / Id<int64>(10) + (int64)(Id<int32>(1) << Id<int32>(10));
		Check(124, "v0", (double)v0, 0);
		Check(124, "v1", (double)v1, -36);
		Check(124, "v2", (double)v2, -40);
		Check(124, "v3", (double)v3, -28);
		Check(124, "v4", (double)v4, 80);
		Check(124, "v5", (double)v5, 115);
		Check(124, "v6", (double)v6, -10);
		Check(124, "v7", (double)v7, 32);
		Check(124, "v8", (double)v8, -76);
		Check(124, "v9", (double)v9, 71);
		Check(124, "v10", (double)v10, -416);
		Check(124, "v11", (double)v11, 1030);
		Check(124, "v12", (double)v12, -1);
	}
	[NoInline] static void Fn125(int64 pv0, int64 pv1, int64 pv2, int64 pv3, double pv4, int32 pv5)
	{
		int64 v0 = pv0;
		int64 v1 = pv1;
		int64 v2 = pv2;
		int64 v3 = pv3;
		double v4 = pv4;
		int32 v5 = pv5;
		v5 = (int32)(v5 + v5);
		bool f7 = v5 < v5;
		asm (in r14d = v5, out rbx = v1, inout v3, clobbers(r12, r15, r8, rax, xmm14, xmm4))
		{
			mov r12, -1
			mov r15, -1
			mov r8, -1
			mov rax, -1
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm4, xmm4
			mov rbx, v3
			add rbx, v2
			add v2, v3
			add v3, v2
		}
		if (f7)
		{
			asm (in r14 = v0, out v2, inout rcx = v1, clobbers(rax, rbx, rdi, rdx))
			{
				mov rax, -1
				mov rbx, -1
				mov rdi, -1
				mov rdx, -1
				mov v2, rcx
				add v2, v2
				add v2, v2
				add rcx, r14
				add rcx, r14
			}
		}
		Check(125, "v0", (double)v0, 11);
		Check(125, "v1", (double)v1, 107);
		Check(125, "v2", (double)v2, 107);
		Check(125, "v3", (double)v3, 184);
		Check(125, "v4", (double)v4, 29);
		Check(125, "v5", (double)v5, -178);
	}
	[NoInline] static void Fn126(double pv0, int64 pv1, double pv2, int64 pv3, int64 pv4, double pv5)
	{
		double v0 = pv0;
		int64 v1 = pv1;
		double v2 = pv2;
		int64 v3 = pv3;
		int64 v4 = pv4;
		double v5 = pv5;
		float v6 = Id<float>(-73);
		double v7 = Id<double>(43);
		double v8 = Id<double>(48);
		float v9 = Id<float>(-84);
		asm (in xmm13 = v5, inout r12 = v3, out v4, clobbers(r15, xmm12, xmm2, xmm8))
		{
			mov r15, -1
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm8, xmm8
			mov v4, v1
			add r12, r12
			add v4, r12
			add r12, v4
		}
		bool f21 = v1 < v4;
		asm (out v1, out v4, clobbers(r14, r15, rdi, xmm0, xmm14, xmm15, xmm3, xmm5, xmm6, xmm7, xmm8))
		{
			mov r14, -1
			mov r15, -1
			mov rdi, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm8, xmm8
			mov v1, 0
			mov v4, v1
		}
		if (f21)
		{
			asm (clobbers(r10, r8, r9, rax, rbx, rdi))
			{
				mov r10, -1
				mov r8, -1
				mov r9, -1
				mov rax, -1
				mov rbx, -1
				mov rdi, -1
			}
		}
		asm (in v5, in v6, in v2, in v8, clobbers(r13, rdi, xmm11))
		{
			mov r13, -1
			mov rdi, -1
			pcmpeqd xmm11, xmm11
		}
		Check(126, "v0", (double)v0, 1);
		Check(126, "v1", (double)v1, 0);
		Check(126, "v2", (double)v2, -68);
		Check(126, "v3", (double)v3, -270);
		Check(126, "v4", (double)v4, 0);
		Check(126, "v5", (double)v5, -62);
		Check(126, "v6", (double)v6, -73);
		Check(126, "v7", (double)v7, 43);
		Check(126, "v8", (double)v8, 48);
		Check(126, "v9", (double)v9, -84);
	}
	[NoInline] static void Fn127(int64 pv0, float pv1, int32 pv2, float pv3, float pv4, int32 pv5)
	{
		int64 v0 = pv0;
		float v1 = pv1;
		int32 v2 = pv2;
		float v3 = pv3;
		float v4 = pv4;
		int32 v5 = pv5;
		double v6 = Id<double>(23);
		int32 v7 = Id<int32>(23);
		v7 = (int32)(v7 + v7);
		bool f9 = v2 < v2;
		asm (clobbers(r10, r11, r8, rax, rbx, rdi))
		{
			mov r10, -1
			mov r11, -1
			mov r8, -1
			mov rax, -1
			mov rbx, -1
			mov rdi, -1
		}
		if (f9)
		{
			asm (in v4, out rbx = v0, clobbers(r8, rdx, xmm15, xmm3, xmm7))
			{
				mov r8, -1
				mov rdx, -1
				pcmpeqd xmm15, xmm15
				pcmpeqd xmm3, xmm3
				pcmpeqd xmm7, xmm7
				mov rbx, 38
			}
		}
		Check(127, "v0", (double)v0, 21);
		Check(127, "v1", (double)v1, -2);
		Check(127, "v2", (double)v2, -28);
		Check(127, "v3", (double)v3, -69);
		Check(127, "v4", (double)v4, -45);
		Check(127, "v5", (double)v5, -55);
		Check(127, "v6", (double)v6, 23);
		Check(127, "v7", (double)v7, 46);
	}
	[NoInline] static void Fn128(int64 pv0, double pv1, int64 pv2, int32 pv3, int64 pv4, int32 pv5)
	{
		int64 v0 = pv0;
		double v1 = pv1;
		int64 v2 = pv2;
		int32 v3 = pv3;
		int64 v4 = pv4;
		int32 v5 = pv5;
		int16 v6 = Id<int16>(5);
		int64 v7 = Id<int64>(58);
		int64 v8 = Id<int64>(-67);
		int64 v9 = Id<int64>(-70);
		asm (out v1, in r11 = v0, clobbers(r13, rax, rcx, rdx, rsi))
		{
			mov r13, -1
			mov rax, -1
			mov rcx, -1
			mov rdx, -1
			mov rsi, -1
			xorps v1, v1
			add v2, r11
			add v4, r11
			add v4, r11
		}
		asm (out v5, in v6, in v1, out rdx = v8, clobbers(r12, r13, r8, r9, rax, rcx, xmm10, xmm11, xmm13, xmm5, xmm8))
		{
			mov r12, -1
			mov r13, -1
			mov r8, -1
			mov r9, -1
			mov rax, -1
			mov rcx, -1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm8, xmm8
			mov v5, -43
			mov rdx, 12
			add rdx, rdx
			add rdx, v0
			add v0, rdx
		}
		asm (clobbers(r15, xmm0, xmm10, xmm12, xmm2, xmm8))
		{
			mov r15, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm8, xmm8
		}
		asm (out r8 = v9, inout v5, out v6, out v4, in v3, clobbers(r10, r12, r15, rbx, rcx))
		{
			mov r10, -1
			mov r12, -1
			mov r15, -1
			mov rbx, -1
			mov rcx, -1
			mov r8, v7
			mov v6, -36
			mov v4, r8
			add v4, r8
			add v5, v5
			add v7, r8
		}
		asm (inout dx = v6, in r15 = v9, in v1, clobbers(r11, r8, r9, rbx, rcx, rdi, xmm1, xmm11, xmm12, xmm13, xmm15, xmm2, xmm3, xmm8))
		{
			mov r11, -1
			mov r8, -1
			mov r9, -1
			mov rbx, -1
			mov rcx, -1
			mov rdi, -1
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm8, xmm8
		}
		v3 = (int32)(v3 + v5);
		Check(128, "v0", (double)v0, -44);
		Check(128, "v1", (double)v1, 0);
		Check(128, "v2", (double)v2, -98);
		Check(128, "v3", (double)v3, -147);
		Check(128, "v4", (double)v4, 116);
		Check(128, "v5", (double)v5, -86);
		Check(128, "v6", (double)v6, -36);
		Check(128, "v7", (double)v7, 116);
		Check(128, "v8", (double)v8, -10);
		Check(128, "v9", (double)v9, 58);
	}
	[NoInline] static void Fn129(int64 pv0, float pv1, int64 pv2, int16 pv3, int32 pv4, int32 pv5)
	{
		int64 v0 = pv0;
		float v1 = pv1;
		int64 v2 = pv2;
		int16 v3 = pv3;
		int32 v4 = pv4;
		int32 v5 = pv5;
		int32 v6 = Id<int32>(37);
		int16 v7 = Id<int16>(57);
		int16 v8 = Id<int16>(-65);
		double v9 = Id<double>(-73);
		asm (out v5, clobbers(r15, rdi, rsi))
		{
			mov r15, -1
			mov rdi, -1
			mov rsi, -1
			mov v5, v6
			add v5, v6
			add v5, v5
			add v5, v5
		}
		asm (out v4, out v7, inout xmm3 = v9, out v2, in v5, clobbers(r10, r12, r15, rax, rbx, xmm0, xmm10, xmm11, xmm4, xmm6, xmm8))
		{
			mov r10, -1
			mov r12, -1
			mov r15, -1
			mov rax, -1
			mov rbx, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm8, xmm8
			mov v4, v5
			mov v7, 8
			mov v2, -3
			add v7, v7
			add v2, v0
		}
		asm (inout v4, clobbers(r10, r14, r9, rax, rdi, rdx))
		{
			mov r10, -1
			mov r14, -1
			mov r9, -1
			mov rax, -1
			mov rdi, -1
			mov rdx, -1
			add v4, v4
		}
		asm (inout v1, in r14w = v8, inout r11 = v2, clobbers(r10, r13, r8, rcx, xmm0, xmm2, xmm4, xmm5, xmm7, xmm8))
		{
			mov r10, -1
			mov r13, -1
			mov r8, -1
			mov rcx, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm8, xmm8
			addss v1, v1
			add r11, r11
			addss v1, v1
			addss v1, v1
		}
		Check(129, "v0", (double)v0, -35);
		Check(129, "v1", (double)v1, -176);
		Check(129, "v2", (double)v2, -76);
		Check(129, "v3", (double)v3, -57);
		Check(129, "v4", (double)v4, 592);
		Check(129, "v5", (double)v5, 296);
		Check(129, "v6", (double)v6, 37);
		Check(129, "v7", (double)v7, 16);
		Check(129, "v8", (double)v8, -65);
		Check(129, "v9", (double)v9, -73);
	}
	[NoInline] static void Fn130(double pv0, int64 pv1, float pv2, int64 pv3, double pv4, float pv5)
	{
		double v0 = pv0;
		int64 v1 = pv1;
		float v2 = pv2;
		int64 v3 = pv3;
		double v4 = pv4;
		float v5 = pv5;
		int64 v6 = Id<int64>(35);
		float v7 = Id<float>(33);
		int64 v8 = Id<int64>(-76);
		int16 v9 = Id<int16>(80);
		int64 v10 = Id<int64>(49);
		int32 v11 = Id<int32>(40);
		int64 v12 = Id<int64>(-78);
		for (int i13 < 3)
		{
			asm (clobbers(rdx, xmm6)) { mov rdx, -1; pcmpeqd xmm6, xmm6 }
			v4 += (double)1;
		}
		asm (in v1, in edi = v11, in v9, clobbers(r14, rbx, rcx))
		{
			mov r14, -1
			mov rbx, -1
			mov rcx, -1
			add v3, v1
			add v3, v1
			add v3, v1
		}
		Check(130, "v0", (double)v0, -79);
		Check(130, "v1", (double)v1, -60);
		Check(130, "v2", (double)v2, -24);
		Check(130, "v3", (double)v3, -257);
		Check(130, "v4", (double)v4, 14);
		Check(130, "v5", (double)v5, -7);
		Check(130, "v6", (double)v6, 35);
		Check(130, "v7", (double)v7, 33);
		Check(130, "v8", (double)v8, -76);
		Check(130, "v9", (double)v9, 80);
		Check(130, "v10", (double)v10, 49);
		Check(130, "v11", (double)v11, 40);
		Check(130, "v12", (double)v12, -78);
	}
	[NoInline] static void Fn131(float pv0, int64 pv1, int16 pv2, float pv3)
	{
		float v0 = pv0;
		int64 v1 = pv1;
		int16 v2 = pv2;
		float v3 = pv3;
		bool f4 = v3 < v3;
		asm (in v1, clobbers(r10, r11, r13, rdi, rdx, rsi, xmm14, xmm6))
		{
			mov r10, -1
			mov r11, -1
			mov r13, -1
			mov rdi, -1
			mov rdx, -1
			mov rsi, -1
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm6, xmm6
		}
		if (f4)
		{
			asm (out v1, out v2, clobbers(r14, r8, r9, rbx, rdi, xmm14, xmm2, xmm3, xmm4))
			{
				mov r14, -1
				mov r8, -1
				mov r9, -1
				mov rbx, -1
				mov rdi, -1
				pcmpeqd xmm14, xmm14
				pcmpeqd xmm2, xmm2
				pcmpeqd xmm3, xmm3
				pcmpeqd xmm4, xmm4
				mov v1, 18
				mov v2, -38
				add v1, v1
				add v1, v1
			}
		}
		v1 = v1 / Id<int64>(7) + (int64)(Id<int32>(1) << Id<int32>(7));
		v1 = v1 / Id<int64>(10) + (int64)(Id<int32>(1) << Id<int32>(10));
		asm (clobbers(xmm14, xmm7, xmm8))
		{
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm8, xmm8
		}
		asm (clobbers(r13, r8, rax, rdi, rdx))
		{
			mov r13, -1
			mov r8, -1
			mov rax, -1
			mov rdi, -1
			mov rdx, -1
		}
		asm (inout v2, inout rcx = v1, out v0, clobbers(r13))
		{
			mov r13, -1
			movss v0, v3
			addss v0, v0
			add rcx, rcx
			addss v0, v0
		}
		asm (inout v1, clobbers(rcx, xmm0, xmm1, xmm10, xmm11, xmm14, xmm2, xmm5, xmm6, xmm9))
		{
			mov rcx, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm9, xmm9
			add v1, v1
			add v1, v1
		}
		Check(131, "v0", (double)v0, -60);
		Check(131, "v1", (double)v1, 8288);
		Check(131, "v2", (double)v2, 33);
		Check(131, "v3", (double)v3, -15);
	}
	[NoInline] static void Fn132(float pv0, double pv1, int32 pv2, int16 pv3, int64 pv4, int16 pv5)
	{
		float v0 = pv0;
		double v1 = pv1;
		int32 v2 = pv2;
		int16 v3 = pv3;
		int64 v4 = pv4;
		int16 v5 = pv5;
		int32 v6 = Id<int32>(14);
		int64 v7 = Id<int64>(-9);
		asm (clobbers(rcx, xmm0, xmm1, xmm11, xmm12, xmm13, xmm14, xmm2, xmm3, xmm9))
		{
			mov rcx, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm9, xmm9
		}
		for (int i21 < 3)
		{
			asm (clobbers(r15, xmm13)) { mov r15, -1; pcmpeqd xmm13, xmm13 }
			v6 += (int32)1;
		}
		asm (inout v4, clobbers(r9, rax, rbx, rdi))
		{
			mov r9, -1
			mov rax, -1
			mov rbx, -1
			mov rdi, -1
			add v4, v4
		}
		asm (inout v5, clobbers(xmm11, xmm3, xmm6, xmm8))
		{
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm8, xmm8
			add v5, v5
		}
		v6 = (int32)(v6 + v6);
		Check(132, "v0", (double)v0, 13);
		Check(132, "v1", (double)v1, -65);
		Check(132, "v2", (double)v2, -69);
		Check(132, "v3", (double)v3, -87);
		Check(132, "v4", (double)v4, -40);
		Check(132, "v5", (double)v5, -78);
		Check(132, "v6", (double)v6, 34);
		Check(132, "v7", (double)v7, -9);
	}
	[NoInline] static void Fn133(int32 pv0, int64 pv1, int16 pv2, float pv3, int64 pv4, int32 pv5)
	{
		int32 v0 = pv0;
		int64 v1 = pv1;
		int16 v2 = pv2;
		float v3 = pv3;
		int64 v4 = pv4;
		int32 v5 = pv5;
		bool f6 = v5 < v0;
		asm (clobbers(r11, r12, rbx, rdi, rdx))
		{
			mov r11, -1
			mov r12, -1
			mov rbx, -1
			mov rdi, -1
			mov rdx, -1
		}
		if (f6)
		{
			asm (inout v0, inout rcx = v1, in v4, out v2, inout v5, clobbers(r10, r11, r12, r14, r9, rdx, xmm14))
			{
				mov r10, -1
				mov r11, -1
				mov r12, -1
				mov r14, -1
				mov r9, -1
				mov rdx, -1
				pcmpeqd xmm14, xmm14
				mov v2, 43
				add v2, v2
				add v5, v0
				add v0, v5
				add v0, v0
			}
		}
		asm (out v3, clobbers(r8, rbx, xmm1, xmm10, xmm14, xmm15, xmm2, xmm3, xmm4, xmm7))
		{
			mov r8, -1
			mov rbx, -1
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm7, xmm7
			xorps v3, v3
		}
		asm (out v4, inout xmm3 = v3, clobbers(xmm1, xmm8, xmm9))
		{
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm8, xmm8
			pcmpeqd xmm9, xmm9
			mov v4, v1
		}
		Check(133, "v0", (double)v0, 17);
		Check(133, "v1", (double)v1, -6);
		Check(133, "v2", (double)v2, -5);
		Check(133, "v3", (double)v3, 0);
		Check(133, "v4", (double)v4, -6);
		Check(133, "v5", (double)v5, 67);
	}
	[NoInline] static void Fn134(float pv0, int64 pv1, float pv2, int32 pv3, int32 pv4, int16 pv5)
	{
		float v0 = pv0;
		int64 v1 = pv1;
		float v2 = pv2;
		int32 v3 = pv3;
		int32 v4 = pv4;
		int16 v5 = pv5;
		asm (inout r12d = v3, in v4, in xmm9 = v0, inout v5, in v2, clobbers(r13, r8, rax, xmm10, xmm14, xmm15, xmm5))
		{
			mov r13, -1
			mov r8, -1
			mov rax, -1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm5, xmm5
		}
		asm (out r9w = v5, out v1, in v0, clobbers(r10, r11, r12, r13, r14, rdx))
		{
			mov r10, -1
			mov r11, -1
			mov r12, -1
			mov r13, -1
			mov r14, -1
			mov rdx, -1
			mov r9w, -38
			mov v1, 25
			add v1, v1
		}
		asm (in v1, out v3, inout v2, out ax = v5, in v0, clobbers(r10, r12, r9, rcx, rdx, rsi, xmm1, xmm10, xmm11, xmm12, xmm13, xmm14, xmm4, xmm8))
		{
			mov r10, -1
			mov r12, -1
			mov r9, -1
			mov rcx, -1
			mov rdx, -1
			mov rsi, -1
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm8, xmm8
			mov v3, v4
			mov ax, -12
		}
		asm (clobbers(rcx, xmm14))
		{
			mov rcx, -1
			pcmpeqd xmm14, xmm14
		}
		bool f52 = v1 < v1;
		asm (out v4, inout v0, inout v5, clobbers(r12, r14, r15, rcx, rdi))
		{
			mov r12, -1
			mov r14, -1
			mov r15, -1
			mov rcx, -1
			mov rdi, -1
			mov v4, -17
			add v4, v4
			add v4, v4
		}
		if (f52)
		{
			asm (in v2, inout v3, in v4, out v0, inout v1, clobbers(r13, r8, xmm11, xmm12, xmm2, xmm3, xmm5, xmm6, xmm7, xmm8, xmm9))
			{
				mov r13, -1
				mov r8, -1
				pcmpeqd xmm11, xmm11
				pcmpeqd xmm12, xmm12
				pcmpeqd xmm2, xmm2
				pcmpeqd xmm3, xmm3
				pcmpeqd xmm5, xmm5
				pcmpeqd xmm6, xmm6
				pcmpeqd xmm7, xmm7
				pcmpeqd xmm8, xmm8
				pcmpeqd xmm9, xmm9
				movss v0, v2
				add v1, v1
				add v3, v3
			}
		}
		bool f84 = v3 < v3;
		asm (out edx = v3, out v1, in v2, out v5, inout edi = v4, clobbers(xmm0, xmm13, xmm5))
		{
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm5, xmm5
			mov edx, edi
			mov v1, -34
			mov v5, -43
			add v1, v1
		}
		if (f84)
		{
			asm (out v1, clobbers(r14, r8, rbx, rdx, xmm5))
			{
				mov r14, -1
				mov r8, -1
				mov rbx, -1
				mov rdx, -1
				pcmpeqd xmm5, xmm5
				mov v1, 20
				add v1, v1
			}
		}
		Check(134, "v0", (double)v0, -51);
		Check(134, "v1", (double)v1, -68);
		Check(134, "v2", (double)v2, 87);
		Check(134, "v3", (double)v3, -68);
		Check(134, "v4", (double)v4, -68);
		Check(134, "v5", (double)v5, -43);
	}
	[NoInline] static void Fn135(int16 pv0, int16 pv1, int64 pv2, float pv3, int64 pv4, int16 pv5)
	{
		int16 v0 = pv0;
		int16 v1 = pv1;
		int64 v2 = pv2;
		float v3 = pv3;
		int64 v4 = pv4;
		int16 v5 = pv5;
		int16 v6 = Id<int16>(-75);
		int16 v7 = Id<int16>(-15);
		double v8 = Id<double>(31);
		int64 v9 = Id<int64>(2);
		int64 v10 = Id<int64>(11);
		float v11 = Id<float>(-78);
		v2 = (int64)(v2 + v4);
		bool f13 = v10 < v9;
		asm (clobbers(r11, r13, r15, r9, rax))
		{
			mov r11, -1
			mov r13, -1
			mov r15, -1
			mov r9, -1
			mov rax, -1
		}
		if (f13)
		{
			asm (inout r8w = v0, inout v11, inout v6, out r13w = v5, out r12 = v4, clobbers(r15, r9, rcx, xmm1, xmm10, xmm13, xmm5, xmm7, xmm9))
			{
				mov r15, -1
				mov r9, -1
				mov rcx, -1
				pcmpeqd xmm1, xmm1
				pcmpeqd xmm10, xmm10
				pcmpeqd xmm13, xmm13
				pcmpeqd xmm5, xmm5
				pcmpeqd xmm7, xmm7
				pcmpeqd xmm9, xmm9
				mov r13w, v6
				mov r12, 33
				add r13w, r8w
				addss v11, v11
				add r13w, r13w
				addss v11, v11
			}
		}
		asm (in cx = v5, in r11 = v2, clobbers(r13, r9, rax, rdi, rdx, rsi))
		{
			mov r13, -1
			mov r9, -1
			mov rax, -1
			mov rdi, -1
			mov rdx, -1
			mov rsi, -1
			add v0, cx
			add v0, cx
		}
		asm (inout v2, clobbers(r12, r13, r14, r8, rax, rsi, xmm1, xmm15, xmm8))
		{
			mov r12, -1
			mov r13, -1
			mov r14, -1
			mov r8, -1
			mov rax, -1
			mov rsi, -1
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm8, xmm8
			add v2, v2
			add v2, v2
		}
		Check(135, "v0", (double)v0, 65);
		Check(135, "v1", (double)v1, -45);
		Check(135, "v2", (double)v2, -76);
		Check(135, "v3", (double)v3, 33);
		Check(135, "v4", (double)v4, 27);
		Check(135, "v5", (double)v5, 2);
		Check(135, "v6", (double)v6, -75);
		Check(135, "v7", (double)v7, -15);
		Check(135, "v8", (double)v8, 31);
		Check(135, "v9", (double)v9, 2);
		Check(135, "v10", (double)v10, 11);
		Check(135, "v11", (double)v11, -78);
	}
	[NoInline] static void Fn136(int32 pv0, double pv1, float pv2, double pv3, float pv4, double pv5)
	{
		int32 v0 = pv0;
		double v1 = pv1;
		float v2 = pv2;
		double v3 = pv3;
		float v4 = pv4;
		double v5 = pv5;
		double v6 = Id<double>(39);
		int32 v7 = Id<int32>(-88);
		int64 v8 = Id<int64>(85);
		double v9 = Id<double>(-28);
		int64 v10 = Id<int64>(-2);
		float v11 = Id<float>(-54);
		v8 = v8 / Id<int64>(7) + (int64)(Id<int32>(1) << Id<int32>(7));
		asm (clobbers(r14, rdx, xmm0, xmm11, xmm13, xmm14))
		{
			mov r14, -1
			mov rdx, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm14, xmm14
		}
		asm (in v2, clobbers(rcx, xmm0, xmm15, xmm2, xmm4))
		{
			mov rcx, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm4, xmm4
		}
		v8 = (int64)(v8 + v10);
		v8 = (int64)(v8 + v8);
		Check(136, "v0", (double)v0, -10);
		Check(136, "v1", (double)v1, 67);
		Check(136, "v2", (double)v2, -50);
		Check(136, "v3", (double)v3, 70);
		Check(136, "v4", (double)v4, -20);
		Check(136, "v5", (double)v5, 42);
		Check(136, "v6", (double)v6, 39);
		Check(136, "v7", (double)v7, -88);
		Check(136, "v8", (double)v8, 276);
		Check(136, "v9", (double)v9, -28);
		Check(136, "v10", (double)v10, -2);
		Check(136, "v11", (double)v11, -54);
	}
	[NoInline] static void Fn137(double pv0, float pv1, double pv2, double pv3, double pv4, float pv5)
	{
		double v0 = pv0;
		float v1 = pv1;
		double v2 = pv2;
		double v3 = pv3;
		double v4 = pv4;
		float v5 = pv5;
		int16 v6 = Id<int16>(-30);
		int64 v7 = Id<int64>(-75);
		int64 v8 = Id<int64>(66);
		int16 v9 = Id<int16>(-37);
		int16 v10 = Id<int16>(-18);
		int64 v11 = Id<int64>(-54);
		int16 v12 = Id<int16>(-52);
		v9 = (int16)(v9 + v9);
		asm (in xmm12 = v2, inout r11w = v12, clobbers(r10, r12, r13, rdi, rdx, xmm13, xmm2, xmm6, xmm7))
		{
			mov r10, -1
			mov r12, -1
			mov r13, -1
			mov rdi, -1
			mov rdx, -1
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm7, xmm7
			add r11w, v10
			add r11w, v10
			add r11w, v10
			add r11w, r11w
		}
		asm (out v11, in xmm0 = v3, inout r8w = v6, inout v1, clobbers(xmm12))
		{
			pcmpeqd xmm12, xmm12
			mov v11, -16
			add r8w, v12
			add v11, v11
		}
		bool f37 = v0 < v3;
		asm (inout r15 = v8, clobbers(r10, r11, r13, r9, rax, rcx, xmm0, xmm1, xmm11, xmm2, xmm7))
		{
			mov r10, -1
			mov r11, -1
			mov r13, -1
			mov r9, -1
			mov rax, -1
			mov rcx, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm7, xmm7
			add r15, r15
			add r15, r15
		}
		if (f37)
		{
			asm (out r8w = v12, out bx = v9, inout v3, inout r9 = v8, clobbers(rcx, xmm10, xmm7))
			{
				mov rcx, -1
				pcmpeqd xmm10, xmm10
				pcmpeqd xmm7, xmm7
				mov r8w, v6
				mov bx, 25
				add bx, bx
				add r8w, bx
				add r9, r9
				add r9, r9
			}
		}
		asm (clobbers(r9, rdi, xmm13, xmm14, xmm4, xmm9))
		{
			mov r9, -1
			mov rdi, -1
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm9, xmm9
		}
		asm (in r9w = v12, inout v5, inout v6, out v11, inout v0, clobbers(r10, r11, r13, r8, rbx, rdx, xmm3, xmm4))
		{
			mov r10, -1
			mov r11, -1
			mov r13, -1
			mov r8, -1
			mov rbx, -1
			mov rdx, -1
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm4, xmm4
			mov v11, 28
		}
		Check(137, "v0", (double)v0, 6);
		Check(137, "v1", (double)v1, -4);
		Check(137, "v2", (double)v2, -35);
		Check(137, "v3", (double)v3, -2);
		Check(137, "v4", (double)v4, 29);
		Check(137, "v5", (double)v5, -62);
		Check(137, "v6", (double)v6, -242);
		Check(137, "v7", (double)v7, -75);
		Check(137, "v8", (double)v8, 264);
		Check(137, "v9", (double)v9, -74);
		Check(137, "v10", (double)v10, -18);
		Check(137, "v11", (double)v11, 28);
		Check(137, "v12", (double)v12, -212);
	}
	[NoInline] static void Fn138(int16 pv0, int16 pv1, int16 pv2, int64 pv3, double pv4, int32 pv5)
	{
		int16 v0 = pv0;
		int16 v1 = pv1;
		int16 v2 = pv2;
		int64 v3 = pv3;
		double v4 = pv4;
		int32 v5 = pv5;
		asm (out v2, clobbers(r10, r11, r14, r15, rax, xmm1, xmm5, xmm6))
		{
			mov r10, -1
			mov r11, -1
			mov r14, -1
			mov r15, -1
			mov rax, -1
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm6, xmm6
			mov v2, v0
			add v0, v2
		}
		bool f19 = v2 < v0;
		asm (out r13d = v5, inout v4, in v1, in rdi = v3, out r11w = v0, clobbers(r10, r15, rbx, rcx, rsi))
		{
			mov r10, -1
			mov r15, -1
			mov rbx, -1
			mov rcx, -1
			mov rsi, -1
			mov r13d, 44
			mov r11w, -28
			add v2, r11w
		}
		if (f19)
		{
			asm (inout cx = v1, clobbers(r10, r13, r9, rbx))
			{
				mov r10, -1
				mov r13, -1
				mov r9, -1
				mov rbx, -1
				add cx, cx
				add cx, cx
			}
		}
		bool f43 = v5 < v5;
		asm (inout r15w = v1, out ax = v0, clobbers(rbx, rdx, rsi))
		{
			mov rbx, -1
			mov rdx, -1
			mov rsi, -1
			mov ax, v2
			add v2, r15w
		}
		if (f43)
		{
			asm (clobbers(r13, r14, r9, rcx))
			{
				mov r13, -1
				mov r14, -1
				mov r9, -1
				mov rcx, -1
			}
		}
		Check(138, "v0", (double)v0, -35);
		Check(138, "v1", (double)v1, 30);
		Check(138, "v2", (double)v2, -5);
		Check(138, "v3", (double)v3, 64);
		Check(138, "v4", (double)v4, 66);
		Check(138, "v5", (double)v5, 44);
	}
	[NoInline] static void Fn139(float pv0, float pv1, float pv2, float pv3, int16 pv4, float pv5)
	{
		float v0 = pv0;
		float v1 = pv1;
		float v2 = pv2;
		float v3 = pv3;
		int16 v4 = pv4;
		float v5 = pv5;
		int16 v6 = Id<int16>(-19);
		float v7 = Id<float>(-19);
		int32 v8 = Id<int32>(-61);
		int32 v9 = Id<int32>(-11);
		int64 v10 = Id<int64>(20);
		int16 v11 = Id<int16>(-27);
		float v12 = Id<float>(71);
		asm (in r15 = v10, in v11, inout xmm5 = v12, inout v4, clobbers(xmm12, xmm13, xmm14, xmm3, xmm6, xmm8, xmm9))
		{
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm8, xmm8
			pcmpeqd xmm9, xmm9
			add v4, v11
			addss xmm5, xmm5
			add v4, v4
		}
		asm (out xmm7 = v5, out xmm10 = v2, out xmm15 = v12, in v11, clobbers(r10, r15, r9, rbx, rdx, xmm1, xmm11, xmm13, xmm14, xmm3, xmm4, xmm5, xmm8, xmm9))
		{
			mov r10, -1
			mov r15, -1
			mov r9, -1
			mov rbx, -1
			mov rdx, -1
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm8, xmm8
			pcmpeqd xmm9, xmm9
			xorps xmm7, xmm7
			movss xmm10, xmm7
			movss xmm15, xmm7
			addss xmm7, xmm7
			addss xmm7, xmm10
		}
		Check(139, "v0", (double)v0, 42);
		Check(139, "v1", (double)v1, -85);
		Check(139, "v2", (double)v2, 0);
		Check(139, "v3", (double)v3, 39);
		Check(139, "v4", (double)v4, 42);
		Check(139, "v5", (double)v5, 0);
		Check(139, "v6", (double)v6, -19);
		Check(139, "v7", (double)v7, -19);
		Check(139, "v8", (double)v8, -61);
		Check(139, "v9", (double)v9, -11);
		Check(139, "v10", (double)v10, 20);
		Check(139, "v11", (double)v11, -27);
		Check(139, "v12", (double)v12, 0);
	}
	[NoInline] static void Fn140(float pv0, int32 pv1, int32 pv2, float pv3, double pv4, int64 pv5)
	{
		float v0 = pv0;
		int32 v1 = pv1;
		int32 v2 = pv2;
		float v3 = pv3;
		double v4 = pv4;
		int64 v5 = pv5;
		int16 v6 = Id<int16>(75);
		int16 v7 = Id<int16>(59);
		int64 v8 = Id<int64>(49);
		int32 v9 = Id<int32>(67);
		int64 v10 = Id<int64>(62);
		int16 v11 = Id<int16>(-34);
		asm (clobbers(r13, r9, rbx, rdi, rsi))
		{
			mov r13, -1
			mov r9, -1
			mov rbx, -1
			mov rdi, -1
			mov rsi, -1
		}
		bool f20 = v9 < v2;
		asm (in v2, inout v1, in xmm9 = v4, inout ecx = v9, in v10, clobbers(rax, xmm12, xmm14, xmm4))
		{
			mov rax, -1
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm4, xmm4
			add v1, ecx
			add ecx, ecx
			add v1, v1
		}
		if (f20)
		{
			asm (out v6, in v5, inout v1, in v3, clobbers(rax, rdx, xmm0, xmm10, xmm11, xmm12, xmm14, xmm2, xmm5, xmm6, xmm7))
			{
				mov rax, -1
				mov rdx, -1
				pcmpeqd xmm0, xmm0
				pcmpeqd xmm10, xmm10
				pcmpeqd xmm11, xmm11
				pcmpeqd xmm12, xmm12
				pcmpeqd xmm14, xmm14
				pcmpeqd xmm2, xmm2
				pcmpeqd xmm5, xmm5
				pcmpeqd xmm6, xmm6
				pcmpeqd xmm7, xmm7
				mov v6, v7
				add v1, v1
				add v6, v7
				add v7, v6
				add v2, v1
			}
		}
		asm (in v4, in r9 = v8, inout ecx = v1, inout r15 = v5, in r13d = v2, clobbers(r10, r12, r8, rdi, rsi))
		{
			mov r10, -1
			mov r12, -1
			mov r8, -1
			mov rdi, -1
			mov rsi, -1
			add v10, r9
			add v10, r9
			add r15, r15
		}
		Check(140, "v0", (double)v0, 69);
		Check(140, "v1", (double)v1, 92);
		Check(140, "v2", (double)v2, 10);
		Check(140, "v3", (double)v3, -50);
		Check(140, "v4", (double)v4, -60);
		Check(140, "v5", (double)v5, -166);
		Check(140, "v6", (double)v6, 75);
		Check(140, "v7", (double)v7, 59);
		Check(140, "v8", (double)v8, 49);
		Check(140, "v9", (double)v9, 134);
		Check(140, "v10", (double)v10, 160);
		Check(140, "v11", (double)v11, -34);
	}
	[NoInline] static void Fn141(int32 pv0, int32 pv1, int32 pv2, int32 pv3, double pv4, int32 pv5)
	{
		int32 v0 = pv0;
		int32 v1 = pv1;
		int32 v2 = pv2;
		int32 v3 = pv3;
		double v4 = pv4;
		int32 v5 = pv5;
		int64 v6 = Id<int64>(75);
		int64 v7 = Id<int64>(-84);
		int16 v8 = Id<int16>(34);
		v5 = v5 / Id<int32>(3) + (int32)(Id<int32>(1) << Id<int32>(3));
		asm (inout v5, in v2, inout v6, clobbers(r14, rax, xmm1, xmm12, xmm3, xmm6, xmm7))
		{
			mov r14, -1
			mov rax, -1
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm7, xmm7
			add v6, v6
			add v5, v2
		}
		for (int i22 < 3)
		{
			asm (clobbers(r15, xmm14)) { mov r15, -1; pcmpeqd xmm14, xmm14 }
			v4 += (double)1;
		}
		Check(141, "v0", (double)v0, 85);
		Check(141, "v1", (double)v1, 42);
		Check(141, "v2", (double)v2, -33);
		Check(141, "v3", (double)v3, -21);
		Check(141, "v4", (double)v4, 92);
		Check(141, "v5", (double)v5, -52);
		Check(141, "v6", (double)v6, 150);
		Check(141, "v7", (double)v7, -84);
		Check(141, "v8", (double)v8, 34);
	}
	[NoInline] static void Fn142(int64 pv0, double pv1, double pv2, int64 pv3, int16 pv4, double pv5)
	{
		int64 v0 = pv0;
		double v1 = pv1;
		double v2 = pv2;
		int64 v3 = pv3;
		int16 v4 = pv4;
		double v5 = pv5;
		double v6 = Id<double>(26);
		int32 v7 = Id<int32>(-86);
		int32 v8 = Id<int32>(-62);
		v0 = (int64)(v0 + v0);
		asm (out v6, in xmm9 = v2, out r8w = v4, out v0, clobbers(rbx, xmm1, xmm7))
		{
			mov rbx, -1
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm7, xmm7
			movsd v6, xmm9
			mov r8w, 0
			mov v0, 10
		}
		Check(142, "v0", (double)v0, 10);
		Check(142, "v1", (double)v1, -27);
		Check(142, "v2", (double)v2, -45);
		Check(142, "v3", (double)v3, 90);
		Check(142, "v4", (double)v4, 0);
		Check(142, "v5", (double)v5, -42);
		Check(142, "v6", (double)v6, -45);
		Check(142, "v7", (double)v7, -86);
		Check(142, "v8", (double)v8, -62);
	}
	[NoInline] static void Fn143(float pv0, int16 pv1, float pv2, int16 pv3, int32 pv4, int32 pv5)
	{
		float v0 = pv0;
		int16 v1 = pv1;
		float v2 = pv2;
		int16 v3 = pv3;
		int32 v4 = pv4;
		int32 v5 = pv5;
		int64 v6 = Id<int64>(7);
		int16 v7 = Id<int16>(48);
		int32 v8 = Id<int32>(-59);
		int64 v9 = Id<int64>(36);
		double v10 = Id<double>(87);
		asm (clobbers(r13, r15, rbx, rcx, rdx, rsi, xmm0, xmm11, xmm14, xmm15, xmm4, xmm7, xmm9))
		{
			mov r13, -1
			mov r15, -1
			mov rbx, -1
			mov rcx, -1
			mov rdx, -1
			mov rsi, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm9, xmm9
		}
		bool f27 = v5 < v5;
		asm (out v9, in r11w = v7, in r12 = v6, out v1, clobbers(xmm0, xmm12, xmm13, xmm14, xmm2, xmm7, xmm8))
		{
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm8, xmm8
			mov v9, -25
			mov v1, r11w
			add v1, v1
			add v9, r12
			add v9, v9
			add v1, v1
		}
		if (f27)
		{
			asm (inout v10, in v6, in ebx = v5, out xmm5 = v2)
			{
				xorps xmm5, xmm5
				add v9, v6
				add v9, v6
			}
		}
		asm (out dx = v7, inout v10, in ax = v3, inout xmm12 = v0, out v8, clobbers(r10, r11, r12, rbx, rcx, rsi))
		{
			mov r10, -1
			mov r11, -1
			mov r12, -1
			mov rbx, -1
			mov rcx, -1
			mov rsi, -1
			mov dx, v1
			mov v8, 50
			add v8, v8
			add v1, ax
		}
		asm (out v1, out si = v7, clobbers(xmm1, xmm5))
		{
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm5, xmm5
			mov v1, -9
			mov si, v1
		}
		bool f73 = v8 < v8;
		asm (in xmm12 = v10, clobbers(r14, r15, r8, r9, rbx))
		{
			mov r14, -1
			mov r15, -1
			mov r8, -1
			mov r9, -1
			mov rbx, -1
		}
		if (f73)
		{
			asm (out v3, out v0, inout v2, in v1, clobbers(r13, r15, rcx, rdi, rdx, rsi, xmm12, xmm15))
			{
				mov r13, -1
				mov r15, -1
				mov rcx, -1
				mov rdi, -1
				mov rdx, -1
				mov rsi, -1
				pcmpeqd xmm12, xmm12
				pcmpeqd xmm15, xmm15
				mov v3, v1
				movss v0, v2
				add v3, v1
				add v3, v1
				addss v0, v2
				addss v2, v2
			}
		}
		asm (in v5, inout v4, clobbers(r10, r11, r14))
		{
			mov r10, -1
			mov r11, -1
			mov r14, -1
			add v4, v4
			add v4, v5
			add v4, v4
			add v4, v4
		}
		asm (out v10, out r10d = v8, in v4, inout xmm8 = v2, inout ebx = v5, clobbers(r13, r15, rcx, rdi, xmm0, xmm10, xmm13, xmm4, xmm6))
		{
			mov r13, -1
			mov r15, -1
			mov rcx, -1
			mov rdi, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm6, xmm6
			xorps v10, v10
			mov r10d, v4
			addss xmm8, xmm8
			addss xmm8, xmm8
			add r10d, ebx
			add ebx, v4
		}
		Check(143, "v0", (double)v0, 72);
		Check(143, "v1", (double)v1, -9);
		Check(143, "v2", (double)v2, -244);
		Check(143, "v3", (double)v3, 82);
		Check(143, "v4", (double)v4, 648);
		Check(143, "v5", (double)v5, 738);
		Check(143, "v6", (double)v6, 7);
		Check(143, "v7", (double)v7, -9);
		Check(143, "v8", (double)v8, 738);
		Check(143, "v9", (double)v9, -36);
		Check(143, "v10", (double)v10, 0);
	}
	[NoInline] static void Fn144(int32 pv0, int16 pv1, int32 pv2)
	{
		int32 v0 = pv0;
		int16 v1 = pv1;
		int32 v2 = pv2;
		asm (in r10d = v0, out di = v1, inout edx = v2, clobbers(r11, r13, r14, r9, rcx, rsi))
		{
			mov r11, -1
			mov r13, -1
			mov r14, -1
			mov r9, -1
			mov rcx, -1
			mov rsi, -1
			mov di, -4
			add di, di
			add edx, r10d
			add edx, r10d
			add di, di
		}
		asm (in v0, out v1, clobbers(r10, r11, r14, rdi, rdx, rsi, xmm10, xmm11, xmm14, xmm15, xmm3, xmm6, xmm7, xmm9))
		{
			mov r10, -1
			mov r11, -1
			mov r14, -1
			mov rdi, -1
			mov rdx, -1
			mov rsi, -1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm9, xmm9
			mov v1, 0
			add v1, v1
			add v1, v1
			add v1, v1
			add v2, v0
		}
		asm (inout dx = v1, in v2, inout r12d = v0, clobbers(xmm13, xmm15, xmm7, xmm9))
		{
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm9, xmm9
			add r12d, v2
			add r12d, r12d
			add r12d, r12d
		}
		asm (clobbers(r10, r11, r8, rax, rdi, rdx, xmm0, xmm1, xmm10, xmm13, xmm14, xmm15, xmm3, xmm6, xmm9))
		{
			mov r10, -1
			mov r11, -1
			mov r8, -1
			mov rax, -1
			mov rdi, -1
			mov rdx, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm9, xmm9
		}
		v0 = (int32)(v0 + v2);
		Check(144, "v0", (double)v0, 572);
		Check(144, "v1", (double)v1, 0);
		Check(144, "v2", (double)v2, 88);
	}
	[NoInline] static void Fn145(int64 pv0, double pv1, int64 pv2, double pv3, double pv4, int32 pv5)
	{
		int64 v0 = pv0;
		double v1 = pv1;
		int64 v2 = pv2;
		double v3 = pv3;
		double v4 = pv4;
		int32 v5 = pv5;
		int64 v6 = Id<int64>(-28);
		double v7 = Id<double>(-60);
		double v8 = Id<double>(5);
		int32 v9 = Id<int32>(60);
		asm (inout v2, in xmm15 = v1, inout v9, clobbers(r12, r8, rcx, rdi, rsi))
		{
			mov r12, -1
			mov r8, -1
			mov rcx, -1
			mov rdi, -1
			mov rsi, -1
		}
		v9 = (int32)(v9 + v5);
		asm (out v9, in v2, in v7, clobbers(r15, rbx, xmm1, xmm12))
		{
			mov r15, -1
			mov rbx, -1
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm12, xmm12
			mov v9, 47
			add v0, v2
		}
		asm (out r14 = v6, clobbers(xmm1, xmm13, xmm6, xmm9))
		{
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm9, xmm9
			mov r14, v0
			add v0, r14
		}
		asm (clobbers(r14, rsi, xmm3, xmm6))
		{
			mov r14, -1
			mov rsi, -1
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm6, xmm6
		}
		v9 = (int32)(v9 + v9);
		bool f45 = v2 < v6;
		asm (out edi = v9, inout v0, clobbers(r10, r11, r13, r14, r8))
		{
			mov r10, -1
			mov r11, -1
			mov r13, -1
			mov r14, -1
			mov r8, -1
			mov edi, 45
			add v0, v0
		}
		if (f45)
		{
			asm (inout v6, in xmm12 = v4, clobbers(r10, r11, r12, rax, rdi, rsi))
			{
				mov r10, -1
				mov r11, -1
				mov r12, -1
				mov rax, -1
				mov rdi, -1
				mov rsi, -1
			}
		}
		Check(145, "v0", (double)v0, -488);
		Check(145, "v1", (double)v1, -23);
		Check(145, "v2", (double)v2, -72);
		Check(145, "v3", (double)v3, 17);
		Check(145, "v4", (double)v4, 67);
		Check(145, "v5", (double)v5, -39);
		Check(145, "v6", (double)v6, -122);
		Check(145, "v7", (double)v7, -60);
		Check(145, "v8", (double)v8, 5);
		Check(145, "v9", (double)v9, 45);
	}
	[NoInline] static void Fn146(int32 pv0, int64 pv1, float pv2)
	{
		int32 v0 = pv0;
		int64 v1 = pv1;
		float v2 = pv2;
		asm (inout v1, out r10d = v0, clobbers(r11, r15, rax, rdi, xmm0, xmm13, xmm15, xmm2, xmm3, xmm4))
		{
			mov r11, -1
			mov r15, -1
			mov rax, -1
			mov rdi, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm4, xmm4
			mov r10d, -35
			add v1, v1
			add v1, v1
			add v1, v1
			add v1, v1
		}
		v1 = (int64)(v1 + v1);
		v1 = (int64)(v1 + v1);
		bool f23 = v0 < v0;
		asm (in edx = v0, clobbers(r10, xmm11, xmm12, xmm14, xmm15, xmm2, xmm3, xmm5))
		{
			mov r10, -1
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm5, xmm5
		}
		if (f23)
		{
			asm (inout v0, clobbers(r8, rax, rcx, rdi, rdx))
			{
				mov r8, -1
				mov rax, -1
				mov rcx, -1
				mov rdi, -1
				mov rdx, -1
				add v0, v0
			}
		}
		Check(146, "v0", (double)v0, -35);
		Check(146, "v1", (double)v1, -64);
		Check(146, "v2", (double)v2, -82);
	}
	[NoInline] static void Fn147(int32 pv0, int16 pv1, float pv2, int32 pv3)
	{
		int32 v0 = pv0;
		int16 v1 = pv1;
		float v2 = pv2;
		int32 v3 = pv3;
		asm (inout r11d = v0, in v2, inout r13d = v3, out v1, clobbers(r14, r8, xmm0, xmm10, xmm11, xmm12, xmm13, xmm15, xmm2, xmm9))
		{
			mov r14, -1
			mov r8, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm9, xmm9
			mov v1, -17
			add r11d, r11d
			add v1, v1
			add v1, v1
		}
		asm (clobbers(r15, r8, r9, rax, rdi, xmm0, xmm10, xmm12, xmm13, xmm14, xmm15, xmm3, xmm4, xmm8))
		{
			mov r15, -1
			mov r8, -1
			mov r9, -1
			mov rax, -1
			mov rdi, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm13, xmm13
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm8, xmm8
		}
		bool f38 = v3 < v3;
		asm (out v3, out xmm6 = v2, out v1, clobbers(r11, r12, r15, r9, rax, xmm1, xmm10, xmm11, xmm2, xmm3, xmm4, xmm8))
		{
			mov r11, -1
			mov r12, -1
			mov r15, -1
			mov r9, -1
			mov rax, -1
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm10, xmm10
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm3, xmm3
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm8, xmm8
			mov v3, v0
			xorps xmm6, xmm6
			mov v1, -22
			add v3, v3
			add v3, v0
		}
		if (f38)
		{
			asm (inout xmm4 = v2, out v0, in r15d = v3, clobbers(xmm12, xmm13, xmm14, xmm3, xmm5))
			{
				pcmpeqd xmm12, xmm12
				pcmpeqd xmm13, xmm13
				pcmpeqd xmm14, xmm14
				pcmpeqd xmm3, xmm3
				pcmpeqd xmm5, xmm5
				mov v0, r15d
			}
		}
		v0 = v0 / Id<int32>(7) + (int32)(Id<int32>(1) << Id<int32>(7));
		asm (clobbers(xmm0, xmm11, xmm15, xmm4, xmm5, xmm8))
		{
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm5, xmm5
			pcmpeqd xmm8, xmm8
		}
		bool f81 = v2 < v2;
		asm (inout v1, inout xmm9 = v2, inout v0, clobbers(r10, rdi, rdx))
		{
			mov r10, -1
			mov rdi, -1
			mov rdx, -1
			add v0, v0
			add v3, v0
			add v3, v0
		}
		if (f81)
		{
			asm (inout v1, inout r13d = v3, clobbers(r11, r15, rbx, xmm1, xmm11, xmm2, xmm3, xmm4, xmm6, xmm7, xmm8, xmm9))
			{
				mov r11, -1
				mov r15, -1
				mov rbx, -1
				pcmpeqd xmm1, xmm1
				pcmpeqd xmm11, xmm11
				pcmpeqd xmm2, xmm2
				pcmpeqd xmm3, xmm3
				pcmpeqd xmm4, xmm4
				pcmpeqd xmm6, xmm6
				pcmpeqd xmm7, xmm7
				pcmpeqd xmm8, xmm8
				pcmpeqd xmm9, xmm9
			}
		}
		Check(147, "v0", (double)v0, 250);
		Check(147, "v1", (double)v1, -22);
		Check(147, "v2", (double)v2, 0);
		Check(147, "v3", (double)v3, 428);
	}
	[NoInline] static void Fn148(int16 pv0, double pv1, float pv2)
	{
		int16 v0 = pv0;
		double v1 = pv1;
		float v2 = pv2;
		v1 = (double)(v1 + v1);
		asm (clobbers(r12, r14, r9, rcx, rsi, xmm0))
		{
			mov r12, -1
			mov r14, -1
			mov r9, -1
			mov rcx, -1
			mov rsi, -1
			pcmpeqd xmm0, xmm0
		}
		asm (out v2, out dx = v0, clobbers(r11, r13, rax, rcx, xmm0, xmm1, xmm15, xmm2))
		{
			mov r11, -1
			mov r13, -1
			mov rax, -1
			mov rcx, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm1, xmm1
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm2, xmm2
			xorps v2, v2
			mov dx, -5
			add dx, dx
		}
		asm (clobbers(r13, r15, rdx))
		{
			mov r13, -1
			mov r15, -1
			mov rdx, -1
		}
		Check(148, "v0", (double)v0, -10);
		Check(148, "v1", (double)v1, 8);
		Check(148, "v2", (double)v2, 0);
	}
	[NoInline] static void Fn149(int32 pv0, double pv1, double pv2, int16 pv3)
	{
		int32 v0 = pv0;
		double v1 = pv1;
		double v2 = pv2;
		int16 v3 = pv3;
		bool f4 = v3 < v3;
		asm (out r12w = v3, inout v0, in v2, inout xmm4 = v1, clobbers(r11, r14, r8, r9, rcx, rdx, xmm0, xmm12, xmm2, xmm6, xmm7, xmm9))
		{
			mov r11, -1
			mov r14, -1
			mov r8, -1
			mov r9, -1
			mov rcx, -1
			mov rdx, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm12, xmm12
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm6, xmm6
			pcmpeqd xmm7, xmm7
			pcmpeqd xmm9, xmm9
			mov r12w, 36
			add v0, v0
			add r12w, r12w
		}
		if (f4)
		{
			asm (inout v3, out ecx = v0, in v2, in xmm8 = v1, clobbers(r13, r8, rbx))
			{
				mov r13, -1
				mov r8, -1
				mov rbx, -1
				mov ecx, -42
				add v3, v3
				add v3, v3
			}
		}
		asm (out v0, in xmm13 = v1, inout v2, in r12w = v3, clobbers(r15, rsi, xmm11, xmm15, xmm4, xmm8))
		{
			mov r15, -1
			mov rsi, -1
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm15, xmm15
			pcmpeqd xmm4, xmm4
			pcmpeqd xmm8, xmm8
			mov v0, -8
			add v0, v0
			addsd v2, v2
			addsd v2, xmm13
			addsd v2, xmm13
		}
		v1 = (double)(v1 + v1);
		asm (out r8d = v0, clobbers(r10, r13, rax, rdi, rsi, xmm0, xmm11, xmm14, xmm2, xmm3))
		{
			mov r10, -1
			mov r13, -1
			mov rax, -1
			mov rdi, -1
			mov rsi, -1
			pcmpeqd xmm0, xmm0
			pcmpeqd xmm11, xmm11
			pcmpeqd xmm14, xmm14
			pcmpeqd xmm2, xmm2
			pcmpeqd xmm3, xmm3
			mov r8d, -10
		}
		Check(149, "v0", (double)v0, -10);
		Check(149, "v1", (double)v1, 56);
		Check(149, "v2", (double)v2, 14);
		Check(149, "v3", (double)v3, 72);
	}
	[Test]
	static void Run()
	{
		int a = Id<int>(11), b = Id<int>(22), c = Id<int>(33), d = Id<int>(44), e = Id<int>(55); double x = Id<double>(1.5), y = Id<double>(2.5);
		Fn0(88, 28, 81);
		Check(-0, "caller", (a + b * 2 + c * 3 + d * 4 + e * 5) + x + y * 2, 611.5);
		Fn1(33, -12, 50, 50, 19, 21);
		Fn2(82, 19, -53, 1);
		Fn3(-61, -81, -74, 78);
		Fn4(20, -46, 81, -22, 36, 14);
		Fn5(-60, 65, -75, 16, -40, 13);
		Fn6(-49, 85, 84, -85, -87, -54);
		Fn7(55, 46, -7, 85, 59, -40);
		Fn8(-25, -59, -27, -36, 3, -10);
		Fn9(-32, -44, -33);
		Fn10(8, -53, -5, 17, -66, -82);
		Check(-10, "caller", (a + b * 2 + c * 3 + d * 4 + e * 5) + x + y * 2, 611.5);
		Fn11(20, -26, 24, -38);
		Fn12(-35, -42, -79, 80, -1, 90);
		Fn13(39, 48, 35, -67, -65, 73);
		Fn14(-48, -3, -9, 56, -16);
		Fn15(-2, 49, 49, -62);
		Fn16(-56, -90, -69, -11, -48);
		Fn17(-58, 72, 40, -27, 67, -84);
		Fn18(-10, -11, 50, -34);
		Fn19(-63, -57, 66, -13, -74, 48);
		Fn20(-22, 69, 6, 61, -89, -34);
		Check(-20, "caller", (a + b * 2 + c * 3 + d * 4 + e * 5) + x + y * 2, 611.5);
		Fn21(50, 83, -9, -14, -77, -66);
		Fn22(-21, 24, -25);
		Fn23(-73, 66, 10);
		Fn24(-69, 75, -72);
		Fn25(-5, 46, -63, -32, 10, 20);
		Fn26(-66, -39, -3, 46, 75, -23);
		Fn27(-54, -61, 6, -52, 31, -67);
		Fn28(88, 11, -68, 12, 38, -23);
		Fn29(-67, -46, 25, 82);
		Fn30(16, 0, -43, 13, 89, -73);
		Check(-30, "caller", (a + b * 2 + c * 3 + d * 4 + e * 5) + x + y * 2, 611.5);
		Fn31(-47, -34, 35, -53, -36, -30);
		Fn32(38, -56, -86, -40, 80, 34);
		Fn33(-60, 75, -20, -57, -36, 17);
		Fn34(44, 11, 79, 48, -57, 2);
		Fn35(-75, -14, -42, -4, 40, 18);
		Fn36(-61, 4, -76, -77);
		Fn37(-71, 19, 73, -14);
		Fn38(26, 0, -69, -22, 82, 26);
		Fn39(-9, 74, -72, -48, 53, 3);
		Fn40(31, 11, 71, 75, -72, -14);
		Check(-40, "caller", (a + b * 2 + c * 3 + d * 4 + e * 5) + x + y * 2, 611.5);
		Fn41(-24, 80, 87, 1, 72, -40);
		Fn42(-2, 17, 14, 70);
		Fn43(13, -74, 83, -9, 53, 33);
		Fn44(-38, -2, 6);
		Fn45(-21, -30, -84, 30, -4, 9);
		Fn46(23, 79, -70, -5, -65, 71);
		Fn47(39, -17, 72, 37, -90, 68);
		Fn48(51, 43, 45, -79, 75, 31);
		Fn49(12, 89, 25, -64, 63, 21);
		Fn50(-8, 12, 62, -18, -38, -1);
		Check(-50, "caller", (a + b * 2 + c * 3 + d * 4 + e * 5) + x + y * 2, 611.5);
		Fn51(-51, 51, 22, -28, -28, -1);
		Fn52(47, -87, 68, -31, -14, -18);
		Fn53(-40, 9, -44, -29, 20, -42);
		Fn54(45, 86, -17, 81, 41, -89);
		Fn55(44, -3, -21, -15);
		Fn56(46, 6, -15, 6);
		Fn57(-29, -3, 2, -14, 58, 32);
		Fn58(2, 50, 31, -43, 35, -14);
		Fn59(-32, 25, -54, 30, 66);
		Fn60(33, 24, -85, 24, 42, -8);
		Check(-60, "caller", (a + b * 2 + c * 3 + d * 4 + e * 5) + x + y * 2, 611.5);
		Fn61(72, 28, -51, -13, -51);
		Fn62(-38, -44, -16, 25, -80, -10);
		Fn63(84, -30, 89, -83, -13, -87);
		Fn64(69, 81, 57);
		Fn65(1, -42, -42, -59, 35, -71);
		Fn66(12, 7, 60, 89);
		Fn67(55, -81, -60);
		Fn68(14, -23, 74, 77, -20, -78);
		Fn69(14, -80, 48, 17, 11, -45);
		Fn70(29, -12, -28, -7, -56, 82);
		Check(-70, "caller", (a + b * 2 + c * 3 + d * 4 + e * 5) + x + y * 2, 611.5);
		Fn71(7, -73, 4, 27, 5, 59);
		Fn72(-32, 19, -21, -11, 64, 48);
		Fn73(-8, 66, 57, -29, -66);
		Fn74(-90, 4, 0, -14, 66, 40);
		Fn75(-37, 38, 21, -78, -16, 38);
		Fn76(19, -61, -52, -17, 8, 49);
		Fn77(-36, -5, -31, -79, 40, 25);
		Fn78(-11, -88, -12, -18, -2, -62);
		Fn79(41, -73, -58, 82, 12, 74);
		Fn80(-37, -52, -67, -42, 56, 43);
		Check(-80, "caller", (a + b * 2 + c * 3 + d * 4 + e * 5) + x + y * 2, 611.5);
		Fn81(-14, 12, 23, -5, 11, -61);
		Fn82(-35, -64, 82);
		Fn83(60, 61, 61, -14, 21, -71);
		Fn84(-47, -1, -68);
		Fn85(-88, 64, 86, 46, 75, -36);
		Fn86(-87, 0, 78, 17, -56, 8);
		Fn87(21, 24, 8);
		Fn88(-73, 89, 54, -66, -13, 39);
		Fn89(-1, 80, 30, -13, 12, -3);
		Fn90(-12, 22, 0, -76, 41, 53);
		Check(-90, "caller", (a + b * 2 + c * 3 + d * 4 + e * 5) + x + y * 2, 611.5);
		Fn91(-63, 32, 89, -44, 56, -3);
		Fn92(32, 27, 20, 50, 24, 25);
		Fn93(54, 68, 7, -56, -80, -58);
		Fn94(-24, 57, -79, 27, -56, -34);
		Fn95(-3, -46, -83, -47, -77, 60);
		Fn96(-37, -89, -44, 35, 0, -73);
		Fn97(-90, 26, -24, -1, 74, -25);
		Fn98(88, 81, 0, 63, -17, -13);
		Fn99(-54, -17, -47, -55, 3, 84);
		Fn100(-65, -8, 87);
		Check(-100, "caller", (a + b * 2 + c * 3 + d * 4 + e * 5) + x + y * 2, 611.5);
		Fn101(-81, -78, -24, 26, -59, -88);
		Fn102(-34, 49, -68, 14, -20, -24);
		Fn103(-17, 28, 40, -35, 57, -44);
		Fn104(-62, -12, -89, -20, -51, -62);
		Fn105(-14, 51, 89, -15, -26, 19);
		Fn106(-40, 41, 15, -63, -65, -59);
		Fn107(15, -60, 55, 72, -17, -18);
		Fn108(54, 42, 76, -41, -28, 27);
		Fn109(34, -76, -40, -76, -56, 20);
		Fn110(19, 66, -26, -34, 32, 53);
		Check(-110, "caller", (a + b * 2 + c * 3 + d * 4 + e * 5) + x + y * 2, 611.5);
		Fn111(52, -46, -5);
		Fn112(-61, 7, -29, 21, -47);
		Fn113(44, -74, 80);
		Fn114(57, 80, -18, -53, 30, -68);
		Fn115(-32, -52, 78, -11, -63, -41);
		Fn116(23, -56, 2, 66, -31, -58);
		Fn117(-11, 76, -20, -4, -45);
		Fn118(-76, -19, 85, 74, -12, -55);
		Fn119(-58, 29, -89, 11, -45);
		Fn120(41, -90, 69, -28);
		Check(-120, "caller", (a + b * 2 + c * 3 + d * 4 + e * 5) + x + y * 2, 611.5);
		Fn121(54, 54, -55, 57, 7, -42);
		Fn122(-41, -24, -19, -15, 9, -58);
		Fn123(-9, 77, -75, -27, 74, 0);
		Fn124(-55, -36, -20, -28, 80, -86);
		Fn125(11, 35, 30, 77, 29, -89);
		Fn126(1, -90, -68, -45, -12, -62);
		Fn127(21, -2, -28, -69, -45, -55);
		Fn128(-34, 12, -64, -61, 50, 33);
		Fn129(-35, -22, -48, -57, 59, 45);
		Fn130(-79, -60, -24, -77, 11, -7);
		Check(-130, "caller", (a + b * 2 + c * 3 + d * 4 + e * 5) + x + y * 2, 611.5);
		Fn131(-81, -12, 33, -15);
		Fn132(13, -65, -69, -87, -20, -39);
		Fn133(17, -6, -5, 59, 9, 67);
		Fn134(-51, 44, 87, 75, -11, 87);
		Fn135(61, -45, -46, 33, 27, 2);
		Fn136(-10, 67, -50, 70, -20, 42);
		Fn137(6, -4, -35, -2, 29, -62);
		Fn138(-7, 30, 52, 64, 66, 1);
		Fn139(42, -85, -46, 39, 48, 6);
		Fn140(69, -21, 10, -50, -60, -83);
		Check(-140, "caller", (a + b * 2 + c * 3 + d * 4 + e * 5) + x + y * 2, 611.5);
		Fn141(85, 42, -33, -21, 89, -81);
		Fn142(9, -27, -45, 90, 41, -42);
		Fn143(72, 43, -61, 82, 36, 90);
		Fn144(33, 30, -11);
		Fn145(-50, -23, -72, 17, 67, -39);
		Fn146(84, -1, -82);
		Fn147(-12, -76, 42, -8);
		Fn148(60, 4, -16);
		Fn149(-29, 28, -21, 82);
	}
}