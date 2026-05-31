import pandas as pd
import matplotlib.pyplot as plt
from pathlib import Path

plt.rcParams["text.usetex"] = True
plt.rcParams["font.family"] = "serif"
plt.rcParams["font.size"] = 10

BASE_DIR = Path(__file__).resolve().parent
RESULTS_DIR = BASE_DIR / "results"
PLOTS_DIR = RESULTS_DIR

def plot_speedup_vs_threads():
    df = pd.read_csv(RESULTS_DIR / "thread_sweep.csv")
    fig, ax = plt.subplots(figsize=(8, 5))
    ax.plot(df["threads_per_block"], df["speedup"], marker='o', linestyle='-', color='#1f77b4', linewidth=2)
    ax.set_title("Speedup vs. Threads per Block", fontsize=12, fontweight="bold")
    ax.set_xlabel("Threads per Block")
    ax.set_ylabel("Speedup over CPU")
    ax.set_xscale("log", base=2)
    ax.set_xticks(df["threads_per_block"])
    ax.set_xticklabels(df["threads_per_block"])
    ax.grid(True, alpha=0.3)
    fig.tight_layout()
    fig.savefig(PLOTS_DIR / "plot_time_vs_threads.png", dpi=150, bbox_inches="tight")
    plt.close(fig)

def plot_time_vs_n():
    df = pd.read_csv(RESULTS_DIR / "n_sweep.csv")
    fig, ax = plt.subplots(figsize=(8, 5))
    ax.plot(df["N"], df["gpu_ms"], marker='s', linestyle='-', color='#2ca02c', label="GPU (CUDA)", linewidth=2)
    ax.plot(df["N"], df["cpu_ms"], marker='o', linestyle='-', color='#d62728', label="CPU (-Ofast)", linewidth=2)
    ax.set_title("Execution Time vs. Problem Size (N)", fontsize=12, fontweight="bold")
    ax.set_xlabel("Problem Size (N)")
    ax.set_ylabel("Execution Time (ms)")
    ax.set_xscale("log", base=2)
    ax.set_yscale("log")
    ax.grid(True, alpha=0.3, which="both")
    ax.legend()
    fig.tight_layout()
    fig.savefig(PLOTS_DIR / "plot_time_vs_N_gpu_cpu.png", dpi=150, bbox_inches="tight")
    plt.close(fig)

def plot_speedup_vs_n():
    df = pd.read_csv(RESULTS_DIR / "n_sweep.csv")
    fig, ax = plt.subplots(figsize=(8, 5))
    ax.plot(df["N"], df["speedup"], marker='D', linestyle='-', color='#9467bd', linewidth=2)
    ax.set_title("Speedup vs. Problem Size (N)", fontsize=12, fontweight="bold")
    ax.set_xlabel("Problem Size (N)")
    ax.set_ylabel("Speedup over CPU")
    ax.set_xscale("log", base=2)
    ax.grid(True, alpha=0.3)
    fig.tight_layout()
    fig.savefig(PLOTS_DIR / "plot_speedup_vs_N.png", dpi=150, bbox_inches="tight")
    plt.close(fig)

def plot_half2_thread_sweep():
    df = pd.read_csv(RESULTS_DIR / "half2_thread_sweep.csv")
    fig, ax = plt.subplots(figsize=(8, 5))
    ax.plot(df["threads_per_block"], df["speedup_full"], marker='o', linestyle='-', color='#1f77b4', label="Full Pipeline Speedup", linewidth=2)
    ax.plot(df["threads_per_block"], df["speedup_mul"], marker='s', linestyle='--', color='#ff7f0e', label="Multiply-Only Speedup", linewidth=2)
    ax.set_title("__half2 Speedup vs. Threads per Block", fontsize=12, fontweight="bold")
    ax.set_xlabel("Threads per Block")
    ax.set_ylabel("Speedup over CPU")
    ax.set_xscale("log", base=2)
    ax.set_xticks(df["threads_per_block"])
    ax.set_xticklabels(df["threads_per_block"])
    ax.grid(True, alpha=0.3)
    ax.legend()
    fig.tight_layout()
    fig.savefig(PLOTS_DIR / "plot_half2_thread_sweep.png", dpi=150, bbox_inches="tight")
    plt.close(fig)

def plot_half2_n_sweep():
    df = pd.read_csv(RESULTS_DIR / "half2_n_sweep.csv")
    fig, ax = plt.subplots(figsize=(8, 5))
    ax.plot(df["N"], df["full_pipeline_ms"], marker='s', linestyle='-', color='#2ca02c', label="GPU Full Pipeline", linewidth=2)
    ax.plot(df["N"], df["mul_only_ms"], marker='^', linestyle='--', color='#98df8a', label="GPU Multiply Only", linewidth=2)
    ax.plot(df["N"], df["cpu_ms"], marker='o', linestyle='-', color='#d62728', label="CPU (-Ofast)", linewidth=2)
    ax.set_title("__half2 Execution Time vs. Problem Size (N)", fontsize=12, fontweight="bold")
    ax.set_xlabel("Problem Size (N)")
    ax.set_ylabel("Execution Time (ms)")
    ax.set_xscale("log", base=2)
    ax.set_yscale("log")
    ax.grid(True, alpha=0.3, which="both")
    ax.legend()
    fig.tight_layout()
    fig.savefig(PLOTS_DIR / "plot_half2_n_sweep.png", dpi=150, bbox_inches="tight")
    plt.close(fig)

def plot_half2_speedup():
    df = pd.read_csv(RESULTS_DIR / "half2_n_sweep.csv")
    fig, ax = plt.subplots(figsize=(8, 5))
    ax.plot(df["N"], df["speedup_full"], marker='o', linestyle='-', color='#1f77b4', label="Full Pipeline Speedup", linewidth=2)
    ax.plot(df["N"], df["speedup_mul"], marker='s', linestyle='--', color='#ff7f0e', label="Multiply-Only Speedup", linewidth=2)
    ax.set_title("__half2 Speedup vs. Problem Size (N)", fontsize=12, fontweight="bold")
    ax.set_xlabel("Problem Size (N)")
    ax.set_ylabel("Speedup over CPU")
    ax.set_xscale("log", base=2)
    ax.grid(True, alpha=0.3)
    ax.legend()
    fig.tight_layout()
    fig.savefig(PLOTS_DIR / "plot_half2_speedup.png", dpi=150, bbox_inches="tight")
    plt.close(fig)

if __name__ == "__main__":
    plot_speedup_vs_threads()
    plot_time_vs_n()
    plot_speedup_vs_n()
    plot_half2_thread_sweep()
    plot_half2_n_sweep()
    plot_half2_speedup()
    print("All plots generated successfully.")
