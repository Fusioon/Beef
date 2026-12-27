from res import *
SetTD=fn('BfResolvePassData_SetSymbolReferenceTypeDef',None,P,cs); SetF=fn('BfResolvePassData_SetSymbolReferenceFieldIdx',None,P,I)
SetM=fn('BfResolvePassData_SetSymbolReferenceMethodIdx',None,P,I); SetPr=fn('BfResolvePassData_SetSymbolReferencePropertyIdx',None,P,I)
SetL=fn('BfResolvePassData_SetLocalId',None,P,I); SetDoc=fn('BfResolvePassData_SetDocumentationRequest',None,P,cs)
GetRefs=fn('BfCompiler_GetSymbolReferences',cs,P,P,P); DbgExpr=fn('BfParser_GetDebugExpressionAt',cs,P,I)
def cls(src,kind,cursor,doc=None):
    """like res.classify, but returns chardata and allows a documentation request"""
    global cur
    import res
    s=src.encode(); p=CreateParser(sys_,proj); SetCls(p); SetSource(p,s,len(s),b'C:\\x\\a.bf',0)
    if kind>2: SetAC(p,max(cursor,0))
    pi=CreatePass(sys_); rp=RPD(p,kind,False)
    if doc: SetDoc(rp,doc.encode())
    Parse(p,pi,False); Reduce(p,pi); Lock(sys_,0)
    if kind<=2:
        if res.cur: SetNext(res.cur,p); DelParser(sys_,res.cur)
        res.cur=p
    BuildDefs(p,pi,rp,kind==2); cd=(CD*(len(s)+1))(); CreateClassifier(p,pi,rp,cd)
    Classify(comp,pi,rp); FinishClassifier(p,rp)
    info=(GetAC(comp) or b'').decode(errors='replace')
    es=[]
    while True:
        e=Pop(pi)
        if not e: break
        es.append(e.decode(errors='replace'))
    RPDDel(rp); PIDel(pi)
    if kind>2: DelParser(sys_,p)
    RemoveOld(sys_); RemoveOldData(sys_); Unlock(sys_)
    return info,es,cd
def complete(src,doc=None):
    i=src.index('|'); s=src[:i]+src[i+1:]
    info,e,_=cls(s,3,i,doc); ents={}; rng=None; unc=False
    for l in info.split('\n'):
        if not l: continue
        t,_,r=l.partition('\t')
        if t=='uncertain': unc=True; continue
        if t=='insertRange': a=[int(x) for x in r.split()]; rng=s[a[0]:a[1]]; rs=a; continue
        n,_,d=r.partition('\x03'); n=n.split('\x02')[0].split('\t')[0]
        ents.setdefault(n,(t,d))
    return ents,rng,unc
def hover(src):
    i=src.index('|'); s=src[:i]+src[i+1:]
    return cls(s,14,i)[0]
def goto(src):
    i=src.index('|'); s=src[:i]+src[i+1:]
    info=cls(s,5,i)[0]
    for l in info.split('\n'):
        if l.startswith('defLoc'):
            _,f,ln,c=l.split('\t'); 
            if not f.endswith('a.bf'): return f
            off=sum(len(x)+1 for x in s.split('\n')[:int(ln)])+int(c)
            return off
    return None
def rename(src,kind=7):
    """returns list of (offset,text) of what would be renamed"""
    import res
    i=src.index('|'); s=src[:i]+src[i+1:]
    cls(s,2,0)
    info=cls(s,6,i)[0]; d={}
    for l in info.split('\n'):
        a=l.split('\t'); d[a[0]]=a[1:]
    if not any(k in d for k in ('localId','fieldRef','propertyRef','methodRef','typeRef')): return None
    Lock(sys_,0)
    p=res.cur; SetAC(p,i) if 'localId' in d else SetAC(p,-1)
    pi=CreatePass(sys_); rp=RPD(p,kind,False)
    if 'fieldRef' in d: SetTD(rp,d['fieldRef'][0].encode()); SetF(rp,int(d['fieldRef'][1]))
    elif 'propertyRef' in d: SetTD(rp,d['propertyRef'][0].encode()); SetPr(rp,int(d['propertyRef'][1]))
    elif 'methodRef' in d:
        SetTD(rp,d['methodRef'][0].encode()); SetM(rp,int(d['methodRef'][1]))
        if 'localId' in d: SetL(rp,int(d['localId'][0]))
    elif 'typeRef' in d: SetTD(rp,d['typeRef'][0].encode())
    r=(GetRefs(comp,pi,rp) or b'').decode(); RPDDel(rp); PIDel(pi); RemoveOld(sys_); RemoveOldData(sys_); Unlock(sys_)
    out=set()
    for l in r.split('\n'):
        if '\t' not in l: continue
        f,v=l.split('\t'); v=[int(x) for x in v.split()]
        for a,n in zip(v[::2],v[1::2]): out.add((a,s[a:a+n]) if f.endswith('a.bf') else (f,a))
    ir=d.get('insertRange')
    a=[int(x) for x in ir[0].split()] if ir else None
    return sorted(out,key=str), (s[a[0]:a[1]] if a else None)
TY=['Normal','Keyword','Literal','Comment','Identifier','Local','Parameter','Member','Static','Method','Type','PrimitiveType','Struct','GenericParam','RefType','Interface','Namespace']
def colours(src):
    _,e,cd=cls(src,2,0); import re
    return [(m.group(),TY[cd[m.start()].t]) for m in re.finditer(r'[@\w]+',src)]
