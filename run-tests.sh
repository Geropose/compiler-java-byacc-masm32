#!/usr/bin/env bash
# Runs the regression tests against build/compiler.jar.
#
# Usage: ./run-tests.sh
#
#   tests/lexer      only the lexer: token listing, errors, symbol table
#   tests/parser     the whole compiler
#   tests/semantic   the whole compiler
#   tests/codegen    the whole compiler
#   examples         the whole compiler
#
# Each program is compiled and the output is compared with the files in the
# "expected" folder next to it: <name>.txt is what the compiler prints and
# <name>.asm is the generated assembly (only programs without errors have
# one). Line endings are ignored in the comparison.
#
# The generated assembly targets MASM32, which only exists for Windows, so
# this script does not assemble or run it: run-tests.bat does.
#
# Results are left in build/test-output.
set -u
cd "$(dirname "$0")"

if [ ! -f build/compiler.jar ]; then
    echo "build/compiler.jar not found: run ./build.sh first" >&2
    exit 1
fi

out="build/test-output"
rm -rf "$out"
passed=0
failed=0
ok=1
test=""

fail() {
    echo "  FAIL $test: $1"
    ok=0
}

# check <expected file> <actual file> <what is being compared>
check() {
    if [ ! -f "$1" ]; then
        fail "$3: the expected file $1 is missing"
    elif [ ! -f "$2" ]; then
        fail "$3 was not produced"
    elif ! cmp -s <(tr -d '\r' < "$1") <(tr -d '\r' < "$2"); then
        fail "$3 differs: compare $1 with $2"
    fi
}

finish() {
    if [ "$ok" -eq 1 ]; then
        echo "  ok   $test"
        passed=$((passed + 1))
    else
        failed=$((failed + 1))
    fi
}

echo "=== lexer ==="
mkdir -p "$out/lexer"
for source in tests/lexer/*.txt; do
    name="$(basename "$source" .txt)"
    test="lexer/$name"
    ok=1
    if ! java -cp build/compiler.jar lexico.Main "$source" > "$out/lexer/$name.txt" 2> "$out/lexer/$name.err"; then
        fail "the lexer ended with an error, see $out/lexer/$name.err"
    fi
    check "tests/lexer/expected/$name.txt" "$out/lexer/$name.txt" "token listing"
    finish
done

# suite <folder with the programs> <name of the suite>
suite() {
    echo "=== $2 ==="
    mkdir -p "$out/$2"
    for source in "$1"/*.txt; do
        name="$(basename "$source" .txt)"
        test="$2/$name"
        ok=1
        if ! java -jar build/compiler.jar "$source" "$out/$2/$name.asm" > "$out/$2/$name.txt" 2> "$out/$2/$name.err"; then
            fail "the compiler ended with an error, see $out/$2/$name.err"
        fi
        check "$1/expected/$name.txt" "$out/$2/$name.txt" "compiler output"
        if [ -f "$1/expected/$name.asm" ]; then
            check "$1/expected/$name.asm" "$out/$2/$name.asm" "generated assembly"
        elif [ -f "$out/$2/$name.asm" ]; then
            fail "an .asm file was generated but none was expected"
        fi
        finish
    done
}

suite tests/parser parser
suite tests/semantic semantic
suite tests/codegen codegen
suite examples examples

echo
echo "$passed passed, $failed failed"
[ "$failed" -eq 0 ]
