#include <assert.h>
#include <stdio.h>

#define M 4
#define N 4

int max(int a, int b) {
  return (a > b) ? a : b;
}

int recolte(int champ[M][N], int i, int j) {
  /* Cas de base */
  if (i == 0 && j == 0)
    return champ[0][0];
  if (i == 0)
    return champ[0][j] + recolte(champ, 0, j - 1);
  if (j == 0)
    return champ[i][0] + recolte(champ, i - 1, 0);
  /* Cas général */
  return champ[i][j] + max(recolte(champ, i - 1, j), recolte(champ, i, j - 1));
}

void deplacements(int fleurs[M][N], int i, int j) {
  if (i == 0 && j == 0) {
    printf("Case A, ");
    return;
  }
  if (i == 0) {
    deplacements(fleurs, 0, j - 1);
    printf("Aller à droite, ");
    return;
  }
  if (j == 0) {
    deplacements(fleurs, i - 1, 0);
    printf("Descendre, ");
    return;
  }
  if (fleurs[i - 1][j] > fleurs[i][j - 1]) {
    deplacements(fleurs, i - 1, j);
    printf("Descendre, ");
  } else {
    deplacements(fleurs, i, j - 1);
    printf("Aller à droite, ");
  }
}

int recolte_iterative(int champ[M][N], int i, int j, int fleurs[M][N]) {
  int x, y;
  fleurs[0][0] = champ[0][0];
  /* Bord gauche (première colonne) */
  for (x = 1; x <= i; x++) {
    fleurs[x][0] = champ[x][0] + fleurs[x - 1][0];
  }
  /* Bord haut (première ligne) */
  for (y = 1; y <= j; y++) {
    fleurs[0][y] = champ[0][y] + fleurs[0][y - 1];
  }
  /* Autres cases */
  for (y = 1; y <= j; y++) {
    for (x = 1; x <= i; x++) {
      fleurs[x][y] = champ[x][y] + max(fleurs[x - 1][y], fleurs[x][y - 1]);
    }
  }

  deplacements(fleurs, i, j);
  return fleurs[i][j];
}

int main(void) {
  int champ[M][N] = {
    {0, 1, 2, 3},
    {1, 2, 3, 4},
    {2, 3, 4, 0},
    {3, 4, 0, 1},
  };
  int fleurs[M][N];
  assert(recolte(champ, 3, 3) == 11);
  int res = recolte_iterative(champ, 3, 3, fleurs);
  printf("\n");
  assert(res == 11);
  return 0;
}
