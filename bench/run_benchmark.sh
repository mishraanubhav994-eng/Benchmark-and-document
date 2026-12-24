#!/usr/bin/env bash
# Times the allocator on generated (synthetic) inputs. Run from the repo root: make bench
# Each time is the median of 5 whole-process runs (includes reading and writing CSV).
T=$(mktemp -d)
R=output/benchmark-results.csv
TIMEFORMAT=%R
mkdir -p output
echo "scenario,shipments,vehicles,median_seconds,allocated,unallocated,checks" > $R

gen_shipments() { # deterministic: the same n always gives the same file
  awk -v n=$1 'BEGIN{ print "shipment_id,zone,weight,priority,vehicle_capacity"
    split("A B C",z," "); split("high medium low",p," ")
    for(i=1;i<=n;i++) printf "SYN-%07d,%s,%d,%s,%d\n", i, z[i%3+1], (i*7919)%20+1, p[int(i/3)%3+1], 50+(i*31)%51 }'
}
gen_fleet() { # $1 = vehicles per zone, $2 = capacity
  awk -v k=$1 -v c=$2 'BEGIN{ print "vehicle_id,zone,capacity"; split("A B C",z," ")
    for(i=1;i<=k;i++) for(j=1;j<=3;j++) printf "SYN-V%d-%s,%s,%d\n", i, z[j], z[j], c }'
}
bench() { # scenario n vehicles_per_zone
  gen_shipments $2 > $T/s.csv
  gen_fleet $3 50 > $T/v.csv
  : > $T/times
  for run in 1 2 3 4 5; do
    { time ./allocator $T/s.csv $T/v.csv $T >/dev/null 2>&1; } 2>> $T/times
  done
  median=$(sort -n $T/times | sed -n 3p)
  a=$(($(wc -l < $T/allocations.csv)-1))
  u=$(($(wc -l < $T/unallocated.csv)-1))
  over=$(awk -F, 'NR>1 && $4>$3' $T/vehicle_summary.csv | wc -l)
  status=PASS; [ $((a+u)) -eq $2 ] && [ $over -eq 0 ] || status=FAIL
  echo "$1,$2,$(($3*3)),$median,$a,$u,$status" | tee -a $R
}
for n in 1000 10000 100000 500000 1000000; do bench fixed_fleet $n 1; done
for n in 1000 5000 10000 20000 50000; do bench growing_fleet $n $((n/15)); done
rm -rf $T
! grep -q FAIL $R
