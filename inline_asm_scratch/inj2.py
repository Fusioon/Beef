import lldb
def go(debugger, command, result, d):
    t=debugger.GetSelectedTarget(); p=t.GetProcess(); th=p.GetSelectedThread(); f=th.GetFrameAtIndex(0)
    v=f.FindVariable('text'); e=lldb.SBError()
    raw=p.ReadMemory(v.GetLoadAddress(), 48, e); print(raw)
    ptr=int.from_bytes(raw[16:24],'little')
    for off in range(0,48,8):
        ptr=int.from_bytes(raw[off:off+8],'little'); d2=p.ReadMemory(ptr,16,e) if ptr>65536 else None
        print(off,hex(ptr),d2)
    a=v.GetLoadAddress(); 
    i=raw.find(b'mov')
    if i>=0: p.WriteMemory(a+i,b'qov',e)
    else:
        for off in range(0,48,8):
            ptr=int.from_bytes(raw[off:off+8],'little'); d2=p.ReadMemory(ptr,3,e) if ptr>65536 else None
            if d2==b'mov': p.WriteMemory(ptr,b'qov',e); print('patched')
def __lldb_init_module(dbg, d): dbg.HandleCommand('command script add -f inj2.go inj')
