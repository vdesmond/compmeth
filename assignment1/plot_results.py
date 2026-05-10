#!/usr/bin/env python3
from pathlib import Path

import matplotlib.pyplot as plt
import numpy as np

plt.rcParams["text.usetex"] = True
plt.rcParams["font.family"] = "serif"
plt.rcParams["font.size"] = 10

BASE_DIR = Path(__file__).resolve().parent
RESULTS_DIR = BASE_DIR / "results"
DATA_DIR = RESULTS_DIR / "data"
PLOTS_DIR = RESULTS_DIR / "plots"
PLOTS_DIR.mkdir(parents=True, exist_ok=True)

TEST_NAMES = {"0": "Sinusoid", "1": "White Noise", "2": "16-QAM"}
FFT_SIZES = (64, 256, 1024)
Y_MIN, Y_MAX = 0, 145


def parse_result_file(path: Path):
    input_db = []
    snr_fp16 = []
    snr_q15 = []
    snr_q24 = []

    with path.open("r") as file:
        for line in file:
            if line.startswith("#"):
                continue
            parts = line.strip().split(",")
            if len(parts) < 4:
                continue
            try:
                db = float(parts[0])
                fp16 = float(parts[1])
                q15 = float(parts[2])
                q24 = float(parts[3])
            except (ValueError, OverflowError):
                continue
            if np.isfinite(fp16) and np.isfinite(q15) and np.isfinite(q24):
                input_db.append(db)
                snr_fp16.append(fp16)
                snr_q15.append(q15)
                snr_q24.append(q24)

    return np.array(input_db), np.array(snr_fp16), np.array(snr_q15), np.array(snr_q24)


for size in FFT_SIZES:
    for test_type, test_name in TEST_NAMES.items():
        data_file = DATA_DIR / f"fft_{size}_test{test_type}.csv"
        if not data_file.exists():
            continue

        input_db, snr_fp16, snr_q15, snr_q24 = parse_result_file(data_file)
        if input_db.size == 0:
            continue

        fig, ax = plt.subplots(figsize=(10, 6))
        fig.suptitle(
            f"Dynamic Range - FFT Size {size} - {test_name}",
            fontsize=13,
            fontweight="bold",
        )
        ax.plot(
            input_db,
            snr_q15,
            marker="o",
            markersize=6,
            linewidth=2,
            color="#1f77b4",
            label="Q15",
        )
        ax.plot(
            input_db,
            snr_q24,
            marker="s",
            markersize=6,
            linewidth=2,
            color="#ff7f0e",
            label="Q24xQ17",
        )
        ax.plot(
            input_db,
            snr_fp16,
            marker="^",
            markersize=6,
            linewidth=2,
            color="#2ca02c",
            label="FP16",
        )
        ax.set_xlabel("Input Signal Level (dB)", fontsize=11)
        ax.set_ylabel("SDR (dB)", fontsize=11)
        ax.set_ylim(Y_MIN, Y_MAX)
        ax.grid(True, alpha=0.3)
        ax.legend(fontsize=10)

        output_file = PLOTS_DIR / f"fft_{size}_test{test_type}_{test_name.replace(' ', '_')}.png"
        fig.tight_layout()
        fig.savefig(output_file, dpi=150, bbox_inches="tight")
        plt.close(fig)
        print(f"Saved: {output_file.relative_to(BASE_DIR)}")
