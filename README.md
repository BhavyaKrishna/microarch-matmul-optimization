# Microarchitecture-Driven Matmul Optimization

Optimizing 512×512 double-precision matrix multiplication in stages, using
PMU counters (AWS Graviton3 / Neoverse V1) and gem5 simulation to validate
*why* each change helps, not just that it does.

## Setup
- Hardware: AWS `c7g.large` — Graviton3, Neoverse V1, ARMv9-A
- Caches: L1D 64KB/core, L2 1MB/core, L3 32MB shared
- Compiler: gcc, `-O0` throughout (isolates algorithmic effect from
  compiler optimization — vectorization is a later, separate stage)
- Measurement: `perf stat -r 15` (15-run mean, see Notes on Methodology)

## Results

| Stage | Time (s) | L1D miss rate | L2D miss rate | IPC | Notes |
|---|---|---|---|---|---|
| 1. Naive baseline | 0.552 | 4.61% | 0.45% | 3.08 | Column-wise access to B |
| 2. Cache blocking | 0.532 | 5.97% | 0.057% | 3.39 | 32×32 tiles |
| 3. Branch prediction | TBD | TBD | TBD | TBD | |
| 4. Vectorization | TBD | TBD | TBD | TBD | |

## Stage 1: Naive Baseline

**Hypothesis:** the textbook triple-loop accesses `B` column-wise
(`B[k*n+j]`, stride = 4096 bytes), defeating spatial locality — each
64-byte cache line fetched from B is used for only one multiply-add
instead of eight.

**Measured** (15-run mean via `perf stat -r 15`):
L1D_CACHE_REFILL: 100,397,118 / L1D_CACHE: 2,179,658,587 → 4.61% miss rate
L2D_CACHE_REFILL: 1,210,614 / L2D_CACHE: 272,051,576 → 0.45% miss rate
IPC: 4,171,413,876 instructions / 1,356,597,285 cycles ≈ 3.08
Wall time: 0.552s ± 0.20%

**Interpretation:** L1 absorbs most of the traffic but still misses on
~4.6% of accesses — consistent with the predicted stride pattern. L2
catches nearly everything L1 misses. This is the target for Stage 2.

## Stage 2: Cache Blocking

**Hypothesis:** tiling the loop nest into 32×32 blocks (8KB per tile —
fits well within the 64KB L1D and 1MB L2) keeps each tile of A, B, and C
resident across the inner `k` loop, converting most of Stage 1's L2
traffic into L1 hits.

**Measured** (15-run mean via `perf stat -r 15`):
L1D_CACHE_REFILL: 134,856,064 / L1D_CACHE: 2,258,047,026 → 5.97% miss rate
L2D_CACHE_REFILL: 175,151 / L2D_CACHE: 307,268,377 → 0.057% miss rate
IPC: 4,465,156,134 instructions / 1,315,794,798 cycles ≈ 3.39
Wall time: 0.532s ± 0.19%

**Interpretation:** L2D miss rate dropped ~87% (0.45% → 0.057%), confirming
the tiling hypothesis — working sets are staying resident well enough that
L2 is rarely touched. Instruction count rose ~7% (tile-loop bookkeeping,
uncompensated at `-O0`), which combined with a slightly higher L1D miss
rate (three live 8KB tiles approach the 64KB L1D capacity) limits the net
wall-clock gain to ~4% despite the much healthier cache behavior. IPC rose
from 3.08 to 3.39. This is a case where the memory-hierarchy win is real
but only partially converts to wall-clock time at `-O0` — worth
re-measuring once compiler optimization is layered on in later stages.

## Notes on Methodology
- Correctness checked via known-value test: A=1.0, B=2.0 → every C
  element should equal `N × 1.0 × 2.0`.
- `perf_event_paranoid` set to -1 to enable full counter access.
- Multiplexing: when >4 events are requested simultaneously, `perf`
  scales reported counts (shown as a % in raw output). Where this
  happens, results are noted as estimates.
- All stages report `run_bench.sh`'s `perf stat -r 15` output (15
  repetitions, mean ± relative stddev).

## Reproducing
```bash
make
perf stat -e cycles,instructions,l1d_cache_refill,l1d_cache,l2d_cache_refill,l2d_cache -- ./bin/matmul
# or, via the benchmark script (also saves results/ and runs `perf stat -r`):
./run_bench.sh ./bin/matmul
```
