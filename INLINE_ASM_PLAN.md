# Inline assembly for Beef: plan and handover

Handover written 2026-12-27. Phases 1–5 are built and tested on Windows x64. Phase 6 (IDE support) was stopped part-way; its state is in "Phase 6 state at handover" below. The first thing to do when resuming is rebuild and run the regression suites, because none has been run since the phase 6 changes.

The work is on the branch `feature/inline-asm`, as work-in-progress commits: one with the feature and this file, one with the scratch harness (`inline_asm_scratch/`), which should be dropped before the branch is merged anywhere. The branch was made from `fix/linker-args-stack-overflow`, so that branch's one commit (a fix in `IDE/src/IDEApp.bf`) sits underneath.

## Decisions (made by the repo owner, do not re-ask)

- Structured, Intel-syntax `asm (bindings) { ... }` statement, not a string form.
- Register bindings from the start: `in`, `out`, `inout`, to a fixed register or a compiler-chosen one.
- Both backends in v1: LLVM and the native Beef backend (BeMCContext, Win64).
- Clobbers are inferred from the instructions. Where they cannot be inferred it is a compile error that asks for an explicit `clobbers(...)`; never a silent "assume everything".
- `clobbers(callersaved)` shorthand for the target ABI's caller-saved registers.
- Full IDE support is required (autocomplete, hover, navigation, colouring, live errors). This means the Beef IDE only. The LSP is out of scope: do not inspect or adapt the LSP project, and do not rebuild `BeefLsp_d.exe`.

## The language feature

```beef
int result;
asm (in rcx = a, in b, out rax = result, inout p, clobbers(r10, r11))
{
    mov rax, rcx
    add rax, b                          // b is in a compiler-chosen register
    add rax, qword ptr [p + rdx*8 + offsetof(Foo, mBar)]
loopTop:
    dec rcx; jnz loopTop                // ';' separates instructions on a line
    lock xadd dword ptr [counter], eax  // unbound Beef local: memory operand
}
```

Header:
- `in | out | inout NAME [= expr]`. If `NAME` is a register it is a fixed-register binding. Otherwise `NAME` is a block-local operand in a compiler-chosen register; `in a` is shorthand for `in a = a`.
- `in` takes any rvalue; `out` an assignable lvalue; `inout` an lvalue that is read and written.
- Bindable types: integers, bool, chars, enums, pointers, object references, function pointers (general register); float and double (XMM). `GetTypeRegister` in `BfInlineAsmEvaluator.cpp` is where vector types would be added.
- A fixed general-register binding needs a type of exactly the register's size.
- Not bindable: stack pointer, instruction pointer, frame pointer, `ah/bh/ch/dh`, segment/flags/x87/mask registers.
- `clobbers(reg, ...)` adds to the inferred set. `clobbers()` is legal. `callersaved` (any letter case) is only meaningful inside this list.

Body:
- One instruction per line, or several separated by `;`. Labels are `name:` and are local to the block. Beef comments work.
- Name lookup for a bare identifier operand: register, then binding, then label, then Beef expression. Any other expression, including a parenthesised identifier such as `(rax)`, is always a Beef expression.
- A Beef integer constant is an immediate. A Beef lvalue is a memory operand, sized from its type; an explicit `size ptr` prefix overrides.
- Brackets hold registers, bindings (pointer-sized), `reg*scale`, and Beef integer constants. A bracket holding only a Beef lvalue is that variable's memory operand. An lvalue mixed with other terms is an error.
- Labels are only usable as targets of direct branches.

Inference and its errors:
- Clobbers come from each instruction's explicit and implicit register writes, taken from LLVM's instruction descriptions through `BfAsmTarget::AnalyzeInstruction`, with corrections for gaps in LLVM's data. Flags and x87/SSE status are always treated as clobbered.
- An `in` register that the block overwrites needs no annotation.
- Cannot be inferred, so an error unless the header has a `clobbers(...)` clause: `call`, `syscall`, `sysenter`, `int`, data directives (`.byte`, `_emit`) and the other instructions on the service's unknown-effects list.
- Always an error: `ret`/`iret`, indirect `jmp`, far `jmp`/`call`, writing the frame pointer, writing the stack pointer other than through `push`, `pop`, `add rsp, const`, `sub rsp, const`.
- The stack pointer must be back where it started by the end of the block. This is checked in text order, not along jumps.
- Calling a method that contains asm at comptime gives "Inline assembly cannot be executed at compile time". Containing asm is fine.
- Targets: x64 and 32-bit x86. Others give "Inline assembly is not supported for this target".

