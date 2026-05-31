# Introduction to CUDA Programming Lecture

## Title: "Getting Started with CUDA: Programming on the GPU"

---

## 1. What is CUDA?
**Objective:** Understand what CUDA is and why it's useful.

- **CUDA**: Compute Unified Device Architecture by NVIDIA
- Enables general-purpose computing on GPUs (GPGPU)
- **Why CUDA?**
  - CPUs: Relatively few powerful cores
  - GPUs: Thousands of lightweight threads
- **Applications**: Deep learning, simulations, image/video processing, cryptography, high-performance computing (HPC)

---

## 1a. CPU vs. GPU vs. Grace-Hopper Comparison Table

**Objective:** Highlight architectural differences across modern compute platforms.

| Feature / Platform       | x86 Server CPU     | Hopper GPU (H100)       | Blackwell GPU (B100)        | Grace-Blackwell Superchip   |
|-------------------------|--------------------|--------------------------|------------------------------|------------------------------|
| Architecture            | x86                | NVIDIA GPU (Ampere/Hopper) | NVIDIA GPU (Blackwell)      | Arm + Blackwell              |
| Cores                   | ~32–64             | 16896 CUDA cores         | TBD (estimated 20000+)       | 72 Arm cores + B100 GPU      |
| Memory Type             | DDR5               | HBM3                     | HBM3e                         | LPDDR5X + HBM3e              |
| Peak FP64 Performance   | ~1 TFLOP           | 30 TFLOPS+               | 45+ TFLOPS                   | 45+ TFLOPS                   |
| Memory Bandwidth        | ~200 GB/s          | ~3 TB/s                  | ~4 TB/s                      | CPU: 800 GB/s, GPU: ~4 TB/s  |
| Interconnect            | PCIe               | NVLink / PCIe            | NVLink                        | NVLink-C2C                   |
| Use Cases               | General workloads  | HPC, AI, simulations      | Advanced HPC, AI             | Next-gen exascale workloads  |

> Note: Performance figures approximate and may vary by specific SKU or configuration.

## 2. CUDA Architecture Basics
**Objective:** Understand hardware/software hierarchy.

- **Thread Hierarchy**:
  - Threads → Blocks → Grids
  - Example: <<<1, 256>>> — launches 1 block of 256 threads, where each thread runs an instance of the kernel.
- **Memory Hierarchy**:
  - Registers
  - Shared Memory (per Block)
  - Global Memory (all Threads)
  - Constant & Texture Memory
- **Execution Model**:
  - SIMT: Single Instruction, Multiple Threads

---

## CUDA Execution Hierarchy Diagram
**Objective:** Visualize CUDA's parallel architecture.

```text
+-------------------+
|       Grid        |
+-------------------+
| Block 0 | Block 1 | ...
|-------- |-------- |
|Thread 0 |Thread 0 |
|Thread 1 |Thread 1 |
|  ...    |  ...    |
+-------------------+
```

- **Grid**: Set of blocks that execute a kernel
- **Block**: Set of threads that can cooperate via shared memory
- **Thread**: Executes an instance of the kernel function
- Threads in a block are indexed with `threadIdx.x` — this identifies each thread's position within its block
- Blocks in a grid are indexed with `blockIdx.x` — this identifies the block's position in the grid
- Use `blockDim.x` for block size in indexing — it's the number of threads in each block, useful when computing a global thread index like `int i = threadIdx.x + blockIdx.x * blockDim.x`
## 3. Setting Up the Environment
**Objective:** Prepare to run CUDA code on the GH200 system.

- **Instructions**:
  - You will access a Grace-Hopper (GH200) machines via Jupyterhub. Check if ```/usr/local/cuda/bin``` is in your path and if not
```
export PATH=$PATH:/usr/local/cuda/bin
```

- **Environment**:
  - The CUDA Toolkit is pre-installed. You can see its version
  - There is no need for specific CUDA modules to be loaded.

