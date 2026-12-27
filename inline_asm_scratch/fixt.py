import sys
p='E:/BeefLSP/Beef/IDEHelper/Tests/src/InlineAsm.bf'
s=open(p,'rb').read().decode('utf8').replace('\r\n','\n')
def r(a,b):
    global s
    assert s.count(a)==1,(s.count(a),a); s=s.replace(a,b)
def cut(a,b,new):
    global s
    i=s.index(a); j=s.index(b,i); s=s[:i]+new+s[j:]
exec(open(sys.argv[1]).read())
open(p,'wb').write(s.replace('\n','\r\n').encode('utf8'))
