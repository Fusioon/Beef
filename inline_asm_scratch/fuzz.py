import random,sys
random.seed(int(sys.argv[1])); NF=int(sys.argv[2])
GP=['rax','rcx','rdx','rbx','rsi','rdi','r8','r9','r10','r11','r12','r13','r14','r15']
XM=['xmm%d'%i for i in range(16)]
SZ={'int64':0,'int32':1,'int16':2}
SUB={'rax':['rax','eax','ax'],'rcx':['rcx','ecx','cx'],'rdx':['rdx','edx','dx'],'rbx':['rbx','ebx','bx'],'rsi':['rsi','esi','si'],'rdi':['rdi','edi','di']}
for i in range(8,16): SUB['r%d'%i]=['r%d'%i,'r%dd'%i,'r%dw'%i]
LIM={'int64':2**62,'int32':2**31-1,'int16':2**15-1,'double':2**50,'float':2**22}
ADD={'double':'addsd','float':'addss'}; MOV={'double':'movsd','float':'movss'}
class Bad(Exception): pass
out=[]
def gen(n):
    L=[]; V={}; T={}
    cnt=random.randint(3,13)
    ps=[]
    for i in range(cnt):
        t=random.choice(['int64','int64','int32','int16','double','float']); v='v%d'%i
        T[v]=t; V[v]=random.randint(-90,90)
        isp=i<6
        if isp: ps.append((v,t,V[v])); L.append(f'{t} {v} = p{v};')
        else: L.append(f'{t} {v} = Id<{t}>({V[v]});')
    def setv(v,x):
        if abs(x)>=LIM[T[v]]: raise Bad()
        V[v]=x
    def asm(ind,rep=1):
        ks=list(V); random.shuffle(ks)
        nb=random.randint(0,min(5,len(ks)))
        bound=ks[:nb]; mem=ks[nb:nb+random.randint(0,3)]
        clob=set(random.sample(GP,random.randint(0,6)))|set(random.sample(XM,random.randint(0,14-0 if False else 9)))
        if random.random()<.3: clob=set(random.sample(GP,random.randint(3,6)))
        b=[];ref={};kind={}
        used=set(clob)
        for v in bound:
            fl=T[v] in ADD
            k=random.choice(['in','inout','out']); kind[v]=k
            pool=[r for r in (XM if fl else GP) if r not in used]
            if random.random()<.4 and pool:
                r=random.choice(pool); used.add(r)
                nm=r if fl else SUB[r][SZ[T[v]]]
                b.append(f'{k} {nm} = {v}'); ref[v]=nm
            else: b.append(f'{k} {v}'); ref[v]=v
        for m in mem: ref[m]=m
        # memory to memory not possible; scratch reg needed
        ins=[]
        for c in sorted(clob):
            if c.startswith('x'): ins.append(f'pcmpeqd {c}, {c}')
            else: ins.append(f'mov {c}, -1')
        W={v:(None if kind[v]=='out' else V[v]) for v in bound}
        for m in mem: W[m]=V[m]
        for v in [v for v in bound if kind[v]=='out']:
            if T[v] in ADD:
                src=[u for u in bound+mem if T[u]==T[v] and W[u] is not None]
                if src: u=random.choice(src); ins.append(f'{MOV[T[v]]} {ref[v]}, {ref[u]}'); W[v]=W[u]
                else: ins.append(f'xorps {ref[v]}, {ref[v]}'); W[v]=0
            else:
                src=[u for u in bound+mem if T[u]==T[v] and W[u] is not None]
                if src and random.random()<.7: u=random.choice(src); ins.append(f'mov {ref[v]}, {ref[u]}'); W[v]=W[u]
                else: x=random.randint(-50,50); ins.append(f'mov {ref[v]}, {x}'); W[v]=x
        steps=[]
        for _ in range(random.randint(0,4)):
            c=[(a,u) for a in bound+mem for u in bound+mem if T[a]==T[u] and kind.get(a)!='in' and not (a in mem and (u in mem or T[a] in ADD))]
            if not c: break
            a,u=random.choice(c); ins.append(f'{ADD.get(T[a],"add")} {ref[a]}, {ref[u]}'); W[a]=W[a]+W[u]
            if abs(W[a])>=LIM[T[a]]: raise Bad()
        if not ins: ins=['nop']
        for v in bound+mem:
            if kind.get(v)!='in': setv(v,W[v])
        ca=''
        if clob: b.append('clobbers('+', '.join(sorted(clob))+')')
        # fixed inouts/ins that are unused give warnings only
        L.append(ind+(f'asm ({", ".join(b)})' if b else 'asm')); L.append(ind+'{')
        for i in ins: L.append(ind+'\t'+i)
        L.append(ind+'}')
    for _ in range(random.randint(2,7)):
        k=random.random()
        ks=list(V)
        if k<.6: asm('')
        elif k<.75:
            a=random.choice(ks); c=random.choice([u for u in ks if T[u]==T[a]])
            L.append(f'{a} = ({T[a]})({a} + {c});'); setv(a,V[a]+V[c])
        elif k<.9:
            a=random.choice(ks); c=random.choice([u for u in ks if T[u]==T[a]])
            t=V[a]<V[c]
            flag=f'f{len(L)}'; L.append(f'bool {flag} = {a} < {c};')
            asm('')
            L.append(f'if ({flag})'); L.append('{')
            if t: asm('\t')
            else:
                S=dict(V); asm('\t'); V.update(S)
            L.append('}')
        elif k<.94:
            iv=[u for u in ks if T[u] in ('int64','int32')]
            if not iv: continue
            a=random.choice(iv); d=random.choice([3,7,10])
            L.append(f'{a} = {a} / Id<{T[a]}>({d}) + ({T[a]})(Id<int32>(1) << Id<int32>({d}));'); q=abs(V[a])//d; setv(a,(q if V[a]>=0 else -q)+(1<<d))
        elif k<.98:
            L.append(f'for (int i{len(L)} < 3)'); L.append('{')
            a=random.choice(ks); c=random.choice(ks); n0=len(L)
            r=random.choice([g for g in GP]); r2=random.choice(XM)
            L.append(f'\tasm (clobbers({r}, {r2})) {{ mov {r}, -1; pcmpeqd {r2}, {r2} }}')
            L.append(f'\t{a} += ({T[a]})1;'); setv(a,V[a]+3)
            L.append('}')
        else:
            a=random.choice([u for u in ks]); L.append(f'{a} = Id<{T[a]}>({a});')
    for v in V: L.append(f'Check({n}, "{v}", (double){v}, {V[v]});')
    sig=', '.join(f'{t} p{v}' for v,t,_ in ps); args=', '.join(str(x) for _,_,x in ps)
    return sig,args,L
