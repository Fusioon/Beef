exec(open(__file__.replace('p3e.py','rw.py')).read())
rw('IDEHelper.vcxproj',[('''    <ClCompile Include="Compiler\\BfInlineAsm.cpp" />
''','''    <ClCompile Include="Compiler\\BfInlineAsm.cpp" />
    <ClCompile Include="Compiler\\BfInlineAsmEvaluator.cpp" />
''')])
rw('IDEHelper.vcxproj.filters',[('''    <ClCompile Include="Compiler\\BfInlineAsm.cpp">
      <Filter>Compiler</Filter>
    </ClCompile>
''','''    <ClCompile Include="Compiler\\BfInlineAsm.cpp">
      <Filter>Compiler</Filter>
    </ClCompile>
    <ClCompile Include="Compiler\\BfInlineAsmEvaluator.cpp">
      <Filter>Compiler</Filter>
    </ClCompile>
''')])
rw('CMakeLists.txt',[('''    Compiler/BfInlineAsm.cpp
''','''    Compiler/BfInlineAsm.cpp
    Compiler/BfInlineAsmEvaluator.cpp
''')])
