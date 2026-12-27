from base import *
def body(s): return w(s)
def rn(src,**k):
    r=rename(src,**k); 
    if r is None: print('   -> none'); return
    s=src.replace('|',''); refs,sel=r
    print('   sel=%r'%sel,[(s[:a].count('\n')+1,a-s.rfind('\n',0,a)-1,t) if isinstance(a,int) else (a,t) for a,t in refs])
B='''asm (in value, out r = local, in ptr2 = ptrVal, inout self2 = small)
			{
			loop1:
				mov eax, [ptr2 + value*4]
				mov r, eax
				inc self2
				add refVal, Foo.cSize
				mov eax, offsetof(Foo, b)
				mov foo.a, eax
				mov eax, sCount
				jne loop1
				jmp done
			done:
			}
			asm (in r = local)
			{
			loop1:
				mov eax, r
				jmp loop1
			}'''
def at(n,k=0,off=0,src=B):
    i=-1
    for _ in range(k+1): i=src.index(n,i+1)
    return src[:i+off]+'|'+src[i+off:]
for n,k,o in [('value',0,1),('value',1,1),('r =',0,0),('mov r,',0,4),('ptr2',0,1),('ptr2',1,2),('ptrVal',0,1),('self2',1,1),('loop1',0,1),('loop1',1,1),('done',0,1),('done',1,1),('refVal',0,2),('cSize',0,1),('foo.a',0,0),('foo.a',0,4),('Foo, b',0,5),('sCount',0,1),('r = local',1,0),(', r\n',0,2),('loop1',2,1),('loop1',3,1),('mov',0,1),('eax',0,1)]:
    src=w(at(n,k,o)); g=goto(src); s=src.replace('|','')
    print(n,k,'goto',(s[:g].count('\n')+1,g-s.rfind('\n',0,g)-1,s[g:g+8]) if isinstance(g,int) else g); rn(src)
print('from outside: value decl'); src=w(B); i=src.index('int64 value'); rn(src[:i+6]+'|'+src[i+6:])
print('field sCount decl'); i=src.index('sCount;'); rn(src[:i]+'|'+src[i:])
print('const cSize'); i=src.index('cSize'); rn(src[:i]+'|'+src[i:])
print('field b'); i=src.index('int64 b'); rn(src[:i+6]+'|'+src[i+6:])
# lambda and local function
L='''function void() f = () => { asm { x1: jmp x1 } };
			delegate void() d = scope () => { asm (in value) { x2: mov rax, value
 jmp x2 } };
			void Loc() { int64 q = 1; asm (in q, in z = q) { mov rax, q
 mov rbx, z } }'''
for n,k,o in [('x1',0,1),('x1',1,1),('x2',1,1),('value',1,1),('q)',0,0),('q\n',0,0),('z =',0,0),('z }',0,0)]:
    print('L',n,k,goto(w(at(n,k,o,L)))); rn(w(at(n,k,o,L)))
i=0
print(colours(w(B))[60:])
