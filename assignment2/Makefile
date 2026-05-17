CC = gcc

CFLAGS = -Wall -mmmx -msse -msse2 -mssse3 -msse4 -mavx2 -mavx512f -mavx512bw -Ofast

all: lab2

src/lab2.o: src/lab2.c
	$(CC) -g -ggdb -c $(CFLAGS) -o $@ $<

lab2: src/lab2.o
	$(CC) src/lab2.o -o lab2

clean:
	rm -f src/*.o lab2
