import sys
from res import *
s=open(sys.argv[1],encoding='utf8',newline='').read(); h,src=s.split('\n',1); n,k,c=eval(h)
if len(sys.argv)>2: setmain('namespace P; class Program { public static void Main() { } }')
print(n,k,c); print(classify(src,k,min(c,len(src.encode()))))
