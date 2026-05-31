# Computational Methods Lab Assignments

Hands-on laboratory assignments from EURECOM's Computational Methods course.

This repository covers 3 assignments spanning fixed-point FFT implementation, SIMD vectorisation, and GPU programming with CUDA.

## Structure

Each assignment folder (`assignment1/`, `assignment2/`, `assignment3/`) is structured identically:

```text
assignmentN/
├── src/            # C/C++/CUDA source and Makefiles
├── results/        # benchmark CSVs, profiling traces, and plots
├── report/         # LaTeX source and compiled PDF
└── plot_results.py # Python script (run via uv) to generate graphs
```

---

## Assignments

### [Assignment 1 — Fixed-Point FFT](assignment1/assignment1.md)
**Objective:** Evaluate three reduced-precision FFT implementations and compare them against a double-precision reference.

- Q15, Q24×Q17, and hardware FP16 fixed-point formats
- Radix-4 FFT with varying scaling schedules
- Signal-to-distortion ratio analysis across Sinusoid, White Noise, and 16-QAM inputs
- Input level sweep and exhaustive scaling search

**Platform:** Apple M4

**Build & run:**
```bash
cd assignment1
make
./run.sh
uv run plot_results.py
```

---

### [Assignment 2 — SIMD Optimisation](assignment2/assignment2.md)
**Objective:** Benchmark SIMD-accelerated Q15 componentwise multiply across x86 and ARM architectures.

- Scalar baseline vs. compiler auto-vectorisation
- Hand-written SSE4, AVX2, AVX-512 intrinsics
- Native NEON on ARM and SIMDe cross-platform translation
- Callgrind instruction profiling and disassembly analysis

**Platforms:** Intel Xeon 6252 and Apple M4

**Build & run:**
```bash
cd assignment2
make              # use Makefile.mac on Apple Silicon
./lab2 <N>
uv run plot_results.py
```

---

### [Assignment 3 — CUDA GPU Programming](assignment3/cuda_intro.md)
**Objective:** Implement and profile element-wise vector multiply on an NVIDIA GPU, then extend to packed FP16.

- CUDA kernel launch, thread-block and grid sizing
- N-sweep and thread-count benchmarking
- `__half2` packed FP16 format vs. `int32` baseline
- NVIDIA Nsight Systems profiling (kernel time, memory bandwidth)

**Platform:** NVIDIA GH200

**Build & run:**
```bash
cd assignment3/src
make
./multiply32 <N> <threadsPerBlock> baseline
cd ..
uv run plot_results.py
```

---

## Environment

Python plotting uses [uv](https://github.com/astral-sh/uv) and dependencies (matplotlib, numpy, pandas) are pinned in `pyproject.toml`.

```bash
uv run plot_results.py
```

---

Authored by **Vignesh Mohan** (vignesh.mohan@eurecom.fr)
