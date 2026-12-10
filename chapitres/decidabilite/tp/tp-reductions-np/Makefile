all: tp
	./tp

tp: tp-reductions-np.c
	gcc -std=c11 -Wall -Wextra -Wno-unused-parameter -O2 $< -o $@

%: tp
	./tp $@

Makefile:;
