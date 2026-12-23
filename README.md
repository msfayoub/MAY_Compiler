# MAY Compiler

A compiler for MAY, a small statically typed language, written in C with Flex and Bison. It produces RISC-V assembly that runs in the [RARS](https://github.com/TheThirdOne/rars) simulator.

> Team project for the Compilers course at UM6P, College of Computing. This is Ayoub Moussaif's fork of [YassineBourich/MAY_Compiler](https://github.com/YassineBourich/MAY_Compiler), where the team worked. Yassine Bourich wrote most of the code. My own commit adds [nested functions](https://github.com/msfayoub/MAY_Compiler/commits/AYOUB_MOUSSAIF); the main branch contains a later, reworked version of that feature. In this fork I also added this README and the automated tests.

## Example

```c
program demo;

int factorial(int n) {
    if (n <= 1) { return 1; }
    return n * factorial(n - 1);
}

var a = 10;
var b = a + 2.5;          // inferred type: float
print(factorial(5));
```

## What it supports

- `int`, `float`, `bool`, `string`, structs and arrays, with type inference through `var`
- Functions with overloading, recursion, nesting and any number of arguments
- `if`, `for`, `while`, `do`, `switch`, and short-circuit `&&` and `||`
- Several errors reported in one run, each with line and column

## Pipeline

| Stage | Files |
|---|---|
| Lexer | `lexer/may_lexer.l` |
| Parser, abstract syntax tree | `parser/may_parser.y`, `parser/ast.c` |
| Types, scopes, overload resolution | `semantic_analyzer/semantic.c` |
| Intermediate code (quadruples) | `ir/ir.c` |
| RISC-V code generation | `machine_code/risc_v/riscv.c` |

## Build and run

You need `gcc`, `flex` and `bison`, plus Java for RARS.

```bash
make                                  # builds may.exe, on Linux too
./may.exe test/test_full.may -o out.s
java -jar rars.jar nc out.s
```

`--ast` prints the syntax tree and `--ir` the intermediate code.

## Tests

```bash
test/run_tests.sh path/to/rars.jar
```

This compiles the samples, runs them in RARS, and compares program output and error messages with `test/expected`.

## Known limits

- Nested functions cannot use local variables of the enclosing function (no closures).
- The grammar has 9 shift/reduce conflicts, which Bison resolves with its default rule.
