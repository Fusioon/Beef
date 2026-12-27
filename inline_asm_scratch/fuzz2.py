import sys,random,re,difflib
sys.path.insert(0,r'C:\Users\USERNAME\AppData\Local\Temp\claude\s\380795802415\scratchpad')
from fmt import run
nz=lambda s:''.join(s.split())
body=['mov rax, rcx\n','add rax, b\n','lea rax, [p + rdx*8 - 4]\n','loopTop:\n','dec rcx; jnz loopTop\n','lock xadd dword ptr [counter], eax\n','mov rdx, gs:[0x30]\n']
csrc='class P\n{\n\tstatic void T()\n\t{\n\t\tif (a)\n\t\t{\n\t\t\tFoo(a, b[3 + 4], c);\n\t\t\tx = y * (3 + z); w++;\n\t\t\tint q = r[4];\n\t\t}\n\t\tint after = 1;\n\t}\n}\n'
asrc='class P\n{\n\tstatic void T()\n\t{\n\t\tasm (in rcx = a, out b, clobbers(r10))\n\t\t{\n\t\t\t'+'\t\t\t'.join(body)+'\t\t}\n\t\tint after = 1;\n\t}\n}\n'
random.seed(2); seen={}
for name,src in (('plain',csrc),('asm',asrc)):
    toks=re.findall(r'\s+|\w+|.',src); lo=next(i for i,t in enumerate(toks) if t in('if','asm')); hi=max(i for i,t in enumerate(toks) if t=='int')
    st=[0,0,0,0]; ex=[]
    for k in range(2000):
        l=list(toks); i=random.randrange(lo,hi); r=random.random()
        if r<.6: del l[i]
        else: l.insert(i,random.choice(['[',']','(',')',',',';',':','+','*','ptr ','qword ','=','.','\n','5 ','foo ']))
        s=''.join(l); e,o=run(s); c=nz(o)!=nz(s)
        st[(2 if e else 0)+c]+=1
        if c: ex.append((not e,s,o,e))
    print(name,'noerr ok/changed',st[:2],'err ok/changed',st[2:])
    if name=='asm':
        seen=set()
        for ne,s,o,e in sorted(ex,key=lambda x:-x[0]):
            sm=difflib.SequenceMatcher(None,nz(s),nz(o),False); d=tuple((op,nz(s)[max(0,a-12):b+6],nz(o)[max(0,c-12):d2+6]) for op,a,b,c,d2 in sm.get_opcodes() if op!='equal')
            if d in seen: continue
            seen.add(d); 
            if len(seen)<25: print(ne,d,e[:1])
