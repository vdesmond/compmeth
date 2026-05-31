#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>
#include <time.h>
#include <string.h>
#include <cuda_runtime.h>

static void checkCuda(cudaError_t err, const char *what) {
    if (err != cudaSuccess) {
        fprintf(stderr, "CUDA Error at %s: %s\n", what, cudaGetErrorString(err));
        exit(EXIT_FAILURE);
    }
}

__global__ void multiply(const int32_t *a, const int32_t *b, int32_t *c, int N) {
    int i = threadIdx.x + blockDim.x * blockIdx.x;
    if (i < N) {
        c[i] = (int32_t)(a[i] * b[i]);
    }
}

__device__ __forceinline__ int16_t q15mul_round(int16_t x, int16_t y) {
    int32_t prod = (int32_t)x * (int32_t)y;
    int32_t scaled = (prod + (1 << 14)) >> 15;
    if (scaled > 32767) scaled = 32767;
    if (scaled < -32768) scaled = -32768;
    return (int16_t)scaled;
}

__global__ void multiplyFixedPointSIMD(const int32_t *a, const int32_t *b, int32_t *c, int packedN) {
    int i = threadIdx.x + blockDim.x * blockIdx.x;
    if (i < packedN) {
        int32_t pa = a[i];
        int32_t pb = b[i];

        int16_t a0 = (int16_t)(pa & 0xFFFF);
        int16_t a1 = (int16_t)((pa >> 16) & 0xFFFF);
        int16_t b0 = (int16_t)(pb & 0xFFFF);
        int16_t b1 = (int16_t)((pb >> 16) & 0xFFFF);

        int16_t r0 = q15mul_round(a0, b0);
        int16_t r1 = q15mul_round(a1, b1);

        uint32_t lo = (uint16_t)r0;
        uint32_t hi = ((uint32_t)(uint16_t)r1) << 16;
        c[i] = (int32_t)(lo | hi);
    }
}

static float cpuMultiplyAndTime(const int32_t *a, const int32_t *b, int32_t *c, int N) {
    struct timespec t0, t1;
    if (clock_gettime(CLOCK_MONOTONIC, &t0) != 0) {
        fprintf(stderr, "clock_gettime start failed\n");
        exit(EXIT_FAILURE);
    }

    for (int i = 0; i < N; ++i) {
        c[i] = (int32_t)(a[i] * b[i]);
    }

    if (clock_gettime(CLOCK_MONOTONIC, &t1) != 0) {
        fprintf(stderr, "clock_gettime stop failed\n");
        exit(EXIT_FAILURE);
    }

    double seconds = (double)(t1.tv_sec - t0.tv_sec) +
                     (double)(t1.tv_nsec - t0.tv_nsec) / 1e9;
    return (float)(seconds * 1000.0);
}

static int16_t cpuQ15MulRound(int16_t x, int16_t y) {
    int32_t prod = (int32_t)x * (int32_t)y;
    int32_t scaled = (prod + (1 << 14)) >> 15;
    if (scaled > 32767) scaled = 32767;
    if (scaled < -32768) scaled = -32768;
    return (int16_t)scaled;
}

static float cpuMultiplyFixedPointAndTime(const int16_t *a, const int16_t *b, int16_t *c, int N) {
    struct timespec t0, t1;
    if (clock_gettime(CLOCK_MONOTONIC, &t0) != 0) {
        fprintf(stderr, "clock_gettime start failed\n");
        exit(EXIT_FAILURE);
    }

    for (int i = 0; i < N; ++i) {
        c[i] = cpuQ15MulRound(a[i], b[i]);
    }

    if (clock_gettime(CLOCK_MONOTONIC, &t1) != 0) {
        fprintf(stderr, "clock_gettime stop failed\n");
        exit(EXIT_FAILURE);
    }

    double seconds = (double)(t1.tv_sec - t0.tv_sec) +
                     (double)(t1.tv_nsec - t0.tv_nsec) / 1e9;
    return (float)(seconds * 1000.0);
}

