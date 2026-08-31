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
| 4. Vectorization | 0.059 | 5.97% | 0.52% | 4.90 | `-O3`, NEON auto-vec, block=16 |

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
the tiling hypothesis — L2 is accessed about as often as before (it still
catches every L1 miss), but the tiles now fit well enough that L2 itself
almost never has to fall through to L3/memory. Instruction count rose
~7% (tile-loop bookkeeping, uncompensated at `-O0`), which combined
with a slightly higher L1D miss
rate (three live 8KB tiles approach the 64KB L1D capacity) limits the net
wall-clock gain to ~4% despite the much healthier cache behavior. IPC rose
from 3.08 to 3.39. This is a case where the memory-hierarchy win is real
but only partially converts to wall-clock time at `-O0` — worth
re-measuring once compiler optimization is layered on in later stages.

### Block-size sweep (16 / 32 / 64)

`matmul_blocked` takes the block size as an argument (`./bin/matmul_blocked <block>`,
default 32). Sweeping it isolates the tile-size tradeoff: small tiles fit
the 64KB L1D more comfortably; large tiles amortize each L2/L3 round trip
over more arithmetic before the tile is evicted.

| Block | Tile size (3 arrays) | Time (s) | L1D miss rate | L2D miss rate | IPC |
|---|---|---|---|---|---|
| 16 | 6KB | **0.510** | **3.37%** | 0.077% | **3.79** |
| 32 | 24KB | 0.539 | 5.59% | 0.055% | 3.46 |
| 64 | 96KB | 0.525 | 4.78% | **0.033%** | 3.48 |

**Interpretation:** block=16 wins on wall time and IPC — its 6KB working
set (A+B+C tiles combined) leaves plenty of headroom in the 64KB L1D, so
L1D misses stay lowest. Block=64's 96KB working set already exceeds the
L1D outright, yet it posts the *lowest* L2D miss rate: each L3/memory
fetch there is reused over far more multiply-adds before eviction (see
Stage 2 discussion above), so fewer fetches are needed relative to total
L2 traffic — but that L2-side win doesn't outweigh the L1D pressure, so
block=64 still loses to block=16 on wall time. Block=32 (the original
hypothesis) turns out to be the worst of the three on both time and L1D
miss rate — large enough to start crowding the L1D without buying enough
extra L2 benefit to compensate. Takeaway: L1D residency and L2
amortization pull in opposite directions as block size grows, and at
`-O0` the L1D side dominates.

## Stage 4: Compiler Optimization & Vectorization

Stages 1-2 held `-O0` fixed to isolate the algorithmic effect of blocking.
This stage instead holds the algorithm fixed (`matmul_blocked`, block=16 —
the winner of the Stage 2 sweep) and varies compiler flags, to separate
*general* optimization (register allocation, scheduling — nothing
algorithm-specific) from vectorization specifically, and to compare two
vector ISAs available on Neoverse V1: 128-bit NEON and 256-bit SVE
(vector length confirmed via `prctl(PR_SVE_GET_VL)`: 32 bytes = 4 doubles/vector,
vs. NEON's fixed 2 doubles/vector).

**Hypothesis:** most of the `-O0`-to-optimized gap is `-O0` itself being
pathological (reloading every value from memory instead of using
registers), not vectorization. Vectorization should add a further,
smaller win on top — and SVE's wider vectors should beat NEON's.

**Measured** (15-run mean via `perf stat -r 15`, all at block=16):

| Build | Time (s) | Speedup vs `-O0` | IPC | L1D miss rate | L2D miss rate | Instructions |
|---|---|---|---|---|---|---|
| `-O0` | 0.509 | 1.00× | 3.80 | 3.37% | 0.075% | 4.79B |
| `-O2` | 0.072 | 7.05× | 5.91 | 5.32% | 0.49% | 1.04B |
| `-O3`, vectorization disabled | 0.074 | 6.87× | 5.74 | 5.15% | 0.64% | 1.03B |
| `-O3`, NEON auto-vec | **0.059** | **8.69×** | 4.90 | 5.97% | 0.52% | 0.69B |
| `-O3`, SVE auto-vec | 0.072 | 7.12× | 2.17 | 8.86% | 0.42% | 0.38B |

(NEON vs. no-vectorization confirmed by disassembly, not just flags: the
NEON binary's inner loop contains `fmla v1.2d, v0.2d, v4.2d` fed by a
16-byte `ldr q4, [x2], #16`; the SVE binary instead shows predicated SVE
instructions — `whilelo p2.d, ...`, `ld1d {z4.d}, p0/z, ...`,
`fmla z0.d, p0/m, z1.d, z4.d`; the non-vectorized build has neither.)

**Interpretation:** the hypothesis's first half holds — `-O2` and `-O3`
without vectorization land within noise of each other (6.87× and
7.05×), all
from eliminating `-O0`'s reload-every-statement overhead (instruction
count drops 4.6× before any SIMD is involved). NEON vectorization adds a
further, genuine win on top: instructions drop another 33% and wall time
falls by 20.9% relative to the non-vectorized `-O3` build (0.074s →
0.059s — a 1.26× speedup ratio; not the same number as "26% less time,"
which it isn't).

The second half of the hypothesis — SVE beating NEON — is **wrong**.
Despite 2× the vector width and the fewest instructions of any build
(0.38B, ~45% fewer than NEON's 0.69B), SVE is slower than NEON (0.072s
vs. 0.059s) and even slightly slower than plain `-O2`. Its IPC (2.17) is
by far the lowest of any build, and its L1D miss rate (8.86%) is the
highest — the wider 256-bit loads and predicate bookkeeping (`whilelo`
per iteration) appear to cost more in stalls than the halved instruction
count saves, at this block size. This is a case where "fewer
instructions" and "faster" diverge, and it's worth re-testing at other
block sizes before concluding SVE is a net loss here — a 16×16 tile may
simply be too small to amortize SVE's per-loop predicate setup.


**Caveat:** the `-O2`/`-O3` binaries here were built directly with `gcc`
outside the Makefile (which still only builds `-O0`, matching Stages
1-2's methodology). If this comparison becomes a permanent fixture rather
than a one-off, it should get dedicated Makefile targets for
reproducibility.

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
