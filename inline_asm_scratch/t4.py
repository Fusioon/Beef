from base import *

def errsof(a): 
    s=w(a); s=s.replace('|','')
    _,e,_=cls(s,2,0); e=[x for x in ' '.join(e).split(':error ') if x.startswith('ERROR')]; ln=s[:s.index(a.split(chr(10))[0])].count(chr(10))+1
    import re
    print(repr(a)[:100],len(e)); [print('      +%d'%(int(re.search(r'at line (\d+)',x).group(1))-ln),x.split(' at line')[0]) for x in e]
P='asm (in value)\n{\n\tmov rax, 1\n%s\n\tmov rcx, value\n\tadd rax, rcx\n}\nint32 zz = 3;'
for x in ['mov ','mov','mo','mov rax,','mov rax, [','mov rax, [rcx','mov rax, dword','mov rax, dword ptr','mov rax, Foo.','mov rax, foo.','lab','lab:','jmp','jmp ','jmp no','lock','push rax','mov rax, "','mov rax, sizeof(','mov rax, (','call rax','mov rax, offsetof(Foo, ','mov eax, rbx','bogus rax','/*','mov rax, {']: errsof(P%('\t'+x))
for a in ['asm','asm ','asm (','asm (in','asm (in ','asm (in value','asm (in value,','asm (in value)','asm (clobbers','asm (clobbers(','asm (clobbers(rax','asm (in x = ','asm {','asm { mov eax, 1','asm (in value) {']: errsof(a+'\nint32 zz = 3;\nzz++;')
