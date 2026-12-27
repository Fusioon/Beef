
	// More values than registers, which must all survive blocks that change nearly every register
	[Test]
	static void TestLiveValues()
	{
		int i0 = GetValue(1);
		int32 i1 = (.)GetValue(2);
		int16 i2 = (.)GetValue(3);
		uint8 i3 = (.)GetValue(4);
		int i4 = GetValue(5);
		int i5 = GetValue(6);
		int i6 = GetValue(7);
		int i7 = GetValue(8);
		int i8 = GetValue(9);
		double d0 = GetValue(10);
		double d1 = GetValue(11);
		double d2 = GetValue(12);
		float f0 = GetValue(13);
		float f1 = GetValue(14);
		float f2 = GetValue(15);
		int64* p0 = &sArray[1];
		int64* p1 = &sArray[2];
		Object obj = scope Holder() { mValue = 5 };

		mixin CheckLocals()
		{
			Test.Assert((i0 == 1001) && (i1 == 1002) && (i2 == 1003) && (i3 == (uint8)1004) && (i4 == 1005));
			Test.Assert((i5 == 1006) && (i6 == 1007) && (i7 == 1008) && (i8 == 1009));
			Test.Assert((d0 == 1010) && (d1 == 1011) && (d2 == 1012) && (f0 == 1013) && (f1 == 1014) && (f2 == 1015));
			Test.Assert((*p0 == 20) && (*p1 == 30) && (((Holder)obj).mValue == 5));
		}

		int total = 0;
		for (int loop < 3)
		{
			asm (clobbers(rax, rbx, rcx, rdx, rsi, rdi, r8, r9, r10, r11, r12, r13, r14, r15))
			{
				mov rax, -1
				mov rbx, rax
				mov rcx, rax
				mov rdx, rax
				mov rsi, rax
				mov rdi, rax
				mov r8, rax
				mov r9, rax
				mov r10, rax
				mov r11, rax
				mov r12, rax
				mov r13, rax
				mov r14, rax
				mov r15, rax
			}
			CheckLocals!();

			asm
			{
				pcmpeqd xmm0, xmm0
				pcmpeqd xmm1, xmm1
				pcmpeqd xmm2, xmm2
				pcmpeqd xmm3, xmm3
				pcmpeqd xmm4, xmm4
				pcmpeqd xmm5, xmm5
				pcmpeqd xmm6, xmm6
				pcmpeqd xmm7, xmm7
				pcmpeqd xmm8, xmm8
				pcmpeqd xmm9, xmm9
				pcmpeqd xmm10, xmm10
				pcmpeqd xmm11, xmm11
				pcmpeqd xmm12, xmm12
				pcmpeqd xmm13, xmm13
				pcmpeqd xmm14, xmm14
				pcmpeqd xmm15, xmm15
			}
			CheckLocals!();

			asm (in loop, inout total, clobbers(callersaved)) { lea total, [total + loop + 1] }
			CheckLocals!();
		}
		Test.Assert(total == 6);
	}

	// Every register is an operand, and the outputs are a different permutation than the inputs
	[Test]
	static void TestAllRegisters()
	{
		int[14] input = ?;
		int[14] output = default;
		for (int i < 14)
			input[i] = GetValue(i);
		asm (in rax = input[0], in rbx = input[1], in rcx = input[2], in rdx = input[3], in rsi = input[4], in rdi = input[5], in r8 = input[6],
			in r9 = input[7], in r10 = input[8], in r11 = input[9], in r12 = input[10], in r13 = input[11], in r14 = input[12], in r15 = input[13],
			out rbx = output[0], out rcx = output[1], out rdx = output[2], out rsi = output[3], out rdi = output[4], out r8 = output[5], out r9 = output[6],
			out r10 = output[7], out r11 = output[8], out r12 = output[9], out r13 = output[10], out r14 = output[11], out r15 = output[12], out rax = output[13])
		{
			add rax, 1
			xchg rcx, rdx
			xchg rcx, rdx
		}
		int sum = 0;
		for (int i < 14)
			sum += output[i];
		Test.Assert(output[0] == 1001);
		Test.Assert(output[13] == 1001);
		Test.Assert(output[5] == 1006);
		Test.Assert(sum == 14 * 1000 + 13 * 14 / 2 + 1);

		// Swapped through the bindings alone
		int a = GetValue(1);
		int b = GetValue(2);
		asm (in rcx = a, in rdx = b, out rcx = b, out rdx = a) { nop }
		Test.Assert((a == 1002) && (b == 1001));
	}

	[NoInline]
	static int ChangeCalleeSaved(int value)
	{
		int result = 0;
		asm (in value, out result, clobbers(rbx, rsi, rdi, r12, r13, r14, r15, xmm6, xmm7, xmm8, xmm15))
		{
			xor ebx, ebx
			xor esi, esi
			xor edi, edi
			xor r12, r12
			xor r13, r13
			xor r14, r14
			xor r15, r15
			xorps xmm6, xmm6
			xorps xmm7, xmm7
			xorps xmm8, xmm8
			xorps xmm15, xmm15
			lea result, [value + 1]
		}
		return result;
	}

	// The same without changing anything in the text
	[NoInline]
	static int ChangeCalleeSavedStack(int value)
	{
		int result = value;
		asm (clobbers(rbx, rdi, r15, xmm9))
		{
			push result
			mov rbx, 5
			mov rdi, rbx
			mov r15, rbx
			movq xmm9, rbx
			pop rax
			inc rax
			mov result, rax
		}
		return result;
	}

	// The comparison results shouldn't be kept in the flags
	[Test]
	static void TestFlags()
	{
		int a = GetValue(1);
		int b = GetValue(2);

		mixin ChangeFlags(var value)
		{
			asm (inout value) { add value, 1 }
		}

		int count = 0;
		bool less = a < b;
		asm (in a) { cmp a, a }
		if (less)
			count++;
		if (!less)
			count += 100;

		mixin IsLess(int lhs, int rhs)
		{
			int temp = lhs;
			defer
			{
				ChangeFlags!(temp);
				count++;
			}
			lhs < rhs
		}

		{
			if (IsLess!(a, b))
				count++;
		}
		{
			if (!IsLess!(a, b))
				count += 100;
		}
		{
			if ((a != 5) && (IsLess!(a, b)) && (b != 5))
				count++;
		}
		{
			bool either = (IsLess!(b, a)) || (IsLess!(a, b));
			if (either)
				count++;
		}
		{
			int selected = IsLess!(b, a) ? 100 : 1;
			count += selected;
		}
		Test.Assert(count == 1 + 2 + 1 + 2 + 3 + 2);

		if ((IsLessAsm(a, b)) && (!IsLessAsm(b, a)))
			count = 0;
		Test.Assert(count == 0);
	}

	[Inline]
	static bool IsLessAsm(int lhs, int rhs)
	{
		bool result = lhs < rhs;
		int temp = lhs;
		asm (inout temp) { xor temp, temp }
		return result && (temp == 0);
	}

	[Test]
	static void TestLoop()
	{
		int32[5] values = .(3, 1, 4, 1, 5);
		int32 sum = 0;
		for (int pass < 10)
		{
			for (int32 value in ref values)
			{
				if (@value.Index == 3)
					continue;
				asm (in value, in eax = 2, inout sum, clobbers(rcx, rdx, rsi, rdi))
				{
					mov ecx, value
					xor edx, edx
					mul ecx
					add sum, eax
				}
				if (pass == 9)
					break;
			}
		}
		Test.Assert(sum == 9 * 2 * 13 + 6);

		// The iteration count comes from the block itself
		uint32 bits = 0b1011010;
		int count = 0;
		repeat
		{
			asm
			{
				mov eax, bits
				lea ecx, [eax - 1]
				and eax, ecx
				mov bits, eax
			}
			count++;
		}
		while (bits != 0);
		Test.Assert(count == 4);
	}

	[Test]
	static void TestDefer()
	{
		int value = GetValue(0);
		int order = 0;
		{
			defer
			{
				asm (in value, inout order)
				{
					imul order, order, 10
					add order, 1
					cmp value, 1002
					jne end
					add order, 1
				end:
				}
			}
			for (int i < 2)
			{
				defer:: { asm { inc value } }
				asm (inout order) { imul order, order, 10 }
			}
			order += 3;
		}
		Test.Assert((value == 1002) || (value == 1000));
		Test.Assert((order == 32) || (order == 31));
		Test.Assert(value == 1002);

		int scopedVal = 5;
		for (int i < 3)
		{
			defer:: AddAsm(ref scopedVal, 1);
			AddAsm(ref scopedVal, 10);
		}
		Test.Assert(scopedVal == 35);
	}

	static void AddAsm(ref int target, int amount)
	{
		asm (in amount) { lock add target, amount }
	}

	struct Bytes<TCount> where TCount : const int
	{
		public uint8[TCount] mValues;
	}

	[NoInline]
	static Bytes<TCount> MakeBytes<TCount>(int first) where TCount : const int
	{
		Bytes<TCount> result = ?;
		void* ptr = &result;
		asm (in rdi = ptr, in rcx = TCount, in rax = first)
		{
			cld
		next:
			stosb
			inc al
			loop next
		}
		return result;
	}

	[NoInline]
	static Bytes<TCount> MakeBytesDirect<TCount>(uint8 value) where TCount : const int
	{
		Bytes<TCount> result = default;
		asm (in value, clobbers(callersaved, rbx, rsi, rdi, r12, r13))
		{
			mov result.mValues[0], value
			mov result.mValues[1], 7
			add result.mValues[TCount - 1], 9
		}
		return result;
	}

	static void CheckBytes<TCount>() where TCount : const int
	{
		int before = GetValue(0);
		let bytes = MakeBytes<TCount>(3);
		for (int i < TCount)
			Test.Assert(bytes.mValues[i] == (uint8)(i + 3));

		let direct = MakeBytesDirect<TCount>(200);
		Test.Assert((direct.mValues[0] == 200) && (direct.mValues[1] == 7) && (direct.mValues[TCount - 1] == 9));
		Test.Assert(before == 1000);
	}

	// The storage of a returned struct can be combined with that of the caller
	[Test]
	static void TestStructReturn()
	{
		CheckBytes<3>();
		CheckBytes<4>();
		CheckBytes<8>();
		CheckBytes<12>();
		CheckBytes<16>();
		CheckBytes<100>();
	}

	// Nothing else in this method needs a stack frame
	[NoInline]
	static int GetStackMisalignment(int value, out int outPushed)
	{
		int misalignment = 0;
		int pushed = value;
		asm (out misalignment)
		{
			mov misalignment, rsp
			and misalignment, 15
			push pushed
			add pushed, 1
			push pushed
			pop pushed
			pop rax
			add pushed, rax
		}
		outPushed = pushed;
		return misalignment;
	}

	[Test]
	static void TestLeafStack()
	{
		int pushed = 0;
		Test.Assert(GetStackMisalignment(20, out pushed) == 0);
		Test.Assert(pushed == 41);
	}

	// A lot of variables that aren't locals, so that every one of them needs an address
	[NoInline]
	static void AddAll(ref int64 a, ref int64 b, ref int64 c, int64* d, Holder holder, int index)
	{
		asm (in value = index, clobbers(rax, r8, r9, r10, r11))
		{
			mov rax, value
			add a, rax
			add rax, a
			add b, rax
			add rax, b
			add c, rax
			add rax, c
			add *d, rax
			add holder.mValue, rax
			add d[1], 1
		}
	}

	[Test]
	static void TestIndirect()
	{
		int64 a = 1;
		int64 b = 2;
		int64 c = 3;
		int64[2] d = .(4, 10);
		let holder = scope Holder();
		holder.mValue = 5;
		AddAll(ref a, ref b, ref c, &d, holder, GetValue(-990));
		Test.Assert((a == 11) && (b == 23) && (c == 47));
		Test.Assert((d[0] == 95) && (d[1] == 11) && (holder.mValue == 96));
	}

	delegate int IntFunc(int value);

	[Test]
	static void TestNested()
	{
		int captured = GetValue(0);
		IntFunc outer = scope [&] (value) =>
			{
				IntFunc inner = scope [&] (value2) =>
					{
						asm (in value2, clobbers(callersaved)) { add captured, value2 }
						return captured;
					};
				int result = value;
				for (int i < 2)
				{
					int innerResult = inner(i + 1);
					asm (in innerResult, inout result, clobbers(rbx, rsi, rdi)) { add result, innerResult }
				}
				return result;
			};
		Test.Assert(outer(5) == 5 + 1001 + 1003);
		Test.Assert(captured == 1003);

		// Several copies of the same block in one method, that all have their own labels and registers
		int total = 0;
		for (int i < 5)
			total = AddInlined(AddInlined(total, i), AddInlined(i, 0));
		Test.Assert(total == 20);
	}

	[Inline]
	static int AddInlined(int a, int b)
	{
		int result = 0;
		asm (in a, in b, out result)
		{
			mov result, a
			test b, b
			jz done
			add result, b
		done:
		}
		return result;
	}
