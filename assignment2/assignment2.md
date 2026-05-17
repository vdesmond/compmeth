**Assignment 2: SIMD Programming**

**Computational Methods**

March 2025

Instructor

:   \
    Prof. R. Knopp\
    Institut Eurécom\
    knopp\@eurecom.fr
    
Introduction
============

The main objective here is to understand some basics about SIMD optimization on x86 and ARM computers. Also the methods for making an implementation portable between these architectures, 
here via the SIMDe package.

Getting Started
===============

Make sure you a using a linux x86-based system or aarch64 for your initial development. Install the SIMDe
package on your machine (https://github.com/simd-everywhere/simde)

There are several files in the `assignment2` directory:

1.  `Makefile`: This is a GNU makefile for generating the testbench. You
    shouldn't have to modify it

2.  `Makefile.arm`: This is a GNU makefile for generating the testbench on *aarch64*. You
    shouldn't have to modify it

3.  `time_meas.h`: This is a header file containing macros for time measurement.
    You shouldn't have to modify it.

4.  `lab2.c`: This contains the basic vector multiplication routine for real-valued 
    inputs and outputs and some example macros for complex arithmetic. 

What to do
----------

1. Check that you can build. On x86:
````{verbatim}
make
````
   On *aarch64*
````{verbatim}
make -f Makefile.arm
````
2. The output should look something like:
````{verbatim}
knopp@broadbill:~/compmeth/assignment2$ ./lab2
avg time 2513 (cycles) max 28819
````
3. First try to measure the times of the best realization of gcc of the scalar code. Use godbolt to understand what the compiler is actually doing, or you can also use objdump like:
````{verbatim}
objdump -D -S lab2.o
````
Some specific things to do/investigate (please document everything you did and share it with me at the end)
- see if the scalar code with appropriate tuning (compiler optimizations like **-funroll-loops** or **-O**2 or **-O**3 instead of **-Ofast**) can do as well as the 128-bit 
SIMD code, very likely it will create 256-bit SIMD code. Make a 256-bit version with AVX2 intrinsics and use SIMDe so that it is portable to *aarch64* after. (Note: SIMDe is natively added to all "OAI" containers on the EURECOM Jupyterhub).
- if you do loop unrolling, consider doing it by hand also as I showed in class where it can sometimes do better than gcc's loop-unrolling
- try also with AVX512 on an appropriate machine to compare
- investigate what happens when N is large (i.e. something like 4096-16384). You can even plot a graph with points like $N=2^i$ $(i=4...16)$ and
try to reason why there could be a big dip in performance
4. *aarch64*: There are a couple of machines you can use in EURECOM's internal network. I created an account "compmeth2025" with password "a1arch64tests" on armix (Ampere Altramax 80-core Neoverse N1) and radxa5a0 
(rockchip RK3588S, quad-core A76 + quad-core A55).
To access these machines from inside eurecom:
````{verbatim}
ssh username@tolix.sboai.cs.eurecom.fr -p 22424
````
and from outside eurecom:
````{verbatim}
ssh username@csinfra.eurecom.fr -p 22424
````
then ssh into one of the machines with the *compmeth2025* username and password.
````{verbatim}
[knopp@tolix ~]$ ssh compmeth2025@radxa5a0
compmeth2025@radxa5a0's password:
Linux rock-5a 6.1.43-20-rk2312 #3e26818dc SMP Tue Nov 19 07:21:24 UTC 2024 aarch64

The programs included with the Debian GNU/Linux system are free software;
the exact distribution terms for each program are described in the
individual files in /usr/share/doc/*/copyright.

Debian GNU/Linux comes with ABSOLUTELY NO WARRANTY, to the extent
permitted by applicable law.
Last login: Thu Mar 27 08:18:51 2025 from 172.21.16.100
````
Regarding *aarch64* testing. Some specific things to investigate:
- compare cycle counts on the 2 machines. They should be very different since one is a much more advanced version of the micro-architecture
- does SIMDe do a good job with translating AVX2 (256-bit SIMD) to 128-bit NEON? Check the difference in times of the SSE4 version tranlated to NEON or the scalar code
- how do the 2 compare when $N$ increases?
