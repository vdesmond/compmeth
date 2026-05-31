# half2 Repeat Summary (N=16777216, threadsPerBlock=256, repeats=5)

| metric | mean_ms | std_ms |
|---|---:|---:|
| full pipeline (conv+conv+mul) | 0.683878 | 0.002105 |
| conversion only (conv+conv)   | 0.382522 | 0.000742 |
| multiply_half2 only           | 0.229446 | 0.000714 |
| CPU float reference           | 6.513229 | 0.112960 |
