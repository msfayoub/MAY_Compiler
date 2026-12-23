#!/bin/sh
# Compiles every sample and compares the result with test/expected:
#   NAME.out  output of the program when its assembly runs in RARS
#   NAME.err  errors the compiler must report
# Usage: test/run_tests.sh path/to/rars.jar
set -u
cd "$(dirname "$0")/.." || exit 1
rars=${1:?usage: test/run_tests.sh path/to/rars.jar}
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
gcc -std=gnu11 -O2 -w -o "$tmp/may" may.c parser/may_parser.tab.c lexer/lex.yy.c parser/ast.c \
    semantic_analyzer/semantic.c ir/ir.c machine_code/risc_v/riscv.c || exit 1
failed=0
for want in test/expected/*; do
    name=$(basename "${want%.*}")
    "$tmp/may" "test/$name.may" -o "$tmp/out.s" > "$tmp/got" 2>&1; status=$?
    case $want in
        *.out) [ $status -eq 0 ] && java -jar "$rars" nc me 1000000 "$tmp/out.s" > "$tmp/got" 2>/dev/null ;;
        *.err) [ $status -ne 0 ] || echo "expected a compile error" > "$tmp/got" ;;
    esac
    if cmp -s "$tmp/got" "$want"; then echo "ok    $name"; else echo "FAIL  $name"; failed=1; fi
done
exit $failed
