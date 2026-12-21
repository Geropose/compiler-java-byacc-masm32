# The source language

This is a description of the language the compiler accepts, written from the
grammar ([src/parser/gramatica.y](../src/parser/gramatica.y)), the lexer tables
and the behaviour of the compiler. The language has no name of its own.

Every rule below was checked by compiling a program. The programs in
[examples/](../examples/) show most of the features working together.

- [A first look](#a-first-look)
- [Lexical elements](#lexical-elements)
- [Types](#types)
- [Program structure](#program-structure)
- [Declarations](#declarations)
- [Statements](#statements)
- [Expressions](#expressions)
- [Scopes](#scopes)
- [Classes in detail](#classes-in-detail)
- [What happens at run time](#what-happens-at-run-time)
- [Grammar summary](#grammar-summary)

## A first look

```
// Functions receive their parameters by copy and give a value back with ret.
functions
shortint n;
shortint function square(shortint x)
begin
    ret(x * x);
end;
begin
    n := square(9$s);
    pout(n);
end
```

A program is a name, a list of declarations, and the statements to run between
`begin` and `end`. This one prints `81`.

## Lexical elements

### Comments and blanks

A comment starts with `//` and ends at the end of the line. Spaces, tabs and
line breaks separate tokens and are otherwise ignored. Windows, Unix and old
Mac line endings are all accepted.

### Identifiers

An identifier starts with a letter and continues with letters, digits and
underscores. Only lowercase letters are allowed: `total_2` is valid, `varX` is
a lexical error.

The first 22 characters are significant. A longer identifier is cut to 22
characters and the compiler gives a warning, so two long names that share
their first 22 characters are the same identifier.

### Reserved words

```
if      else     end_if   begin    end      pout     ret
class   function shortint singlef  from     to       by
repeat  auto     comptime extends  tosf
```

Reserved words are recognized in any combination of upper and lower case:
`begin`, `BEGIN` and `Begin` are the same word.

### Numeric constants

| Kind | Form | Examples | Range |
|---|---|---|---|
| Integer | digits followed by `$s` | `0$s` `25$s` `127$s` | -128 to 127 |
| Floating point | digits, a point and digits; optionally `s`, a sign and an exponent | `15.2` `.6` `3.0s-5` `1.2s+10` | 1.17549435s-38 < \|x\| < 3.40282347s+38, or `0.0` |

- The `$s` suffix is mandatory. `25` alone is a lexical error.
- In a floating point constant the digits before the point are optional (`.6`),
  the digits after it are not (`3.` is an error).
- The exponent is written with the letter `s` instead of `e`: `2.5s-1` is 0.25.
  The sign of the exponent is optional, its digits are not.
- A constant can be negative by writing `-` in front of it: `-128$s`, `-2.5`.
  The largest positive integer is `127$s`; `128$s` is only valid after a minus
  sign.
- The limits of the floating point range are excluded.

### Strings

A string is written between double quotes and can only appear as the argument
of `pout`. It may continue on the following lines: the line breaks are dropped
and the rest of the text, including leading spaces, is kept. There are no
escape sequences, so a string cannot contain a double quote. `""` is valid.

### Operators and punctuation

```
+  -  *  /        arithmetic
:=                assignment
=                 assignment inside an expression
==  !=  <  >  <=  >=    comparison
(  )  [  ]  ,  ;  .
```

## Types

| Type | Meaning |
|---|---|
| `shortint` | signed integer of 8 bits, from -128 to 127 |
| `singlef` | floating point number of 32 bits |

There are no implicit conversions. The two operands of an arithmetic operation
or a comparison, the two sides of an assignment, each argument and its
parameter, and a returned value and the type of its function must have the
same type. The only conversion is `tosf(expression)`, which turns a `shortint`
value into a `singlef`. There is no conversion in the other direction.

A class is also a type, but only for declaring objects. Strings are not a type
a variable can have.

## Program structure

```
program_name
    declarations
begin
    statements
end
```

All the declarations come before `begin`. The program name is an identifier
and becomes the outermost scope.

## Declarations

### Variables

```
shortint a, b, c;
singlef x;
```

### Compile-time variables

```
comptime shortint size;
```

A `comptime` variable exists only while the program is being compiled. It
takes a value with a normal assignment, and every later use is replaced by the
value it has at that point of the text. No memory is reserved for it and no
code is generated for its assignments.

- The assigned value must be known by the compiler: a constant, another
  `comptime` variable, or operations and `tosf` applied to those.
- It cannot be assigned inside an `if` or a `from`, where the compiler could
  not tell whether the assignment runs.
- Using it before it has a value is an error.
- It can be assigned more than once; each use sees the latest value above it.

```
size := 4$s;
area := size * size + 2$s;     // compiled as area := 18$s
size := size + 1$s;
pout(size);                    // prints 5
```

### Functions

```
shortint function suma(shortint p, shortint q)
    shortint local;
begin
    local := p + q;
    ret(local);
end;
```

- The header has the return type, the word `function`, the name and the
  parameters, each with its type. At least one parameter is required.
- Between the header and `begin` a function can declare anything a program
  can: variables, `comptime` variables, classes, objects and other functions.
  A function declared inside another one is only visible there.
- Arguments are passed by copy.
- `ret(expression)` ends the function and gives the value back. The value must
  have the type of the function. A function that reaches its `end` without a
  `ret` returns zero.
- The closing `end` may be followed by `;` or not.
- A function has to be declared before the place where it is called.

### Auto functions

```
auto function half(shortint v)
begin
    ret(tosf(v) / 2.0);
end;
```

An `auto function` does not state its return type: the compiler takes it from
its `ret` statements. If all of them return a `shortint` the function is
`shortint`; if any returns a `singlef` the function is `singlef`, and the
`shortint` values it returns are converted.

- It needs at least one `ret`.
- It has no declarations of its own: `begin` comes right after the header.
- It cannot be called from inside its own body, because its type is not known
  yet at that point.
- The closing `end` must be followed by `;`.

### Classes

```
class counter c1
begin
    shortint value, limit;
    shortint add(shortint amount)
    begin
        value := value + amount;
        ret(value);
    end;
    extends base_a, base_b;
end;
```

The header has two identifiers: the name of the class and its *layout code*.
The body can contain, in any order:

- **attributes**, declared like variables;
- **methods**, declared like functions but without the word `function` and
  without local declarations. A method uses the attributes of its class by
  name;
- **`extends`** with one or more classes that were declared before. The class
  inherits their attributes and methods.

See [Classes in detail](#classes-in-detail) for the layout of an object, the
meaning of the code and the lookup order with multiple inheritance.

### Objects

```
counter a, b;
```

The name of a class followed by a list of identifiers declares objects of that
class. The class must be declared first.

## Statements

Every statement ends with `;`.

### Assignment

```
a := b + 1$s;
p1[0$s] := 10$s;
k1 := p1;
```

The target is a variable, a parameter, an attribute (by name inside a method,
or by position through an object) or an object. An object can be assigned to
another one if both belong to the same class or to classes with the same
layout code; all the attributes are copied.

### if

```
if (a > b)
    pout("greater");
else
begin
    pout("not greater");
    a := b;
end
end_if;
```

The condition is a single comparison between two expressions of the same type.
Each branch is one statement or a block between `begin` and `end`. The `else`
branch is optional, and `end_if;` always closes the statement.

### from

```
from i := 1$s to 6$s by 1$s repeat
    total := total + i;

from i := 10$s to 0$s by 5$s repeat
begin
    pout(i);
end;
```

`from variable := first to last by step repeat body`

- The control variable is a `shortint` variable or parameter.
- `first`, `last` and `step` are integer constants, and `step` is greater than
  zero.
- The direction is decided by the compiler. If `first` is less than or equal
  to `last` the loop counts up and runs while the variable is less than
  `last`; otherwise it counts down and runs while the variable is greater than
  `last`. In both cases `last` itself is left out: the first loop above runs
  for 1 to 5, the second for 10 and 5.
- The compiler rejects a loop whose control variable would leave the
  `shortint` range on its final step, such as `from x := 100$s to 127$s by
  20$s`.
- The body is one statement, or a block between `begin` and `end;`.

### pout

```
pout("a text");
pout(a * b);
```

Prints a string or the value of an expression, followed by a line break.
A `singlef` is printed with six decimals. Objects cannot be printed.

### ret

`ret(expression);` returns from a function or method. In the main program it
ends the program.

## Expressions

| Precedence | Operators | Associativity |
|---|---|---|
| higher | `*` `/` | left |
| lower | `+` `-` | left |

The operands of an expression can be:

- a variable, a parameter or an attribute;
- a numeric constant, optionally negative;
- a function call: `suma(3$s, 4$s)`;
- a method call: `p1.mover(5$s)`;
- an attribute by position: `p1[0$s]`, `q1[k]`;
- a conversion: `tosf(expression)`;
- an assignment inside the expression: `x = (expression)`.

Division between `shortint` values truncates towards zero: `-4$s / 3$s` is
`-1`.

There are no parentheses for grouping, no unary minus applied to a variable
and no logical operators.

### Assignment inside an expression

`variable = (expression)` assigns the value and can be used as an operand; its
value is the variable after the assignment. It uses `=` rather than `:=` and
the parentheses are part of the form. It cannot be nested inside another one.

```
area := x = (3$s) + size;      // x gets 3, then area gets x + size
```

### Operations between constants

When both operands of an operation are known at compile time the compiler
computes the result. While doing so it reports a division by zero and a result
outside the range of the type as errors, instead of leaving them for run time.

## Scopes

The program, each function, each method and each class open a scope. A name is
looked up in the current scope and then outwards, one scope at a time, so:

- a function can use the variables of the program and of the functions that
  contain it;
- a name declared in an inner scope hides the same name from an outer one;
- a name can be declared only once in each scope, whatever it names.

Inside a class, the lookup also goes through the classes it extends.

## Classes in detail

### Positions

The attributes of an object are numbered from zero: first the attributes the
class declares, in order, and then the ones of each class it extends, in the
order of the `extends` list. This applies again inside each parent.

```
class punto c10
begin
    shortint px, py;
end;
class punto3 c20
begin
    shortint pz;
    extends punto;
end;
punto3 q1;
```

Here `q1[0$s]` is `pz`, `q1[1$s]` is `px` and `q1[2$s]` is `py`.

Outside the methods of the class this is the only way to reach an attribute.
The index is a `shortint` constant or variable:

- with a constant, the compiler checks that the position exists and the type
  of the access is the type of that attribute;
- with a variable, all the attributes of the class must have the same type,
  because the compiler cannot know which one will be used.

### Methods

`object.method(arguments)` calls a method on an object. The method is looked
up in the class of the object and then in the classes it extends, in the order
of the `extends` list, going through all the ancestors of one parent before
moving to the next.

### Layout codes

The second identifier of a class header is its layout code. Two classes with
the same code must have the same number of attributes, with the same types in
the same positions (inherited ones included; methods and names do not count).
In exchange, an object of one can be assigned to an object of the other.

### Diamond inheritance

If a class reaches the same ancestor through two parents, the attributes of
that ancestor appear twice in its positions. When a method runs, both
positions hold the same attribute and the first one is the one that is used.
[tests/codegen/diamond_inheritance.txt](../tests/codegen/diamond_inheritance.txt)
shows the exact behaviour.

## What happens at run time

The generated program stops with a message and exit code 1 in these cases:

| Situation | Message |
|---|---|
| Division by zero, with either type | `Error en ejecucion: division por cero` |
| A sum of `shortint` values that leaves -128..127 | `Error en ejecucion: overflow en una suma de enteros` |
| A product of `singlef` values beyond the largest `singlef` | `Error en ejecucion: overflow en un producto de flotantes` |
| A function or method that calls itself | `Error en ejecucion: una funcion no puede invocarse a si misma` |

Nothing else is checked. In particular, a `shortint` subtraction or product
that leaves the range wraps around silently, and a variable index used on an
object is not compared with the number of attributes. The complete list is in
the [limitations](../README.md#limitations).

## Grammar summary

The grammar without its error rules, in EBNF. `ID`, `INT`, `FLOAT` and
`STRING` are the tokens described above.

```ebnf
program      = ID { declaration } "begin" { statement } "end" ;

declaration  = variables | comptime | function | auto_function | class | objects ;
type         = "shortint" | "singlef" ;
variables    = type ID { "," ID } ";" ;
comptime     = "comptime" type ID { "," ID } ";" ;
parameters   = type ID { "," type ID } ;
function     = type "function" ID "(" parameters ")"
               { declaration } "begin" { statement } "end" [ ";" ] ;
auto_function = "auto" "function" ID "(" parameters ")"
               "begin" { statement } "end" ";" ;
class        = "class" ID ID "begin" { member } "end" ";" ;
member       = variables | method | "extends" ID { "," ID } ";" ;
method       = type ID "(" parameters ")" "begin" { statement } "end" ";" ;
objects      = ID ID { "," ID } ";" ;

statement    = assignment | if | from | pout | ret ;
assignment   = ( ID | access ) ":=" expression ";" ;
if           = "if" "(" condition ")" block [ "else" block ] "end_if" ";" ;
block        = statement | "begin" { statement } "end" ;
condition    = expression ( "<" | ">" | "<=" | ">=" | "==" | "!=" ) expression ;
from         = "from" ID ":=" constant "to" constant "by" constant "repeat"
               ( statement | "begin" { statement } "end" ";" ) ;
pout         = "pout" "(" ( STRING | expression ) ")" ";" ;
ret          = "ret" "(" expression ")" ";" ;

expression   = term { ( "+" | "-" ) term } ;
term         = factor { ( "*" | "/" ) factor } ;
factor       = ID | constant | call | method_call | access
             | "tosf" "(" expression ")"
             | ID "=" "(" expression ")" ;
constant     = [ "-" ] ( INT | FLOAT ) ;
access       = ID "[" ( ID | constant ) "]" ;
call         = ID "(" expression { "," expression } ")" ;
method_call  = ID "." ID "(" expression { "," expression } ")" ;
```