## Status by phase

| # | Phase | Status |
|---|---|---|
| 1 | Parser, AST, reducer, printer, classifier | Done |
| 2 | Analysis service (`BfAsmTarget`) | Done |
| 3 | Semantic pass, inference, IR command, `callersaved` | Done |
| 4 | LLVM backend | Done, tested on Win64 at O0/O2/O3 |
| 5 | Beef backend (Win64), per-instruction debug lines | Done |
| 6 | IDE: autocomplete, hover, navigation, colouring | In progress when stopped |
| 7 | Remaining test and platform work | Partly done (see below) |

Last recorded test results (after phase 5, Windows x64, Debug `IDEHelper64_d.dll`):
- `IDEHelper\Tests`: 258/258 (29 of them are the asm tests, on the Beef backend). corlib 48/48. BeefLinq 42/42.
- `InlineAsm.bf` plus scratch tests: 36/36 on the Beef backend, LLVM O0/O2/O3, and O3 with AVX2.
- The PDB has one line entry per asm instruction; lldb stepped through them in order.

These were run by the implementing agent and not independently rerun. Nothing has been code-reviewed.

Never verified: Linux or macOS (build or run), running anything on Win32, Release with ThinLTO, stepping in Beef's own debugger, a hot-swap session, anything in a running Beef IDE.

## Where the code is

All under `IDEHelper/` unless noted.

| File | Contents |
|---|---|
| `Compiler/BfInlineAsm.h/.cpp` (new) | `BfAsmTarget`: register table, mnemonic list, `AnalyzeInstruction`, `Assemble`, `GetCallerSavedRegisters`, `GetSizedRegister`; name tables `gBfAsmPrefixNames`, `gBfAsmSizeNames`, `gBfAsmSegmentNames`, `gBfAsmClobberNames` |
| `Compiler/BfInlineAsmEvaluator.cpp` (new) | Semantic pass: `BfModule::Visit(BfInlineAsmStatement*)`. Runs in every mode, including the IDE's resolve pass |
| `Compiler/BfAst.h/.cpp` | `BfInlineAsmStatement`, `BfInlineAsmBinding`, `BfInlineAsmInstruction`, `BfInlineAsmOperand`, `BfInlineAsmMemTerm`, `BfInlineAsmBlock` |
| `Compiler/BfParser.cpp`, `BfReducer.cpp` | Newline-sensitive block lexing; `CreateInlineAsmStatement` |
| `Compiler/BfPrinter.cpp`, `BfSourceClassifier.cpp`, `BfElementVisitor.cpp` | Formatter, colouring, visitors |
| `Compiler/BfIRBuilder.h/.cpp` | `BfIRCmd_InlineAsm`, `BfIRInlineAsmBase`, `BfIRInlineAsmOperandBase`, `BfIRReadInlineAsm`, `ExpandText` |
| `Compiler/BfIRCodeGen.cpp` | LLVM emission; LLVM asm diagnostics become build errors |
| `Compiler/CeMachine.cpp` | Comptime error |
| `Backend/BeModule.*`, `BeIRCodeGen.cpp`, `BeMCContext.*` | `BeInlineAsmInst`; `CreateInlineAsm` (lowering) and `EmitInlineAsm` (assembling) |
| `Tests/src/InlineAsm.bf` (new) | Runtime tests. Guard: `#if BF_MACHINE_X64 && (BF_PLATFORM_WINDOWS \|\| BF_TEST_INLINE_ASM)` |
| `IDEHelper.vcxproj`, `.filters`, `CMakeLists.txt` | New files registered |
| `Compiler/BfAutoComplete.*`, `DebugManager.cpp`, `IDE/src/ui/SourceEditWidgetContent.bf` | Phase 6, in progress |

AST rules later code relies on:
- `mMnemonic` can be NULL (label-only line) or a non-identifier token (`in`, `not`).
- A missing operand has no node; take the operand index from comma positions.
- AST nodes are bump-allocated and never destructed, so they must not hold `String` or `Array` members.