static void packInt16Pairs(const int16_t *src, int32_t *dst, int N) {
    int packedN = (N + 1) / 2;
    for (int i = 0; i < packedN; ++i) {
        int j = i * 2;
        int16_t v0 = src[j];
        int16_t v1 = (j + 1 < N) ? src[j + 1] : 0;
        uint32_t lo = (uint16_t)v0;
        uint32_t hi = ((uint32_t)(uint16_t)v1) << 16;
        dst[i] = (int32_t)(lo | hi);
    }
}

static void unpackInt16Pairs(const int32_t *src, int16_t *dst, int N) {
    int packedN = (N + 1) / 2;
    for (int i = 0; i < packedN; ++i) {
        int j = i * 2;
        int32_t packed = src[i];
        dst[j] = (int16_t)(packed & 0xFFFF);
        if (j + 1 < N) {
            dst[j + 1] = (int16_t)((packed >> 16) & 0xFFFF);
        }
    }
}

int main(int argc, char **argv) {
    int N = 1024;
    if (argc >= 2) {
        N = atoi(argv[1]);
    }
    if (N <= 0) {
        fprintf(stderr, "N must be > 0\n");
        return EXIT_FAILURE;
    }

    int threadsPerBlock = 256;
    if (argc >= 3) {
        threadsPerBlock = atoi(argv[2]);
    }
    if (threadsPerBlock <= 0 || threadsPerBlock > 1024) {
        fprintf(stderr, "threadsPerBlock must be in [1, 1024]\n");
        return EXIT_FAILURE;
    }

    const char *mode = (argc >= 4) ? argv[3] : "baseline";
    int runSimd = (strcmp(mode, "simd") == 0);
    if (!runSimd && strcmp(mode, "baseline") != 0) {
        fprintf(stderr, "mode must be 'baseline' or 'simd'\n");
        return EXIT_FAILURE;
    }

    if (!runSimd) {
        int numBlocks = (N + threadsPerBlock - 1) / threadsPerBlock;
        size_t bytes = (size_t)N * sizeof(int32_t);

        int32_t *hA = (int32_t *)malloc(bytes);
        int32_t *hB = (int32_t *)malloc(bytes);
        int32_t *hC = (int32_t *)malloc(bytes);
        int32_t *hRef = (int32_t *)malloc(bytes);
        if (!hA || !hB || !hC || !hRef) {
            fprintf(stderr, "Host allocation failed\n");
            free(hA);
            free(hB);
            free(hC);
            free(hRef);
            return EXIT_FAILURE;
        }

        for (int i = 0; i < N; ++i) {
            hA[i] = (int32_t)((i % 251) - 125);
            hB[i] = (int32_t)(((i * 3) % 257) - 128);
            hC[i] = 0;
            hRef[i] = 0;
        }

        int32_t *dA = NULL;
        int32_t *dB = NULL;
        int32_t *dC = NULL;

        checkCuda(cudaMalloc((void **)&dA, bytes), "cudaMalloc(dA)");
        checkCuda(cudaMalloc((void **)&dB, bytes), "cudaMalloc(dB)");
        checkCuda(cudaMalloc((void **)&dC, bytes), "cudaMalloc(dC)");

        checkCuda(cudaMemcpy(dA, hA, bytes, cudaMemcpyHostToDevice), "cudaMemcpy H2D dA");
        checkCuda(cudaMemcpy(dB, hB, bytes, cudaMemcpyHostToDevice), "cudaMemcpy H2D dB");

        cudaEvent_t start, stop;
        checkCuda(cudaEventCreate(&start), "cudaEventCreate(start)");
        checkCuda(cudaEventCreate(&stop), "cudaEventCreate(stop)");

        printf("Running mode=%s with N=%d, threadsPerBlock=%d, numBlocks=%d\n", mode, N, threadsPerBlock, numBlocks);

        checkCuda(cudaEventRecord(start), "cudaEventRecord(start)");
        multiply<<<numBlocks, threadsPerBlock>>>(dA, dB, dC, N);
        checkCuda(cudaGetLastError(), "cudaGetLastError(kernel launch)");
        checkCuda(cudaDeviceSynchronize(), "cudaDeviceSynchronize(kernel)");
        checkCuda(cudaEventRecord(stop), "cudaEventRecord(stop)");
        checkCuda(cudaEventSynchronize(stop), "cudaEventSynchronize(stop)");

        float gpuMs = 0.0f;
        checkCuda(cudaEventElapsedTime(&gpuMs, start, stop), "cudaEventElapsedTime(gpu)");

        checkCuda(cudaMemcpy(hC, dC, bytes, cudaMemcpyDeviceToHost), "cudaMemcpy D2H hC");

        float cpuMs = cpuMultiplyAndTime(hA, hB, hRef, N);

        int mismatches = 0;
        for (int i = 0; i < N; ++i) {
            if (hC[i] != hRef[i]) {
                if (mismatches < 5) {
                    fprintf(stderr, "Mismatch at i=%d: gpu=%d cpu=%d\n", i, hC[i], hRef[i]);
                }
                ++mismatches;
            }
        }

        if (mismatches == 0) {
            printf("Validation: PASS\n");
        } else {
            printf("Validation: FAIL (%d mismatches)\n", mismatches);
        }

        double speedup = (gpuMs > 0.0f) ? ((double)cpuMs / (double)gpuMs) : 0.0;
        printf("GPU elapsed time: %f ms\n", gpuMs);
        printf("CPU elapsed time: %f ms\n", cpuMs);
        printf("Speedup (CPU/GPU): %.3f\n", speedup);

        checkCuda(cudaEventDestroy(start), "cudaEventDestroy(start)");
        checkCuda(cudaEventDestroy(stop), "cudaEventDestroy(stop)");
        checkCuda(cudaFree(dA), "cudaFree(dA)");
        checkCuda(cudaFree(dB), "cudaFree(dB)");
        checkCuda(cudaFree(dC), "cudaFree(dC)");
        free(hA);
        free(hB);
        free(hC);
        free(hRef);

        return (mismatches == 0) ? EXIT_SUCCESS : EXIT_FAILURE;
    }

    int packedN = (N + 1) / 2;
    int numBlocks = (packedN + threadsPerBlock - 1) / threadsPerBlock;
    size_t bytes16 = (size_t)N * sizeof(int16_t);
    size_t bytesPacked = (size_t)packedN * sizeof(int32_t);

    int16_t *hA16 = (int16_t *)malloc(bytes16);
    int16_t *hB16 = (int16_t *)malloc(bytes16);
    int16_t *hC16 = (int16_t *)malloc(bytes16);
    int16_t *hRef16 = (int16_t *)malloc(bytes16);
    int32_t *hAPacked = (int32_t *)malloc(bytesPacked);
    int32_t *hBPacked = (int32_t *)malloc(bytesPacked);
    int32_t *hCPacked = (int32_t *)malloc(bytesPacked);
    if (!hA16 || !hB16 || !hC16 || !hRef16 || !hAPacked || !hBPacked || !hCPacked) {
        fprintf(stderr, "Host allocation failed\n");
        free(hA16);
        free(hB16);
        free(hC16);
        free(hRef16);
        free(hAPacked);
        free(hBPacked);
        free(hCPacked);
        return EXIT_FAILURE;
    }

    for (int i = 0; i < N; ++i) {
        hA16[i] = (int16_t)(((i * 29) % 65535) - 32768);
        hB16[i] = (int16_t)(((i * 31 + 7) % 65535) - 32768);
        hC16[i] = 0;
        hRef16[i] = 0;
    }

    packInt16Pairs(hA16, hAPacked, N);
    packInt16Pairs(hB16, hBPacked, N);

    int32_t *dAPacked = NULL;
    int32_t *dBPacked = NULL;
    int32_t *dCPacked = NULL;

    checkCuda(cudaMalloc((void **)&dAPacked, bytesPacked), "cudaMalloc(dAPacked)");
    checkCuda(cudaMalloc((void **)&dBPacked, bytesPacked), "cudaMalloc(dBPacked)");
    checkCuda(cudaMalloc((void **)&dCPacked, bytesPacked), "cudaMalloc(dCPacked)");

    checkCuda(cudaMemcpy(dAPacked, hAPacked, bytesPacked, cudaMemcpyHostToDevice), "cudaMemcpy H2D dAPacked");
    checkCuda(cudaMemcpy(dBPacked, hBPacked, bytesPacked, cudaMemcpyHostToDevice), "cudaMemcpy H2D dBPacked");

    cudaEvent_t start, stop;
    checkCuda(cudaEventCreate(&start), "cudaEventCreate(start)");
    checkCuda(cudaEventCreate(&stop), "cudaEventCreate(stop)");

    printf("Running mode=%s with N=%d (packedN=%d), threadsPerBlock=%d, numBlocks=%d\n", mode, N, packedN, threadsPerBlock, numBlocks);

    checkCuda(cudaEventRecord(start), "cudaEventRecord(start)");
    multiplyFixedPointSIMD<<<numBlocks, threadsPerBlock>>>(dAPacked, dBPacked, dCPacked, packedN);
    checkCuda(cudaGetLastError(), "cudaGetLastError(simd kernel launch)");
    checkCuda(cudaDeviceSynchronize(), "cudaDeviceSynchronize(simd kernel)");
    checkCuda(cudaEventRecord(stop), "cudaEventRecord(stop)");
    checkCuda(cudaEventSynchronize(stop), "cudaEventSynchronize(stop)");

    float gpuMs = 0.0f;
    checkCuda(cudaEventElapsedTime(&gpuMs, start, stop), "cudaEventElapsedTime(gpu)");

    checkCuda(cudaMemcpy(hCPacked, dCPacked, bytesPacked, cudaMemcpyDeviceToHost), "cudaMemcpy D2H hCPacked");
    unpackInt16Pairs(hCPacked, hC16, N);

    float cpuMs = cpuMultiplyFixedPointAndTime(hA16, hB16, hRef16, N);

    int mismatches = 0;
    for (int i = 0; i < N; ++i) {
        if (hC16[i] != hRef16[i]) {
            if (mismatches < 5) {
                fprintf(stderr, "Mismatch at i=%d: gpu=%d cpu=%d\n", i, (int)hC16[i], (int)hRef16[i]);
            }
            ++mismatches;
        }
    }

    if (mismatches == 0) {
        printf("Validation: PASS\n");
    } else {
        printf("Validation: FAIL (%d mismatches)\n", mismatches);
    }

    double speedup = (gpuMs > 0.0f) ? ((double)cpuMs / (double)gpuMs) : 0.0;
    printf("GPU elapsed time: %f ms\n", gpuMs);
    printf("CPU elapsed time: %f ms\n", cpuMs);
    printf("Speedup (CPU/GPU): %.3f\n", speedup);

    checkCuda(cudaEventDestroy(start), "cudaEventDestroy(start)");
    checkCuda(cudaEventDestroy(stop), "cudaEventDestroy(stop)");
    checkCuda(cudaFree(dAPacked), "cudaFree(dAPacked)");
    checkCuda(cudaFree(dBPacked), "cudaFree(dBPacked)");
    checkCuda(cudaFree(dCPacked), "cudaFree(dCPacked)");
    free(hA16);
    free(hB16);
    free(hC16);
    free(hRef16);
    free(hAPacked);
    free(hBPacked);
    free(hCPacked);

    return (mismatches == 0) ? EXIT_SUCCESS : EXIT_FAILURE;
}
