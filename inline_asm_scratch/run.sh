#!/bin/bash
S=/c/Users/USERNAME/AppData/Local/Temp/claude/s/380795802415/scratchpad
for n in "$@"; do echo "=== $n"; timeout 180 ${BB:-/e/BeefLSP/Beef/IDE/dist/BeefBuild_d.exe} -proddir="$(cygpath -aw $S/cases/$n)" $X 2>&1 | cut -c1-400; echo "rc ${PIPESTATUS[0]}"; done
