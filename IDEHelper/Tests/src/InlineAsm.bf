#pragma warning disable 168

using System;
using System.Collections;

// Nobody has run this on x64 platforms other than Windows yet, so it needs a config that defines BF_TEST_INLINE_ASM there
#if BF_MACHINE_X64 && (BF_PLATFORM_WINDOWS || BF_TEST_INLINE_ASM)

namespace Tests;

class InlineAsm
{
	enum Flags : int32
	{
		None = 0,
		A = 0x10,
		B = 0x20
	}

	[CRepr]
	struct Item
	{
		public int32 mFirst;
		public int32 mSecond;
		public int64 mThird;
	}

	[Align(64)]
	struct Aligned
	{
		public int[8] mValues;
	}

	class Holder
	{
		public int64 mPadding;
		public int64 mValue;
	}

	const int cConst = 40;

	// The optimizer doesn't know the values of these
	static int sSeed = 1000;
	static int32 sStatic32 = 5;
	static int64[4] sArray = .(10, 20, 30, 40);
	static float sFloat = 1.5f;

	[NoInline]
	static int GetValue(int offset) => sSeed + offset;

	[Test]
	static void TestFixed()
	{
		int a = GetValue(1);
		int b = GetValue(2);
		int result = 0;
		asm (in rcx = a, in rdx = b, out rax = result)
		{
			mov rax, rcx
			sub rax, rdx
		}
		Test.Assert(result == -1);

		int32 a32 = (.)a;
		uint8 low = 0;
		int16 word = 0;
		asm (in eax = a32, out al = low, out cx = word)
		{
			mov cx, ax
			add al, 3
		}
		Test.Assert(low == (uint8)(1001 + 3));
		Test.Assert(word == 1001);

		// The constants get the size of the register
		int32 sum = 0;
		asm (in ecx = 5, in edx = -7, out eax = sum)
		{
			lea eax, [ecx + edx]
		}
		Test.Assert(sum == -2);

		int value = a;
		asm (inout rbx = value)
		{
			inc rbx
		}
		Test.Assert(value == a + 1);

		// The old value goes in and the new value comes out somewhere else
		int next = 0;
		asm (in rsi = a, out rsi = next) { add rsi, 5 }
		Test.Assert((a == 1001) && (next == 1006));
	}

	[Test]
	static void TestClass()
	{
		int a = GetValue(1);
		int b = GetValue(2);
		int result = 0;
		int accum = 5;
		asm (in a, in other = b, out result, inout accum)
		{
			mov result, 100 // Must not share a register with an input
			add result, a
			add result, other
			add accum, a
		}
		Test.Assert(result == 100 + 1001 + 1002);
		Test.Assert(accum == 5 + 1001);
		Test.Assert(a == 1001);

		// The same value in multiple registers, where one of them changes
		int same = a;
		asm (in a, in copy = a, inout same)
		{
			shl same, 1
			add same, a
			sub same, copy
		}
		Test.Assert(same == 2002);

		// Outputs to something that isn't a local
		let holder = scope Holder();
		int[3] arr = .(1, 2, 3);
		int idx = GetValue(-998);
		asm (out x = holder.mValue, inout y = arr[idx])
		{
			mov x, 77
			neg y
		}
		Test.Assert(holder.mValue == 77);
		Test.Assert((arr[0] == 1) && (arr[1] == 2) && (arr[2] == -3));
	}

	[Test]
	static void TestSizes()
	{
		uint8 v8 = (.)GetValue(0);
		uint16 v16 = (.)GetValue(0);
		uint32 v32 = (.)GetValue(0);
		uint64 v64 = (.)GetValue(0);
		uint32 out8 = 0;
		uint32 out16 = 0;
		uint64 out32 = 0;
		asm (in v8, in v16, in v32, in v64, out out8, out out16, out out32)
		{
			movzx out8, v8
			movzx out16, v16
			mov out32, v64
			add v8, 1
			add v16, 1
			add v32, 1
			add v64, 1
		}
		Test.Assert(out8 == (uint8)1000);
		Test.Assert(out16 == 1000);
		Test.Assert(out32 == 1000);
		// The registers were changed, but these weren't
		Test.Assert((v8 == (uint8)1000) && (v16 == 1000) && (v32 == 1000) && (v64 == 1000));

		bool isLess = false;
		char8 c = 'a';
		Flags flags = .A;
		asm (in v32, out isLess, inout c, inout flags)
		{
			cmp v32, 2000
			setl isLess
			sub c, 'a' - 'A'
			or flags, Flags.B
		}
		Test.Assert(isLess);
		Test.Assert(c == 'A');
		Test.Assert(flags == (.A | .B));

		// Prevents the use of registers that need a REX prefix
		uint8 high = 0;
		asm (in v16, out high)
		{
			mov ax, v16
			mov high, ah
		}
		Test.Assert(high == 1000 >> 8);
	}

