S=/c/Users/USERNAME/AppData/Local/Temp/claude/s/380795802415/scratchpad
timeout 180 /e/BeefLSP/Beef/IDE/dist/BeefBuild_d.exe -proddir="$(cygpath -aw $S/cases/${1:-bad})" -config=${2:-TestO0} -platform=${3:-Win64} 2>&1 | sed -E 's/ in c:.*scratchpad.*src.([A-Za-z]+\.bf)/ \1/'; echo "rc ${PIPESTATUS[0]}"
