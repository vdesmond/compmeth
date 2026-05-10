/* FP16 floating-point FFT implementation */
#include <stdio.h>
#include <math.h>
#include "../fft.h"

void twiddle_fp16(struct complex_fp16 *W, int N, double stuff)
{
    W->r = (_Float16)cos(stuff * 2.0 * PI / (double)N);
    W->i = (_Float16)(-sin(stuff * 2.0 * PI / (double)N));
}

void bit_r4_reorder_fp16(struct complex_fp16 *W, int N)
{
    int bits, i, j, k;
    _Float16 tempr, tempi;

    for (i = 0; i < MAXPOW; i++)
        if (pow_2[i] == N)
            bits = i;

    for (i = 0; i < N; i++)
    {
        j = 0;
        for (k = 0; k < bits; k += 2)
        {
            if (i & pow_2[k])
                j += pow_2[bits - k - 2];
            if (i & pow_2[k + 1])
                j += pow_2[bits - k - 1];
        }

        if (j > i) /** Only make "up" swaps */
        {
            tempr = W[i].r;
            tempi = W[i].i;
            W[i].r = W[j].r;
            W[i].i = W[j].i;
            W[j].r = tempr;
            W[j].i = tempi;
        }
    }
}

/** RADIX-4 FFT ALGORITHM */
/* FP16 precision */
void radix4_fp16(struct complex_fp16 *x, int N)
{
    int n2, k1, N1, N2;
    struct complex_fp16 W, bfly[4];

    N1 = 4;
    N2 = N / 4;

    /** Do 4 Point DFT */
    for (n2 = 0; n2 < N2; n2++)
    {
        /** Radix 4 butterfly */
        bfly[0].r = (x[n2].r + x[N2 + n2].r + x[2 * N2 + n2].r + x[3 * N2 + n2].r);
        bfly[0].i = (x[n2].i + x[N2 + n2].i + x[2 * N2 + n2].i + x[3 * N2 + n2].i);

        bfly[1].r = (x[n2].r + x[N2 + n2].i - x[2 * N2 + n2].r - x[3 * N2 + n2].i);
        bfly[1].i = (x[n2].i - x[N2 + n2].r - x[2 * N2 + n2].i + x[3 * N2 + n2].r);

        bfly[2].r = (x[n2].r - x[N2 + n2].r + x[2 * N2 + n2].r - x[3 * N2 + n2].r);
        bfly[2].i = (x[n2].i - x[N2 + n2].i + x[2 * N2 + n2].i - x[3 * N2 + n2].i);

        bfly[3].r = (x[n2].r - x[N2 + n2].i - x[2 * N2 + n2].r + x[3 * N2 + n2].i);
        bfly[3].i = (x[n2].i + x[N2 + n2].r - x[2 * N2 + n2].i - x[3 * N2 + n2].r);

        /** In-place results */
        for (k1 = 0; k1 < N1; k1++)
        {
            twiddle_fp16(&W, N, (double)k1 * (double)n2);
            x[n2 + N2 * k1].r = bfly[k1].r * W.r - bfly[k1].i * W.i;
            x[n2 + N2 * k1].i = bfly[k1].i * W.r + bfly[k1].r * W.i;
        }
    }

    /** Don't recurse if we're down to one butterfly */
    if (N2 != 1)
        for (k1 = 0; k1 < N1; k1++)
        {
            radix4_fp16(&x[N2 * k1], N2);
        }
}

double test_fp16(struct complex *input_data, struct complex *ref_data,
                 struct complex_fp16 *data_fp16, int N)
{
    int i;
    double mean_in = 0.0, mean_error = 0.0;

    // convert to FP16
    for (i = 0; i < N; i++)
    {
        data_fp16[i].r = (_Float16)input_data[i].r;
        data_fp16[i].i = (_Float16)input_data[i].i;
    }

    radix4_fp16(data_fp16, N);
    bit_r4_reorder_fp16(data_fp16, N);

    // Convert to double for comparison and scaling
    for (i = 0; i < N; i++)
    {
        double real_val = (double)data_fp16[i].r / sqrt(N);
        double imag_val = (double)data_fp16[i].i / sqrt(N);

        mean_in += ref_data[i].r * ref_data[i].r + ref_data[i].i * ref_data[i].i;
        mean_error += pow((ref_data[i].r - real_val), 2) +
                      pow((ref_data[i].i - imag_val), 2);
    }

    return 10 * log10(mean_in / mean_error);
}
