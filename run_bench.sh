#!/bin/bash
# Usage: ./run_bench.sh <binary> [runs] [binary_args...]
# Example: ./run_bench.sh ./bin/matmul_baseline 15
# Example: ./run_bench.sh ./bin/matmul_blocked 15 64

BIN=$1
RUNS=${2:-15}
shift $(( $# < 2 ? $# : 2 ))
BIN_ARGS=("$@")

if [ -z "$BIN" ]; then
  echo "Usage: $0 <binary> [runs] [binary_args...]"
  exit 1
fi

mkdir -p results

# Derive a clean label from the binary name plus any args, e.g.
# ./bin/matmul_blocked 64 -> matmul_blocked_64
NAME=$(basename "$BIN")
if [ ${#BIN_ARGS[@]} -gt 0 ]; then
  NAME="${NAME}_$(IFS=_; echo "${BIN_ARGS[*]}")"
fi
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
OUTFILE="results/${NAME}_${TIMESTAMP}.txt"

{
  echo "=== $NAME — $(date) ==="
  echo "=== Correctness check ==="
  "$BIN" "${BIN_ARGS[@]}"

  echo ""
  echo "=== perf stat ($RUNS runs) ==="
  PERF_OUTPUT=$(perf stat -r "$RUNS" \
    -e cycles,instructions,l1d_cache_refill,l1d_cache,l2d_cache_refill,l2d_cache \
    -- "$BIN" "${BIN_ARGS[@]}" 2>&1)
  echo "$PERF_OUTPUT"

  parse() {
    echo "$PERF_OUTPUT" | awk -v f="$1" '{gsub(",","",$1)} $2==f {print $1; exit}'
  }
  CYCLES=$(parse cycles)
  INSTR=$(parse instructions)
  L1_REFILL=$(parse l1d_cache_refill)
  L1_ACCESS=$(parse l1d_cache)
  L2_REFILL=$(parse l2d_cache_refill)
  L2_ACCESS=$(parse l2d_cache)
  TIME_S=$(echo "$PERF_OUTPUT" | awk '{gsub(",","",$1)} $4=="seconds" && $5=="time" {print $1; exit}')

  IPC=$(awk -v a="$INSTR" -v b="$CYCLES" 'BEGIN{ if (b+0>0) printf "%.3f", a/b; else print "NA" }')
  L1_MISS=$(awk -v a="$L1_REFILL" -v b="$L1_ACCESS" 'BEGIN{ if (b+0>0) printf "%.3f%%", (a/b)*100; else print "NA" }')
  L2_MISS=$(awk -v a="$L2_REFILL" -v b="$L2_ACCESS" 'BEGIN{ if (b+0>0) printf "%.3f%%", (a/b)*100; else print "NA" }')

  echo ""
  echo "=== Summary ==="
  printf "%-12s %-14s %-14s %-8s\n" "Time (s)" "L1D miss rate" "L2D miss rate" "IPC"
  printf "%-12s %-14s %-14s %-8s\n" "$TIME_S" "$L1_MISS" "$L2_MISS" "$IPC"
} 2>&1 | tee "$OUTFILE"

echo ""
echo "Saved to $OUTFILE"