IR description (the contract between frontend and backends):
- Text: Intel syntax, one instruction or label per line. `$N` is operand N, `$LN` is label N, `$$` is a dollar sign. Fixed-register operands appear by name, not as placeholders. Memory operands expand to an address including the brackets.
- Operand: kind (In, Out, InOut, Mem), register class (GPR, XMM), flags (Modified, NoRex, MemRead, MemWritten), bit size, alignment, `mRegister` (empty when the backend chooses), `mSuggestedRegister` (used by the Beef backend, ignored by LLVM), value and/or address. Backends do the stores for outputs.
- Block: `mClobbers` (full register names; excludes outputs, modified fixed inputs and the stack pointer), flags ClobbersMemory and UsesStack, `mFreeRegisters` (registers the block does not use, for memory-operand addresses in the Beef backend), `mLines` (source line and column per text line), `mLocation` (text to append to an error).

Backend notes:
- LLVM: outputs are always early-clobber with tied inputs. A block that moves the stack pointer gets both an `~{rsp}` clobber and `alignstack`; both are needed (tested all four combinations at O3).
- LLVM: when a function uses rbx as base pointer (over-aligned local plus dynamic alloca), memory addresses go through a register and fixed rbx bindings are copied through a compiler-chosen one. `TestBasePointer` covers it.
- Beef backend: operands go through stack slots before their registers are loaded. Only registers the block touches are saved; callee-saved ones go through the prologue with unwind info. A UsesStack block forces an RBP frame. A compare used after a block becomes a real bool.
- `callersaved` on Win64 adds xmm6–15 when anything in the workspace enables AVX.

## Phase 6 state at handover

The implementing agent was stopped part-way through phase 6. No source file was left with a half-written edit, and nothing of its was still running.

Compile state:
- The C++ side last built cleanly (Debug x64) and no C++ source changed after that build.
- `IDE/src/ui/SourceEditWidgetContent.bf` compiled as part of a separately named IDE build and did not change after it.
- **No regression suite has been run since the phase 6 changes.** Run the commands under "Building and testing" first. Expected: `IDEHelper\Tests` 258/258 + 1/1, corlib 48/48, BeefLinq 42/42.

Done, and checked by driving the Debug DLL's exports from scripts and reading the output (not asserting tests, and never seen in a running IDE):
- Completion in mnemonic, operand, bracket, header and clobber contexts.
- Hover for mnemonics, registers, bindings, memory operands, labels, the `asm` keyword and `callersaved`.
- Go to definition and rename for bindings and labels; same-named ones in another asm block are untouched.
- Colouring of mnemonics, registers, bindings, labels and keywords.
- Errors while typing: an incomplete instruction gives errors only on its own line. An unclosed header without a body (`asm (`, `asm (in`, `clobbers(rax`) gives one error on its own line; this was the last C++ change (`BfReducer::CreateInlineAsmStatement`) and the compile-fail set has not been rerun since.
- Still cascades to the end of the file: an unclosed `asm {` and `mov rax, {`.

Written, only partly verified (all in `IDE/src/ui/SourceEditWidgetContent.bf`):
- Indentation inside asm bodies: new `IsInlineAsmKeywordBefore`, `IsInlineAsmBlockStart`, `IsInInlineAsm`; `GetLineEndColumn` treats each asm line as a complete statement.
- Enter no longer commits a completion when nothing is typed or the name is already complete, unless the user opened or navigated the list.
- One scripted typing run in a real IDE build got through 5 of 6 cases. Instructions, labels, `;`, a comment, a multi-line header and `if/else` + `asm` kept the right indent. One case was invalid (the first typed character was lost, probably a harness or focus problem) and one was not run. Blank lines appeared after `{` and before `}`, probably from the script, not confirmed.
- The completion list, documentation popup and hover have not been looked at in a running IDE.

Known bug, not fixed:
- Typing an uppercase mnemonic in the IDE corrupts it: `MOV EAX, EBX` became `movsd EAX, EBX`. `SelectEntry` in `IDE/src/ui/AutoComplete.bf` matches exact names case-sensitively and then falls back to the most recently used case-insensitive prefix match. Planned fix: have the compiler emit mnemonic and register entries in uppercase when the typed filter is all uppercase, after confirming the evaluator accepts uppercase names.