	[Test]
	static void TestFloat()
	{
		float f = sFloat;
		double d = sFloat;
		float fOut = 0;
		double dOut = 0;
		asm (in f, in d, out fOut, out dOut)
		{
			movaps fOut, f
			addss fOut, f
			movapd dOut, d
			mulsd dOut, d
		}
		Test.Assert(fOut == 3.0f);
		Test.Assert(dOut == 2.25);

		asm (in xmm3 = f, in xmm4 = d, out xmm5 = fOut, inout xmm6 = dOut)
		{
			cvtsd2ss xmm5, xmm4
			subss xmm5, xmm3
			addsd xmm6, xmm4
		}
		Test.Assert(fOut == 0.0f);
		Test.Assert(dOut == 3.75);

		int32 bits = 0;
		asm (in f, out bits) { movd bits, f }
		Test.Assert(bits == 0x3FC00000);

		// x87, through memory
		double x87Result = 0;
		asm
		{
			fld f
			fld d
			faddp st(1), st
			fstp x87Result
		}
		Test.Assert(x87Result == 3.0);
		Test.Assert((f == 1.5f) && (d == 1.5));
	}

	[Test]
	static void TestMemory()
	{
		int32 counter = (.)GetValue(0);
		int32 copy;
		asm
		{
			mov eax, counter
			mov copy, eax
			add counter, 5
			inc [counter]
		}
		Test.Assert(copy == 1000);
		Test.Assert(counter == 1006);

		// The size of the instruction can be different
		uint32 parts = 0xAABBCCDD;
		uint8 lowPart = 0;
		asm
		{
			mov al, byte ptr parts
			mov lowPart, al
			mov word ptr [parts], 0x1122
		}
		Test.Assert(lowPart == 0xDD);
		Test.Assert(parts == 0xAABB1122);

		sStatic32 = 5;
		asm
		{
			mov eax, sStatic32
			imul eax, eax, 3
			mov sStatic32, eax
		}
		Test.Assert(sStatic32 == 15);

		Item item = .() { mFirst = 1, mSecond = 2, mThird = 3 };
		asm
		{
			mov eax, item.mSecond
			add item.mFirst, eax
			mov item.mThird, 50
		}
		Test.Assert((item.mFirst == 3) && (item.mSecond == 2) && (item.mThird == 50));

		// A read-only local doesn't need to have an address of its own
		let readOnly = GetValue(3);
		int result = 0;
		asm
		{
			mov rax, readOnly
			add rax, readOnly
			mov result, rax
		}
		Test.Assert(result == 2006);

		// The parentheses make this a Beef variable
		int64 rcx = GetValue(4);
		asm
		{
			mov rcx, 7
			add rcx, (rcx)
			mov (rcx), rcx
		}
		Test.Assert(rcx == 1011);

		Test.Assert(AddArgs(3, .() { mFirst = 10, mSecond = 20, mThird = 30 }) == 33);
	}

	[NoInline]
	static int64 AddArgs(int64 a, Item item)
	{
		int64 result = 0;
		asm
		{
			mov rax, a
			add rax, item.mThird
			mov result, rax
		}
		return result;
	}

