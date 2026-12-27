from res import *
from res1 import SRC
import res
s=SRC.replace('out rax = mv)','out rax = mv, clobbers(rbx, CallerSaved))').replace('int64 mv;','int64 mv; int callersaved = 1; callersaved++;')
setmain(s)
b=s.encode(); p=CreateParser(sys_,proj); SetCls(p); SetSource(p,b,len(b),b'C:\\x\\a.bf',0); pi=CreatePass(sys_); rp=RPD(p,1,False); Parse(p,pi,False); Reduce(p,pi); Lock(sys_,0); SetNext(res.cur,p); BuildDefs(p,pi,rp,False)
class CD4(C.Structure): _fields_=[('c',C.c_ubyte),('p',C.c_ubyte),('t',C.c_ubyte),('f',C.c_ubyte)]
cd=(CD4*(len(b)+1))(); CreateClassifier(p,pi,rp,cd); Classify(comp,pi,rp); FinishClassifier(p,rp)
import re
for w in ('int callersaved','clobbers','CallerSaved','rbx','inout','mov','in rcx'):
    i=s.find(w); 
    if i>=0: j=i+(4 if w.startswith('int ') else 0); print(repr(w),{cd[q].t for q in range(j,i+len(w)) if s[q]!=' '})
Unlock(sys_)