Not started:
- The uppercase fix above.
- Checking that a digit operand does not commit a register (`mov eax, 8` + Enter must not become `r8`).
- Repo tests: `IDE/Tests/CompileFail001/src/InlineAsm.bf` with its lines in `scripts/CompileFail.txt`; asm indent and autocomplete scripts, planned for `IDE/Tests/IndentTest` as `src/InlineAsm.bf` and `scripts/InlineAsm.txt` (scripts can call `ShowAutoComplete()` then `AssertAutocompleteEntry("x")`; use 32-bit register names because `test_ide.bat` also runs Win32).
- Table-driven asserting checks for completion, hover, goto, rename and colours.
- Crash fuzzing of the phase 6 paths, including with a second thread compiling.
- Mnemonic warm-up and `BfAsmTarget::Shutdown` checks, and confirming that builds without asm never start the warm-up.
- Checking operand narrowing against what the assembler accepts; x86-32 completion and hover; documentation requests; unused-variable analysis; unresolved generics.
- Icons: `label` and `token` completion entries have no icon in the IDE; left as it is.

Files touched in phase 6: `IDEHelper/Compiler/BfInlineAsm.h/.cpp`, `BfInlineAsmEvaluator.cpp`, `BfAutoComplete.h/.cpp`, `BfSourceClassifier.cpp`, `BfReducer.cpp`; `IDEHelper/DebugManager.cpp`; `IDE/src/ui/SourceEditWidgetContent.bf`.

## Scratch harness (`inline_asm_scratch/`)

The agent's scripts and test sources, copied from its temp folder without build output (1.7 MB). They are working tools, not repo tests: most have paths hard-coded to the original machine (`e:\BeefLSP\Beef` and a temp folder) and need editing before use. It is committed separately so it can be dropped before a merge. The local user name in paths was replaced with `USERNAME`.

- `ide.py`, `res.py`, `base.py`: Python harness that drives the Debug DLL's exports. Functions `complete`, `hover`, `goto`, `rename`, `colours`; the cursor is marked with `|` in the source text.
- `t1.py` to `t5.py`: completion, hover, goto/rename, errors while typing, colours. Run `python t1.py`.
- `resfuzz.py`: resolve-pass fuzzer. `python resfuzz.py <cursor|trunc|mut> <seed> [start] [count]`.
- `fuzz.py`, `fz.sh`: compile fuzzer (random live values, bindings, clobbers, memory operands).
- `rt.sh`, `bad.sh`, `cases/`: runtime and compile-fail suites per backend config. `bash rt.sh TestOg TestO0 TestO2 TestO3 TestAVX` (expected 36/36 each), `bash bad.sh bad TestO0` (expected 90 error lines).
- `rw.py`: edit helper that keeps CRLF line endings.
- `mkide.py`, `ideb.sh`: make a temporary copy of the IDE project with two test-only script commands (`TypeText`, `DumpText`) and build it as `IDE/dist/BeefIDE_asm_d.exe`, without touching `BeefIDE_d.exe` or tracked project files. Run `bash ideb.sh`.
- `ider.sh`, `typ/`: the scripted typing test. `bash ider.sh typ slow.txt` (or `fast.txt`), output in `typ/out.txt`; pass a larger time limit as the third argument for `slow.txt`.
- `crash_mut_*.txt`: fuzz inputs that crashed the compiler outside asm code (the pre-existing fixit crashes).

## Remaining work

Phase 6, IDE support (Beef IDE only):
1. Completion by cursor context, working in half-typed code:
   - Mnemonic position (line start, after `label:`, after a prefix, after `;`): mnemonics and prefixes only, not Beef keywords or locals.
   - Operand position: registers (narrowed to what the instruction accepts when cheap), this block's bindings, labels for direct branches, size keywords then `ptr`, segment names, and normal Beef completions (locals, fields, constants, `Foo.` members, `offsetof(Foo, `).
   - Header: `in`/`out`/`inout`/`clobbers` after `asm (` or a comma; registers and locals after the kind; normal expression completion after `=`; registers and `callersaved` inside `clobbers(`.
   - Icons for new entry types in `IDE/src/ui/AutoComplete.bf` (around the `switch (entryType)`).
   - Warm up the mnemonic list off the UI path; the first call takes 1–2 s in Debug.
2. Hover: mnemonic (operand forms, implicit reads and writes), register (size, full register, role in the block), binding (direction, type, fixed or compiler-chosen), memory-operand variable, label, and on the `asm` keyword the block's inferred clobbers, stack use and memory writes.
3. Go to definition, find references and rename for bindings and labels; Beef variables in operands must behave as in ordinary code.
4. Colouring: distinct classifications for registers, bindings, labels, mnemonics, size and segment keywords.
5. Editor typing helpers inside asm bodies: auto-indent, auto-closing brackets, anything that inserts `;` or reformats.
6. Live errors at the right ranges while typing, without unrelated errors on other lines.

