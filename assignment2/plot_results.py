from pathlib import Path

import matplotlib.pyplot as plt
import numpy as np
import pandas as pd

plt.rcParams["text.usetex"] = True
plt.rcParams["font.family"] = "serif"
plt.rcParams["font.size"] = 10

BASE_DIR = Path(__file__).resolve().parent
RESULTS_DIR = BASE_DIR / "results"
PLOTS_DIR = BASE_DIR / "results" / "plots"
PLOTS_DIR.mkdir(parents=True, exist_ok=True)

COLORS = {
    "scalar": "#d62728",
    "scalar_round": "#e377c2",
    "scalar_autovec": "#ff7f0e",
    "sse4": "#2ca02c",
    "sse4_unroll4": "#98df8a",
    "avx2": "#1f77b4",
    "avx2_unroll4": "#aec7e8",
    "avx512": "#9467bd",
    "avx512_unroll4": "#c5b0d5",
    "neon": "#2ca02c",
    "neon_unroll4": "#98df8a",
    "neon_unroll8": "#17becf",
    "neon_native": "#2ca02c",
    "neon_native_unroll4": "#98df8a",
}

MARKERS = {
    "scalar": "o",
    "scalar_round": "v",
    "scalar_autovec": "^",
    "sse4": "s",
    "sse4_unroll4": "s",
    "avx2": "D",
    "avx2_unroll4": "D",
    "avx512": "P",
    "avx512_unroll4": "P",
    "neon": "s",
    "neon_unroll4": "s",
    "neon_unroll8": "h",
    "neon_native": "s",
    "neon_native_unroll4": "s",
}

LABELS = {
    "scalar": "Scalar (no auto-vec)",
    "scalar_round": "Scalar (rounding)",
    "scalar_autovec": "Scalar (auto-vec)",
    "sse4": "SSE4 128-bit",
    "sse4_unroll4": r"SSE4 128-bit ($4\times$ unroll)",
    "avx2": "AVX2 256-bit",
    "avx2_unroll4": r"AVX2 256-bit ($4\times$ unroll)",
    "avx512": "AVX-512 512-bit",
    "avx512_unroll4": r"AVX-512 512-bit ($4\times$ unroll)",
    "neon": "NEON 128-bit",
    "neon_unroll4": r"NEON 128-bit ($4\times$ unroll)",
    "neon_unroll8": r"NEON 128-bit ($8\times$ unroll)",
    "neon_native": "NEON native 128-bit",
    "neon_native_unroll4": r"NEON native ($4\times$ unroll)",
}


def plot_benchmark(df, methods, title, ylabel, outname, figsize=(10, 6)):
    fig, ax = plt.subplots(figsize=figsize)
    fig.suptitle(title, fontsize=13, fontweight="bold")

    for m in methods:
        sub = df[df["method"] == m].sort_values("N")
        if sub.empty:
            continue
        ls = "--" if "unroll" in m else "-"
        ax.plot(
            sub["N"],
            sub[ylabel],
            marker=MARKERS.get(m, "o"),
            markersize=5,
            linewidth=1.8,
            linestyle=ls,
            color=COLORS.get(m, "#333333"),
            label=LABELS.get(m, m),
        )

    ax.set_xlabel("Vector size $N$", fontsize=11)
    ax.set_ylabel("Average cycles" if "cycle" in ylabel else "Average ticks", fontsize=11)
    ax.set_xscale("log", base=2)
    ax.set_yscale("log")
    ax.grid(True, alpha=0.3, which="both")
    ax.legend(fontsize=8, loc="upper left")

    fig.tight_layout()
    fig.savefig(PLOTS_DIR / outname, dpi=150, bbox_inches="tight")
    plt.close(fig)
    print(f"Saved: {outname}")


xeon = pd.read_csv(RESULTS_DIR / "benchmark_full_v2.csv")
m4_neon = pd.read_csv(RESULTS_DIR / "benchmark_m4_neon.csv")
m4_simde = pd.read_csv(RESULTS_DIR / "benchmark_m4_simde.csv")

plot_benchmark(
    xeon,
    ["scalar", "scalar_autovec", "sse4", "sse4_unroll4", "avx2", "avx2_unroll4", "avx512", "avx512_unroll4"],
    r"Xeon x86 --- Cycles vs.\ Vector Size",
    "avg_cycles",
    "xeon_all_methods.png",
)

plot_benchmark(
    xeon,
    ["scalar", "scalar_autovec", "sse4", "avx2", "avx512"],
    r"Xeon x86 --- SIMD Width Comparison (no unrolling)",
    "avg_cycles",
    "xeon_simd_width.png",
)

plot_benchmark(
    m4_neon,
    ["scalar", "scalar_autovec", "neon", "neon_unroll4", "neon_unroll8"],
    r"Apple M4 (ARM) --- Native NEON Performance",
    "avg_ticks",
    "m4_neon_native.png",
)

simde_methods = ["scalar", "scalar_autovec", "sse4", "sse4_unroll4", "avx2", "avx2_unroll4", "neon_native", "neon_native_unroll4"]
plot_benchmark(
    m4_simde,
    simde_methods,
    r"Apple M4 --- SIMDe Translation Quality (excl.\ AVX-512)",
    "avg_ticks",
    "m4_simde_quality.png",
)

simde_with_avx512 = m4_simde[m4_simde["method"].isin(["avx2", "avx512", "neon_native"])]
plot_benchmark(
    simde_with_avx512,
    ["avx2", "avx512", "neon_native"],
    r"Apple M4 --- AVX-512 Emulation Overhead via SIMDe",
    "avg_ticks",
    "m4_avx512_emulation.png",
)

