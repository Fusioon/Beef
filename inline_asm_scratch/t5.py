from base import *
B='''asm (in value, out r = local, in rcx = ptrVal, clobbers(rbx, callersaved))
			{
			loop1:
				lock add dword ptr gs:[r9 + value*4], 1
				mov r, eax
				fadd st(1), st
				add refVal, Foo.cSize
				mov foo.a, eax
				.byte 1
				and eax, (local)
				jne loop1
				in al, dx
			}'''
c=colours(w(B)); i=[x[0] for x in c].index('asm'); print(' '.join('%s:%s'%x for x in c[i-8:i+52]))
