@echo off
for /f "usebackq tokens=*" %%i in (`"E:\BeefLSP\Beef\bin\vswhere" -prerelease -latest -products * -property installationPath`) do set "VI=%%i"
call "%VI%\VC\Auxiliary\Build\vcvars64.bat" >nul
cd /d %~dp0
set R=E:\BeefLSP\Beef
set L=
for %%f in (%R%\extern\llvm_win64_22_1_5\Debug\lib\LLVM*.lib) do call set L=%%L%% %%~nxf
cl /nologo /std:c++17 /MTd /Zi /EHsc /W0 /bigobj /D_DEBUG /DWIN32 /D_WINDOWS /I%R% /I%R%\IDEHelper /I%R%\BeefySysLib\platform\win /I%R%\BeefySysLib\third_party /I%R%\extern\llvm-project_22_1_5\llvm\include /I%R%\extern\llvm_win64_22_1_5\include main.cpp %R%\IDEHelper\Compiler\BfInlineAsm.cpp /Fe:h.exe /link /LIBPATH:%R%\extern\llvm_win64_22_1_5\Debug\lib %R%\IDE\dist\x64\Debug\BeefySysLib_static_d.lib rpcrt4.lib cabinet.lib winmm.lib user32.lib gdi32.lib oleaut32.lib dbghelp.lib iphlpapi.lib LLVMX86AsmParser.lib LLVMX86Desc.lib LLVMX86Info.lib LLVMMCParser.lib LLVMMC.lib LLVMMCDisassembler.lib LLVMDebugInfoCodeView.lib LLVMDebugInfoDWARFLowLevel.lib LLVMBinaryFormat.lib LLVMTargetParser.lib LLVMSupport.lib LLVMDemangle.lib LLVMCodeGenTypes.lib LLVMCore.lib LLVMRemarks.lib LLVMBitstreamReader.lib ntdll.lib advapi32.lib ole32.lib shell32.lib uuid.lib ws2_32.lib psapi.lib
