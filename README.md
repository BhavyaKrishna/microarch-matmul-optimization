# Microarchitecture-Driven Matmul Optimization

Optimizing 512×512 double-precision matrix multiplication in stages, using
PMU counters (AWS Graviton3 / Neoverse V1) and gem5 simulation to validate
*why* each change helps, not just that it does.

## Setup
- Hardware: AWS `c7g.large` — Graviton3, Neoverse V1, ARMv9-A
- Caches: L1D 64KB/core, L2 1MB/core, L3 32MB shared
- Compiler: gcc, `-O0` throughout (isolates algorithmic effect from
  compiler optimization — vectorization is a later, separate stage)
- Measurement: `perf stat`, 1 run per stage (see Notes on Methodology)

## Results

| Stage | Time (s) | L1D miss rate | L2D miss rate | IPC | Notes |
|---|---|---|---|---|---|
| 1. Naive baseline | 0.531 | 4.5% | 0.45% | 3.11 | Column-wise access to B |
| 2. Cache blocking | TBD | TBD | TBD | TBD | 32×32 tiles |
| 3. Branch prediction | TBD | TBD | TBD | TBD | |
| 4. Vectorization | TBD | TBD | TBD | TBD | |

## Stage 1: Naive Baseline

**Hypothesis:** the textbook triple-loop accesses `B` column-wise
(`B[k*n+j]`, stride = 4096 bytes), defeating spatial locality — each
64-byte cache line fetched from B is used for only one multiply-add
instead of eight.

**Measured:**
L1D_CACHE_REFILL: 96,670,262 / L1D_CACHE: 2,169,926,616 → 4.5% miss rate
L2D_CACHE_REFILL: 1,233,629 / L2D_CACHE: 271,995,749 → 0.45% miss rate
IPC: 4,198,659,943 instructions / 1,351,102,609 cycles ≈ 3.11
Wall time: 0.531s

**Interpretation:** L1 absorbs most of the traffic but still misses on
~4.5% of accesses — consistent with the predicted stride pattern. L2
catches nearly everything L1 misses. This is the target for Stage 2.

## Notes on Methodology
- Correctness checked via known-value test: A=1.0, B=2.0 → every C
  element should equal `N × 1.0 × 2.0`.
- `perf_event_paranoid` set to -1 to enable full counter access.
- Multiplexing: when >4 events are requested simultaneously, `perf`
  scales reported counts (shown as a % in raw output). Where this
  happens, results are noted as estimates.
- Single-run measurements for now; repeat runs / averaging planned
  before final numbers.

## Reproducing
```bash
gcc -O0 -o matmul_baseline matmul.c
perf stat -e cycles,instructions,l1d_cache_refill,l1d_cache,l2d_cache_refill,l2d_cache -- ./matmul_baseline
```
