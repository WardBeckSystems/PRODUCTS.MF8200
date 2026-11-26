echo off
del 8205otl.21k

g21k -c 8205init.asm 8205otl.asm
ld21k -map 8205init.o 8205otl.o -o 8205otl.21k -a ezkit.ach -x -s
del *.o

rem asm21k 8205init.asm
rem asm21k 8205otl.asm
rem ld21k -map 8205init.obj 8205otl.obj -o 8205otl.21k -a 8205arch.ach -x -s
rem del *.obj

