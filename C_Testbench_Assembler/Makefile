main: model.c FuncDef.c FuncDef.h assembler.c
	gcc -std=c23 model.c FuncDef.c -o model
	gcc -std=c23 assembler.c -o assembler

.PHONY:
	rm -f model.exe
	rm -f assembler.exe