#include <stdint.h>
#include <stdlib.h>
#include <math.h>
#include <time.h>
#include <cuda_fp16.h>
#include <cuda_runtime.h>

/* ── Error checking helper ──────────────────────────────────────────────── */

static void checkCuda(cudaError_t err, const char *what)
{
    if (err != cudaSuccess)
    {
        fprintf(stderr, "CUDA Error at %s: %s\n", what, cudaGetErrorString(err));
        exit(EXIT_FAILURE);
    }
}

__global__ void q15_to_half2(
    const int16_t *__restrict__ in,
    __half2 *__restrict__ out,
    int N)
{
    int i = blockIdx.x * blockDim.x + threadIdx.x;
    if (2 * i + 1 < N)
    {
        const float scale = 1.0f / 32768.0f;
        float f0 = (float)in[2 * i] * scale;
        float f1 = (float)in[2 * i + 1] * scale;
        out[i] = __floats2half2_rn(f0, f1);
    }
}

__global__ void multiply_half2(
    const __half2 *__restrict__ a,
    const __half2 *__restrict__ b,
    __half2 *__restrict__ c,
    int N_half2)
{
    int i = blockIdx.x * blockDim.x + threadIdx.x;
    if (i < N_half2)
    {
        c[i] = __hfma2(a[i], b[i], __float2half2_rn(0.0f));
    }
}

static float cpuFloatMulAndTime(
    const int16_t *a, const int16_t *b, float *c, int N)
{
    struct timespec t0, t1;
    clock_gettime(CLOCK_MONOTONIC, &t0);

    const float scale = 1.0f / 32768.0f;
    for (int i = 0; i < N; ++i)
        c[i] = (float)a[i] * scale * (float)b[i] * scale;

    clock_gettime(CLOCK_MONOTONIC, &t1);
    double s = (double)(t1.tv_sec - t0.tv_sec) +
               (double)(t1.tv_nsec - t0.tv_nsec) / 1e9;
    return (float)(s * 1000.0);
}