	[Test]
	static void TestAddress()
	{
		int64* p = &sArray;
		int idx = GetValue(-999);
		int64 a = 0;
		int64 b = 0;
		int32 idx32 = 0;
		asm (in p, in idx, out a, out b)
		{
			mov a, [p + idx*8 + 16]
			mov b, qword ptr [p + 8*idx - 8]
			add qword ptr [p + sizeof(int64)*3], 2
		}
		Test.Assert(a == 40);
		Test.Assert(b == 10);
		Test.Assert(sArray[3] == 42);
		sArray[3] = 40;

		Item[2] items = .(.() { mFirst = 1, mSecond = 2, mThird = 3 }, .() { mFirst = 4, mSecond = 5, mThird = 6 });
		Item* itemPtr = &items;
		int32 second = 0;
		int64 third = 0;
		asm (in itemPtr, out second, out third)
		{
			mov second, [itemPtr + sizeof(Item) + offsetof(Item, mSecond)]
			mov third, [itemPtr + offsetof(Item, mThird)]
		}
		Test.Assert(second == 5);
		Test.Assert(third == 3);

		// Through the address of a local
		int64 viaLea = 1;
		asm
		{
			lea rax, viaLea
			mov qword ptr [rax], 99
		}
		Test.Assert(viaLea == 99);
	}

	[Test]
	static void TestConstants()
	{
		const int cLocal = 3;
		int a = 0;
		int b = 0;
		int c = 0;
		asm (out a, out b, out c)
		{
			mov a, cConst + 2
			mov b, sizeof(Item)
			imul b, b, cLocal
			mov c, Flags.B
			add c, offsetof(Item, mThird)
			sub c, -1
			add c, true
		}
		Test.Assert(a == 42);
		Test.Assert(b == sizeof(Item) * 3);
		Test.Assert(c == 0x20 + 8 + 1 + 1);
	}

	[Test]
	static void TestLabels()
	{
		int count = GetValue(-990);
		int sum = 0;
		asm (in count, inout sum)
		{
			test count, count
			jz end
		next:
			add sum, count
			dec count
			jnz next
		end:
		}
		Test.Assert(sum == 55);
		Test.Assert(count == 10);

		// Same names as in the other block
		asm (in ecx = 4, inout sum)
		{
			jmp next
		skipped: add sum, 1000
		next: add sum, 1
			loop next
		end: nop
		}
		Test.Assert(sum == 59);

		int total = 0;
		for (int i < 4)
			total += CountBits(i);
		Test.Assert(total == 4);
	}

	[Inline]
	static int CountBits(int value)
	{
		int result = 0;
		asm (in value, out result)
		{
			xor result, result
		next:
			test value, value
			jz done
			lea rax, [value - 1]
			and value, rax
			inc result
			jmp next
		done:
		}
		return result;
	}

	static T Double<T>(T value) where T : var
	{
		T result = value;
		asm (inout result, in value)
		{
			test value, value
			jz done
			add result, value
		done:
		}
		return result;
	}

	static int SizeOf<T>()
	{
		int result = 0;
		asm (out result) { mov result, sizeof(T) }
		return result;
	}

	static mixin AddTo(int target, int amount)
	{
		int added = target;
		asm (inout added, in amount)
		{
			cmp amount, 0
			je done
			add added, amount
		done:
		}
		added
	}

	[Test]
	static void TestGenericAndMixin()
	{
		Test.Assert(Double<int32>(21) == 42);
		Test.Assert(Double<int64>(0x1'0000'0000) == 0x2'0000'0000);
		Test.Assert(Double<uint8>(200) == 144);
		Test.Assert(SizeOf<int32>() == 4);
		Test.Assert(SizeOf<Item>() == 16);

		int value = GetValue(0);
		int first = AddTo!(value, 5);
		int second = AddTo!(first, 0);
		Test.Assert(first == 1005);
		Test.Assert(second == 1005);
	}

	[Test]
	static void TestLambda()
	{
		int captured = GetValue(0);
		int written = 0;
		delegate int(int) func = scope [&] (value) =>
			{
				int result = value;
				asm
				{
					mov rax, captured
					mov written, rax
					add result, rax
				}
				return result;
			};
		Test.Assert(func(1) == 1001);
		Test.Assert(written == 1000);
	}

