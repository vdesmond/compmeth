CC = clang

CFLAGS = -Wall -march=armv8.2-a+fp16

FORMAT_OBJS = src/format/float.o src/format/q15.o src/format/q24_17.o src/format/fp16.o

UTIL_OBJS = src/taus.o src/rangen_double.o src/fft_utils.o

all: fft

src/format/%.o: src/format/%.c src/fft.h
	$(CC) -c $(CFLAGS) -o $@ $<

src/%.o: src/%.c src/fft.h
	$(CC) -c $(CFLAGS) -o $@ $<

fft: $(FORMAT_OBJS) $(UTIL_OBJS) src/main.o
	$(CC) $(FORMAT_OBJS) $(UTIL_OBJS) src/main.o -o fft -lm

clean:
	rm -f src/*.o src/format/*.o fft
