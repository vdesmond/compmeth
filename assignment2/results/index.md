# Results Index

Platform: Intel Xeon Gold 6154 @ 3.00GHz (Skylake-SP), 36 cores
L1d: 32KB, L2: 1MB, L3: 25MB (shared)

## Benchmarks

- **benchmark_full.csv** — CSV of all methods x all N sizes (16 to 32768), columns: method, N, avg_cycles, max_cycles. 10000 trials per measurement with 100 warmup iterations.

## Callgrind (cache simulation)

Built with `-mno-avx512f -Ofast` so valgrind can handle the instructions. N=32768, 1000 iterations.

- **callgrind_summary.txt** — Formatted comparison of scalar vs SSE4 vs AVX2 cache behavior with key observations.
- **callgrind_scalar_32768.out** — Raw callgrind data, scalar, N=32768.
- **callgrind_sse4_32768.out** — Raw callgrind data, SSE4 128-bit, N=32768.
- **callgrind_avx2_32768.out** — Raw callgrind data, AVX2 256-bit, N=32768.
- **callgrind_scalar_32768_annotated.txt** — Per-function annotated output from `callgrind_annotate`, scalar.
- **callgrind_sse4_32768_annotated.txt** — Per-function annotated output, SSE4.
- **callgrind_avx2_32768_annotated.txt** — Per-function annotated output, AVX2.

## Disassembly

- **objdump_full.txt** — `objdump -d -S` of AVX-512 build (`-mavx512f -mavx512bw -Ofast`).
- **objdump_noavx512_full.txt** — `objdump -d -S` of AVX2-only build (`-mno-avx512f -Ofast`). Useful for seeing how SIMDe emulates AVX-512 with AVX2.
- **lab2_avx512.s** — Raw gcc assembly output (`gcc -S`), AVX-512 build.
- **lab2_avx2only.s** — Raw gcc assembly output (`gcc -S`), AVX2-only build.

## System

- **cpu_info.txt** — `lscpu` output and cache configuration (`getconf`).
