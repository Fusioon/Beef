import ctypes as C, os, sys, glob, random, time
d=r'E:\BeefLSP\Beef\IDE\dist'; os.add_dll_directory(d); h=C.CDLL(d+r'\IDEHelper64_d.dll')
P=C.c_void_p
def fn(n,res,*a):
    f=getattr(h,n); f.restype=res; f.argtypes=list(a); return f
cs=C.c_char_p; I=C.c_int; B=C.c_bool
CreateParser=fn('BfSystem_CreateParser',P,P,P); CreatePass=fn('BfSystem_CreatePassInstance',P,P)
SetSource=fn('BfParser_SetSource',None,P,cs,I,cs,I); Parse=fn('BfParser_Parse',B,P,P,B); Reduce=fn('BfParser_Reduce',B,P,P)
BuildDefs=fn('BfParser_BuildDefs',B,P,P,P,B); SetNext=fn('BfParser_SetNextRevision',None,P,P)
RPD=fn('BfParser_CreateResolvePassData',P,P,I,B); RPDDel=fn('BfResolvePassData_Delete',None,P); PIDel=fn('BfPassInstance_Delete',None,P)
SetAC=fn('BfParser_SetAutocomplete',None,P,I); SetCls=fn('BfParser_SetIsClassifying',None,P); SetCur=fn('BfParser_SetCursorIdx',None,P,I)
CreateClassifier=fn('BfParser_CreateClassifier',None,P,P,P,P); FinishClassifier=fn('BfParser_FinishClassifier',None,P,P)
Classify=fn('BfCompiler_ClassifySource',B,P,P,P); GetAC=fn('BfCompiler_GetAutocompleteInfo',cs,P)
Compile=fn('BfCompiler_Compile',B,P,P,cs); Lock=fn('BfSystem_Lock',None,P,I); Unlock=fn('BfSystem_Unlock',None,P)
Pop=fn('BfPassInstance_PopOutString',cs,P); ErrCount=fn('BfPassInstance_GetErrorCount',I,P)
DelParser=fn('BfSystem_DeleteParser',None,P,P)
RemoveOld=fn('BfSystem_RemoveOldParsers',None,P); RemoveOldData=fn('BfSystem_RemoveOldData',None,P)
sys_=fn('BfSystem_Create',P)()
cp=fn('BfSystem_CreateProject',P,P,cs,cs)
corlib=cp(sys_,b'corlib',b'E:\\BeefLSP\\Beef\\BeefLibs\\corlib'); proj=cp(sys_,b'P',b'C:\\x')
comp=fn('BfSystem_CreateCompiler',P,P,B)(sys_,True)
macros=b'\n'.join([b'BF_LITTLE_ENDIAN',b'BF_64_BIT',b'BF_MACHINE_X64',b'BF_PLATFORM_WINDOWS',b'BF_RUNTIME_CHECKS',b'BF_ENABLE_OBJECT_DEBUG_FLAGS',b'BF_DYNAMIC_CAST_CHECK',b'BF_DEBUG_ALLOC',b'BF_LARGE_COLLECTIONS'])
so=fn('BfProject_SetOptions',None,P,I,cs,cs,I,I,I,I,I)
so(corlib,4,b'',macros,0,0,0,0,0); so(proj,0,b'P.Program',macros,0,0,0,0,0)
fn('BfProject_AddDependency',None,P,P)(proj,corlib)
fn('BfCompiler_SetOptions',None,P,P,I,cs,cs,I,I,I,I,I,cs,cs)(comp,None,0,os.environ.get('TRIPLE','x86_64-pc-windows-msvc').encode(),b'',2,0,1,2,0x3,b'',b'')
def errs(pi):
    r=[]
    while True:
        e=Pop(pi)
        if not e: break
        r.append(e.decode(errors='replace').split('\n')[0][:160])
    return r
pi=CreatePass(sys_)
for f in glob.glob(r'E:\BeefLSP\Beef\BeefLibs\corlib\src\**\*.bf',recursive=True):
    s=open(f,'rb').read(); 
    if s[:3]==b'\xef\xbb\xbf': s=s[3:]
    p=CreateParser(sys_,corlib); SetSource(p,s,len(s),f.encode(),0); Parse(p,pi,False); Reduce(p,pi); BuildDefs(p,pi,None,False)
cur=None
class CD(C.Structure): _fields_=[('c',C.c_ubyte),('p',C.c_ubyte),('t',C.c_ubyte),('f',C.c_ubyte)]
def setmain(src):
    global cur
    s=src.encode(); p=CreateParser(sys_,proj); SetSource(p,s,len(s),b'C:\\x\\a.bf',0)
    pi=CreatePass(sys_); Parse(p,pi,False); Reduce(p,pi)
    if cur: SetNext(cur,p); DelParser(sys_,cur)
    BuildDefs(p,pi,None,False); cur=p
    Lock(sys_,0); rp=RPD(None,1,False); r=Classify(comp,pi,rp); RPDDel(rp); RemoveOld(sys_); RemoveOldData(sys_); Unlock(sys_)
    e=errs(pi); PIDel(pi); return e
