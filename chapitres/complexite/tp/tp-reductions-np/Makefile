all: tp
	./tp

tp: tp-reductions-np.c tests.c outils.h
	gcc -std=c11 -Wall -Wextra -Wno-unused-parameter -g -fsanitize=address -O2 tp-reductions-np.c tests.c -o $@

%: tp
	./tp $@

Makefile:;
