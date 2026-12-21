@echo off
rem ---------------------------------------------------------------------
rem Assembles and links a .asm file produced by the compiler, then runs
rem the resulting program. Windows only: it needs the MASM32 SDK.
rem
rem Usage: assemble.bat [--no-run] file.asm
rem
rem MASM32 is taken from the MASM32_HOME environment variable, or from
rem C:\masm32 (its default install folder). The .obj and .exe files are
rem written next to the .asm file.
rem ---------------------------------------------------------------------
setlocal
set "RUN=1"
if "%~1"=="--no-run" set "RUN=0"
if "%~1"=="--no-run" shift

if "%~1"=="" (
    echo Usage: assemble.bat [--no-run] file.asm
    exit /b 1
)
if not exist "%~1" (
    echo ERROR: file not found: %~1
    exit /b 1
)

set "MASM=%MASM32_HOME%"
if not defined MASM set "MASM=C:\masm32"
if not exist "%MASM%\bin\ml.exe" (
    echo ERROR: MASM32 was not found in %MASM%. Install it or set MASM32_HOME.
    exit /b 1
)

rem The generated code includes windows.inc, kernel32.inc and msvcrt.inc
rem without a path, so the include and library folders are given here.
rem ml.exe and link.exe are called with their full path because another
rem program named link may come first in the PATH.
pushd "%~dp1"
"%MASM%\bin\ml.exe" /c /coff /nologo /I"%MASM%\include" "%~nx1"
if errorlevel 1 goto :failed
"%MASM%\bin\link.exe" /nologo /SUBSYSTEM:CONSOLE /LIBPATH:"%MASM%\lib" "%~n1.obj"
if errorlevel 1 goto :failed
popd

if "%RUN%"=="0" exit /b 0
"%~dpn1.exe"
exit /b %ERRORLEVEL%

:failed
popd
echo *** Could not assemble or link %~nx1 ***
exit /b 1
