#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <string.h>
#include <sys/time.h>

#include "fft.h"

#define SCALE64 0x0006
#define SCALE256 0x0016
#define SCALE1024 0x0056
#define SCALE4096 0x0156

void fft_distortion_test(int N, char *scale,
                         double *SNR_Q15, double *SNR_Q24,
                         struct complex *data, struct complex *ref_data,
                         struct complex16 *data16, struct complex32 *data32)
{
    *SNR_Q15 = test_Q15(data, ref_data, data16, N, scale);
    *SNR_Q24 = test_Q24xQ17(data, ref_data, data32, N, scale);
}

static void setup_input(int N, char test, double input_dB,
                        struct complex *data, struct complex *ref_data,
                        struct complex_fp16 *data_fp16, double *SNR_FP16)
{
    int i;
    generate_input_signal(data, N, test, input_dB);

    for (i = 0; i < N; i++)
    {
        ref_data[i].r = data[i].r;
        ref_data[i].i = data[i].i;
    }
    radix4(ref_data, N);
    for (i = 0; i < N; i++)
    {
        ref_data[i].r /= sqrt(N);
        ref_data[i].i /= sqrt(N);
    }
    bit_r4_reorder(ref_data, N);

    *SNR_FP16 = test_fp16(data, ref_data, data_fp16, N);
}

