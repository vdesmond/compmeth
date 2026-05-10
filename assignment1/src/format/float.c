#include <stdio.h>
#include <math.h>
#include "../fft.h"

void twiddle(struct complex *W, int N, double stuff)
{
    W->r = cos(stuff * 2.0 * PI / (double)N);
    W->i = -sin(stuff * 2.0 * PI / (double)N);
}

void bit_r4_reorder(struct complex *W,
                    int N)
{
    int bits, i, j, k;
    double tempr, tempi;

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
/* Double precision*/
void radix4(struct complex *x, int N)
{
    int n2, k1, N1, N2;
    struct complex W, bfly[4];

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
            twiddle(&W, N, (double)k1 * (double)n2);
            x[n2 + N2 * k1].r = bfly[k1].r * W.r - bfly[k1].i * W.i;
            x[n2 + N2 * k1].i = bfly[k1].i * W.r + bfly[k1].r * W.i;
        }
    }

    /** Don't recurse if we're down to one butterfly */
    if (N2 != 1)
        for (k1 = 0; k1 < N1; k1++)
        {
            radix4(&x[N2 * k1], N2);
        }
}

void QAM_input(struct complex *data, double amp, int N, int Nu, char M)
{

    int i, rv;
    int FCO = (N - (Nu >> 1)); // First non-zero carrier offset

    for (i = 0; i < N; i++)
    {
        data[i].r = 0.0;
        data[i].i = 0.0;
    }

    for (i = 0; i < Nu; i++)
    {

        rv = taus();

        switch (M)
        {

        case 0: // QPSK
            data[(i + FCO) % N].r = ((rv & 1) ? -amp : amp) / sqrt(2.0);
            data[(i + FCO) % N].i = (((rv >> 1) & 1) ? -amp : amp) / sqrt(2.0);
            break;
        case 1: // 16QAM
            data[(i + FCO) % N].r = (2 * (rv & 3) - 3) * amp / sqrt(10);
            data[(i + FCO) % N].i = (2 * ((rv >> 2) & 3) - 3) * amp / sqrt(10);
            break;
        default:
            break;
        }
    }
}

// Generate input signal based on test type
void generate_input_signal(struct complex *data, int N, char test, double input_dB)
{
    int i;
    for (i = 0; i < N; i++)
    {
        data[i].r = 0.0;
        data[i].i = 0.0;
    }

    switch (test)
    {
    case 0: // Cosine
        for (i = 0; i < N; i++)
            data[i].r = pow(10, .05 * input_dB) * cos(2.0 * PI * .1 * i) * sqrt(2);
        break;
    case 1: // White noise
        for (i = 0; i < N; i++)
        {
            data[i].r = pow(10, .05 * input_dB) * gaussdouble(0.0, 1.0);
            data[i].i = pow(10, .05 * input_dB) * gaussdouble(0.0, 1.0);
        }
        break;
    case 2: // 16-QAM
        QAM_input(data, pow(10, .05 * input_dB), N, N, 1);
        break;
    default:
        break;
    }
}
