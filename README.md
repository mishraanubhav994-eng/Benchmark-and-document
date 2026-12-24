# SWYNEX Task 04: Benchmark and Document

Benchmarks the Task 3 capacity allocator on increasing input sizes and tests oversized items. All data is fictional.

## Setup and run
C++17 compiler, make, bash and awk.

    make          # build (-O2)
    make test     # 4 validation cases -> evidence/
    make run      # allocation of the practice data -> output/
    make bench    # benchmark -> output/benchmark-results.csv

## Workflow
`data/practice-data.csv` + `data/synthetic_vehicles.csv` -> validate -> priority queue (high > medium > low, FIFO) -> first fit per zone -> `allocations.csv`, `unallocated.csv`, `vehicle_summary.csv`

For benchmarking, `bench/run_benchmark.sh` generates synthetic shipments and fleets (deterministic formula, no randomness), runs the allocator and records the results.

## Benchmark method
- Median of 5 whole-process runs, so times include CSV reading and writing.
- `fixed_fleet`: 3 vehicles, 1,000 to 1,000,000 shipments.
- `growing_fleet`: fleet grows with input (vehicles = 3 * (n/15)), 1,000 to 50,000 shipments.
- Each size also checks that allocated + unallocated = input and no vehicle is over capacity.

## Reading the results
`output/benchmark-results.csv` holds the measured times. They depend on the machine, and very small times are near timer resolution (milliseconds).
- Fixed fleet: growth is close to linear over these sizes. The work is O(n log n) for the queue plus O(n*v) scanning with v = 3.
- Growing fleet: time grows much faster than input at the larger sizes, because first fit scans vehicles one by one. With v proportional to n, the worst case is O(n^2).
- Possible improvement (not implemented): keep vehicles grouped by zone, with a tree over remaining capacity to find the first fit in O(log v).

## Oversized items
| Case | Result |
|---|---|
| Weight equals vehicle capacity (50) | allocated |
| Weight 51 | unallocated: heavier than any vehicle in zone |
| Weight above the row's vehicle_capacity | rejected as invalid |
| Weight above 1,000,000 | rejected as invalid |

## Assumptions
- The supplied data has no fleet, so vehicles are synthetic (one of capacity 50 per zone).
- A vehicle serves only its zone; shipments are not split.
- `vehicle_capacity` in a shipment row is a per-row limit, in the same unspecified unit as weight.
- Missing or invalid values are reported, never filled in.

## Changes from Task 3
Added the benchmark script and oversized-item test, built with -O2, and made the range error message clearer. Allocation logic is unchanged.

## Limitations
- Greedy, not optimal.
- Simple CSV only; the JSON file is kept for reference.
- Benchmark measures time only, not memory, and uses one data distribution.
