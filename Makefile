CC := gcc
CFLAGS := -O0
SRC_DIR := src
BIN_DIR := bin
BLOCKED_SRC := $(SRC_DIR)/matmul_blocked.c

SOURCES := $(wildcard $(SRC_DIR)/*.c)
BINARIES := $(patsubst $(SRC_DIR)/%.c,$(BIN_DIR)/%,$(SOURCES))

# Stage 4 (see README): same source, different compiler flags, isolating
# general optimization vs. vectorization vs. vector ISA. All built from
# matmul_blocked.c, so run each with a block-size argument, e.g.:
#   ./bin/matmul_blocked_vec 16
VARIANTS := matmul_blocked_O2 matmul_blocked_novec matmul_blocked_vec matmul_blocked_sve
VARIANT_BINARIES := $(addprefix $(BIN_DIR)/,$(VARIANTS))

.PHONY: all variants clean

all: $(BINARIES)

variants: $(VARIANT_BINARIES)

# Default: -O0, matching Stages 1-2's methodology of isolating algorithmic
# effects from compiler optimization.
$(BIN_DIR)/%: $(SRC_DIR)/%.c | $(BIN_DIR)
	$(CC) $(CFLAGS) -o $@ $<

# -O2: general optimization only (register allocation, scheduling) with no
# explicit vectorization flag.
$(BIN_DIR)/matmul_blocked_O2: $(BLOCKED_SRC) | $(BIN_DIR)
	$(CC) -O2 -o $@ $<

# -O3 with auto-vectorization explicitly turned off: isolates -O3's other
# optimizations from the vectorization -O3 also enables by default.
$(BIN_DIR)/matmul_blocked_novec: $(BLOCKED_SRC) | $(BIN_DIR)
	$(CC) -O3 -fno-tree-vectorize -fno-tree-slp-vectorize -o $@ $<

# -O3 with 128-bit NEON auto-vectorization. -ffast-math is required here:
# without it GCC won't reorder the `sum +=` reduction (that would change
# rounding), so plain -O3 alone silently stays scalar — verified by
# disassembly (see README Stage 4).
$(BIN_DIR)/matmul_blocked_vec: $(BLOCKED_SRC) | $(BIN_DIR)
	$(CC) -O3 -ffast-math -o $@ $<

# -O3 targeting SVE explicitly (256-bit vectors on this machine's
# Neoverse V1 — confirmed via prctl(PR_SVE_GET_VL), see README). Needs
# -march=+sve specifically: -march=native/-mcpu=native still pick NEON
# codegen for this loop even though the host supports SVE. Only portable
# to CPUs with SVE; not for cross-compiling to non-SVE targets.
$(BIN_DIR)/matmul_blocked_sve: $(BLOCKED_SRC) | $(BIN_DIR)
	$(CC) -O3 -march=armv8-a+sve -ffast-math -o $@ $<

$(BIN_DIR):
	mkdir -p $(BIN_DIR)

clean:
	rm -rf $(BIN_DIR)