opts = pd.read_csv(RESULTS_DIR / "benchmark_m4_compiler_opts.csv")
o1_autovec = opts[(opts["opt_level"] == "O1") & (opts["method"] == "scalar_autovec")].copy()
o2_autovec = opts[(opts["opt_level"] == "O2") & (opts["method"] == "scalar_autovec")].copy()
o2_neon = opts[(opts["opt_level"] == "O2") & (opts["method"] == "neon")].copy()

fig, ax = plt.subplots(figsize=(10, 6))
fig.suptitle(r"Apple M4 --- Compiler Optimization: Scalar Auto-vec vs.\ NEON", fontsize=13, fontweight="bold")

for data, label, color, marker in [
    (o1_autovec, r"Scalar auto-vec (\texttt{-O1})", "#d62728", "v"),
    (o2_autovec, r"Scalar auto-vec (\texttt{-O2})", "#ff7f0e", "^"),
    (o2_neon, "NEON intrinsic", "#2ca02c", "s"),
]:
    data = data.sort_values("N")
    ax.plot(data["N"], data["avg_ticks"], marker=marker, markersize=5, linewidth=1.8, color=color, label=label)

ax.set_xlabel("Vector size $N$", fontsize=11)
ax.set_ylabel("Average ticks", fontsize=11)
ax.set_xscale("log", base=2)
ax.set_yscale("log")
ax.grid(True, alpha=0.3, which="both")
ax.legend(fontsize=9)

fig.tight_layout()
fig.savefig(PLOTS_DIR / "m4_compiler_opts.png", dpi=150, bbox_inches="tight")
plt.close(fig)
print("Saved: m4_compiler_opts.png")

xeon_opts = pd.read_csv(RESULTS_DIR / "benchmark_xeon_compiler_opts.csv")
xeon_ofast = xeon[xeon["method"] == "scalar_autovec"].copy()
xeon_ofast["opt_level"] = "Ofast"

fig, ax = plt.subplots(figsize=(10, 6))
fig.suptitle(r"Xeon x86 --- Compiler Optimization: Scalar Auto-vec vs.\ SSE4", fontsize=13, fontweight="bold")

for opt, label, color, marker in [
    ("O1", r"Scalar auto-vec (\texttt{-O1})", "#d62728", "v"),
    ("O2", r"Scalar auto-vec (\texttt{-O2})", "#ff7f0e", "^"),
    ("O3", r"Scalar auto-vec (\texttt{-O3})", "#17becf", "D"),
    ("O2_funroll", r"Scalar auto-vec (\texttt{-O2 -funroll-loops})", "#e377c2", "p"),
    ("Ofast", r"Scalar auto-vec (\texttt{-Ofast})", "#8c564b", "h"),
]:
    if opt == "Ofast":
        data = xeon_ofast.sort_values("N")
        ax.plot(data["N"], data["avg_cycles"], marker=marker, markersize=5, linewidth=1.8, color=color, label=label)
    else:
        data = xeon_opts[xeon_opts["opt_level"] == opt].sort_values("N")
        ax.plot(data["N"], data["avg_cycles"], marker=marker, markersize=5, linewidth=1.8, color=color, label=label)

sse4_ref = xeon[xeon["method"] == "sse4"].sort_values("N")
ax.plot(sse4_ref["N"], sse4_ref["avg_cycles"], marker="s", markersize=5, linewidth=1.8, color="#2ca02c", linestyle="--", label=r"SSE4 intrinsic (\texttt{-Ofast})")

ax.set_xlabel("Vector size $N$", fontsize=11)
ax.set_ylabel("Average cycles", fontsize=11)
ax.set_xscale("log", base=2)
ax.set_yscale("log")
ax.grid(True, alpha=0.3, which="both")
ax.legend(fontsize=8, loc="upper left")

fig.tight_layout()
fig.savefig(PLOTS_DIR / "xeon_compiler_opts.png", dpi=150, bbox_inches="tight")
plt.close(fig)
print("Saved: xeon_compiler_opts.png")

fig, ax = plt.subplots(figsize=(10, 6))
fig.suptitle("Cross-Platform Comparison --- Wall-Clock Time", fontsize=13, fontweight="bold")

xeon_best = xeon[xeon["method"] == "avx512_unroll4"].sort_values("N")
xeon_sse4 = xeon[xeon["method"] == "sse4"].sort_values("N")
m4_best = m4_neon[m4_neon["method"] == "neon_unroll8"].sort_values("N")
m4_base = m4_neon[m4_neon["method"] == "neon"].sort_values("N")

for data, label, color, marker in [
    (xeon_sse4, "Xeon SSE4 128-bit", "#2ca02c", "s"),
    (xeon_best, r"Xeon AVX-512 ($4\times$ unroll)", "#9467bd", "P"),
    (m4_base, "M4 NEON 128-bit", "#1f77b4", "D"),
    (m4_best, r"M4 NEON ($8\times$ unroll)", "#17becf", "h"),
]:
    ax.plot(data["N"], data["avg_ns"], marker=marker, markersize=5, linewidth=1.8, color=color, label=label)

ax.set_xlabel("Vector size $N$", fontsize=11)
ax.set_ylabel("Average time (ns)", fontsize=11)
ax.set_xscale("log", base=2)
ax.set_yscale("log")
ax.grid(True, alpha=0.3, which="both")
ax.legend(fontsize=9)

fig.tight_layout()
fig.savefig(PLOTS_DIR / "cross_platform_ns.png", dpi=150, bbox_inches="tight")
plt.close(fig)
print("Saved: cross_platform_ns.png")
