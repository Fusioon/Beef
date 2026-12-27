#include <atomic>
#include "Compiler/BfInlineAsm.h"
#pragma warning(disable:4146 4244 4267 4624 4996)
#include "llvm/MC/MCInstrInfo.h"
#include "llvm/MC/MCRegisterInfo.h"
#include "llvm/MC/MCInstPrinter.h"
#include "llvm/MC/MCAsmInfo.h"
#include "llvm/MC/MCSubtargetInfo.h"
#include "llvm/MC/TargetRegistry.h"
#include "llvm/TargetParser/Triple.h"
#include "llvm/IR/InlineAsm.h"
#include "llvm/Support/raw_ostream.h"
#include <thread>
#include <vector>
#include <chrono>
USING_NS_BF;
static String Regs(const Array<const BfAsmRegister*>& r){ String s; for (auto x:r){ if(!s.IsEmpty()) s+=","; s+=x->mName;} return s.IsEmpty()?String("-"):s; }
static String St(int f){ String s; if(f&1)s+="EFLAGS "; if(f&2)s+="DF "; if(f&4)s+="X87 "; if(f&8)s+="MXCSR "; return s.IsEmpty()?String("-"):s; }
static void Show(BfAsmTarget* t,const char* text){
  BfAsmInstInfo i; bool ok=t->AnalyzeInstruction(text,i);
  if(!ok){ printf("%-38s ERROR(col %d): %s\n",text,i.mErrorColumn,i.mError.c_str()); return; }
  printf("%-38s xdef=%s idef=%s xuse=%s mem=%s iuse=%s sdef=%s suse=%s%s%s%s%s%s%s%s%s%s",text,Regs(i.mExplicitDefs).c_str(),Regs(i.mImplicitDefs).c_str(),Regs(i.mExplicitUses).c_str(),Regs(i.mMemoryUses).c_str(),Regs(i.mImplicitUses).c_str(),St(i.mStatusDefs).c_str(),St(i.mStatusUses).c_str(),
   i.mMayLoad?" LOAD":"",i.mMayStore?" STORE":"",i.mTouchesX87Stack?" X87STACK":"",i.mIsCall?" CALL":"",i.mIsReturn?" RET":"",i.mIsBranch?" BR":"",i.mIsIndirectBranch?" INDIRECT":"",i.mIsConditionalBranch?" COND":"",i.mIsDirective?" DIRECTIVE":"");
  printf(" ops=["); for(auto&o:i.mOperands) printf("%s%s%s ",o.mKind==1?o.mRegister->mName.c_str():o.mKind==2?"mem":"other",o.mIsRead?":r":"",o.mIsWritten?":w":""); printf("]");
  if(i.mUnknownEffects) printf(" UNKNOWN(%s)",i.mUnknownReason.c_str()); printf("\n");
}
static void Asm(BfAsmTarget* t,const char* text){
  Array<uint8> b; Array<int> o; String e; int l; bool ok=t->Assemble(text,b,&o,e,&l);
  String d(text); for(int k=0;k<(int)d.length();k++) if(d[k]=='\n') d[k]='|';
  printf("ASM {%s} -> ",d.c_str()); if(!ok){printf("ERROR line %d: %s\n",l,e.c_str());return;} for(auto x:b)printf("%02x ",x); printf(" offsets:"); for(auto x:o)printf(" %d",x); printf("\n");
}
static void Sweep(){
  using namespace llvm; std::string err; Triple tr("x86_64-pc-linux-gnu"); auto T=TargetRegistry::lookupTarget(tr,err); MCTargetOptions opt;
  std::unique_ptr<MCRegisterInfo> R(T->createMCRegInfo(tr)); std::unique_ptr<MCInstrInfo> I(T->createMCInstrInfo());
  for(unsigned k=0;k<I->getNumOpcodes();k++){ auto&d=I->get(k); if(d.isPseudo()) continue; bool se=d.hasUnmodeledSideEffects(); 
    StringRef n=I->getName(k); if(!se && !n.starts_with("LOOP") && !n.starts_with("J")) continue;
    std::string s=n.str(); s+=" def:"; for(auto r:d.implicit_defs()){s+=R->getName(r);s+=",";} s+=" use:"; for(auto r:d.implicit_uses()){s+=R->getName(r);s+=",";}
    s+=" nops="+std::to_string(d.getNumOperands())+" ndefs="+std::to_string(d.getNumDefs()); if(d.mayLoad())s+=" L"; if(d.mayStore())s+=" S"; if(!se) s+=" (noSE)"; printf("%s\n",s.c_str()); }
}
int main(int argc,char**argv){
  auto t=BfAsmTarget::Get(BfMachineType_x64); auto t32=BfAsmTarget::Get(BfMachineType_x86);
  if(!t||!t32){printf("Get failed\n");return 1;}
  if(argc>1&&!strcmp(argv[1],"sweep")){Sweep();return 0;}
  const char* insts[]={"mov eax, 1","xchg rax, rcx","mul rcx","div ecx","cpuid","rep movsb","push rax","add qword ptr [rax + rcx*8], rdx","cmpxchg qword ptr [rdi], rsi","call rax","syscall","jmp rax","ret","vaddps ymm0, ymm1, ymm2","mov al, 1",
   "sysenter","int 0x80","int3","xgetbv","rdtsc","rdtscp","rdpmc","rdmsr","loop foo","loopne foo","jrcxz foo","jecxz foo","jne foo","jnz foo","jmp foo","vzeroupper","vzeroall","fld st(1)","fstp st(0)","fld qword ptr [rax]","fninit","emms","paddb mm0, mm1","ldmxcsr dword ptr [rax]","stmxcsr dword ptr [rax]","fxrstor [rax]","xsave [rax]","lock xadd dword ptr [rbx], eax","mov rdx, gs:[0x30]","mov rdx, qword ptr gs:[rcx+0x30]","xor eax, eax","cld","std","pushfq","popfq","lahf","sahf","leave","enter 16, 0","cmp rax, rbx","adc rax, 1","imul rax, rbx, 3","bsf rax, rcx","mov rax, 0x123456789abcdef0","lea rax, [rbx+rcx*4+8]","movaps xmm0, xmm1","shl eax, cl","mov ah, bl","cmpxchg16b xmmword ptr [rdi]","maskmovdqu xmm0, xmm1","monitorx","mwait","rdrand eax","xlatb","in al, dx","out dx, al","rep lodsq","scasb","repne scasb",".byte 0x90","_emit 0x90",".globl x","mov eax, rcx","foo eax","mov eax","movabs rax, foo","lock add rax, rbx","swapgs","wrmsr","umwait eax","ptwrite eax","serialize","clzero rax","vpgatherdd xmm0, dword ptr [rax + xmm1*4], xmm2","jmp foo","lar eax, cx","sidt [rax]","hlt","xsetbv","pause","ud2","rdfsbase rax","tpause eax","aesenc128kl xmm0, [rax]","loadiwkey xmm0, xmm1","encodekey128 eax, ecx","sha256rnds2 xmm0, xmm1","pcmpestri xmm0, xmm1, 0","blendvps xmm1, xmm2","xstore","rep movsd","movsd xmm0, xmm1","call foo","pushad","mov cr0, rax","incsspd eax","jmp fword ptr [rax]","call fword ptr [rax]","push fs","pop gs","lfs rax, [rbx]","sgdt [rax]","fnstsw ax","fxch st(2)","faddp st(1), st","fcomi st, st(1)","cbw","cqo","mulx rax, rbx, rcx","pcmpestrm xmm0, xmm1, 0","pcmpistri xmm1, xmm2, 0","xchg qword ptr [rax], rcx","xchg rcx, rdx","loope foo","stosb","insb","cmpsb","mul bl","shld eax, ecx, cl","setne al","cmovne rax, rcx","test eax, ecx","prefetcht0 [rax]","nop dword ptr [rax]","aesencwide128kl [rax]","kmovw k1, eax","vaddps zmm0, zmm1, zmm2","mov eax, flags","lea rax, [rip+4]","vcmpeq_uqps ymm0, ymm1, ymm2","movq xmm0, rax","movsxd rax, ecx","mov ds, ax","tzcnt eax, ecx","xcryptcbc","lock mov eax, ecx","mov dword ptr [rax], 5","mov [rax], 5"};
  for(auto x:insts) Show(t,x);
  printf("--- x86\n"); for(auto x:{"mov eax, 1","mov rax, 1","push eax","pushad","popad","rep movsb","cpuid","loop foo","aaa","mov sil, 1","syscall","inc eax","call eax","leave","enter 8, 0","cmpxchg8b qword ptr [edi]","bound eax, qword ptr [ecx]","les eax, [ecx]","xlatb"}) Show(t32,x);
  printf("--- mnemonics\n"); printf("flags reg=%d eflags=%d mxcsr=%d RAX=%d\n",!!t->FindRegister("flags"),!!t->FindRegister("eflags"),!!t->FindRegister("mxcsr"),!!t->FindRegister("RAX")); { int b=0; for(auto&m:t->GetMnemonics()) if(!t->IsMnemonic(m)) b++; printf("list/IsMnemonic mismatches %d\n",b);}  for(auto m:{"mov","add","lea","cpuid","rdtsc","syscall","movaps","vaddps","popcnt","cmpxchg","jne","jnz","MOV","lock","rep","foo","movv","ptr","_emit",".byte",".globl","movsd","movabs","nop","ret","retn","in","out","and","or","xor","not","int","pushad","cmpeqps","sal"}) printf("%s=%d ",m,t->IsMnemonic(m)); printf("\n");
  auto t0=std::chrono::steady_clock::now(); Array<String>&ms=(Array<String>&)t->GetMnemonics(); Array<String>&ms32=(Array<String>&)t32->GetMnemonics(); auto t1=std::chrono::steady_clock::now(); printf("x64 mnemonics %d, x86 %d, %d ms for both\n",(int)ms.size(),(int)ms32.size(),(int)std::chrono::duration_cast<std::chrono::milliseconds>(t1-t0).count());
  int dup=0; for(int i=1;i<(int)ms.size();i++) if(ms[i]==ms[i-1])dup++; printf("dups %d\n",dup);
  for(auto m:{"mov","add","jne","jnz","cpuid","vaddps","popcnt","pushad","cmpxchg"}) printf("list %s: x64=%d x86=%d\n",m,(int)ms.Contains(String(m)),(int)ms32.Contains(String(m)));
  if(argc>1&&!strcmp(argv[1],"list")) for(auto&m:ms) printf("%s ",m.c_str()); printf("\n");
  for(auto tt:{t,t32}){ printf("REGS %d: ",(int)tt->GetRegisters().size()); for(auto r:tt->GetRegisters()) printf("%s/%d/c%d/e%d%s->%s ",r->mName.c_str(),r->mBitSize,r->mClass,r->mEncoding,r->mIsReserved?"!":"",r->mFullRegister->mName.c_str()); printf("\n"); }
  Asm(t,"mov eax, 1\nret"); Asm(t,"top:\n dec rcx\n jnz top\n jmp done\nnop\ndone: ret"); Asm(t,"jmp nowhere"); Asm(t,"mov rax, foo"); Asm(t,"mov rax, qword ptr [rax]\nmov eax, rcx"); Asm(t,"_emit 0x90\n.byte 1,2,3\n\n"); Asm(t,""); Asm(t,"a:\na:"); Asm(t,"call foo"); Asm(t,"mov rdx, gs:[0x30]"); Asm(t,".quad foo"); Asm(t32,"mov eax, [ecx+edx*4+8]\npushad");
  // threads
  std::vector<std::thread> th; std::atomic<int> bad=0; for(int k=0;k<8;k++) th.emplace_back([&,k]{ for(int n=0;n<300;n++){ BfAsmInstInfo i; if(!t->AnalyzeInstruction("add qword ptr [rax + rcx*8], rdx",i)||i.mMemoryUses.size()!=2) bad++; if(t->AnalyzeInstruction("mov eax, rcx",i)) bad++; { String m=ms[(n*7+k)%ms.size()]; if(!t->IsMnemonic(m)) {bad++; if(k==0)printf("badmn %s\n",m.c_str());} } Array<uint8> b; String e; if(!t->Assemble("x: dec rcx\njnz x",b,NULL,e)||b.size()!=5) bad++; } }); auto t2=std::chrono::steady_clock::now(); for(auto&x:th)x.join(); auto t3=std::chrono::steady_clock::now(); printf("threads bad=%d in %d ms (2400 x 4 parses)\n",(int)bad,(int)std::chrono::duration_cast<std::chrono::milliseconds>(t3-t2).count());
  return 0;
}