fs=[]
while len(fs)<NF:
    try: fs.append(gen(len(fs)))
    except Bad: pass
o=['using System;','namespace Fuzz;','class F','{','\t[NoInline] static T Id<T>(T v) => v;',
'\tstatic void Check(int fn, StringView name, double got, double want) { if (got != want) { Console.WriteLine($"FUZZ {fn} {name} got {got} want {want}"); Test.Assert(false); } }']
for i,(s,a,L) in enumerate(fs):
    o+=[f'\t[NoInline] static void Fn{i}({s})','\t{']+['\t\t'+l for l in L]+['\t}']
# caller keeps values as well
o+=['\t[Test]','\tstatic void Run()','\t{','\t\tint a = Id<int>(11), b = Id<int>(22), c = Id<int>(33), d = Id<int>(44), e = Id<int>(55); double x = Id<double>(1.5), y = Id<double>(2.5);']
for i,(s,a,L) in enumerate(fs):
    o+=[f'\t\tFn{i}({a});']
    if i%10==0: o+=[f'\t\tCheck(-{i}, "caller", (a + b * 2 + c * 3 + d * 4 + e * 5) + x + y * 2, {11+44+99+176+275+1.5+5});']
o+=['\t}','}']
open(sys.argv[3],'w').write('\n'.join(o))
