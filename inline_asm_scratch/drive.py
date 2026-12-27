import subprocess,sys,re,collections,os,time
mode,seed,total=sys.argv[1],sys.argv[2],int(sys.argv[3]); start=0; sigs=collections.Counter(); ex={}; t0=time.time(); lim=float(sys.argv[4])
while time.time()-t0<lim:
    try: r=subprocess.run([sys.executable,'resfuzz.py',mode,seed,str(start),str(total)],capture_output=True,text=True,timeout=max(20,lim-(time.time()-t0)))
    except subprocess.TimeoutExpired: print('time up'); break
    if 'done' in r.stdout: start=total; break
    h=open(f'res_last_{mode}_{seed}.txt',encoding='utf8').readline(); n=eval(h)[0]
    o=r.stdout; fr=re.findall(r'^   (\S.*)$',o,re.M); asmf='ASMFRAMES []' not in o
    k=(asmf,tuple(fr[:3]) or (o+r.stderr)[-200:]); sigs[k]+=1
    if sigs[k]==1:
        fn=f'crash_{mode}_{seed}_{n}.txt'; open(fn,'w',encoding='utf8',newline='').write(open(f'res_last_{mode}_{seed}.txt',encoding='utf8',newline='').read()); ex[k]=fn
    start=n
n=eval(open(f'res_last_{mode}_{seed}.txt',encoding='utf8').readline())[0]
print('==',mode,seed,'reached',n,'/',total,'of env',os.environ.get('NOASM'))
for k,v in sigs.items(): print(v,k,ex[k])
