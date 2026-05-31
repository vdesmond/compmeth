#!/usr/bin/env python3
import csv
import re
import statistics
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parent
WORK = ROOT / 'src'
RESULTS = ROOT / 'results'
RESULTS.mkdir(parents=True, exist_ok=True)

N = 16777216
TPB = 256
REPEATS = 5

GPU_RE = re.compile(r"GPU elapsed time:\s+([0-9.]+) ms")
CPU_RE = re.compile(r"CPU elapsed time:\s+([0-9.]+) ms")
VAL_RE = re.compile(r"Validation:\s+(PASS|FAIL)")


def run_mode(mode: str):
    rows = []
    for i in range(REPEATS):
        proc = subprocess.run(
            [str(WORK / 'multiply32_ofast'), str(N), str(TPB), mode],
            cwd=str(WORK),
            text=True,
            capture_output=True,
            check=False,
        )
        out = proc.stdout + "\n" + proc.stderr
        gpu_m = GPU_RE.search(out)
        cpu_m = CPU_RE.search(out)
        val_m = VAL_RE.search(out)
        if proc.returncode != 0 or not gpu_m or not cpu_m or not val_m:
            raise RuntimeError(f"Run failed for mode={mode}, iter={i+1}\n{out}")
        rows.append({
            'mode': mode,
            'iter': i + 1,
            'gpu_ms': float(gpu_m.group(1)),
            'cpu_ms': float(cpu_m.group(1)),
            'validation': val_m.group(1),
            'raw': out,
        })
    return rows


def summarize(rows):
    gpu = [r['gpu_ms'] for r in rows]
    cpu = [r['cpu_ms'] for r in rows]
    return {
        'gpu_mean_ms': statistics.mean(gpu),
        'gpu_std_ms': statistics.pstdev(gpu),
        'cpu_mean_ms': statistics.mean(cpu),
        'cpu_std_ms': statistics.pstdev(cpu),
    }


def main():
    all_rows = []
    for mode in ('baseline', 'simd'):
        rows = run_mode(mode)
        all_rows.extend(rows)

        log_path = RESULTS / f'repeat_{mode}_N{N}_t{TPB}.txt'
        with log_path.open('w') as f:
            for r in rows:
                f.write(f"### {mode} iter {r['iter']}\n")
                f.write(r['raw'])
                f.write("\n")

    csv_path = RESULTS / 'repeat_summary.csv'
    with csv_path.open('w', newline='') as f:
        w = csv.writer(f)
        w.writerow(['mode', 'N', 'threadsPerBlock', 'repeats', 'gpu_mean_ms', 'gpu_std_ms', 'cpu_mean_ms', 'cpu_std_ms'])
        for mode in ('baseline', 'simd'):
            rows = [r for r in all_rows if r['mode'] == mode]
            s = summarize(rows)
            w.writerow([mode, N, TPB, REPEATS, f"{s['gpu_mean_ms']:.6f}", f"{s['gpu_std_ms']:.6f}", f"{s['cpu_mean_ms']:.6f}", f"{s['cpu_std_ms']:.6f}"])

    with (RESULTS / 'repeat_summary.md').open('w') as f:
        f.write(f"# Repeat Summary (N={N}, threadsPerBlock={TPB}, repeats={REPEATS})\n\n")
        f.write("| mode | gpu_mean_ms | gpu_std_ms | cpu_mean_ms | cpu_std_ms |\n")
        f.write("|---|---:|---:|---:|---:|\n")
        for mode in ('baseline', 'simd'):
            rows = [r for r in all_rows if r['mode'] == mode]
            s = summarize(rows)
            f.write(f"| {mode} | {s['gpu_mean_ms']:.6f} | {s['gpu_std_ms']:.6f} | {s['cpu_mean_ms']:.6f} | {s['cpu_std_ms']:.6f} |\n")


if __name__ == '__main__':
    main()
