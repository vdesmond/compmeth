#!/bin/bash
for size in 64 256 1024; do
    for test in 0 1 2; do
        echo "running FFT size=$size test=$test..."
        ./fft "$size" "$test" > "results/data/fft_${size}_test${test}.csv"
    done
done

echo "generating plots..."
uv run plot_results.py
echo "Done