from res import *
import res1, re
v=sys.argv[2]
A=res1.SRC
def body(b): return re.sub(r'asm \(.*?\n\t\t\}\n', lambda m:b, A, flags=re.S)
A={'none':body('res = b;\n'),'empty':body('asm { nop }\nres=b;\n'),'in':body('asm (in rcx = a) { nop }\nres=b;\n'),'err':body('res = qqq;\n'),
 'arr':body('res = b; arr[0] = 1;\n'), 'noarr':body('res = b;\n').replace('int64[4] arr = .(1,2,3,4);',''), 'arrasm':body('asm (in rcx = a) { nop }\nres=b;\n').replace('int64[4] arr = .(1,2,3,4);','')}[v]
setmain(A)
for q in range(3):
    for k in [int(x) for x in sys.argv[1].split(',')]:
        print(q,k,classify(A,k,A.index('res = ' if 'res = ' in A else 'nop'))[0:2],flush=True)
