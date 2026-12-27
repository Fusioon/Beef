#!/bin/bash
S=/c/Users/USERNAME/AppData/Local/Temp/claude/s/380795802415/scratchpad
cp /e/BeefLSP/Beef/IDEHelper/Tests/src/InlineAsm.bf $S/cases/rt/src/
for c in "$@"; do echo "=== $c"; timeout 300 /e/BeefLSP/Beef/IDE/dist/BeefBuild_d.exe -proddir="$(cygpath -aw $S/cases/rt)" -config=$c -platform=Win64 -test 2>&1 | cut -c1-500; echo "rc ${PIPESTATUS[0]}"; done
