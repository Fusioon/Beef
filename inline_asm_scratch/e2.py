p=r'E:\BeefLSP\Beef\IDEHelper\Tests\src\InlineAsm.bf'
s=open(p,'rb').read().decode('utf8').replace('\r\n','\n')
s=s.replace('''	class Holder
	{''','''	[Align(64)]
	struct Aligned
	{
		public int[8] mValues;
	}

	class Holder
	{''',1)
i=s.index('#if BF_PLATFORM_WINDOWS\n\t[NoInline]')
s=s[:i]+'''	// The combination of an over-aligned local and a dynamically-sized one makes the compiler address its locals through rbx
	[NoInline]
	static int UseBasePointer(int count)
	{
		Aligned aligned = default;
		aligned.mValues[1] = count;
		int* values = scope int[count]*;
		values[count - 1] = 7;

		int sum = count;
		int fromReg = 0;
		asm (in rbx = count, out fromReg)
		{
			push sum
			add rbx, 5
			mov rax, aligned.mValues[1]
			add sum, rax
			mov fromReg, rbx
			pop aligned.mValues[2]
		}
		Test.Assert((sum == 10) && (fromReg == 10) && (aligned.mValues[2] == 5));

		int doubled = 0;
		asm (out rbx = doubled, in last = values[count - 1])
		{
			mov rbx, last
			shl rbx, 1
		}
		Test.Assert(doubled == 14);

		int32 maxLeaf = 0;
		int32 vendor = 0;
		asm (in eax = 0)
		{
			cpuid
			mov maxLeaf, eax
			mov vendor, ebx
		}
		int32 vendor2 = 0;
		asm (in eax = 0, out ebx = vendor2) { cpuid }
		Test.Assert((maxLeaf > 0) && (vendor == vendor2));

		Test.Assert(((int)(void*)&aligned & 63) == 0);
		return aligned.mValues[1] + values[count - 1];
	}

	[Test]
	static void TestBasePointer()
	{
		Test.Assert(UseBasePointer(GetValue(-995)) == 12);
	}

	// This doesn't need any clobbers, it just can't use those registers
	[Test]
	static void TestCallerSaved()
	{
		int a = GetValue(1);
		int b = GetValue(2);
		int c = GetValue(3);
		double d = GetValue(4);
		float f = GetValue(5);
		int result = 0;
		asm (in a, in b, out result, clobbers(callersaved))
		{
			xor eax, eax
			xor ecx, ecx
			xor edx, edx
			xor r8d, r8d
			xor r11d, r11d
			xorps xmm0, xmm0
			lea result, [a + b]
		}
		Test.Assert(result == 2003);
		Test.Assert((a == 1001) && (b == 1002) && (c == 1003) && (d == 1004) && (f == 1005));

		// The name only has a meaning inside of 'clobbers'
		int callersaved = a;
		asm (in callersaved, out result) { mov result, callersaved }
		Test.Assert(result == 1001);
	}

'''+s[i:]
j=s.index('#endif',s.index('static void TestCall()\n'))
s=s[:j]+'''
	// Changes every register that the calling convention lets it change
	[NoInline]
	static int Trash(int a, int b)
	{
		int result = 0;
		asm (in a, in b, out result, clobbers(callersaved))
		{
			mov rax, -1
			mov rcx, rax
			mov rdx, rax
			mov r8, rax
			mov r9, rax
			mov r10, rax
			mov r11, rax
			movq xmm0, rax
			movq xmm1, rax
			movq xmm2, rax
			movq xmm3, rax
			movq xmm4, rax
			movq xmm5, rax
			imul result, a, 10
			add result, b
		}
		return result;
	}

	[Test]
	static void TestCallCallerSaved()
	{
		int a = GetValue(1);
		int b = GetValue(2);
		int c = GetValue(3);
		int d = GetValue(4);
		int e = GetValue(5);
		double x = GetValue(6);
		float y = GetValue(7);
		double z = x * 2;
		int result = 0;

		mixin CheckLocals()
		{
			Test.Assert((a == 1001) && (b == 1002) && (c == 1003) && (d == 1004) && (e == 1005));
			Test.Assert((x == 1006) && (y == 1007) && (z == 2012));
		}

		function int(int, int) func = => Trash;
		asm (in rcx = a, in rdx = b, in r10 = func, out rax = result, clobbers(callersaved))
		{
			sub rsp, 32
			call r10
			add rsp, 32
		}
		Test.Assert(result == 11012);
		CheckLocals!();

		// These must be in registers that survive the call
		int after = 0;
		asm (in rcx = a, in rdx = b, in func, in c, inout after, out rax = result, clobbers(CallerSaved))
		{
			sub rsp, 32
			call func
			add rsp, 32
			mov after, c
			add after, rax
		}
		Test.Assert(result == 11012);
		Test.Assert(after == 11012 + 1003);
		CheckLocals!();

		asm (in func, in d, out result, clobbers(callersaved, rbx))
		{
			mov rcx, d
			mov edx, 5
			mov rbx, rsp
			sub rsp, 32
			call func
			add rsp, 32
			sub rbx, rsp
			lea result, [rax + rbx]
		}
		Test.Assert(result == 10045);
		CheckLocals!();

		// A callee that also needs an aligned stack
		function int(int, int) func2 = => CallTarget;
		asm (in rcx = a, in rdx = b, in func2, out rax = result, clobbers(callersaved))
		{
			sub rsp, 32
			call func2
			add rsp, 32
		}
		Test.Assert(result == 11012);
		CheckLocals!();
	}
'''+s[j:]
open(p,'wb').write(s.replace('\n','\r\n').encode('utf8'))