Tests and platforms:
- Add asm compile-fail cases to `IDE/Tests/CompileFail001`: a `src/InlineAsm.bf` with `//FAIL` comments plus four lines in `scripts/CompileFail.txt`. It is driven by an IDE script (`bin/test_ide.bat`), so it needs a BeefIDE built from this source.
- Build and run on Linux x64 (SysV), then drop `BF_TEST_INLINE_ASM` from the test guard there. `TestCall`, `Trash` and `TestCallCallerSaved` are Windows-only and need SysV versions.
- Win32: run the tests once the 32-bit runtime libraries are rebuilt.
- Release with ThinLTO.
- An independent code review of the whole change.

Known limits (candidates for later):
- A block that mentions more non-local variables than there are free registers gives "Not enough free registers for the addresses of the variables…". Each mention of a dotted expression such as `holder.mValue` takes a register. Workaround: an `in` pointer binding. LLVM at O0 runs out sooner.
- On LLVM, a memory operand in an `ah/bh/ch/dh` instruction could get a register that cannot be encoded with it.
- Not supported yet, with clear errors: AVX-512 `{k}{z}` decorations, labels as data addresses, method symbols as operands, segment override on a Beef memory operand, vector types in bindings.
- `Assemble` rejects anything that needs a relocation.
- Bracket parsing quirks: a cast like `(int)-8` inside brackets splits at the `-`; `Foo<A,B>` splits operands at the comma; `8*rdx` (scale first) is not recognised as an index.
- Pre-existing compiler crashes found by fuzzing and left alone: `BfAutoComplete::FixitGetParamString` (`BfAutoComplete.cpp:3891`, fixits on an undefined call with a tuple argument) and `FixitGetMemberInsertPos` (`BfAutoComplete.cpp:3525`).

## Building and testing

Setup on a fresh machine: run `bin\build.bat` once. It downloads the dependency packages (LLVM 22.1.5 arrives in `BeefDep3.zip`) and builds the tools into `IDE\dist`.

Rebuild the compiler DLL after C++ changes (from the repo root):

```
bin\msbuild.bat IDEHelper\IDEHelper.vcxproj /p:Configuration=Debug /p:Platform=x64 /p:SolutionDir=<repo root>\ /v:m
```

Regression runs:

```
bin\msbuild.bat IDEHelper\Tests\CLib\CLib.vcxproj /p:Configuration=Debug /p:Platform=x64
IDE\dist\BeefBuild_d -proddir=IDEHelper\Tests -clean -test
IDE\dist\BeefBuild_d -proddir=BeefLibs\corlib -clean -test
IDE\dist\BeefBuild_d -proddir=IDEHelper\Tests\BeefLinq -test
```

Choosing the backend for a test project: `BfOptimizationLevel` under `[Configs.<Config>.Win64]` in `BeefSpace.toml`. `"OgPlus"` (the Win64 Debug default) is the Beef backend; `"O0"`, `"O2"`, `"O3"` are LLVM. `IntermediateType = "ObjectAndIRCode"` writes `.ll` files. To run the asm tests on LLVM, use a project with `BuildKind = "Test"` that includes `InlineAsm.bf`.

Repo C++ rules are in `CLAUDE.md` (NULL, `int32`-style types, `Beefy::String`/`Array`, extra parentheses in compound conditions).

## Not part of this work

- `BeefLibs/corlib/src/Runtime.bf`, `BeefRT/dbg/gc_raw.cpp`, `BeefRT/rt/Object.cpp`: unrelated edits by the repo owner, left uncommitted on the original machine and not on this branch.
- `bin/*.a`: untracked wasm runtime libraries on the original machine.

## Machine-local things that do not carry over

- `IDE/dist` binaries (git-ignored). On the original machine the Debug tools were rebuilt from HEAD; `BeefIDE_d.exe` and `BeefLsp_d.exe` there were stale and probably no longer start. The pre-rebuild binaries were kept in `IDE/dist/_backup_pre_inline_asm`.
- `IDE/dist/BeefIDE_asm_d.exe` and its `.pdb`, `__emit.zip` and `_0/_1/_2.txt` logs: a disposable IDE build from this source with the two test-only script commands. Rebuild it with `inline_asm_scratch/ideb.sh` if needed.
- The implementing agent's build output for its scratch projects stayed in a temp folder on the original machine. The scripts and sources are in `inline_asm_scratch/`.
