PD=/c/Users/USERNAME/AppData/Local/Python/pythoncore-3.14-64
BRK=1 PATH=$PD:$PATH timeout 280 "/c/Program Files/LLVM/bin/lldb.exe" --batch -o run -o "bt 45" -k "bt 45" -- C:/Users/USERNAME/AppData/Local/Python/pythoncore-3.14-64/python.exe "$@" 2>&1 | grep -v "python314\|libffi" | cut -c1-230
