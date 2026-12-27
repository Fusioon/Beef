class Program
{
	static int Test()
	{
		asm(in rcx=a,in b , out rax = result,inout p,clobbers( r10,r11 ))
		{
			mov   rax,rcx
			add rax , b // trailing comment
			add rax, qword ptr[p+rdx * 8+offsetof(Foo,mBar)]
			loopTop:
			dec rcx;jnz loopTop

			lock   xadd dword ptr [counter],eax
			mov rdx,gs:[0x30]
			/* block
			   comment */ nop
			// alone
			mov rax, [rcx-8]
			foo:bar: nop
			.byte 0x90,0x90
			_emit 0x90
			int 3
			and rax,(a+b)*2
			lea rax, [ - 8 + rcx ]
		end:
		}
		asm { nop }
		asm { mov eax,1;ret }
		asm
		{
		}
		asm () { cpuid }
		asm {}
		asm (
			in rcx = a,
			out rax = result
		)
		{
			mov eax, 5
			#if DEBUG
			nop
			#endif
		}
		if (a) asm { nop }
		Foo(
			a,
			b
		);
		if (a) {}
		int after=1; // x
		// y
		after++;
	}
}