- **Compiling CUDA Code**:
  - A `Makefile` will be provided to simplify building your programs in the *work* directory.
  - You will write two `.cu` source files (`hello.cu` and `multiply32.cu` and use `make` to compile.

- Here is the Makefile in `work`:
```makefile
NVCC = nvcc

all: hello multiply32 

hello: hello.cu
	$(NVCC) -o hello hello.cu

multiply32: multiply32.cu
	$(NVCC) -arch=compute_87 -o multiply32 multiply32.cu
clean:
	rm -f hello multiply32
```

- **Execution**:
  - Run your compiled CUDA program using `./hello` or `./multiply32`
  - You may want to include `cudaDeviceSynchronize()` to ensure full execution before exit
  ## 4. First CUDA Program
**Objective:** Write and run a simple kernel. This is `hello.cu`

```cpp
#include <stdio.h>

__global__ void helloFromGPU() {
    printf("Hello from GPU thread %d\n", threadIdx.x);
}

int main() {
    helloFromGPU<<<1, 10>>>();
    cudaDeviceSynchronize();
    return 0;
}
```

- Kernel function uses `__global__` and runs on the GPU device, main() runs on the host
- Launch configuration syntax is <<<blocks, threads>>> — for example, <<<1, 256>>> launches 1 block of 256 threads, where each thread runs an instance of the kernel.
- `cudaDeviceSynchronize()` waits for GPU finish executing all threads that were spawned.

## 5. Vector Multiplication Example
**Objective:** Parallelize a simple task for comparison with a CPU implementation. This is a fixed-point multiply with 32-bit arithmetic. This is similar
to what we did in Lab 2. Here if we have 16-bit inputs (a,b), we need to fill the 32-bit arrays in the 16 least significant bits (with sign extension) 
to ensure there is no overflow.
The GPU only handles 32 or 64 bit arithmetic 
unless SIMD instructions are used (next section) where
the granularity can go down to 8-bits integer formats.
The available number formats depends on the GPU family. In addition to standard integer and floating-point
formats, there are others like 16-bit floating point and block-floating point.


```cpp
#include <stdio.h>
#include <stdint.h>
#include <cuda_runtime.h>


__global__ void multiply(int32_t *a, int32_t *b, int32_t *c, int N) {
    int i = threadIdx.x + blockDim.x * blockIdx.x ;
    if (i<N) c[i] = (int32_t)(a[i] * b[i]);
}

int main(int argc, char **argv) {
    cudaEvent_t start, stop;
    cudaEventCreate(&start);
    cudaEventCreate(&stop);

    int N=1024;
    cudaError_t err;
    int32_t *A; 
    err = cudaMalloc((void**)&A,N*sizeof(int32_t));
    if (err != cudaSuccess) printf("CUDA Error: %s\n", cudaGetErrorString(err));
    int32_t *B;
    err = cudaMalloc((void**)&B,N*sizeof(int32_t));
    if (err != cudaSuccess) printf("CUDA Error: %s\n", cudaGetErrorString(err));
    int32_t *C; 
    err = cudaMalloc((void**)&C,N*sizeof(int32_t));
    if (err != cudaSuccess) printf("CUDA Error: %s\n", cudaGetErrorString(err));
    int numBlocks = 1;
    int threadsPerBlock = 1024; 
    if (argc>=2) N=atoi(argv[1]);
    if (N < 1024) {
       threadsPerBlock = N;
       numBlocks = 1;
    }
    else numBlocks = N>>10;

    printf("Running with %d threadsPerBlock, %d blocks\n",threadsPerBlock,numBlocks);
// Kernel launch here
    cudaEventRecord(start);
    multiply<<<numBlocks, threadsPerBlock>>>(A, B, C, N);
    cudaDeviceSynchronize();
    cudaEventRecord(stop);
    cudaEventSynchronize(stop);
    float milliseconds = 0;
    cudaEventElapsedTime(&milliseconds, start, stop);
    printf("Elapsed time (%d threads): %f ms\n", threadsPerBlock,milliseconds);
    return 0;
}
```
*Questions*

- explain the organization of the threads (i.e. how they partition the overall job)
- where is the memory for a,b,c allocated (lookup cudaMalloc)? On a platform like GH200 which has 
shared memory between GPU and CPU what do you think the consequences
are about accessing this memory from the CPU?

### Performance Comparison
**Objective:** Compare CUDA performance with a CPU implementations (here on Grace).

- We used `cudaEvent_t` to time kernel execution accurately. This is very similar to the start/stop_meas() functions
we used in Lab 2.
- Measure and report total execution time of the GPU portion as a function of the number of threads to see how the processing scales
- Write a C equivalent (scalar) which runs on the host. Is the GPU acceleration significantly faster?
(you can use compiler optimization like ```-Ofast``` if you want, it will probably infer ARM SIMD instructions)

## 6. Core Concepts
**Objective:** Background on foundational knowledge needed to write correct and efficient CUDA code.

- **Thread Index Calculation**  
  Learn to compute a thread’s global index using:
  ```cpp
  int i = threadIdx.x + blockDim.x * blockIdx.x;
  ```
  This ensures each thread works on a unique part of the data. Important for mapping work correctly in 1D grids.

- **Warps & Synchronization: `__syncthreads()`**  
  Threads are executed in groups of 32 called *warps*. Use `__syncthreads()` to synchronize all threads in a block when they must reach the same point before continuing (e.g., after writing to shared memory).

- **Shared vs. Global Memory Latency**  
  - Shared memory is **fast** (like a user-managed L1 cache), accessible by all threads in a block.
  - Global memory is **much slower** and should be accessed carefully (coalesced access patterns help).
  - Rule of thumb: use shared memory for temporary, reused data within a block.

- **Error Checking with `cudaGetLastError()`**  
  After kernel launches, always check for errors:
  ```cpp
  multiply<<<gridDim, blockDim>>>(...);
  cudaError_t err = cudaGetLastError();
  if (err != cudaSuccess) printf("CUDA Error: %s\n", cudaGetErrorString(err));
  ```
## 6a. Advanced: SIMD Intrinsics for Fixed-Point Multiply (ignore for now)
**Objective:** Improve performance of integer vector multiplication using GPU SIMD instructions (Hopper architecture).

In the CPU version, we used 16-bit fixed-point arithmetic and SIMD intrinsics like `_mm_mulhrs_epi16`. CUDA provides intrinsics that allow us to leverage similar optimizations on NVIDIA GPUs. You find the set of mathematical functions here: https://docs.nvidia.com/cuda/cuda-math-api/cuda_math_api/group__CUDA__MATH__INTRINSIC__HALF.html#
It turns out that there is no Q15 type multiplication on current NVidia architecture (at least not with the public API documentation). It can be done using 2 FP16 variables (the so-called ```half2``` type) in one 32-bit word. The following example shows how a Q15 input can be converted to 

Question: Time this routine on the gh200 similarly to the 32-bit multiply above.

```
// q15_half2_test.cu

#include <stdio.h>
#include <cuda_fp16.h>

// ===============================
// Kernel 1: Q15 → half2
// ===============================
__global__ void q15_to_half2(
    const int16_t* __restrict__ in,
    __half2* __restrict__ out,
    int N)
{
    int i = blockIdx.x * blockDim.x + threadIdx.x;

    if (2*i + 1 < N) {

        int16_t x0 = in[2*i];
        int16_t x1 = in[2*i + 1];

        const float scale = 1.0f / 32768.0f;

        float f0 = x0 * scale;
        float f1 = x1 * scale;

        out[i] = __floats2half2_rn(f0, f1);
    }
}

// ===============================
// Kernel 2: half2 multiply
// ===============================
__global__ void multiply_half2(
    const __half2* __restrict__ a,
    const __half2* __restrict__ b,
    __half2* __restrict__ c,
    int N_half2)
{
    int i = blockIdx.x * blockDim.x + threadIdx.x;

    if (i < N_half2) {
        c[i] = __hfma2(a[i], b[i], __float2half2_rn(0.0f));
    }
}

// ===============================
// Host test
// ===============================
int main()
{
    const int N = 16;  // must be even
    const int N_half2 = N / 2;

    int16_t h_a[N], h_b[N];
    float   h_ref[N];

    // Init Q15 data
    for (int i = 0; i < N; i++) {
        h_a[i] = (int16_t)(1000 + i);
        h_b[i] = (int16_t)(2000 + i);
    }

    // Reference computation (float)
    for (int i = 0; i < N; i++) {
        float fa = h_a[i] / 32768.0f;
        float fb = h_b[i] / 32768.0f;
        h_ref[i] = fa * fb;
    }

    // Device buffers
    int16_t *d_a, *d_b;
    __half2 *d_ha, *d_hb, *d_hc;

    cudaMalloc(&d_a, N * sizeof(int16_t));
    cudaMalloc(&d_b, N * sizeof(int16_t));
    cudaMalloc(&d_ha, N_half2 * sizeof(__half2));
    cudaMalloc(&d_hb, N_half2 * sizeof(__half2));
    cudaMalloc(&d_hc, N_half2 * sizeof(__half2));

    cudaMemcpy(d_a, h_a, N * sizeof(int16_t), cudaMemcpyHostToDevice);
    cudaMemcpy(d_b, h_b, N * sizeof(int16_t), cudaMemcpyHostToDevice);

    // Launch parameters
    int block = 128;
    int grid_half2 = (N_half2 + block - 1) / block;

    // Convert Q15 → half2
    q15_to_half2<<<grid_half2, block>>>(d_a, d_ha, N);
    q15_to_half2<<<grid_half2, block>>>(d_b, d_hb, N);

    // Multiply
    multiply_half2<<<grid_half2, block>>>(d_ha, d_hb, d_hc, N_half2);

    // Copy back
    __half2 h_out_half2[N_half2];
    cudaMemcpy(h_out_half2, d_hc, N_half2 * sizeof(__half2), cudaMemcpyDeviceToHost);

    // Convert result to float for checking
    float h_out[N];
    for (int i = 0; i < N_half2; i++) {
        float2 f = __half22float2(h_out_half2[i]);
        h_out[2*i]     = f.x;
        h_out[2*i + 1] = f.y;
    }

    // Compare
    printf("Index | GPU result | Reference\n");
    for (int i = 0; i < N; i++) {
        printf("%2d    | %f | %f\n", i, h_out[i], h_ref[i]);
    }

    // Cleanup
    cudaFree(d_a);
    cudaFree(d_b);
    cudaFree(d_ha);
    cudaFree(d_hb);
    cudaFree(d_hc);

    return 0;
}
```

> This version effectively doubles throughput by using packed 16-bit math per thread.

## 7. Profiling
Look up the tools ```nsys``` and ```ncu``` which are two of the profiling/benchmarking tools to understand what they do. Can you get timing information for the various kernels we have studied here? Also GPU utilization?

## 8. Tools & Resources
- [CUDA Documentation](https://docs.nvidia.com/cuda)
- [CUDA Toolkit Downloads](https://developer.nvidia.com/cuda-toolkit)
- [Nsight Systems](https://developer.nvidia.com/nsight-systems)
- [Nsight Compute](https://developer.nvidia.com/nsight-compute)
- [Grace Hopper Superchip Overview](https://www.nvidia.com/en-us/data-center/grace-hopper-superchip/)
- [Hopper Architecture Whitepaper (SM90)](https://resources.nvidia.com/en-us-tensor-core/hopper-architecture-whitepaper)
- [NVIDIA Hopper Developer Resources](https://developer.nvidia.com/hopper)