int main(int argc, char **argv)
{
    int N = 1024;
    if (argc >= 2)
        N = atoi(argv[1]);
    if (N <= 0 || N % 2 != 0)
    {
        fprintf(stderr, "N must be positive and even\n");
        return EXIT_FAILURE;
    }

    int threadsPerBlock = 256;
    if (argc >= 3)
        threadsPerBlock = atoi(argv[2]);
    if (threadsPerBlock <= 0 || threadsPerBlock > 1024)
    {
        fprintf(stderr, "threadsPerBlock must be in [1, 1024]\n");
        return EXIT_FAILURE;
    }

    int N_half2 = N / 2;
    int numBlocks = (N_half2 + threadsPerBlock - 1) / threadsPerBlock;

    printf("Running q15_half2: N=%d (N_half2=%d), threadsPerBlock=%d, numBlocks=%d\n",
           N, N_half2, threadsPerBlock, numBlocks);

    int16_t *hA = (int16_t *)malloc(N * sizeof(int16_t));
    int16_t *hB = (int16_t *)malloc(N * sizeof(int16_t));
    float *hRef = (float *)malloc(N * sizeof(float));
    float *hOut = (float *)malloc(N * sizeof(float));
    __half2 *hCpack = (__half2 *)malloc(N_half2 * sizeof(__half2));

    if (!hA || !hB || !hRef || !hOut || !hCpack)
    {
        fprintf(stderr, "Host allocation failed\n");
        return EXIT_FAILURE;
    }

    for (int i = 0; i < N; ++i)
    {
        hA[i] = (int16_t)(((i * 29) % 65535) - 32768);
        hB[i] = (int16_t)(((i * 31 + 7) % 65535) - 32768);
    }

    int16_t *dA, *dB;
    __half2 *dHA, *dHB, *dHC;

    checkCuda(cudaMalloc((void **)&dA, N * sizeof(int16_t)), "cudaMalloc dA");
    checkCuda(cudaMalloc((void **)&dB, N * sizeof(int16_t)), "cudaMalloc dB");
    checkCuda(cudaMalloc((void **)&dHA, N_half2 * sizeof(__half2)), "cudaMalloc dHA");
    checkCuda(cudaMalloc((void **)&dHB, N_half2 * sizeof(__half2)), "cudaMalloc dHB");
    checkCuda(cudaMalloc((void **)&dHC, N_half2 * sizeof(__half2)), "cudaMalloc dHC");

    checkCuda(cudaMemcpy(dA, hA, N * sizeof(int16_t), cudaMemcpyHostToDevice), "H2D dA");
    checkCuda(cudaMemcpy(dB, hB, N * sizeof(int16_t), cudaMemcpyHostToDevice), "H2D dB");

    cudaEvent_t evStart, evStopFull, evStopConv, evStopMul;
    checkCuda(cudaEventCreate(&evStart), "cudaEventCreate evStart");
    checkCuda(cudaEventCreate(&evStopFull), "cudaEventCreate evStopFull");
    checkCuda(cudaEventCreate(&evStopConv), "cudaEventCreate evStopConv");
    checkCuda(cudaEventCreate(&evStopMul), "cudaEventCreate evStopMul");

    checkCuda(cudaEventRecord(evStart), "cudaEventRecord evStart");

    q15_to_half2<<<numBlocks, threadsPerBlock>>>(dA, dHA, N);
    checkCuda(cudaGetLastError(), "q15_to_half2 A");
    q15_to_half2<<<numBlocks, threadsPerBlock>>>(dB, dHB, N);
    checkCuda(cudaGetLastError(), "q15_to_half2 B");
    multiply_half2<<<numBlocks, threadsPerBlock>>>(dHA, dHB, dHC, N_half2);
    checkCuda(cudaGetLastError(), "multiply_half2 full");

    checkCuda(cudaDeviceSynchronize(), "DeviceSynchronize full");
    checkCuda(cudaEventRecord(evStopFull), "cudaEventRecord evStopFull");
    checkCuda(cudaEventSynchronize(evStopFull), "cudaEventSynchronize evStopFull");

    float fullMs = 0.0f;
    checkCuda(cudaEventElapsedTime(&fullMs, evStart, evStopFull), "ElapsedTime full");

    checkCuda(cudaEventRecord(evStart), "cudaEventRecord evStart conv");

    q15_to_half2<<<numBlocks, threadsPerBlock>>>(dA, dHA, N);
    checkCuda(cudaGetLastError(), "q15_to_half2 A timed conv");
    q15_to_half2<<<numBlocks, threadsPerBlock>>>(dB, dHB, N);
    checkCuda(cudaGetLastError(), "q15_to_half2 B timed conv");

    checkCuda(cudaDeviceSynchronize(), "DeviceSynchronize conv");
    checkCuda(cudaEventRecord(evStopConv), "cudaEventRecord evStopConv");
    checkCuda(cudaEventSynchronize(evStopConv), "cudaEventSynchronize evStopConv");

    float convMs = 0.0f;
    checkCuda(cudaEventElapsedTime(&convMs, evStart, evStopConv), "ElapsedTime conv");

    checkCuda(cudaEventRecord(evStart), "cudaEventRecord evStart mul");

    multiply_half2<<<numBlocks, threadsPerBlock>>>(dHA, dHB, dHC, N_half2);
    checkCuda(cudaGetLastError(), "multiply_half2 mul-only");

    checkCuda(cudaDeviceSynchronize(), "DeviceSynchronize mul");
    checkCuda(cudaEventRecord(evStopMul), "cudaEventRecord evStopMul");
    checkCuda(cudaEventSynchronize(evStopMul), "cudaEventSynchronize evStopMul");

    float mulMs = 0.0f;
    checkCuda(cudaEventElapsedTime(&mulMs, evStart, evStopMul), "ElapsedTime mul");

    checkCuda(cudaMemcpy(hCpack, dHC, N_half2 * sizeof(__half2),
                         cudaMemcpyDeviceToHost),
              "D2H dHC");

    for (int i = 0; i < N_half2; ++i)
    {
        float2 f = __half22float2(hCpack[i]);
        hOut[2 * i] = f.x;
        hOut[2 * i + 1] = f.y;
    }
    float cpuMs = cpuFloatMulAndTime(hA, hB, hRef, N);

    const float tol = 1e-3f;
    int mismatches = 0;
    float maxErr = 0.0f;
    for (int i = 0; i < N; ++i)
    {
        float err = fabsf(hOut[i] - hRef[i]);
        if (err > maxErr)
            maxErr = err;
        if (err > tol)
        {
            if (mismatches < 5)
                fprintf(stderr, "  Mismatch[%d]: gpu=%.6f ref=%.6f err=%.2e\n",
                        i, hOut[i], hRef[i], err);
            ++mismatches;
        }
    }

    if (mismatches == 0)
        printf("Validation: PASS (max_err=%.2e, tol=%.2e)\n", maxErr, tol);
    else
        printf("Validation: FAIL (%d mismatches, max_err=%.2e)\n", mismatches, maxErr);

    printf("GPU full pipeline time (conv+conv+mul): %.6f ms\n", fullMs);
    printf("GPU conversion-only time (conv+conv):   %.6f ms\n", convMs);
    printf("GPU multiply_half2 only time:           %.6f ms\n", mulMs);
    printf("CPU float reference time:               %.6f ms\n", cpuMs);
    printf("Speedup full-pipeline vs CPU:           %.3f\n",
           cpuMs > 0 ? cpuMs / fullMs : 0.0f);
    printf("Speedup multiply-only vs CPU:           %.3f\n",
           cpuMs > 0 ? cpuMs / mulMs : 0.0f);

    checkCuda(cudaEventDestroy(evStart), "cudaEventDestroy");
    checkCuda(cudaEventDestroy(evStopFull), "cudaEventDestroy");
    checkCuda(cudaEventDestroy(evStopConv), "cudaEventDestroy");
    checkCuda(cudaEventDestroy(evStopMul), "cudaEventDestroy");
    checkCuda(cudaFree(dA), "cudaFree dA");
    checkCuda(cudaFree(dB), "cudaFree dB");
    checkCuda(cudaFree(dHA), "cudaFree dHA");
    checkCuda(cudaFree(dHB), "cudaFree dHB");
    checkCuda(cudaFree(dHC), "cudaFree dHC");
    free(hA);
    free(hB);
    free(hRef);
    free(hOut);
    free(hCpack);

    return (mismatches == 0) ? EXIT_SUCCESS : EXIT_FAILURE;
}
