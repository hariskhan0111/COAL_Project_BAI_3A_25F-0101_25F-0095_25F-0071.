@echo off
rem ===========================================================================
rem  test.bat - builds every test program with NASM (src\ and tests\ on the
rem  include path). Warnings are switched on (-w+all).
rem
rem  Then run them INSIDE DOSBox (they are 16-bit DOS programs):
rem
rem    TESTLOG > RESULT1.TXT     Part 1 logic tests            (181 checks)
rem    TESTP2  > RESULT2.TXT     Part 2 logic tests            (119 checks)
rem    ITEST   > RESULT3.TXT     integration: all 17 rows of Section 7.7,
rem                              keyboard handler, state machine, register
rem                              preservation                  (185 checks)
rem    TTIMER  > RESULT4.TXT     timer vs. the real-time clock (3 checks, ~15 s)
rem    DEMO2                     watch the autoplay bot (any key quits)
rem    SHOTS                     screenshot scenes (a key moves to the next one)
rem
rem  The last line of each result file is  TOTAL PASS=xxxx FAIL=0000
rem ===========================================================================
nasm -w+all -f bin -I src\ -I tests\ tests\testlog.asm -o TESTLOG.COM
if errorlevel 1 goto failed
nasm -w+all -f bin -I src\ -I tests\ tests\testp2.asm  -o TESTP2.COM
if errorlevel 1 goto failed
nasm -w+all -f bin -I src\ -I tests\ tests\itest.asm   -o ITEST.COM
if errorlevel 1 goto failed
nasm -w+all -f bin -I src\ -I tests\ tests\ttimer.asm  -o TTIMER.COM
if errorlevel 1 goto failed
nasm -w+all -f bin -I src\ -I tests\ tests\demo2.asm   -o DEMO2.COM
if errorlevel 1 goto failed
nasm -w+all -f bin -I src\ -I tests\ tests\shots.asm   -o SHOTS.COM
if errorlevel 1 goto failed
echo All test programs built. Now run them in DOSBox (see the list above).
goto end
:failed
echo BUILD FAILED
:end
