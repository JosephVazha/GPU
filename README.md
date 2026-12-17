# Linear regression accelerator

This version uses banked memory so that multiple cores can load data at the same time. Each core processes four points per batch.

## Run

Requires Verilator. The default is four cores with one input bank per core.

```bash
bash run.sh
NUM_CORES=16 bash run.sh
```

## Experiments

The original shared-memory design is in `baseline/`. To compare both designs:

```bash
python3 run_compare.py --cores 4 8 16 32 --sizes 100 256 1024
```

For XC7 resource estimates, use Yosys with slang support:

```bash
python3 run_xc7.py --tool yosys --cores 4 8 16 32
```

Reports are saved under `results/`. Synthesis estimates do not include placement and routing.