	// Many values that are live across the block, so that they would end up in the registers which the instructions change
	[Test]
	static void TestImplicitClobbers()
	{
		int a = GetValue(1);
		int b = GetValue(2);
		int c = GetValue(3);
		int d = GetValue(4);
		int e = GetValue(5);
		int f = GetValue(6);

		int low = 0;
		int high = 0;
		asm (in rax = a, in b, out rax = low, out rdx = high) { mul b }
		Test.Assert((low == 1001 * 1002) && (high == 0));

		int quotient = 0;
		int remainder = 0;
		asm (in value = low, in c, out quotient, out remainder)
		{
			mov rax, value
			cqo
			idiv c
			mov quotient, rax
			mov remainder, rdx
		}
		Test.Assert(quotient == (1001 * 1002) / 1003);
		Test.Assert(remainder == (1001 * 1002) % 1003);

		int32 maxLeaf = 0;
		asm (out maxLeaf)
		{
			xor eax, eax
			xor ecx, ecx
			cpuid
			mov maxLeaf, eax
		}
		Test.Assert(maxLeaf > 0);

		uint8[8] src = .(1, 2, 3, 4, 5, 6, 7, 8);
		uint8[8] dest = default;
		asm (in rsi = &src, in rdi = &dest, in rcx = 8)
		{
			cld
			rep movsb
		}
		Test.Assert(dest == src);

		Test.Assert((a == 1001) && (b == 1002) && (c == 1003) && (d == 1004) && (e == 1005) && (f == 1006));

		double keep = a;
		asm
		{
			xorps xmm0, xmm0
			xorps xmm1, xmm1
			xorps xmm6, xmm6
			xorps xmm7, xmm7
			xor ebx, ebx
			xor r12d, r12d
		}
		Test.Assert((keep == 1001) && (a + b + c + d + e + f == 6021));
	}

	[Test]
	static void TestStack()
	{
		int local = GetValue(1);
		int other = GetValue(2);
		int result = 0;
		asm
		{
			push rbx
			mov rbx, local
			push rbx
			sub rsp, 32
			mov [rsp + 8], rbx
			mov other, rbx
			add local, 1
			mov rax, [rsp + 8]
			add rsp, 32
			pop rcx
			add rax, rcx
			mov result, rax
			pop rbx
		}
		Test.Assert(local == 1002);
		Test.Assert(other == 1001);
		Test.Assert(result == 2002);

		{
			int value = GetValue(3);
			int popped = 0;
			asm
			{
				push value
				inc value
				pop popped
			}
			Test.Assert((value == 1004) && (popped == 1003));
		}
	}

	[Test]
	static void TestModifiedInput()
	{
		int a = GetValue(1);
		int b = GetValue(2);
		int result = 0;
		asm (in rcx = a, in b, out result)
		{
			add rcx, b
			imul b, rcx, 2
			mov result, b
		}
		Test.Assert(result == 4006);
		Test.Assert(a == 1001);
		Test.Assert(b == 1002);

		asm (in rcx = a, in b, out result)
		{
			shr rcx, 1
			mov result, rcx
			xor b, b
		}
		Test.Assert(result == 500);
		Test.Assert((a == 1001) && (b == 1002));
	}

	// The combination of an over-aligned local and a dynamically-sized one makes the compiler address its locals through rbx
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

