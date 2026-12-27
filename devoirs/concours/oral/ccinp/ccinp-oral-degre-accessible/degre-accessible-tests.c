#include <assert.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static void _tp_test_degre_max(void) {
  bool tout[9] = {true, true, true, true, true, true, true, true, true};
  assert(degre_max(&g_exemple, tout) == 3);
  bool pairs[9] = {true, false, true, false, true, false, true, false, true};
  assert(degre_max(&g_exemple, pairs) == 2);
  bool vide[9] = {false};
  assert(degre_max(&g_exemple, vide) == 0);
}

static void _tp_test_accessibles(void) {
  bool *a2 = accessibles(&g_exemple, 2);
  assert(a2 != NULL);
  bool attendu2[9] = {false, false, true, false, true, false, true, true, true};
  for (int i = 0; i < 9; i++) assert(a2[i] == attendu2[i]);
  free(a2);

  bool *a8 = accessibles(&g_exemple, 8);
  assert(a8 != NULL);
  for (int i = 0; i < 9; i++) assert(a8[i] == (i == 8));
  free(a8);

  graphe g_cyc = {
    .n = 4,
    .degre = {1, 2, 2, 0},
    .voisins = {{1}, {2, 3}, {0, 3}, {-1}},
  };
  bool *ac = accessibles(&g_cyc, 0);
  assert(ac != NULL);
  for (int i = 0; i < 4; i++) assert(ac[i]);
  free(ac);
}

static void _tp_test_degre_etoile(void) {
  int attendu_d[9] = {0, 2, 2, 2, 2, 3, 1, 1, 0};
  for (int s = 0; s < 9; s++)
    assert(degre_etoile(&g_exemple, s) == attendu_d[s]);

  graphe g_cyc = {
    .n = 4,
    .degre = {1, 2, 2, 0},
    .voisins = {{1}, {2, 3}, {0, 3}, {-1}},
  };
  assert(degre_etoile(&g_cyc, 0) == 2);
  assert(degre_etoile(&g_cyc, 1) == 2);
  assert(degre_etoile(&g_cyc, 2) == 2);
  assert(degre_etoile(&g_cyc, 3) == 0);
}

int main(int argc, char **argv) {
  const char *noms[] = {"degre_max", "accessibles", "degre_etoile"};
  void (*fns[])(void) = {_tp_test_degre_max, _tp_test_accessibles, _tp_test_degre_etoile};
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
