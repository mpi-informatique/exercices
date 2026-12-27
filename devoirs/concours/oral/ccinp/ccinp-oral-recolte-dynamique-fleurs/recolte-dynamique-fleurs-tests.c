#include <assert.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static void _tp_test_recolte(void) {
  int champ[M][N] = {
    {0, 1, 2, 3},
    {1, 2, 3, 4},
    {2, 3, 4, 0},
    {3, 4, 0, 1},
  };
  assert(recolte(champ, 0, 0) == 0);
  assert(recolte(champ, 0, 3) == 6);
  assert(recolte(champ, 3, 0) == 6);
  assert(recolte(champ, 1, 1) == 3);
  assert(recolte(champ, 2, 2) == 10);
  assert(recolte(champ, 3, 3) == 11);

  int champ2[M][N] = {
    {1, 0, 0, 100},
    {5, 0, 0, 0},
    {5, 10, 0, 0},
    {0, 10, 20, 1},
  };
  assert(recolte(champ2, 0, 3) == 101);
  assert(recolte(champ2, 3, 2) == 51);
  assert(recolte(champ2, 3, 3) == 102);

  int champ3[M][N] = {
    {2, 1, 1, 1},
    {10, 1, 1, 1},
    {10, 1, 1, 1},
    {10, 10, 10, 2},
  };
  assert(recolte(champ3, 3, 3) == 54);
}

static void _tp_test_recolte_iterative(void) {
  int champ[M][N] = {
    {0, 1, 2, 3},
    {1, 2, 3, 4},
    {2, 3, 4, 0},
    {3, 4, 0, 1},
  };
  int attendu[M][N] = {
    {0, 1, 3, 6},
    {1, 3, 6, 10},
    {3, 6, 10, 10},
    {6, 10, 10, 11},
  };
  int fleurs[M][N];
  memset(fleurs, -1, sizeof(fleurs));
  int res = recolte_iterative(champ, 3, 3, fleurs);
  putchar('\n');
  assert(res == 11);
  for (int x = 0; x < M; x++) {
    for (int y = 0; y < N; y++) {
      assert(fleurs[x][y] == attendu[x][y]);
    }
  }

  int champ2[M][N] = {
    {1, 0, 0, 100},
    {5, 0, 0, 0},
    {5, 10, 0, 0},
    {0, 10, 20, 1},
  };
  memset(fleurs, -1, sizeof(fleurs));
  int res2 = recolte_iterative(champ2, 3, 3, fleurs);
  putchar('\n');
  assert(res2 == 102);
  assert(fleurs[0][3] == 101);
  assert(fleurs[3][2] == 51);
  assert(fleurs[3][3] == 102);

  memset(fleurs, -1, sizeof(fleurs));
  int res3 = recolte_iterative(champ2, 2, 1, fleurs);
  putchar('\n');
  assert(res3 == 21);
  assert(fleurs[2][1] == 21);
}

int main(int argc, char **argv) {
  const char *noms[] = {"recolte", "recolte_iterative"};
  void (*fns[])(void) = {_tp_test_recolte, _tp_test_recolte_iterative};
  int nb = (int)(sizeof(noms) / sizeof(noms[0]));
  if (argc == 2 && strcmp(argv[1], "--list") == 0) {
    for (int i = 0; i < nb; i++) printf("%s\n", noms[i]);
    return 0;
  }
  int debut = argc == 2 ? atoi(argv[1]) : 0;
  int fin = argc == 2 ? debut + 1 : nb;
  if (debut < 0 || fin > nb) return 2;
  for (int i = debut; i < fin; i++) {
    fns[i]();
    printf("[TEST] PASS %s\n", noms[i]);
  }
  return 0;
}
