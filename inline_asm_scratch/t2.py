from base import *
def h(a,b=''): print(repr(a)[:110],'\n     ',repr(hover(w(a,b))))
A='''asm (in value, out r = local, in rcx = value, clobbers(rbx))
{
	mul rcx
	mov rax, value
	mov r, eax
	add local, 5
	push rdx
	pop rdx
loop:
	jne loop
	mov dword ptr [rsp - 8], r8d
	lock add [rax + value*8], r9
	movaps xmm0, xmm1
	lea rsi, foo.a
	cmp eax, Foo.cSize
}'''
def at(n,k=0,off=0,src=A):
    i=-1
    for _ in range(k+1): i=src.index(n,i+1)
    return src[:i+off]+'|'+src[i+off:]
for n,k,o in [('asm',0,1),('value',0,1),('r =',0,0),('rcx',0,1),('rbx',0,1),('mul',0,1),('rcx',1,1),('mov',0,1),('rax',0,1),('value',2,1),('eax',0,0),('local',1,1),('add',0,1),('push',0,1),('rdx',0,1),('loop',0,1),('loop',1,1),('jne',0,1),('rsp',0,1),('r8d',0,1),('add',1,1),('r9',0,1),('movaps',0,1),('xmm0',0,1),('xmm1',0,1),('lea',0,1),('a\n\tcmp',0,0),('foo.a',0,1),('cSize',0,1),('cmp',0,1)]:
    h(at(n,k,o))
for a in ['asm (clobbers(call|ersaved)) { call rax }','a|sm (clobbers(callersaved)) { call rax }','a|sm (in value) { inc value\n sub rsp, 8\n add rsp, 8 }','a|sm { mov eax, 1\n bogus eax\n}','a|sm { fld1\n fstp st(0) }','a|sm { cpuid }','a|sm { rep stosb }','a|sm { mov mField, 1 }','asm { rep mov|sb }','asm { sh|l rax, cl }','asm { i|n al, dx }','asm { cp|uid }','asm { ca|ll rax }','asm { ad|d rax, rbx }','asm { cmov|e rax, rbx }','asm { j|mp x }','asm { vpgather|dd xmm0, [rax+xmm1*4], xmm2 }','asm { pshufb| xmm0, xmm1 }','asm { imul| rax, rbx, 3 }','asm { xc|hg rax, rbx }','asm { bog|us rax }','asm { fad|d st(1), st(0) }','asm { fadd st(|1), st }','asm { mov| eax }','asm { vaddps| zmm0, zmm1, zmm2 }','asm { sa|l rax, 1 }','asm { set|z al }','asm { cmpxchg16|b [rax] }', 'asm { cmp|eqps xmm0, xmm1 }','asm { mov dword ptr lo|cal, 1 }','asm { mov eax, re|fVal }', 'asm { movs|d }','asm { movs|d xmm0, xmm1 }']: h(a)
t=time.time(); 
from collections import Counter
