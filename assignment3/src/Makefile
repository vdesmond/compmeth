NVCC = nvcc
ARCH = -arch=sm_90

all: hello multiply32 q15_half2

hello: hello.cu
	$(NVCC) -o hello hello.cu

multiply32: multiply32.cu
	$(NVCC) $(ARCH) -o multiply32 multiply32.cu

multiply32_ofast: multiply32.cu
	$(NVCC) $(ARCH) -Xcompiler -Ofast -o multiply32_ofast multiply32.cu

multiply32_o0: multiply32.cu
	$(NVCC) $(ARCH) -Xcompiler -O0 -o multiply32_o0 multiply32.cu

q15_half2: q15_half2.cu
	$(NVCC) $(ARCH) -Xcompiler -Ofast -o q15_half2 q15_half2.cu

clean:
	rm -f hello multiply32 multiply32_ofast multiply32_o0 q15_half2
