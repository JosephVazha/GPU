import subprocess

sizes = [2, 4, 8, 16, 17, 32, 64, 100, 128, 256, 512, 1024]

for n in sizes:
    run = subprocess.run(
        ["./obj_dir/Vregression_tb", f"+POINTS={n}"],
        capture_output=True,
        text=True,
        check=True
    )

    print(run.stdout, end="")

    # write metrics code here
