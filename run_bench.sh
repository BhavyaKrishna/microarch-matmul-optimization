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
  perf stat -r "$RUNS" \
    -e cycles,instructions,l1d_cache_refill,l1d_cache,l2d_cache_refill,l2d_cache \
    -- "$BIN" "${BIN_ARGS[@]}"
} 2>&1 | tee "$OUTFILE"

echo ""
echo "Saved to $OUTFILE"