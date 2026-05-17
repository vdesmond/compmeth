// Include files for SSE4
#include <simde/x86/avx2.h>
#include <simde/x86/avx512.h>
#include <simde/x86/fma.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include "time_meas.h"
#if defined(__x86_64) || defined(__i386__)
#include "emmintrin.h"
#include "xmmintrin.h"

#if defined(__AVX512BW__) || defined(__AVX512F__)
#include <immintrin.h>
#endif
#elif defined(__arm__) || defined(__aarch64__)

#include <simde/x86/clmul.h>
#include <simde/arm/neon.h>
#endif // x86_64 || i386

// scalar
__attribute__((optimize("no-tree-vectorize"))) void componentwise_multiply_real_scalar(int16_t *x, int16_t *y, int16_t *z, uint16_t N)
{
    for (int i = 0; i < N; i++)
    {
        z[i] = (((int32_t)x[i]) * y[i]) >> 15;
    }
}

// scalar with rounding
__attribute__((optimize("no-tree-vectorize"))) void componentwise_multiply_real_scalar_round(int16_t *x,
                                                                                             int16_t *y,
                                                                                             int16_t *z,
                                                                                             uint16_t N)
{
    for (uint16_t i = 0; i < N; i++)
    {
        z[i] = (int16_t)((((int32_t)x[i] * y[i]) + 0x4000) >> 15);
    }
}

// autovectorized
void componentwise_multiply_real_scalar_autovec(int16_t *x, int16_t *y, int16_t *z, uint16_t N)
{
    for (int i = 0; i < N; i++)
    {
        z[i] = (((int32_t)x[i]) * y[i]) >> 15;
    }
}

// SSE4
void componentwise_multiply_real_sse4(int16_t *x, int16_t *y, int16_t *z, uint16_t N)
{
    simde__m128i *x128 = (simde__m128i *)x;
    simde__m128i *y128 = (simde__m128i *)y;
    simde__m128i *z128 = (simde__m128i *)z;

    for (int i = 0; i < (N >> 3); i++)
        z128[i] = simde_mm_mulhrs_epi16(x128[i], y128[i]);
}

// SSE4 with manual 4x unroll
void componentwise_multiply_real_sse4_unroll4(int16_t *x, int16_t *y, int16_t *z, uint16_t N)
{
    simde__m128i *x128 = (simde__m128i *)x;
    simde__m128i *y128 = (simde__m128i *)y;
    simde__m128i *z128 = (simde__m128i *)z;

    int n128 = N >> 3;
    int i = 0;

    for (; i + 3 < n128; i += 4)
    {
        z128[i] = simde_mm_mulhrs_epi16(x128[i], y128[i]);
        z128[i + 1] = simde_mm_mulhrs_epi16(x128[i + 1], y128[i + 1]);
        z128[i + 2] = simde_mm_mulhrs_epi16(x128[i + 2], y128[i + 2]);
        z128[i + 3] = simde_mm_mulhrs_epi16(x128[i + 3], y128[i + 3]);
    }

    for (; i < n128; i++)
        z128[i] = simde_mm_mulhrs_epi16(x128[i], y128[i]);
}

// AVX2
void componentwise_multiply_real_avx2(int16_t *x, int16_t *y, int16_t *z, uint16_t N)
{
    simde__m256i *x256 = (simde__m256i *)x;
    simde__m256i *y256 = (simde__m256i *)y;
    simde__m256i *z256 = (simde__m256i *)z;

    for (int i = 0; i < (N >> 4); i++)
        z256[i] = simde_mm256_mulhrs_epi16(x256[i], y256[i]);
}

// AVX2 with manual 4x unroll
void componentwise_multiply_real_avx2_unroll4(int16_t *x, int16_t *y, int16_t *z, uint16_t N)
{
    simde__m256i *x256 = (simde__m256i *)x;
    simde__m256i *y256 = (simde__m256i *)y;
    simde__m256i *z256 = (simde__m256i *)z;

    int n256 = N >> 4;
    int i = 0;

    for (; i + 3 < n256; i += 4)
    {
        z256[i] = simde_mm256_mulhrs_epi16(x256[i], y256[i]);
        z256[i + 1] = simde_mm256_mulhrs_epi16(x256[i + 1], y256[i + 1]);
        z256[i + 2] = simde_mm256_mulhrs_epi16(x256[i + 2], y256[i + 2]);
        z256[i + 3] = simde_mm256_mulhrs_epi16(x256[i + 3], y256[i + 3]);
    }

    for (; i < n256; i++)
        z256[i] = simde_mm256_mulhrs_epi16(x256[i], y256[i]);
}

