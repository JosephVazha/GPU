#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
max=${MAX_POINTS:-1024}
if [[ ! $max =~ ^[0-9]+$ ]] || (( max < 2 || max > 16382 )); then
  echo 'MAX_POINTS must be between 2 and 16382' >&2; exit 1
fi
if [[ $# -gt 1 ]]; then echo 'usage: bash run.sh [number_of_points]' >&2; exit 1; fi
if [[ $# -eq 1 ]]; then
  if [[ ! $1 =~ ^[0-9]+$ ]] || (( $1 < 2 || $1 > max )); then
    echo "number of points must be between 2 and $max" >&2; exit 1
  fi
fi
verilator --binary --timing -Wno-fatal --top-module regression_tb -GMAX_POINTS="$max" regression_tb.sv
if [[ $# -eq 1 ]]; then
  ./obj_dir/Vregression_tb +POINTS="$1"
else
  ./obj_dir/Vregression_tb
fi
