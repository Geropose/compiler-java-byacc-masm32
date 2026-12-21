@echo off
rem ---------------------------------------------------------------------
rem Runs the regression tests against build\compiler.jar.
rem
rem Usage: run-tests.bat
rem
rem   tests\lexer      only the lexer: token listing, errors, symbol table
rem   tests\parser     the whole compiler
rem   tests\semantic   the whole compiler
rem   tests\codegen    the whole compiler
rem   examples         the whole compiler
rem
rem Each program is compiled and the output is compared with the files in
rem the "expected" folder next to it: <name>.txt is what the compiler
rem prints and <name>.asm is the generated assembly (only programs without
rem errors have one). If MASM32 is installed, each .asm is also assembled
rem and run, and what the program prints is compared with <name>.run.txt.
rem
rem Results are left in build\test-output.
rem ---------------------------------------------------------------------
setlocal
cd /d "%~dp0"
set "ROOT=%~dp0"

if not exist build\compiler.jar (
    echo build\compiler.jar not found: run build.bat first
    exit /b 1
)

set "MASM=%MASM32_HOME%"
if not defined MASM set "MASM=C:\masm32"
set "HAVE_MASM=0"
if exist "%MASM%\bin\ml.exe" set "HAVE_MASM=1"
if "%HAVE_MASM%"=="0" (
    echo NOTE: MASM32 was not found in %MASM%. The generated .asm files are
    echo compared with the expected ones, but they are not assembled or run.
)

if exist build\test-output rmdir /S /Q build\test-output
set /a PASSED=0
set /a FAILED=0

echo === lexer ===
mkdir build\test-output\lexer
for %%f in (tests\lexer\*.txt) do call :lexer_test "%%~nf"
call :suite tests\parser parser
call :suite tests\semantic semantic
call :suite tests\codegen codegen
call :suite examples examples

echo.
echo %PASSED% passed, %FAILED% failed
if not "%FAILED%"=="0" exit /b 1
exit /b 0

rem --- %1 = folder with the programs, %2 = name of the suite
:suite
echo === %2 ===
mkdir build\test-output\%2
for %%f in (%1\*.txt) do call :compiler_test %1 %2 "%%~nf"
goto :eof

rem --- %1 = test name
:lexer_test
set "OK=1"
set "TEST=lexer/%~1"
java -cp build\compiler.jar lexico.Main "tests/lexer/%~1.txt" > "build\test-output\lexer\%~1.txt" 2> "build\test-output\lexer\%~1.err"
if errorlevel 1 call :fail "the lexer ended with an error, see build\test-output\lexer\%~1.err"
call :check "tests\lexer\expected\%~1.txt" "build\test-output\lexer\%~1.txt" "token listing"
goto :finish

rem --- %1 = folder with the programs, %2 = name of the suite, %3 = test name
:compiler_test
set "OK=1"
set "TEST=%~2/%~3"
set "SRC=%~1"
set "EXP=%~1\expected"
set "OUT=build\test-output\%~2"
rem Forward slashes: the compiler prints the path of the .asm file, and
rem the expected output has to be the same on every system.
java -jar build\compiler.jar "%SRC:\=/%/%~3.txt" "build/test-output/%~2/%~3.asm" > "%OUT%\%~3.txt" 2> "%OUT%\%~3.err"
if errorlevel 1 call :fail "the compiler ended with an error, see %OUT%\%~3.err"
call :check "%EXP%\%~3.txt" "%OUT%\%~3.txt" "compiler output"
if exist "%EXP%\%~3.asm" call :check "%EXP%\%~3.asm" "%OUT%\%~3.asm" "generated assembly"
if not exist "%EXP%\%~3.asm" if exist "%OUT%\%~3.asm" call :fail "an .asm file was generated but none was expected"
if "%HAVE_MASM%"=="1" if exist "%OUT%\%~3.asm" call :run_test "%~3"
goto :finish

rem --- %1 = test name. Assembles, links and runs the generated program
:run_test
call "%ROOT%assemble.bat" --no-run "%OUT%\%~1.asm" > "%OUT%\%~1.build.log" 2>&1
if not exist "%OUT%\%~1.exe" (
    call :fail "could not assemble or link, see %OUT%\%~1.build.log"
    goto :eof
)
"%OUT%\%~1.exe" > "%OUT%\%~1.run.txt" 2>&1
call :check "%EXP%\%~1.run.txt" "%OUT%\%~1.run.txt" "program output"
goto :eof

rem --- %1 = expected file, %2 = actual file, %3 = what is being compared
:check
if not exist "%~1" (
    call :fail "%~3: the expected file %~1 is missing"
    goto :eof
)
if not exist "%~2" (
    call :fail "%~3 was not produced"
    goto :eof
)
fc /b "%~1" "%~2" >nul 2>&1
if errorlevel 1 call :fail "%~3 differs: compare %~1 with %~2"
goto :eof

:fail
echo   FAIL %TEST%: %~1
set "OK=0"
goto :eof

:finish
if "%OK%"=="1" echo   ok   %TEST%
if "%OK%"=="1" set /a PASSED+=1
if "%OK%"=="0" set /a FAILED+=1
goto :eof
