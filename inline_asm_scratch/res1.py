from res import *
SRC='''using System;
namespace P;
class Program
{
	public int64 mField;
	public static int64 Run(int64 a, int64 b)
	{
		int64 res; int64 mv;
		int64[4] arr = .(1,2,3,4);
		asm (in rcx = a, in y = b, out res, out rax = mv)
		{
		again:
			mov res, rcx
			add res, y
			mov rax, qword ptr [rcx + 8]
			add rax, arr
			sub rcx, (sizeof(int32))
			jnz again
		}
		return res;
	}
	public static void Main() { Run(1, 2); }
}
'''
if __name__=='__main__':
    t=time.time(); e=setmain(SRC); print('compile',time.time()-t); [print(' ',x) for x in e[:20]]
    for k in (1,2,3,5,6,7,8,9,10,11,14):
        t=time.time(); ok,e,info=classify(SRC,k,SRC.index('add res, y')+9); print(k,ok,round(time.time()-t,3),e[:5],repr(info[:200]))
    print(classify(SRC.replace('mov res, rcx','mov res, qqq'),1,0))
