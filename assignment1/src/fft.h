#ifndef FFT_H
#define FFT_H

#include <stdint.h>

#define PI 3.14159265359
#define MAXPOW 24

struct complex
{
    double r;
    double i;
};

struct complex16
{
    short r;
    short i;
};

struct complex32
{
    int r;
    int i;
};

struct complex_fp16
{
    _Float16 r;
    _Float16 i;
};

extern int pow_2[MAXPOW];
extern int pow_4[MAXPOW];

/* fixed point function prototypes */
int16_t FIX_MPY(int16_t x, int16_t y);
int32_t FIX_MPY25by18(int32_t x, int32_t y);

int16_t SAT_ADD16(int16_t x, int16_t y);
int32_t SAT_ADD25(int32_t x, int32_t y);

/* rngs */
double gaussdouble(double, double);
unsigned int taus();
void randominit();

/* floating point fft functions */
void twiddle(struct complex *W, int N, double stuff);
void bit_r4_reorder(struct complex *W, int N);
void radix4(struct complex *x, int N);
void QAM_input(struct complex *data, double amp, int N, int Nu, char M);
void generate_input_signal(struct complex *data, int N, char test, double input_dB);

/* q15 fixed-point fft functions */
void twiddle_fixed(struct complex16 *W, int N, double stuff);
void bit_r4_reorder_fixed_Q15(struct complex16 *W, int N, char scale);
void radix4_fixed_Q15(struct complex16 *x, int N, unsigned char *scale, unsigned char stage);
double test_Q15(struct complex *input_data, struct complex *ref_data,
                struct complex16 *data16, int N, char *scale);

/* q24xq17 fixed-point fft functions */
void twiddle_fixed_Q17(struct complex32 *W, int N, double stuff);
void bit_r4_reorder_fixed_Q17(struct complex32 *W, int N, char scale);
void radix4_fixed_Q24xQ17(struct complex32 *x, int N, unsigned char *scale, unsigned char stage);
double test_Q24xQ17(struct complex *input_data, struct complex *ref_data,
                    struct complex32 *data32, int N, char *scale);

/* fp16 floating-point fft functions */
void twiddle_fp16(struct complex_fp16 *W, int N, double stuff);
void bit_r4_reorder_fp16(struct complex_fp16 *W, int N);
void radix4_fp16(struct complex_fp16 *x, int N);
double test_fp16(struct complex *input_data, struct complex *ref_data,
                 struct complex_fp16 *data_fp16, int N);

/* this is my harness */
void fft_distortion_test(int N, char *scale,
                         double *SNR_Q15, double *SNR_Q24,
                         struct complex *data, struct complex *ref_data,
                         struct complex16 *data16, struct complex32 *data32);

#endif
