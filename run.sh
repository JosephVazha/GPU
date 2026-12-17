#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

cores=${NUM_CORES:-4}
banks=${NUM_BANKS:-$cores}
jobs=${JOBS:-4}

case "$cores" in
    4|8|16|32|64) ;;
    *) echo "Use 4, 8, 16, 32 or 64 cores" >&2; exit 1 ;;
esac
case "$banks" in
    1|2|4|8|16|32|64) ;;
    *) echo "NUM_BANKS must be a power of two" >&2; exit 1 ;;
esac
if (( cores % banks != 0 )); then
    echo "NUM_BANKS must divide NUM_CORES" >&2
    exit 1
fi
if [[ ${MAX_POINTS:-1024} != 1024 ]]; then
    echo "The testbench uses MAX_POINTS=1024" >&2
    exit 1
fi
if (( $# > 1 )); then
    echo "Usage: bash run.sh [number_of_points]" >&2
    exit 1
fi
if (( $# == 1 )); then
    if [[ ! $1 =~ ^[0-9]+$ ]] || (( 10#$1 < 2 || 10#$1 > 1024 )); then
        echo "Use 2 to 1024 points" >&2
        exit 1
    fi
fi

build="$PWD/build/banked_c${cores}_b${banks}"
mkdir -p "$build"

verilator --binary --timing -Wno-fatal --top-module regression_tb -j "$jobs" \
    --Mdir "$build" -GNUM_CORES="$cores" -GNUM_BANKS="$banks" -GMAX_POINTS=1024 \
    --output-split 5000 --output-split-cfuncs 100 \
    -MAKEFLAGS 'OPT_FAST=-O0 OPT_SLOW=-O0 OPT_GLOBAL=-O0' regression_tb.sv

if (( $# == 1 )); then
    "$build/Vregression_tb" +POINTS="$1"
else
    "$build/Vregression_tb"
fi
