@echo off
rem ===========================================================================
rem  build.bat - builds MARIO.COM (the game) with NASM
rem  Run it in the project folder (the one that contains src\ and tests\).
rem ===========================================================================
nasm -f bin -I src\ src\mario.asm -o MARIO.COM
if errorlevel 1 goto failed
echo Built MARIO.COM
echo Run it inside DOSBox:  MARIO
goto end
:failed
echo BUILD FAILED
:end