int main(int argc, char *argv[])
{

    int N, radix = 4, test;
    int i;
    char scale[7], maxscale_Q15[7], maxscale_Q24[7], MAXSHIFT;
    double maxSNR_Q15, maxSNR_Q24, maxSNR_FP16, input_dB;
    struct complex *data;
    struct complex *data_ref;
    struct complex16 *data16;
    struct complex32 *data32;
    struct complex_fp16 *data_fp16;

    if (argc != 3)
    {
        printf("fft size(16-4096) test(0-2)!!\n");
        exit(-1);
    }

    N = atoi(argv[1]);

    test = atoi(argv[2]);

    randominit();

    if ((N & 1) == 1)
    {
        printf("Size must be a power of 4!\n");
        exit(-1);
    }

    if ((test > 2) || (test < 0))
    {
        printf("test must be in (0-2)\n");
        exit(-1);
    }

    /** Set up power of two arrays */
    pow_2[0] = 1;
    for (i = 1; i < MAXPOW; i++)
        pow_2[i] = pow_2[i - 1] * 2;
    pow_4[0] = 1;
    for (i = 1; i < MAXPOW; i++)
        pow_4[i] = pow_4[i - 1] * 4;

    if ((data = malloc(sizeof(struct complex) * (size_t)N)) == NULL)
    {
        fprintf(stderr, "Out of memory!\n");
        exit(1);
    }

    if ((data_ref = malloc(sizeof(struct complex) * (size_t)N)) == NULL)
    {
        fprintf(stderr, "Out of memory!\n");
        exit(1);
    }

    if ((data16 = malloc(sizeof(struct complex16) * (size_t)N)) == NULL)
    {
        fprintf(stderr, "Out of memory!\n");
        exit(1);
    }

    if ((data32 = malloc(sizeof(struct complex32) * (size_t)N)) == NULL)
    {
        fprintf(stderr, "Out of memory!\n");
        exit(1);
    }

    if ((data_fp16 = malloc(sizeof(struct complex_fp16) * (size_t)N)) == NULL)
    {
        fprintf(stderr, "Out of memory!\n");
        exit(1);
    }

    printf("# FFT_Size=%d Test=%d\n", N, test);

    for (input_dB = -40; input_dB < 20; input_dB++)
    {

        switch (N)
        {
        case 64:
            MAXSHIFT = 3;
            break;
        case 256:
            MAXSHIFT = 4;
            break;
        case 1024:
            MAXSHIFT = 5;
            break;
        case 4096:
            MAXSHIFT = 6;
            break;
        }

        for (i = 0; i < 7; i++)
        {
            scale[i] = 0;
            maxscale_Q15[i] = 0;
            maxscale_Q24[i] = 0;
        }

        maxSNR_Q15 = -1000;
        maxSNR_Q24 = -1000;

        // generate signal, reference, and FP16 SDR once for this input level
        setup_input(N, test, input_dB, data, data_ref, data_fp16, &maxSNR_FP16);

        switch (N)
        {
        case 4096:
            for (scale[0] = 0; scale[0] <= MAXSHIFT; scale[0]++)
                for (scale[1] = 0; scale[1] <= MAXSHIFT - scale[0]; scale[1]++)
                    for (scale[2] = 0; scale[2] <= MAXSHIFT - scale[0] - scale[1]; scale[2]++)
                        for (scale[3] = 0; scale[3] <= MAXSHIFT - scale[0] - scale[1] - scale[2]; scale[3]++)
                            for (scale[4] = 0; scale[4] <= MAXSHIFT - scale[0] - scale[1] - scale[2] - scale[3]; scale[4]++)
                                for (scale[5] = 0; scale[5] <= MAXSHIFT - scale[0] - scale[1] - scale[2] - scale[3] - scale[4]; scale[5]++)
                                {
                                    double SNR_Q15, SNR_Q24;
                                    scale[6] = MAXSHIFT - scale[0] - scale[1] - scale[2] - scale[3] - scale[4] - scale[5];
                                    fft_distortion_test(N, scale, &SNR_Q15, &SNR_Q24, data, data_ref, data16, data32);

                                    if (SNR_Q15 > maxSNR_Q15)
                                    {
                                        maxSNR_Q15 = SNR_Q15;
                                        memcpy(maxscale_Q15, scale, 7);
                                    }
                                    if (SNR_Q24 > maxSNR_Q24)
                                    {
                                        maxSNR_Q24 = SNR_Q24;
                                        memcpy(maxscale_Q24, scale, 7);
                                    }
                                }
            printf("%f, %f, %f, %f, %d %d %d %d %d %d %d, %d %d %d %d %d %d %d\n",
                   input_dB, maxSNR_FP16, maxSNR_Q15, maxSNR_Q24,
                   maxscale_Q15[0], maxscale_Q15[1], maxscale_Q15[2], maxscale_Q15[3], maxscale_Q15[4], maxscale_Q15[5], maxscale_Q15[6],
                   maxscale_Q24[0], maxscale_Q24[1], maxscale_Q24[2], maxscale_Q24[3], maxscale_Q24[4], maxscale_Q24[5], maxscale_Q24[6]);
            break;
        case 1024:
            for (scale[0] = 0; scale[0] <= MAXSHIFT; scale[0]++)
                for (scale[1] = 0; scale[1] <= MAXSHIFT - scale[0]; scale[1]++)
                    for (scale[2] = 0; scale[2] <= MAXSHIFT - scale[0] - scale[1]; scale[2]++)
                        for (scale[3] = 0; scale[3] <= MAXSHIFT - scale[0] - scale[1] - scale[2]; scale[3]++)
                            for (scale[4] = 0; scale[4] <= MAXSHIFT - scale[0] - scale[1] - scale[2] - scale[3]; scale[4]++)
                            {
                                double SNR_Q15, SNR_Q24;
                                scale[6] = MAXSHIFT - scale[0] - scale[1] - scale[2] - scale[3] - scale[4];
                                fft_distortion_test(N, scale, &SNR_Q15, &SNR_Q24, data, data_ref, data16, data32);

                                if (SNR_Q15 > maxSNR_Q15)
                                {
                                    maxSNR_Q15 = SNR_Q15;
                                    memcpy(maxscale_Q15, scale, 7);
                                }
                                if (SNR_Q24 > maxSNR_Q24)
                                {
                                    maxSNR_Q24 = SNR_Q24;
                                    memcpy(maxscale_Q24, scale, 7);
                                }
                            }
            printf("%f, %f, %f, %f, %d %d %d %d %d %d %d, %d %d %d %d %d %d %d\n",
                   input_dB, maxSNR_FP16, maxSNR_Q15, maxSNR_Q24,
                   maxscale_Q15[0], maxscale_Q15[1], maxscale_Q15[2], maxscale_Q15[3], maxscale_Q15[4], maxscale_Q15[5], maxscale_Q15[6],
                   maxscale_Q24[0], maxscale_Q24[1], maxscale_Q24[2], maxscale_Q24[3], maxscale_Q24[4], maxscale_Q24[5], maxscale_Q24[6]);
            break;
        case 256:
            for (scale[0] = 0; scale[0] <= MAXSHIFT; scale[0]++)
                for (scale[1] = 0; scale[1] <= MAXSHIFT - scale[0]; scale[1]++)
                    for (scale[2] = 0; scale[2] <= MAXSHIFT - scale[0] - scale[1]; scale[2]++)
                        for (scale[3] = 0; scale[3] <= MAXSHIFT - scale[0] - scale[1] - scale[2]; scale[3]++)
                        {
                            double SNR_Q15, SNR_Q24;
                            scale[6] = MAXSHIFT - scale[0] - scale[1] - scale[2] - scale[3];
                            fft_distortion_test(N, scale, &SNR_Q15, &SNR_Q24, data, data_ref, data16, data32);

                            if (SNR_Q15 > maxSNR_Q15)
                            {
                                maxSNR_Q15 = SNR_Q15;
                                memcpy(maxscale_Q15, scale, 7);
                            }
                            if (SNR_Q24 > maxSNR_Q24)
                            {
                                maxSNR_Q24 = SNR_Q24;
                                memcpy(maxscale_Q24, scale, 7);
                            }
                        }
            printf("%f, %f, %f, %f, %d %d %d %d %d %d %d, %d %d %d %d %d %d %d\n",
                   input_dB, maxSNR_FP16, maxSNR_Q15, maxSNR_Q24,
                   maxscale_Q15[0], maxscale_Q15[1], maxscale_Q15[2], maxscale_Q15[3], maxscale_Q15[4], maxscale_Q15[5], maxscale_Q15[6],
                   maxscale_Q24[0], maxscale_Q24[1], maxscale_Q24[2], maxscale_Q24[3], maxscale_Q24[4], maxscale_Q24[5], maxscale_Q24[6]);
            break;

        case 64:
            for (scale[0] = 0; scale[0] <= MAXSHIFT; scale[0]++)
                for (scale[1] = 0; scale[1] <= MAXSHIFT - scale[0]; scale[1]++)
                    for (scale[2] = 0; scale[2] <= MAXSHIFT - scale[0] - scale[1]; scale[2]++)
                    {
                        double SNR_Q15, SNR_Q24;
                        scale[6] = MAXSHIFT - scale[0] - scale[1] - scale[2];
                        fft_distortion_test(N, scale, &SNR_Q15, &SNR_Q24, data, data_ref, data16, data32);

                        if (SNR_Q15 > maxSNR_Q15)
                        {
                            maxSNR_Q15 = SNR_Q15;
                            memcpy(maxscale_Q15, scale, 7);
                        }
                        if (SNR_Q24 > maxSNR_Q24)
                        {
                            maxSNR_Q24 = SNR_Q24;
                            memcpy(maxscale_Q24, scale, 7);
                        }
                    }
            printf("%f, %f, %f, %f, %d %d %d %d %d %d %d, %d %d %d %d %d %d %d\n",
                   input_dB, maxSNR_FP16, maxSNR_Q15, maxSNR_Q24,
                   maxscale_Q15[0], maxscale_Q15[1], maxscale_Q15[2], maxscale_Q15[3], maxscale_Q15[4], maxscale_Q15[5], maxscale_Q15[6],
                   maxscale_Q24[0], maxscale_Q24[1], maxscale_Q24[2], maxscale_Q24[3], maxscale_Q24[4], maxscale_Q24[5], maxscale_Q24[6]);
            break;
        }
    }

    free(data);
    free(data_ref);
    free(data16);
    free(data32);
    free(data_fp16);

    return 0;
}