// AVX-512
void componentwise_multiply_real_avx512(int16_t *x, int16_t *y, int16_t *z, uint16_t N)
{
    simde__m512i *x512 = (simde__m512i *)x;
    simde__m512i *y512 = (simde__m512i *)y;
    simde__m512i *z512 = (simde__m512i *)z;

    for (int i = 0; i < (N >> 5); i++)
        z512[i] = simde_mm512_mulhrs_epi16(x512[i], y512[i]);
}

// AVX-512 with manual 4x unroll
void componentwise_multiply_real_avx512_unroll4(int16_t *x, int16_t *y, int16_t *z, uint16_t N)
{
    simde__m512i *x512 = (simde__m512i *)x;
    simde__m512i *y512 = (simde__m512i *)y;
    simde__m512i *z512 = (simde__m512i *)z;

    int n512 = N >> 5;
    int i = 0;

    for (; i + 3 < n512; i += 4)
    {
        z512[i] = simde_mm512_mulhrs_epi16(x512[i], y512[i]);
        z512[i + 1] = simde_mm512_mulhrs_epi16(x512[i + 1], y512[i + 1]);
        z512[i + 2] = simde_mm512_mulhrs_epi16(x512[i + 2], y512[i + 2]);
        z512[i + 3] = simde_mm512_mulhrs_epi16(x512[i + 3], y512[i + 3]);
    }
    for (; i < n512; i++)
        z512[i] = simde_mm512_mulhrs_epi16(x512[i], y512[i]);
}

// native ARM NEON
#if defined(__arm__) || defined(__aarch64__)
void componentwise_multiply_real_neon(int16_t *x, int16_t *y, int16_t *z, uint16_t N)
{
    // vqrdmulhq_s16: saturating rounding doubling multiply high
    // This computes (x*y*2 + rounding) >> 16, which for Q15 is equivalent to mulhrs
    for (int i = 0; i < N; i += 8)
    {
        int16x8_t vx = vld1q_s16(&x[i]);
        int16x8_t vy = vld1q_s16(&y[i]);
        int16x8_t vz = vqrdmulhq_s16(vx, vy);
        vst1q_s16(&z[i], vz);
    }
}

void componentwise_multiply_real_neon_unroll4(int16_t *x, int16_t *y, int16_t *z, uint16_t N)
{
    int i = 0;
    for (; i + 31 < N; i += 32)
    {
        int16x8_t vx0 = vld1q_s16(&x[i]);
        int16x8_t vy0 = vld1q_s16(&y[i]);
        int16x8_t vx1 = vld1q_s16(&x[i + 8]);
        int16x8_t vy1 = vld1q_s16(&y[i + 8]);
        int16x8_t vx2 = vld1q_s16(&x[i + 16]);
        int16x8_t vy2 = vld1q_s16(&y[i + 16]);
        int16x8_t vx3 = vld1q_s16(&x[i + 24]);
        int16x8_t vy3 = vld1q_s16(&y[i + 24]);

        vst1q_s16(&z[i], vqrdmulhq_s16(vx0, vy0));
        vst1q_s16(&z[i + 8], vqrdmulhq_s16(vx1, vy1));
        vst1q_s16(&z[i + 16], vqrdmulhq_s16(vx2, vy2));
        vst1q_s16(&z[i + 24], vqrdmulhq_s16(vx3, vy3));
    }
    for (; i + 7 < N; i += 8)
    {
        int16x8_t vx = vld1q_s16(&x[i]);
        int16x8_t vy = vld1q_s16(&y[i]);
        vst1q_s16(&z[i], vqrdmulhq_s16(vx, vy));
    }
}
#endif

#define MAX_N 65536
#define TRIALS 10000

typedef void (*multiply_fn)(int16_t *, int16_t *, int16_t *, uint16_t);
typedef struct
{
    const char *name;
    multiply_fn fn;
    int min_n;
} bench_entry_t;

