/* Q15 fixed-point FFT implementation */
#include <stdio.h>
#include <math.h>
#include "../fft.h"

void twiddle_fixed(struct complex16 *W, int N, double stuff)
{
    W->r = (short)(32767.0 * cos(stuff * 2.0 * PI / (double)N));
    W->i = (short)(-32767.0 * sin(stuff * 2.0 * PI / (double)N));
}

void bit_r4_reorder_fixed_Q15(struct complex16 *W,
                              int N,
                              char scale) // shift for output
{
    int bits, i, j, k;
    short tempr, tempi;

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
            tempr = W[i].r >> scale;
            tempi = W[i].i >> scale;
            W[i].r = W[j].r >> scale;
            W[i].i = W[j].i >> scale;
            W[j].r = tempr;
            W[j].i = tempi;
        }
    }
}

void radix4_fixed_Q15(struct complex16 *x,
                      int N,
                      unsigned char *scale, // pointer to scaling schedule
                      unsigned char stage)  // fft stage

{
    int n2, k1, N1, N2;
    struct complex16 W, bfly[4];

    N1 = 4;
    N2 = N / 4;

    for (n2 = 0; n2 < N2; n2++)
    {

        // scale Butterfly input
        x[n2].r >>= scale[stage];
        x[N2 + n2].r >>= scale[stage];
        x[(2 * N2) + n2].r >>= scale[stage];
        x[(3 * N2) + n2].r >>= scale[stage];
        x[n2].i >>= scale[stage];
        x[N2 + n2].i >>= scale[stage];
        x[(2 * N2) + n2].i >>= scale[stage];
        x[(3 * N2) + n2].i >>= scale[stage];

        // radix 4 Butterfly with saturated arithmetic
        bfly[0].r = SAT_ADD16(SAT_ADD16(SAT_ADD16(x[n2].r, x[N2 + n2].r), x[2 * N2 + n2].r), x[3 * N2 + n2].r);
        bfly[0].i = SAT_ADD16(SAT_ADD16(SAT_ADD16(x[n2].i, x[N2 + n2].i), x[2 * N2 + n2].i), x[3 * N2 + n2].i);

        bfly[1].r = SAT_ADD16(SAT_ADD16(x[n2].r, x[N2 + n2].i), SAT_ADD16(-x[2 * N2 + n2].r, -x[3 * N2 + n2].i));
        bfly[1].i = SAT_ADD16(SAT_ADD16(x[n2].i, -x[N2 + n2].r), SAT_ADD16(-x[2 * N2 + n2].i, x[3 * N2 + n2].r));

        bfly[2].r = SAT_ADD16(SAT_ADD16(x[n2].r, -x[N2 + n2].r), SAT_ADD16(x[2 * N2 + n2].r, -x[3 * N2 + n2].r));
        bfly[2].i = SAT_ADD16(SAT_ADD16(x[n2].i, -x[N2 + n2].i), SAT_ADD16(x[2 * N2 + n2].i, -x[3 * N2 + n2].i));

        bfly[3].r = SAT_ADD16(SAT_ADD16(x[n2].r, -x[N2 + n2].i), SAT_ADD16(-x[2 * N2 + n2].r, x[3 * N2 + n2].i));
        bfly[3].i = SAT_ADD16(SAT_ADD16(x[n2].i, x[N2 + n2].r), SAT_ADD16(-x[2 * N2 + n2].i, -x[3 * N2 + n2].r));

        for (k1 = 0; k1 < N1; k1++)
        {
            twiddle_fixed(&W, N, (double)k1 * (double)n2);
            // Complex multiplication using safe fixed-point utilities
            // (bfly.r + j*bfly.i) * (W.r + j*W.i)
            // Result.r = bfly.r*W.r - bfly.i*W.i
            // Result.i = bfly.i*W.r + bfly.r*W.i
            x[n2 + N2 * k1].r = SAT_ADD16(FIX_MPY(bfly[k1].r, W.r), -FIX_MPY(bfly[k1].i, W.i));
            x[n2 + N2 * k1].i = SAT_ADD16(FIX_MPY(bfly[k1].i, W.r), FIX_MPY(bfly[k1].r, W.i));
        }
    }

    // Don't recurse if we're down to one butterfly
    if (N2 != 1)
        for (k1 = 0; k1 < N1; k1++)
        {
            radix4_fixed_Q15(&x[N2 * k1], N2, scale, stage + 1);
        }
}

double test_Q15(struct complex *input_data, struct complex *ref_data,
                struct complex16 *data16, int N, char *scale)
{
    int i;
    double mean_in = 0.0, mean_error = 0.0;

    // convert to Q15
    for (i = 0; i < N; i++)
    {
        data16[i].r = (short)(input_data[i].r * 32767);
        data16[i].i = (short)(input_data[i].i * 32767);
    }

    radix4_fixed_Q15(data16, N, scale, 0);
    bit_r4_reorder_fixed_Q15(data16, N, scale[6]);

    for (i = 0; i < N; i++)
    {
        mean_in += ref_data[i].r * ref_data[i].r + ref_data[i].i * ref_data[i].i;
        mean_error += pow((ref_data[i].r - ((double)data16[i].r / 32767.0)), 2) +
                      pow((ref_data[i].i - ((double)data16[i].i / 32767.0)), 2);
    }

    return 10 * log10(mean_in / mean_error);
}
