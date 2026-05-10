
#include "fft.h"

int pow_2[MAXPOW];
int pow_4[MAXPOW];

/* fixed-point arithmetic utilities */
int16_t FIX_MPY(int16_t x, int16_t y)
{
    return (((int16_t)(((int32_t)x * (int32_t)y) >> 15)));
}

int32_t FIX_MPY25by18(int32_t x, int32_t y)
{
    return ((int32_t)(((int64_t)x * (int64_t)y) >> 17));
}

int16_t SAT_ADD16(int16_t x, int16_t y)
{
    if ((int32_t)x + (int32_t)y > 32767)
        return (32767);
    else if ((int32_t)x + (int32_t)y < -32768)
        return (-32768);
    else
        return (x + y);
}

int32_t SAT_ADD25(int32_t x, int32_t y)
{
    if ((int64_t)x + (int64_t)y > (1 << 24) - 1)
        return ((1 << 24) - 1);
    else if ((int64_t)x + (int64_t)y < -(1 << 24))
        return (-(1 << 24));
    else
        return (x + y);
}
