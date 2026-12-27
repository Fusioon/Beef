from res import *
import res1
for v,s in (('asm',res1.SRC),('noasm',res1.SRC[:res1.SRC.index('\t\tasm')]+'res=a;'+res1.SRC[res1.SRC.index('\t\treturn'):])):
    setmain(s); 
    for f in range(3): t=time.time(); resolveall(); a=time.time()-t; t=time.time(); classify(s,1,0); print(v,'all',round(a,3),'cls',round(time.time()-t,3))
