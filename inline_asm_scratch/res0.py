from res import *
A='namespace P;\nclass Program\n{\n\tpublic static int64 Run(int64 a, int64 b)\n\t{\n\t\tint64 res = a;\n\t\treturn res;\n\t}\n\tpublic static void Main() { Run(1, 2); }\n}\n'
setmain(A)
for q in range(4):
    for k in [int(x) for x in sys.argv[1].split(',')]:
        print(q,k,classify(A,k,A.index('res = a')+7)[0],flush=True)