def classify(src,kind,cursor):
    global cur
    s=src.encode(); p=CreateParser(sys_,proj); SetCls(p); SetSource(p,s,len(s),b'C:\\x\\a.bf',0)
    if kind in (9,11): SetAC(p,-1)
    elif kind>2: SetAC(p,max(cursor,0))
    pi=CreatePass(sys_); rp=RPD(p,kind,False)
    Parse(p,pi,False); Reduce(p,pi); Lock(sys_,0)
    if kind<=2:
        if cur: SetNext(cur,p); DelParser(sys_,cur)
        cur=p
    BuildDefs(p,pi,rp,kind==2)
    if kind==11: SetCur(p,cursor)
    cd=(CD*(len(s)+1))()
    CreateClassifier(p,pi,rp,cd)
    ok=Classify(comp,pi,rp)
    FinishClassifier(p,rp)
    info=(GetAC(comp) or b'').decode(errors='replace')
    
    e=errs(pi); RPDDel(rp); PIDel(pi); 
    if kind>2: DelParser(sys_,p)
    RemoveOld(sys_); RemoveOldData(sys_); Unlock(sys_)
    return ok,e,info
fn('IDEHelper_ProgramStart',None)()

K=C.WinDLL('kernel32'); D=C.WinDLL('dbghelp'); K.GetCurrentProcess.restype=P; HP=P(K.GetCurrentProcess())
D.SymInitialize.argtypes=[P,cs,C.c_int]; D.SymSetOptions(0x12); D.SymInitialize(HP,rb'E:\BeefLSP\Beef\IDE\dist',1)
class SI(C.Structure): _fields_=[('Size',C.c_uint32),('TypeIndex',C.c_uint32),('R',C.c_uint64*2),('Index',C.c_uint32),('S',C.c_uint32),('ModBase',C.c_uint64),('Flags',C.c_uint32),('pad',C.c_uint32),('Value',C.c_uint64),('Address',C.c_uint64),('Reg',C.c_uint32),('Scope',C.c_uint32),('Tag',C.c_uint32),('NameLen',C.c_uint32),('MaxNameLen',C.c_uint32),('Name',C.c_char*500)]
class LI(C.Structure): _fields_=[('Size',C.c_uint32),('Key',P),('Line',C.c_uint32),('File',cs),('Addr',C.c_uint64)]
D.SymFromAddr.argtypes=[P,C.c_uint64,P,P]; D.SymGetLineFromAddr64.argtypes=[P,C.c_uint64,P,P]; D.SymFromName.argtypes=[P,cs,P]
def sym(a):
    si=SI(); si.Size=88; si.MaxNameLen=499; d8=C.c_uint64(); nm='?'
    if D.SymFromAddr(HP,a,C.byref(d8),C.byref(si)): nm=si.Name.decode()
    li=LI(); li.Size=C.sizeof(LI); d4=C.c_uint32(); l=''
    if D.SymGetLineFromAddr64(HP,a-1,C.byref(d4),C.byref(li)): l=os.path.basename(li.File.decode())+':'+str(li.Line)
    return nm+' '+l
class ER(C.Structure): _fields_=[('code',C.c_uint32)]
class EP(C.Structure): _fields_=[('er',C.POINTER(ER)),('ctx',P)]
K.RtlCaptureStackBackTrace.argtypes=[C.c_uint32,C.c_uint32,P,P]
@C.WINFUNCTYPE(C.c_long,C.POINTER(EP))
def veh(ep):
    c=ep[0].er[0].code
    if c in (0xC0000005,0xC000001D,0x80000003):
        b=(C.c_uint64*200)(); n=K.RtlCaptureStackBackTrace(0,200,b,None)
        fr=[sym(x) for x in b[:n]]; k=[x for x in fr if '.cpp:' in x or '.h:' in x]
        print('STACK %x'%c,flush=True); [print('  ',x) for x in k[:int(os.environ.get('FR','14'))]]; print('  ASMFRAMES',[x for x in k if 'InlineAsm' in x],flush=True); os._exit(9)
    return 0
K.AddVectoredExceptionHandler.argtypes=[C.c_ulong,P]; K.AddVectoredExceptionHandler(1,C.cast(veh,P))
for nm in (b'BfpSystem_FatalError',):
    si=SI(); si.Size=88; si.MaxNameLen=499
    if D.SymFromName(HP,nm,C.byref(si)):
        o=C.c_uint32(); K.VirtualProtect.argtypes=[P,C.c_size_t,C.c_uint32,P]; K.VirtualProtect(si.Address,2,0x40,C.byref(o)); C.memmove(si.Address,b'\x0f\x0b',2)
    else: print('no FatalError sym')
def resolveall():
    pi=CreatePass(sys_); Lock(sys_,0); rp=RPD(None,1,False); Classify(comp,pi,rp); RPDDel(rp); RemoveOld(sys_); RemoveOldData(sys_); Unlock(sys_); PIDel(pi)
