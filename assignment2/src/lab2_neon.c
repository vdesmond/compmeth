#include <arm_neon.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include "time_meas.h"

// scalar
#pragma clang optimize off
void componentwise_multiply_real_scalar(int16_t *x, int16_t *y, int16_t *z, uint16_t N)
{
    for (int i = 0; i < N; i++)
        z[i] = (((int32_t)x[i]) * y[i]) >> 15;
}

void componentwise_multiply_real_scalar_round(int16_t *x, int16_t *y, int16_t *z, uint16_t N)
{
    for (uint16_t i = 0; i < N; i++)
        z[i] = (int16_t)((((int32_t)x[i] * y[i]) + 0x4000) >> 15);
}
#pragma clang optimize on

void componentwise_multiply_real_scalar_autovec(int16_t *x, int16_t *y, int16_t *z, uint16_t N)
{
    for (int i = 0; i < N; i++)
        z[i] = (((int32_t)x[i]) * y[i]) >> 15;
}

// NEON
void componentwise_multiply_real_neon(int16_t *x, int16_t *y, int16_t *z, uint16_t N)
{
    for (int i = 0; i < N; i += 8)
    {
        int16x8_t vx = vld1q_s16(&x[i]);
        int16x8_t vy = vld1q_s16(&y[i]);
        int16x8_t vz = vqrdmulhq_s16(vx, vy);
        vst1q_s16(&z[i], vz);
    }
}

// NEON with manual 4x unroll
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

// NEON with manual 8x unroll
void componentwise_multiply_real_neon_unroll8(int16_t *x, int16_t *y, int16_t *z, uint16_t N)
{
    int i = 0;
    for (; i + 63 < N; i += 64)
    {
        int16x8_t vx0 = vld1q_s16(&x[i]);
        int16x8_t vy0 = vld1q_s16(&y[i]);
        int16x8_t vx1 = vld1q_s16(&x[i + 8]);
        int16x8_t vy1 = vld1q_s16(&y[i + 8]);
        int16x8_t vx2 = vld1q_s16(&x[i + 16]);
        int16x8_t vy2 = vld1q_s16(&y[i + 16]);
        int16x8_t vx3 = vld1q_s16(&x[i + 24]);
        int16x8_t vy3 = vld1q_s16(&y[i + 24]);
        int16x8_t vx4 = vld1q_s16(&x[i + 32]);
        int16x8_t vy4 = vld1q_s16(&y[i + 32]);
        int16x8_t vx5 = vld1q_s16(&x[i + 40]);
        int16x8_t vy5 = vld1q_s16(&y[i + 40]);
        int16x8_t vx6 = vld1q_s16(&x[i + 48]);
        int16x8_t vy6 = vld1q_s16(&y[i + 48]);
        int16x8_t vx7 = vld1q_s16(&x[i + 56]);
        int16x8_t vy7 = vld1q_s16(&y[i + 56]);

        vst1q_s16(&z[i], vqrdmulhq_s16(vx0, vy0));
        vst1q_s16(&z[i + 8], vqrdmulhq_s16(vx1, vy1));
        vst1q_s16(&z[i + 16], vqrdmulhq_s16(vx2, vy2));
        vst1q_s16(&z[i + 24], vqrdmulhq_s16(vx3, vy3));
        vst1q_s16(&z[i + 32], vqrdmulhq_s16(vx4, vy4));
        vst1q_s16(&z[i + 40], vqrdmulhq_s16(vx5, vy5));
        vst1q_s16(&z[i + 48], vqrdmulhq_s16(vx6, vy6));
        vst1q_s16(&z[i + 56], vqrdmulhq_s16(vx7, vy7));
    }
    for (; i + 7 < N; i += 8)
    {
        int16x8_t vx = vld1q_s16(&x[i]);
        int16x8_t vy = vld1q_s16(&y[i]);
        vst1q_s16(&z[i], vqrdmulhq_s16(vx, vy));
    }
}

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
        {"neon", componentwise_multiply_real_neon, 8},
        {"neon_unroll4", componentwise_multiply_real_neon_unroll4, 32},
        {"neon_unroll8", componentwise_multiply_real_neon_unroll8, 64},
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
        for (int t = 0; t < 1000; t++)
            entries[found].fn(x, y, z, (uint16_t)N);
        printf("Ran %s with N=%d for 1000 iterations\n", method, N);
        free(x);
        free(y);
        free(z);
        return 0;
    }

    printf("method,N,avg_ticks,max_ticks,avg_ns\n");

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

            // wall-clock measurement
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
