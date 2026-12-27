from res import *
from res1 import SRC as A
setmain(A)
for q in range(4):
    for k in [int(x) for x in sys.argv[1].split(',')]:
        print(q,k,classify(A,k,A.index('add res, y')+7)[0],flush=True)