int main(int argc, char **argv)
{
    // aligned allocation for up to AVX-512
    int16_t *x = (int16_t *)aligned_alloc(64, MAX_N * sizeof(int16_t));
    int16_t *y = (int16_t *)aligned_alloc(64, MAX_N * sizeof(int16_t));
    int16_t *z = (int16_t *)aligned_alloc(64, MAX_N * sizeof(int16_t));

    if (!x || !y || !z)
    {
        fprintf(stderr, "allocation failed\n");
        return 1;
    }

    for (int i = 0; i < MAX_N; i++)
    {
        x[i] = (int16_t)(i * 255);
        y[i] = (int16_t)(i * 13);
    }

    bench_entry_t entries[] = {
        {"scalar", componentwise_multiply_real_scalar, 16},
        {"scalar_round", componentwise_multiply_real_scalar_round, 16},
        {"scalar_autovec", componentwise_multiply_real_scalar_autovec, 16},
        {"sse4", componentwise_multiply_real_sse4, 8},
        {"sse4_unroll4", componentwise_multiply_real_sse4_unroll4, 32},
        {"avx2", componentwise_multiply_real_avx2, 16},
        {"avx2_unroll4", componentwise_multiply_real_avx2_unroll4, 64},
        {"avx512", componentwise_multiply_real_avx512, 32},
        {"avx512_unroll4", componentwise_multiply_real_avx512_unroll4, 128},
#if defined(__arm__) || defined(__aarch64__)
        {"neon_native", componentwise_multiply_real_neon, 8},
        {"neon_native_unroll4", componentwise_multiply_real_neon_unroll4, 32},
#endif
    };

    int n_entries = sizeof(entries) / sizeof(entries[0]);

    if (argc == 3)
    {
        const char *method = argv[1];
        int N = atoi(argv[2]);
        if (N <= 0 || N > MAX_N)
        {
            fprintf(stderr, "N must be between 1 and %d\n", MAX_N);
            return 1;
        }

        // find the method
        int found = -1;
        for (int e = 0; e < n_entries; e++)
        {
            if (strcmp(entries[e].name, method) == 0)
            {
                found = e;
                break;
            }
        }
        if (found < 0)
        {
            fprintf(stderr, "Unknown method '%s'. Available:\n", method);
            for (int e = 0; e < n_entries; e++)
                fprintf(stderr, "  %s\n", entries[e].name);
            return 1;
        }

        // run it (fewer trials under callgrind since it simulates every instruction)
        for (int t = 0; t < 1000; t++)
            entries[found].fn(x, y, z, (uint16_t)N);

        printf("Ran %s with N=%d for 1000 iterations\n", method, N);
        free(x);
        free(y);
        free(z);
        return 0;
    }

    printf("method,N,avg_cycles,max_cycles,avg_ns\n");

    int test_sizes[] = {16, 32, 64, 128, 256, 512, 1024, 2048, 4096, 8192, 16384, 32768};
    int n_sizes = sizeof(test_sizes) / sizeof(test_sizes[0]);

    for (int si = 0; si < n_sizes; si++)
    {
        int N = test_sizes[si];

        for (int e = 0; e < n_entries; e++)
        {
            if (N < entries[e].min_n)
                continue;

            time_stats_t ts;
            reset_meas(&ts);

            // warmup
            for (int t = 0; t < 100; t++)
                entries[e].fn(x, y, z, (uint16_t)N);

            struct timespec t0, t1;
            clock_gettime(CLOCK_MONOTONIC, &t0);
            for (int t = 0; t < TRIALS; t++)
            {
                start_meas(&ts);
                entries[e].fn(x, y, z, (uint16_t)N);
                stop_meas(&ts);
            }
            clock_gettime(CLOCK_MONOTONIC, &t1);

            long long wall_ns = (t1.tv_sec - t0.tv_sec) * 1000000000LL + (t1.tv_nsec - t0.tv_nsec);
            int avg_ns = (int)(wall_ns / TRIALS);

            printf("%s,%d,%d,%d,%d\n",
                   entries[e].name, N,
                   (int)(ts.diff / ts.trials),
                   (int)ts.max,
                   avg_ns);
        }
    }

    free(x);
    free(y);
    free(z);
    return 0;
}
