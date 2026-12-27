def rw(p,reps):
    p='E:/BeefLSP/Beef/IDEHelper/'+p
    s=open(p,'rb').read().decode('utf8'); crlf='\r\n' in s; s=s.replace('\r\n','\n')
    for a,b in reps:
        assert s.count(a)==1,(p,s.count(a),a)
        s=s.replace(a,b)
    if crlf: s=s.replace('\n','\r\n')
    open(p,'wb').write(s.encode('utf8'))
def new(p,s):
    open('E:/BeefLSP/Beef/IDEHelper/'+p,'wb').write(s.replace('\r\n','\n').replace('\n','\r\n').encode('utf8'))
