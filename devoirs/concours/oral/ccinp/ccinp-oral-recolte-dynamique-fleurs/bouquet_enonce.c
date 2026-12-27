#include <stdio.h>

#define M 4
#define N 4

int max(int a, int b) {
  return (a > b) ? a : b;
}

int recolte(int champ[M][N], int i, int j) {
  /* TODO */
  return 0;
}

void deplacements(int fleurs[M][N], int i, int j) {
  /* TODO */
}

int recolte_iterative(int champ[M][N], int i, int j, int fleurs[M][N]) {
  /* TODO */
  return 0;
}

int main(void) {
  int champ[M][N] = {
    {0, 1, 2, 3},
    {1, 2, 3, 4},
    {2, 3, 4, 0},
    {3, 4, 0, 1},
  };
  int fleurs[M][N];
  return 0;
}
