# ider.sh <projdir> <script>
timeout ${3:-150} /e/BeefLSP/Beef/IDE/dist/BeefIDE_asm_d.exe "-proddir=$(cygpath -aw $1)" "-test=$(cygpath -aw $1/scripts/$2)" 2>&1; echo "exit $?"