	// Listing registers is also possible when everything can be inferred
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
			add rax, 100
			add rbx, 101
			add rcx, 102
			add rdx, 103
			add rsi, 104
			add rdi, 105
			add r8, 106
			add r9, 107
			add r10, 108
			add r11, 109
			add r12, 110
			add r13, 111
			add r14, 112
			add r15, 113
		}
		for (int i < 14)
		{
			Test.Assert(input[i] == 1000 + i);
			Test.Assert(output[i] == 1100 + ((i + 1) % 14) * 2);
		}

		// Swapped through the bindings alone
		int a = GetValue(1);
		int b = GetValue(2);
		asm (in rcx = a, in rdx = b, out rcx = b, out rdx = a)
		{
			inc rcx
			inc rdx
		}
		Test.Assert((a == 1003) && (b == 1002));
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
		int32[4] values = .(3, 1, 4, 5);
		int32 sum = 0;
		for (int pass < 10)
		{
			for (int32 value in values)
			{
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
					cmp value, 1002
					jne end
					add order, 2
				end:
				}
			}
			for (int i < 2)
			{
				defer { asm { inc value } }
				asm (inout order) { add order, 1 }
			}
			Test.Assert((value == 1002) && (order == 2));
		}
		Test.Assert(order == 22);

		int scopedVal = 5;
		{
			for (int i < 3)
			{
				defer AddAsm(ref scopedVal, 1);
				AddAsm(ref scopedVal, 10);
			}
			defer AddAsm(ref scopedVal, 100);
			Test.Assert(scopedVal == 38);
		}
		Test.Assert(scopedVal == 138);
	}

	static void AddAsm(ref int target, int amount)
	{
		asm (in amount) { lock add target, amount }
	}

	[CRepr]
	struct Padded<T>
	{
		public uint8 mFirst;
		public T mPadding;
		public uint8 mLast;
	}

	[NoInline]
	static T FillStruct<T>(int first)
	{
		T result = ?;
		asm (in rdi = &result, in rcx = sizeof(T), in rax = first)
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
	static Padded<T> SetPadded<T>(uint8 value)
	{
		Padded<T> result = default;
		asm (in value, clobbers(callersaved, rbx, rsi, rdi, r12, r13))
		{
			mov result.mFirst, value
			add result.mLast, 9
		}
		return result;
	}

	static void CheckPadded<T>()
	{
		int before = GetValue(0);
		var filled = FillStruct<Padded<T>>(3);
		for (int i < sizeof(Padded<T>))
			Test.Assert(((uint8*)&filled)[i] == (uint8)(i + 3));

		let padded = SetPadded<T>(200);
		Test.Assert((padded.mFirst == 200) && (padded.mLast == 9));
		Test.Assert(before == 1000);
	}

	// The storage of a returned struct can be combined with that of the caller
	[Test]
	static void TestStructReturn()
	{
		CheckPadded<uint8>();
		CheckPadded<uint8[2]>();
		CheckPadded<uint8[6]>();
		CheckPadded<uint8[10]>();
		CheckPadded<uint8[14]>();
		CheckPadded<uint8[98]>();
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

	struct ThisFields
	{
		public int mA;
		public int mB;

		// 'this' isn't in memory here
		[NoInline]
		public int Sum()
		{
			int result = 0;
			asm (out result)
			{
				mov result, mA
				add result, mB
				add result, mA
			}
			return result;
		}

		[NoInline]
		public void Change() mut
		{
			asm (clobbers(rax))
			{
				mov rax, mB
				add mA, rax
				add mB, 1
			}
		}
	}

	[Test]
	static void TestThisFields()
	{
		ThisFields value;
		value.mA = GetValue(-990);
		value.mB = GetValue(-999);
		value.Change();
		Test.Assert((value.mA == 11) && (value.mB == 2));
		Test.Assert(value.Sum() == 24);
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

#if BF_PLATFORM_WINDOWS
	[NoInline]
	static int CallTarget(int a, int b)
	{
		// Needs an aligned stack
		String str = scope .();
		str.AppendF("{} {}", a, (double)b);
		Test.Assert(str == "1001 1002");
		return a * 10 + b;
	}

	[Test]
	static void TestCall()
	{
		int a = GetValue(1);
		int b = GetValue(2);
		int c = GetValue(3);
		int result = 0;
		function int(int, int) func = => CallTarget;
		asm (in rcx = a, in rdx = b, in func, out rax = result, clobbers(rcx, rdx, r8, r9, r10, r11, xmm0, xmm1, xmm2, xmm3, xmm4, xmm5))
		{
			sub rsp, 32
			call func
			add rsp, 32
		}
		Test.Assert(result == 11012);

		// Through memory
		asm (in rcx = a, in rdx = b, clobbers(rax, r8, r9, r10, r11, xmm0, xmm1, xmm2, xmm3, xmm4, xmm5))
		{
			sub rsp, 32
			call func
			add rsp, 32
			mov result, rax
			inc c
		}
		Test.Assert(result == 11012);
		Test.Assert((a == 1001) && (b == 1002) && (c == 1004));
	}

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

	// Calls a method while there's something in every register that it has to preserve
	static bool KeepsCalleeSaved(function int(int) func, int value, int expected)
	{
		int result = 0;
		int errors = 0;
		asm (in rcx = value, in rax = func, out rax = result, out rcx = errors, clobbers(callersaved, rbx, rsi, rdi, r12, r13, r14, r15,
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
#endif
}

#endif
