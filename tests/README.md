# Tests

Regression tests: each one is a program in the source language together with
the output the compiler is known to give for it.

| Folder | Programs | What runs | What they cover |
|---|---|---|---|
| `lexer/` | 20 | only the lexer (`lexico.Main`) | constants and their ranges, identifiers, reserved words, comments, strings, operators, line counting |
| `parser/` | 10 | the whole compiler | one valid program per language feature, and a program with syntax errors |
| `semantic/` | 17 | the whole compiler | scopes, declarations, types, `from`, `comptime`, functions, classes, inheritance, constant folding |
| `codegen/` | 13 | the whole compiler | expressions, control flow, functions, objects, inheritance and the four runtime checks |

The example programs in [`../examples`](../examples) are run in the same way,
which makes 66 tests in total.

## Expected files

Next to the programs of each folder there is an `expected` folder with, for a
program `name.txt`:

| File | Content | Compared by |
|---|---|---|
| `name.txt` | everything the compiler prints: triples, errors, warnings, symbol table | both scripts |
| `name.asm` | the generated assembly. Only programs without errors have one | both scripts |
| `name.run.txt` | what the assembled program prints | `run-tests.bat`, when MASM32 is installed |

A test fails if any of these differ, if the compiler ends with an exception, or
if it writes an `.asm` file for a program that is expected to have errors.

The test programs keep their original Windows line endings and the expected
files were generated on Windows, so `.gitattributes` stores this folder byte
for byte. `run-tests.bat` compares the files exactly. `run-tests.sh` ignores
line endings, because on other systems the compiler prints `\n`.

The comments at the top of each program say, in Spanish, what the program
checks and what it should print.

## Running

From the root of the repository, after building:

```
run-tests.bat        (Windows)
./run-tests.sh       (Linux or Git Bash)
```

The results are written to `build/test-output/<folder>/`, with the same file
names as the expected ones, plus `name.err` with anything the compiler wrote
to standard error.

## Adding or updating a test

1. Add the program as `tests/<folder>/<name>.txt`.
2. Run the tests. The new one fails because it has no expected files.
3. Read `build/test-output/<folder>/<name>.txt` (and `.asm`, `.run.txt`) and
   make sure they are right.
4. Copy those files to `tests/<folder>/expected/`.

The same steps apply after a change in the compiler that is meant to alter
its output. Do the last step on Windows with MASM32 if the `.run.txt` files
are affected.
