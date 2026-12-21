# Errors

What each stage of the compiler detects, with examples. The messages are
quoted exactly as the compiler prints them, in Spanish, with their meaning
next to them. The examples on this page are real output.

- [How errors are reported](#how-errors-are-reported)
- [Lexical errors](#lexical-errors)
- [Syntax errors](#syntax-errors)
- [Semantic errors](#semantic-errors)
- [Runtime errors](#runtime-errors)
- [What is not detected](#what-is-not-detected)

## How errors are reported

The three compile-time stages add their errors to one list, which is printed
sorted by line after the intermediate code:

```
ERRORES
Linea 4: ERROR LEXICO - la constante entera "300$s" esta fuera del rango -128 a 127.
Linea 4: ERROR SINTACTICO - falta la expresion despues de ':='.

WARNINGS
(ninguno)

No se genera codigo Assembler por errores de compilacion.
```

- Each line has the line number, the stage (`LEXICO`, `SINTACTICO` or
  `SEMANTICO`) and the description.
- Errors on the same line appear in the order they were found.
- The compiler does not stop at the first error. It reports as many as it can
  in one run.
- Warnings are listed separately and do not prevent code generation. There is
  one warning, for identifiers that are too long.
- With at least one error the `.asm` file is not written and the last line
  above is printed instead.
- The exit code of the compiler is 0 in both cases; the listing is the only
  place where the errors are shown.

Three situations are reported outside this list:

| Situation | What happens |
|---|---|
| No source file given | `Error: Debe indicar el archivo a compilar` |
| The source file does not exist | The compiler ends with a Java exception (`NoSuchFileException`) |
| The `.asm` file cannot be written, for example because its folder does not exist | `No se pudo escribir el assembler en <path>` |

## Lexical errors

Detected by the automaton and its actions while the tokens are formed. The
token that caused the error is discarded and the analysis continues with the
next character, so the parser usually reports a second error on the same line
for the piece that is now missing.

### Example

```
demo
shortint count;
begin
    count := 300$s;
    Count := 1$s;
    count := 25;
    count := 1$s # 2$s;
    pout("never closed);
end
```

```
Linea 4: ERROR LEXICO - la constante entera "300$s" esta fuera del rango -128 a 127.
Linea 4: ERROR SINTACTICO - falta la expresion despues de ':='.
Linea 5: ERROR LEXICO - el identificador "Count" tiene mayusculas; los identificadores van solo en minusculas.
Linea 5: ERROR SINTACTICO - sentencia ejecutable invalida; se descarta hasta el ';'.
Linea 6: ERROR LEXICO - constante entera sin el sufijo $s
Linea 6: ERROR SINTACTICO - falta la expresion despues de ':='.
Linea 7: ERROR LEXICO - caracter no perteneciente al alfabeto del lenguaje ('#')
Linea 7: ERROR SINTACTICO - falta un operador entre dos operandos.
Linea 8: ERROR LEXICO - cadena sin cerrar; la cadena empieza aca.
Linea 10: ERROR SINTACTICO - construccion invalida (syntax error).
```

### Messages

| Message | Meaning |
|---|---|
| `caracter no perteneciente al alfabeto del lenguaje ('c')` | A character that cannot start any token, such as `@`, `#` or a lone `_` |
| `el identificador "x" tiene mayusculas; los identificadores van solo en minusculas.` | An identifier with an uppercase letter |
| `constante entera sin el sufijo $s` | Digits that are not followed by `$s` or by a point |
| `se esperaba s despues de $` | `$` after the digits, but not `$s` |
| `la constante entera "x" esta fuera del rango -128 a 127.` | An integer constant too large or too small for `shortint` |
| `la parte decimal es obligatoria despues del punto` | A number that ends with the point, such as `3.` |
| `falta el exponente despues de la s` | A floating point constant with the `s` but no exponent digits, such as `1.2s` |
| `la constante de punto flotante "x" esta fuera del rango permitido.` | A floating point constant outside the `singlef` range |
| `la constante de punto flotante "x" esta mal formada o fuera de rango permitido.` | A floating point constant that cannot be converted to a number |
| `se esperaba = despues de : o de !` | `:` or `!` not followed by `=` |
| `cadena sin cerrar; la cadena empieza aca.` | The file ended inside a string. The line is the one where the string starts |
| `caracter inesperado` | Fallback for a token cut short in a state without a message of its own |

Warning:

| Message | Meaning |
|---|---|
| `el identificador "x" supera los 22 caracteres y se trunca a "y".` | The identifier is longer than 22 characters. It is still valid, with the shortened name |

Comments are skipped before any of this applies, so a comment can contain
anything.

## Syntax errors

Detected by the parser. The grammar has error rules for the most common
mistakes; each one gives a specific message and lets the analysis continue
from a known point, usually the next `;`.

### Example

```
demo
shortint a, b
singlef x;
begin
    a := 1$s
    b = 2$s;
    if a > b)
        pout("a");
    end_if;
    from a := 0$s to 3$s repeat
        pout(a);
    x := 1.5 + ;
    pout();
end
```

```
Linea 2: ERROR SINTACTICO - falta ';' al final de la declaracion de variables.
Linea 5: ERROR SINTACTICO - falta ';' al final de la asignacion.
Linea 6: ERROR SINTACTICO - la asignacion se escribe con ':=', no con '='.
Linea 7: ERROR SINTACTICO - falta el '(' que abre la condicion del if.
Linea 10: ERROR SINTACTICO - falta algun elemento en el encabezado del from (id, ':=', to, by o constantes).
Linea 12: ERROR SINTACTICO - falta el operando despues de '+'.
Linea 13: ERROR SINTACTICO - falta el argumento de la sentencia pout.
```

A missing `;` is reported on the line where it should have been written, not
on the line of the token that revealed it.

### Messages

Program structure:

| Message | Meaning |
|---|---|
| `falta el nombre del programa.` | The file does not start with an identifier |
| `falta el begin que abre las sentencias ejecutables.` | Statements start without `begin` |
| `falta el end que cierra el programa.` | The file ends without the final `end` |

Missing separators:

| Message | Meaning |
|---|---|
| `falta ';' al final de ...` | A missing `;` after a variable, `comptime` or object declaration, an assignment, `pout`, `ret`, `extends`, `if`, a `from` block, a class, a method or an auto function. The message names which one |
| `falta ',' entre las variables de la declaracion.` | Two names in a declaration without a comma |

Declarations:

| Message | Meaning |
|---|---|
| `falta el tipo en la declaracion comptime.` | `comptime` followed directly by the names |
| `falta el nombre de la funcion.` / `falta el nombre de la funcion auto.` | A function header without a name |
| `la funcion debe tener al menos un parametro.` / `la funcion auto debe tener al menos un parametro.` / `el metodo debe tener al menos un parametro.` | An empty parameter list |
| `falta el nombre del parametro formal.` / `falta el tipo del parametro formal.` | An incomplete parameter |
| `la funcion auto no tiene ninguna sentencia ret.` | An auto function has no `ret` to take its type from |
| `falta el codigo en la declaracion de la clase.` | A class header with only one identifier |
| `falta el nombre o la lista de clases despues de extends.` | `extends;` |

Statements and expressions:

| Message | Meaning |
|---|---|
| `la asignacion se escribe con ':=', no con '='.` | `=` used in an assignment statement |
| `en una asignacion dentro de una expresion va '=', no ':='.` | `:=` used in an assignment inside an expression |
| `no se permite anidamiento de asignaciones en expresiones.` | An assignment inside an expression that contains another one |
| `falta la expresion despues de ':='.` | Nothing valid after the assignment operator |
| `falta el operando despues de '+'.` | An operator (any of `+ - * /`) without its right operand |
| `falta un operador entre dos operandos.` | Two operands in a row |
| `la expresion de la asignacion es invalida.` | Any other mistake in the expression of an assignment |
| `falta el '(' que abre la condicion del if.` / `falta el ')' que cierra la condicion del if.` / `faltan los parentesis de la condicion del if.` | Parentheses missing around the condition |
| `la condicion del if es invalida.` | Any other mistake in the condition |
| `falta end_if.` | An `if` that is not closed |
| `falta algun elemento en el encabezado del from (id, ':=', to, by o constantes).` | An incomplete `from` header. Also given when a limit is not a constant |
| `falta el cuerpo del from despues de repeat.` | `repeat` followed by `;` |
| `falta el argumento de la sentencia pout.` | `pout()` |
| `falta el ')' que cierra los parametros del metodo.` | A method call that is not closed |

General:

| Message | Meaning |
|---|---|
| `sentencia ejecutable invalida; se descarta hasta el ';'.` | A statement that matches no rule. Everything up to the next `;` is skipped |
| `declaracion invalida; se descarta hasta el ';'.` | The same, among the declarations |
| `miembro de clase invalido; se descarta hasta el ';'.` | The same, inside a class |
| `construccion invalida (syntax error).` | An error that no specific rule explained |
| `no se pudo recuperar del error; se abandona el analisis.` | The parser could not resynchronize and stops |

Since expressions have no grouping parentheses or unary minus, writing them
gives syntax errors too:

```
b := (a + 1$s) * 2$s;
```

```
Linea 5: ERROR SINTACTICO - falta ';' al final de la asignacion.
Linea 5: ERROR SINTACTICO - sentencia ejecutable invalida; se descarta hasta el ';'.
```

## Semantic errors

Detected in the grammar actions, as each construct is recognized. An
expression that contains an error is given an internal error type that every
enclosing operation ignores, so a mistake is reported once.

### Example

```
demo
shortint a;
singlef x;
shortint a;
shortint function twice(shortint v)
begin
    ret(v * 2$s);
end;
begin
    x := a;
    a := x + 1$s;
    b := 1$s;
    a := twice(1$s, 2$s);
    a := twice(2.0);
    a := 10$s / 0$s;
    a := 100$s + 100$s;
    twice := 1$s;
end
```

```
Linea 4: ERROR SEMANTICO - a ya fue declarada en este ambito como variable.
Linea 10: ERROR SEMANTICO - falta la conversion tosf para asignar un shortint a un singlef.
Linea 11: ERROR SEMANTICO - no se puede operar un singlef con un shortint sin tosf.
Linea 12: ERROR SEMANTICO - la variable b no fue declarada.
Linea 13: ERROR SEMANTICO - twice recibe 1 parametro y se le pasan 2.
Linea 14: ERROR SEMANTICO - el parametro 1 de twice es shortint y se le pasa un singlef.
Linea 15: ERROR SEMANTICO - division por cero en una expresion conocida en compilacion.
Linea 16: ERROR SEMANTICO - la operacion da 200, que esta fuera del rango de shortint.
Linea 17: ERROR SEMANTICO - twice es una funcion y no se puede usar como variable.
```

### Messages

In the messages, `x`, `f`, `a` and `b` stand for names and `T` for a type.

Declarations and uses:

| Message | Meaning |
|---|---|
| `x ya fue declarada en este ambito como variable.` | The name is already declared in this scope. The message says as what |
| `la variable x no fue declarada.` / `la funcion f no fue declarada.` / `el objeto x no fue declarado.` / `la clase a no fue declarada.` | The name is not visible from this scope |
| `x es una funcion y no se puede usar como variable.` | The name exists but is the wrong kind of thing for this place. The message says what it is and how it was used: as a variable, a function, an object, a class or the control variable of a `from` |

Types:

| Message | Meaning |
|---|---|
| `no se puede operar un T con un T sin tosf.` / `no se puede comparar un T con un T sin tosf.` | Operands of different types |
| `falta la conversion tosf para asignar un shortint a un singlef.` | An assignment that needs `tosf` |
| `no se puede asignar un singlef a un shortint.` | An assignment between types with no conversion |
| `tosf solo convierte expresiones enteras.` | `tosf` applied to a `singlef` |

Values known at compile time:

| Message | Meaning |
|---|---|
| `division por cero en una expresion conocida en compilacion.` | A division whose divisor is a constant zero |
| `la operacion da 200, que esta fuera del rango de shortint.` | An operation between constants with a result outside the type |
| `a la variable comptime x solo se le puede asignar un valor conocido en compilacion.` | A `comptime` variable assigned from something that is only known at run time |
| `no se puede asignar la variable comptime x dentro de un if o un from.` | A `comptime` variable assigned inside a control structure |
| `la variable comptime x se usa antes de tener un valor.` | A `comptime` variable used before its first assignment |

`from`:

| Message | Meaning |
|---|---|
| `la variable de control del from tiene que ser shortint.` | A `singlef` control variable |
| `el valor inicial del from tiene que ser una constante entera.` (also `el valor final`, `el paso`) | A floating point constant in the header |
| `el paso del bucle from debe ser estrictamente positivo.` | A step that is zero or negative |
| `la variable del from se pasa del rango de shortint en la ultima vuelta.` | The last step would take the control variable out of -128..127 |

Functions and methods:

| Message | Meaning |
|---|---|
| `f recibe 1 parametro y se le pasan 2.` | Wrong number of arguments |
| `el parametro 1 de f es shortint y se le pasa un singlef.` | An argument of the wrong type |
| `el parametro 1 de f es singlef: falta la conversion tosf.` | A `shortint` argument for a `singlef` parameter |
| `falta la conversion tosf para devolver un shortint en una funcion singlef.` / `no se puede devolver un singlef en una funcion shortint.` | A `ret` whose value does not have the type of the function |
| `no se puede invocar una auto function dentro de su cuerpo porque todavia no se conoce su tipo de retorno.` | An auto function called from its own body |
| `el metodo m no esta declarado en la clase a.` | The class of the object, and the classes it extends, have no such method |

Classes and objects:

| Message | Meaning |
|---|---|
| `la clase a no puede heredar de si misma.` | A class in its own `extends` list |
| `las clases a y b tienen el mismo codigo y distinta estructura.` | Two classes share the layout code but not the attribute types |
| `no se puede asignar un objeto de clase a a un objeto de clase b: distinto codigo.` | An assignment between objects of unrelated classes |
| `no se puede asignar un objeto a una variable numerica.` / `no se puede asignar un valor numerico a un objeto.` | An assignment that mixes an object and a number |
| `no se puede operar con objetos.` / `no se puede comparar con objetos.` | An object used as an operand |
| `no se puede imprimir un objeto en pout.` / `no se puede retornar un objeto.` | An object given to `pout` or `ret` |
| `el indice de x[i] tiene que ser shortint.` | A `singlef` index |
| `la clase a no tiene atributo en la posicion 3.` | A constant index outside the attributes of the class |
| `la clase a no tiene atributos.` | A variable index on an object of a class without attributes |
| `no se puede saber el tipo de x[i]: la clase a tiene atributos de distinto tipo.` | A variable index on a class whose attributes do not all have the same type |

## Runtime errors

The generated program checks four situations. When one happens it prints the
message and ends with exit code 1.

| Message | Situation |
|---|---|
| `Error en ejecucion: division por cero` | The divisor of a `shortint` or `singlef` division is zero |
| `Error en ejecucion: overflow en una suma de enteros` | The result of a `shortint` sum is outside -128..127 |
| `Error en ejecucion: overflow en un producto de flotantes` | The result of a `singlef` product is beyond the largest `singlef` |
| `Error en ejecucion: una funcion no puede invocarse a si misma` | A function or method reaches a call to itself |

### Example

[examples/runtime_check.txt](../examples/runtime_check.txt):

```
overflow
shortint a, b;
begin
    a := 100$s;
    b := 100$s;
    pout("adding 100 and 100");
    pout(a + b);
    pout("this line is never printed");
end
```

It compiles without errors, because the values of `a` and `b` are not known
to the compiler. The program prints:

```
adding 100 and 100
Error en ejecucion: overflow en una suma de enteros
```

With constants instead of variables (`pout(100$s + 100$s);`) the same mistake
is a semantic error at compile time.

The tests `tests/codegen/runtime_*.txt` have one program for each check.

## What is not detected

- Overflow in a `shortint` subtraction, product or division. The result wraps
  around: with `a` equal to 100 and `b` equal to -100, `a - b` prints `-56`.
- A variable index outside the attributes of an object.
- Indirect recursion.
- A variable that is read before it is assigned. Variables start at zero.
- A function in which some path does not reach a `ret`. It returns zero.

The first three are described with the other
[limitations](../README.md#limitations).
