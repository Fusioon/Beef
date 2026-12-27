import ctypes as C, os, sys
d=r'E:\BeefLSP\Beef\IDE\dist'; os.add_dll_directory(d); h=C.CDLL(d+r'\IDEHelper64_d.dll')
P=C.c_void_p
for n in ['BfSystem_Create','BfSystem_CreateProject','BfSystem_CreateParser','BfSystem_CreatePassInstance']: getattr(h,n).restype=P
h.BfParser_Format.restype=C.c_char_p; h.BfPassInstance_PopOutString.restype=C.c_char_p
sys_=P(h.BfSystem_Create()); proj=P(h.BfSystem_CreateProject(sys_,b'P',b'C:\\x'))
class CD(C.Structure): _fields_=[('c',C.c_ubyte),('p',C.c_ubyte),('t',C.c_ubyte),('f',C.c_ubyte)]
def run(src,cls=False):
    s=src.encode(); p=P(h.BfSystem_CreateParser(sys_,proj)); pi=P(h.BfSystem_CreatePassInstance(sys_))
    if cls: h.BfParser_SetIsClassifying(p)
    h.BfParser_SetSource(p,s,len(s),b'a.bf',0); h.BfParser_Parse(p,pi,False); h.BfParser_Reduce(p,pi)
    errs=[]
    while True:
        e=h.BfPassInstance_PopOutString(pi)
        if not e: break
        errs.append(e.decode().split('\n')[0][:120])
    if cls:
        cd=(CD*(len(s)+1))()
        for i,b in enumerate(s): cd[i].c=b
        h.BfParser_ClassifySource(p,cd,False)
        return errs,''.join('.KL#il pmsMT'[min(cd[i].t,11)] if chr(b) not in ' \t\n' else chr(b) for i,b in enumerate(s))
    m=C.POINTER(C.c_int)(); 
    return errs,h.BfParser_Format(p,0,len(s),C.byref(m),120,4,False,False).decode()
if __name__=='__main__':
    for f in sys.argv[1:]:
        src=open(f,encoding='utf8').read()
        e,o=run(src); print('=====',f,e[:3]); print(o); open(f+'.out','w',newline='').write(o)
        e2,o2=run(o); print('IDEMPOTENT',o2==o, 'NONWS SAME',''.join(o.split())==''.join(src.split()))
        if '-c' in os.environ.get('F',''): print(run(src,True)[1])
