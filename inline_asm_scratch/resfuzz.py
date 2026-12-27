import sys, os
mode,seed,start=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]) if len(sys.argv)>3 else 0
from res import *
HEAD='''using System;
namespace P;
[CRepr] struct It { public int32 mA; public int32 mB; public int64 mC; }
class Program
{
	public int64 mField; public static int32 sStat = 3; const int cK = 40; public int64 Prop { get; set; }
	[ThreadStatic] static int sTls;
'''
CASES=['''	public void Inst(int64 a, int64 b, It* it, ref int32 rr)
	{
		int64 res; int64 mv = 0; It loc = default; float f = 1; double d = 2;
		%s
		mField = res + mv;
	}
''','''	public static T Gen<T>(T a, T b) where T : operator T + T, struct
	{
		T res = default; int64 mv = 0; It loc = default; It* it = &loc; float f = 1; double d = 2; int32 rr = 4;
		%s
		return res;
	}
	public static void UseGen() { Gen<int64>(1, 2); Gen<int32>(1, 2); Gen<float>(1, 2); }
''','''	public static mixin Mix(var a, var b)
	{
		int64 res; int64 mv = 0; It loc = default; It* it = &loc; float f = 1; double d = 2; int32 rr = 4;
		%s
		res + mv
	}
	public static void UseMix() { int64 q = Mix!(3, 4); delegate int64(int64 a, int64 b) dlg = scope (a, b) => { int64 res; int64 mv = 0; It loc = default; It* it = &loc; float f = 1; double d = 2; int32 rr = 4;
		%s
		return res; }; }
''']
ASMS=['''asm (in rcx = a, in y = b, out res, out rax = mv)
		{
		again:
			mov res, rcx
			add res, y
			mov rax, qword ptr [rcx + y * 8 + cK]
			add rax, loc.mC
			sub rcx, (sizeof(int32))
			jnz again
		}''','''asm (in p = it, inout mv, out res, clobbers(rbx, memory, callersaved))
		{
			mov res, [p + 8] /* c */
			push rbx; xor ebx, ebx
			mov ebx, (offsetof(It, mB))
			add mv, rbx // trail
			pop rbx
			lock add dword ptr sStat, 1
			lea rcx, loc.mC
			mov eax, sTls
		}''','''asm (in f, in xmm1 = d, out reg res) clobbers(rax) { cvttss2si res, f; cvttsd2si rax, xmm1; add res, rax }''',
'''asm { nop; call 5; ret; add foo, mField; mov rax, a.b.c; mov Prop, 5; movd xmm0, (a, b); x: jmp x; jmp [rax] }''',
'''asm (in rsi = it, in rcx = 4, out rdi = mv, out res) { cld; rep movsb; mov res, fs:[0]; .byte 1, 2; cpuid; xor res, res; mov [it.mA], eax; mov eax, rr; vmovups zmm0{k1}, zmm1 }''']
if os.environ.get('NOASM'):
    ASMS=['res = a + (.)mv; { mv += loc.mC; it.mA = (int32)(5 * 8 + cK); } if (mv > 3) { mv--; mv = loc.mC; }','do { let q = f + d; mv = (.)q; if (rr > 3) break; it.mB += (int32)(q * 4); } while (mv < 3); asm = 3;']
def make(c,a): 
    s=CASES[c].replace('%s',ASMS[a]); return HEAD+s+'\tpublic static void Main() { }\n}\n'
rnd=random.Random(seed)
TOK=['asm ','(',')','{','}','in ','out ','inout ','clobbers(','callersaved',',','=',';','\n','[',']',':','rax','rbx','xmm0','mv','res','mov ','push ','call ','ret','it.','loc.','loc.mC','*','+','-','8','0x','"','\'','/*','//','a','@','#if X\n','#endif\n','qword ptr ','.','..','<','>','\\','$','$0','lock ','rep ','T','this','null','(int32)','((','))','\u00e9','\0' ]
setmain(make(0,0))
n=0
def go(src,kind,cur_):
    global n
    n+=1
    if n<=start: return
    open('res_last_%s_%d.txt'%(mode,seed),'w',encoding='utf8',newline='').write(repr((n,kind,cur_))+'\n'+src)
    if (mode=='mut') and (kind>=5): resolveall()
    t=time.time(); r=classify(src,kind,min(max(cur_,0),len(src.encode()))); dt=time.time()-t
    if dt>1: print('SLOW',n,dt,flush=True)
    return r
def rng(src):
    a=src.index('asm'); return a-2, src.rindex('public static void Main')-3
if mode=='cursor':
    for c in range(3):
        for a in range(len(ASMS)):
            src=make(c,a); lo,hi=rng(src); 
            for i in range(lo,hi):
                for k in ((3,5,6,7,8,14) if i%3==seed%3 else (3,)): go(src,k,i)
            for k in (1,2,9,10,11): go(src,k,lo+40)
elif mode=='trunc':
    for c in range(3):
        for a in range(len(ASMS)):
            src=make(c,a); lo,hi=rng(src)
            for i in range(lo,hi):
                tail=src[hi:]
                go(src[:i],3,i); go(src[:i]+'\n\t\t}\n\t}\n'+tail,3,i); go(src[:i]+'.',3,i+1)
                if i%5==seed%5: go(src[:i],1,0); go(src[:i]+tail,1,0)
else:
    while n<int(sys.argv[4]):
        src=make(rnd.randrange(3),rnd.randrange(len(ASMS))); lo,hi=rng(src) if 'NOASM' not in os.environ else (src.index('rr'),src.rindex('public static void Main')-3); cu=lo
        if 'NOASM' not in os.environ:
            hi=src.index('\n\t\t}',lo)+3 if '\n\t\t}' in src[lo:] else hi
            q=[src.find(x,lo) for x in ('mField = res','return res','\t\tres + mv')]; hi=min(x for x in q if x>0)-1
        for _ in range(rnd.randint(1,5)):
            i=rnd.randrange(lo,hi); hi=min(hi,len(src)); i=min(i,hi); op=rnd.random()
            if op<.5: t=rnd.choice(TOK); src=src[:i]+t+src[i:]; cu=i+len(t)
            elif op<.8: src=src[:i]+src[min(hi,i+rnd.randint(1,12)):]; cu=i
            else:
                j=rnd.randrange(lo,hi); src=src[:i]+src[j:j+rnd.randint(1,25)]+src[i:]; cu=i
        k=rnd.choice((3,3,3,1,2,5,6,7,8,9,10,11,14)); go(src.replace('\0','' if rnd.random()<.9 else '\1'),k,len(src[:cu].encode()))
print('done',mode,seed,n)
