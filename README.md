the equation used to generate the data is:

`y = 2*x + 3`

## run

open wsl and make sure verilator 5 and a c++ compiler are installed. run the following command from the project folder to compile and test with 100 points.

```sh
bash run.sh 100
```

once the code is compiled, change the number of points without compiling again.

```sh
./obj_dir/Vregression_tb +POINTS=16
./obj_dir/Vregression_tb +POINTS=100
./obj_dir/Vregression_tb +POINTS=1024
```

each run prints the number of points, number of batches, slope, intercept, status and computation clock cycles. the clock cycles do not include loading the data or reading the results. the expected slope is 2 and the expected intercept is 3.

to run all the built in tests, use:

```sh
bash run.sh
```

this tests incomplete batches, multiple runs without resetting, negative slopes, nonlinear data, identical x values, extreme signed input values and invalid point counts. to check the regression calculations separately without verilator, run:

```sh
python3 reference.py
```

the default memory capacity is 1024 points. to change the capacity to 4096 and run with 2000 points, use:

```sh
MAX_POINTS=4096 bash run.sh 2000
```

the supported capacity is between 2 and 16382 points because the generated y values must fit in a signed 16 bit number. changing the capacity changes the memory size and address width, but the number of cores stays at four. the memory usage and timing on the actual fpga have not been tested yet.

## metric work

compile the code using `bash run.sh 16` before running the benchmark.

```sh
python3 benchmark.py
```

benchmark.py runs the simulation for each number of points in the sizes list. change the numbers in this list to test different workloads within the memory capacity.

add the metrics code inside the loop where the comment says write metrics code here. n is the number of points for the current run and run.stdout contains the output from the simulation. use this output to get the clock cycles, number of batches, slope and intercept. additional calculations and code to save results can be added here. no metrics are calculated by benchmark.py yet.
