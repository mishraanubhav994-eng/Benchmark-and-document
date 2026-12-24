#!/usr/bin/env bash
# Run from the repository root (make test).
fail=0
T=$(mktemp -d)
V=evidence/validation-results.csv
echo "test_id,test_case,expected,observed,pass_fail,evidence" > $V
mkdir -p output
run() { # id shipments outdir
  mkdir -p "$3"
  ./allocator "$2" data/synthetic_vehicles.csv "$3" > evidence/$1.log 2>&1
  code=$?
  echo "exit_code=$code" >> evidence/$1.log
}
check() { # id name description expected observed
  local r=PASS; [ "$4" = "$5" ] || { r=FAIL; fail=1; }
  printf 'expected: %s\nobserved: %s\n' "$4" "$5" >> evidence/$1.log
  echo "$1,$2,$3,${5//,/;},$r,evidence/$1.log" >> $V
  echo "$1 $r - $2"
}
ids() { tail -n +2 $1 | cut -d, -f1 | xargs; }
rows() { echo $(($(wc -l < $1)-1)); }

run T01 data/practice-data.csv output
check T01 "Normal input" "exit 0; 16 allocated; 8 unallocated" "0 16 8" \
  "$code $(rows output/allocations.csv) $(rows output/unallocated.csv)"

run T02 tests/inputs/synthetic_empty.csv $T/t02
check T02 "Empty input" "exit 1; empty-file error" "1 1" "$code $(grep -c 'file is empty' evidence/T02.log)"

run T03 tests/inputs/synthetic_oversized.csv $T/t03
cat $T/t03/unallocated.csv >> evidence/T03.log
check T03 "Oversized items" "exit 2; 50 fits; 51 and over-row and huge items reported" \
  "2 [SYN-EXACT SYN-OK] [SYN-OVERROW SYN-HUGE SYN-OVER1] 1" \
  "$code [$(ids $T/t03/allocations.csv)] [$(ids $T/t03/unallocated.csv)] $(grep -c '^SYN-OVER1,.*heavier than any vehicle' $T/t03/unallocated.csv)"

run T04 tests/inputs/no_such_file.csv $T/t04
check T04 "Missing file" "exit 1; cannot-open error" "1 1" "$code $(grep -c 'cannot open' evidence/T04.log)"
rm -rf $T
exit $fail
