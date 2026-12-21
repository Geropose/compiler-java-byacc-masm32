@echo off
rem ---------------------------------------------------------------------
rem Builds the compiler: generates the parser with BYACC/J, compiles the
rem Java sources and packages build\compiler.jar.
rem
rem Usage: build.bat
rem
rem Requirements: a JDK (8 or newer) and BYACC/J. The BYACC/J executable is
rem taken from the BYACCJ environment variable, or from "byaccj" on the
rem PATH, or from tools\yacc.exe inside this repository.
rem ---------------------------------------------------------------------
setlocal
cd /d "%~dp0"

rem --- javac and jar: from the PATH, or from JAVA_HOME
set "CMD_JAVAC="
set "CMD_JAR="
where javac >nul 2>&1
if not errorlevel 1 (
    set "CMD_JAVAC=javac"
    set "CMD_JAR=jar"
    goto :java_found
)
if defined JAVA_HOME if exist "%JAVA_HOME%\bin\javac.exe" (
    set "CMD_JAVAC=%JAVA_HOME%\bin\javac.exe"
    set "CMD_JAR=%JAVA_HOME%\bin\jar.exe"
    goto :java_found
)
echo ERROR: javac and jar were not found. Install a JDK and add it to the PATH or set JAVA_HOME.
goto :failed
:java_found

rem --- BYACC/J
set "CMD_BYACC="
if defined BYACCJ set "CMD_BYACC=%BYACCJ%"
if defined CMD_BYACC goto :byacc_found
where byaccj >nul 2>&1
if not errorlevel 1 (
    set "CMD_BYACC=byaccj"
    goto :byacc_found
)
if exist "%~dp0tools\yacc.exe" (
    set "CMD_BYACC=%~dp0tools\yacc.exe"
    goto :byacc_found
)
echo ERROR: BYACC/J was not found.
echo Set BYACCJ to its executable, put byaccj on the PATH, or copy yacc.exe to tools\.
goto :failed
:byacc_found

echo === 1. Generating the parser with BYACC/J ===
if exist build rmdir /S /Q build
mkdir build\generated\parser
mkdir build\classes
rem BYACC/J writes Parser.java, ParserVal.java and y.output in the current directory
pushd build\generated\parser
"%CMD_BYACC%" -J -Jpackage=parser -v ..\..\..\src\parser\gramatica.y
if errorlevel 1 (
    popd
    goto :failed
)
popd

echo === 2. Compiling (the result runs on Java 8 or newer) ===
rem javac finds the rest of the classes through the source path.
rem --release needs JDK 9 or newer; JDK 8 takes -source and -target.
set "ENTRY_POINTS=src\parser\Compilador.java src\lexico\Main.java"
"%CMD_JAVAC%" --release 8 -Xlint:-options -encoding UTF-8 -d build\classes -sourcepath "src;build\generated" %ENTRY_POINTS% 2>nul
if errorlevel 1 (
    "%CMD_JAVAC%" -source 1.8 -target 1.8 -encoding UTF-8 -d build\classes -sourcepath "src;build\generated" %ENTRY_POINTS%
    if errorlevel 1 goto :failed
)

echo === 3. Packaging build\compiler.jar (with the lexer tables inside) ===
"%CMD_JAR%" cfe build\compiler.jar parser.Compilador -C build\classes . matrices
if errorlevel 1 goto :failed

echo.
echo Done. Usage:
echo     java -jar build\compiler.jar ^<source file^> [output.asm]
endlocal
exit /b 0

:failed
echo *** BUILD FAILED. See the messages above. ***
endlocal
exit /b 1
