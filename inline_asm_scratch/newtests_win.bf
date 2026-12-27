
	// Calls a method while there's something in every register that it has to preserve
	static bool KeepsCalleeSaved(function int(int) func, int value, int expected)
	{
		int result = 0;
		int errors = 0;
		asm (in rcx = value, in rax = func, out rax = result, clobbers(callersaved, rbx, rsi, rdi, r12, r13, r14, r15,
			xmm6, xmm7, xmm8, xmm9, xmm10, xmm11, xmm12, xmm13, xmm14, xmm15))
		{
			mov rbx, 101
			mov rsi, 102
			mov rdi, 103
			mov r12, 104
			mov r13, 105
			mov r14, 106
			mov r15, 107
			movq xmm6, rbx
			movq xmm7, rsi
			movq xmm8, rdi
			movq xmm9, r12
			movq xmm15, r15
			movddup xmm6, xmm6
			movddup xmm15, xmm15

			sub rsp, 32
			call rax
			add rsp, 32

			mov ecx, 1
			cmp rbx, 101
			jne failed
			inc ecx
			cmp rsi, 102
			jne failed
			inc ecx
			cmp rdi, 103
			jne failed
			inc ecx
			cmp r12, 104
			jne failed
			inc ecx
			cmp r13, 105
			jne failed
			inc ecx
			cmp r14, 106
			jne failed
			inc ecx
			cmp r15, 107
			jne failed
			inc ecx
			movq rdx, xmm6
			cmp rdx, 101
			jne failed
			inc ecx
			movhlps xmm6, xmm6
			movq rdx, xmm6
			cmp rdx, 101
			jne failed
			inc ecx
			movq rdx, xmm7
			cmp rdx, 102
			jne failed
			inc ecx
			movq rdx, xmm8
			cmp rdx, 103
			jne failed
			inc ecx
			movq rdx, xmm9
			cmp rdx, 104
			jne failed
			inc ecx
			movhlps xmm15, xmm15
			movq rdx, xmm15
			cmp rdx, 107
			jne failed
			xor ecx, ecx
		failed:
			mov errors, rcx
		}
		return (errors == 0) && (result == expected);
	}

	[Test]
	static void TestCalleeSaved()
	{
		int a = GetValue(1);
		double b = GetValue(2);
		Test.Assert(KeepsCalleeSaved(=> ChangeCalleeSaved, a, 1002));
		Test.Assert(KeepsCalleeSaved(=> ChangeCalleeSavedStack, a, 1002));
		Test.Assert((ChangeCalleeSaved(5) == 6) && (ChangeCalleeSavedStack(7) == 8));
		Test.Assert((a == 1001) && (b == 1002));
	}

	[Import("kernel32.lib"), CLink, CallingConvention(.Stdcall)]
	static extern uint16 RtlCaptureStackBackTrace(uint32 framesToSkip, uint32 framesToCapture, void** backTrace, uint32* backTraceHash);

	// Returns a hash of the callers of the calling method, which can only be found when the unwind info is correct
	[NoInline]
	static int GetCallers(int dummy)
	{
		void*[62] frames = ?;
		int count = RtlCaptureStackBackTrace(0, 62, &frames, null);
		// Skips this method, the method with the block, and the position in the method that calls that
		int hash = count;
		for (int i = 3; i < count; i++)
			hash = hash &* 31 &+ (int)frames[i];
		return (count > 4) ? hash : 0;
	}

	[NoInline]
	static int GetCallersPlain(int value)
	{
		int result = GetCallers(value);
		return result + sSeed - 1000;
	}

	[NoInline]
	static int GetCallersAsm(int value)
	{
		int result = 0;
		function int(int) func = => GetCallers;
		asm (in rcx = value, in func, out rax = result, clobbers(callersaved, rbx, rsi, rdi, r12, xmm6, xmm10, xmm15))
		{
			xor ebx, ebx
			xor esi, esi
			xor edi, edi
			sub rsp, 32
			call func
			add rsp, 32
		}
		return result + sSeed - 1000;
	}

	[Test]
	static void TestUnwind()
	{
		int plain = GetCallersPlain(0);
		int viaAsm = GetCallersAsm(0);
		Test.Assert(plain != 0);
		Test.Assert(plain == viaAsm);
	}
