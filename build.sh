#!/usr/bin/env bash
# Builds the compiler: generates the parser with BYACC/J, compiles the Java
# sources and packages build/compiler.jar.
#
# Usage: ./build.sh
#
# Requirements: a JDK (8 or newer) and BYACC/J. The BYACC/J executable is taken
# from the BYACCJ environment variable, or from "byaccj" on the PATH, or from
# tools/yacc(.exe) inside this repository.
set -eu
cd "$(dirname "$0")"
root="$(pwd)"

if ! command -v javac >/dev/null 2>&1 || ! command -v jar >/dev/null 2>&1; then
    echo "ERROR: javac and jar were not found. Install a JDK and add it to the PATH." >&2
    exit 1
fi

byacc="${BYACCJ:-}"
if [ -z "$byacc" ]; then
    if command -v byaccj >/dev/null 2>&1; then
        byacc="byaccj"
    elif [ -x "$root/tools/yacc" ]; then
        byacc="$root/tools/yacc"
    elif [ -f "$root/tools/yacc.exe" ]; then
        byacc="$root/tools/yacc.exe"
    else
        echo "ERROR: BYACC/J was not found." >&2
        echo "Set BYACCJ to its executable, put byaccj on the PATH, or copy it to tools/." >&2
        exit 1
    fi
fi

# Windows JDKs take ';' between the entries of a path list
separator=":"
case "$(uname -s)" in
    MINGW*|MSYS*|CYGWIN*) separator=";" ;;
esac

echo "=== 1. Generating the parser with BYACC/J ==="
rm -rf build
mkdir -p build/generated/parser build/classes
# BYACC/J writes Parser.java, ParserVal.java and y.output in the current directory
(cd build/generated/parser && "$byacc" -J -Jpackage=parser -v ../../../src/parser/gramatica.y)

echo "=== 2. Compiling (the result runs on Java 8 or newer) ==="
# javac finds the rest of the classes through the source path
entry_points="src/parser/Compilador.java src/lexico/Main.java"
sources="src${separator}build/generated"
# --release needs JDK 9 or newer; JDK 8 takes -source and -target
if ! javac --release 8 -Xlint:-options -encoding UTF-8 -d build/classes -sourcepath "$sources" $entry_points 2>/dev/null; then
    javac -source 1.8 -target 1.8 -encoding UTF-8 -d build/classes -sourcepath "$sources" $entry_points
fi

echo "=== 3. Packaging build/compiler.jar (with the lexer tables inside) ==="
jar cfe build/compiler.jar parser.Compilador -C build/classes . matrices

echo
echo "Done. Usage:"
echo "    java -jar build/compiler.jar <source file> [output.asm]"
