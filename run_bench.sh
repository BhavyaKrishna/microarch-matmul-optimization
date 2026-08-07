#!/bin/bash
# Usage: ./run_bench.sh <binary> [runs]
# Example: ./run_bench.sh ./bin/matmul_baseline 15

BIN=$1
RUNS=${2:-15}

if [ -z "$BIN" ]; then
  echo "Usage: $0 <binary> [runs]"
  exit 1
fi

mkdir -p results

# Derive a clean label from the binary name, e.g. ./matmul_blocked -> matmul_blocked
NAME=$(basename "$BIN")
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
OUTFILE="results/${NAME}_${TIMESTAMP}.txt"

{
  echo "=== $NAME — $(date) ==="
  echo "=== Correctness check ==="
  $BIN

  echo ""
  echo "=== perf stat ($RUNS runs) ==="
  perf stat -r "$RUNS" \
    -e cycles,instructions,l1d_cache_refill,l1d_cache,l2d_cache_refill,l2d_cache \
    -- "$BIN"
} 2>&1 | tee "$OUTFILE"

echo ""
echo "Saved to $OUTFILE"