import struct,sys
def pe(p):
    b=open(p,'rb').read(); o=struct.unpack_from('<I',b,0x3c)[0]; n=struct.unpack_from('<H',b,o+6)[0]; os=struct.unpack_from('<H',b,o+20)[0]
    dd=o+24+112; secs=[struct.unpack_from('<8sIIII',b,o+24+os+40*i) for i in range(n)]
    def r(rva):
        for s in secs:
            if s[2]<=rva<s[2]+max(s[1],s[3]): return rva-s[2]+s[4]
    def z(x): return b[x:b.index(b'\0',x)].decode()
    return b,struct.unpack_from('<4I',b,dd),r,z
def exports(p):
    b,d,r,z=pe(p); e=r(d[0]); n=struct.unpack_from('<I',b,e+24)[0]; t=r(struct.unpack_from('<I',b,e+32)[0]); return {z(r(struct.unpack_from('<I',b,t+4*i)[0])) for i in range(n)}
def imports(p):
    b,d,r,z=pe(p); i=r(d[2]); out={}
    while True:
        f=struct.unpack_from('<5I',b,i)
        if f[3]==0: return out
        t=r(f[0] or f[4]); l=[]
        while True:
            v=struct.unpack_from('<Q',b,t)[0]
            if not v: break
            if not v>>63: l.append(z(r(v)+2))
            t+=8
        out[z(r(f[3]))]=l; i+=20
import os
for e in sys.argv[1:]:
    for d,l in imports(e).items():
        q=os.path.join(os.path.dirname(e),d)
        if os.path.exists(q): m=[x for x in l if x not in exports(q)]; print(os.path.basename(e),d,len(l),'missing',m)
        elif not d.lower().startswith(('kernel','api','user','gdi','ole','adv','shell','com')): print(e,'not found',d)
