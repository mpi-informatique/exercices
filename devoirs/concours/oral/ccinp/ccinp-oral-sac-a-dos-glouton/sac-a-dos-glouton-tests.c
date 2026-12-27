#include <assert.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static void _tp_test_choix_glouton_base(void) {
  int p1[3] = {6, 5, 5};
  int *x1 = choix_glouton(3, 10, p1);
  assert(x1 != NULL);
  assert(x1[0] == 1 && x1[1] == 0 && x1[2] == 0);
  free(x1);

  int p2[4] = {4, 7, 3, 3};
  int *x2 = choix_glouton(4, 10, p2);
  assert(x2 != NULL);
  assert(x2[0] == 1 && x2[1] == 0 && x2[2] == 1 && x2[3] == 1);
  free(x2);
}

static void _tp_test_choix_glouton_limites(void) {
  int p1[2] = {5, 10};
  int *x1 = choix_glouton(2, 0, p1);
  assert(x1 != NULL);
  assert(x1[0] == 0 && x1[1] == 0);
  free(x1);

  int p2[3] = {0, 5, 0};
  int *x2 = choix_glouton(3, 0, p2);
  assert(x2 != NULL);
  assert(x2[0] == 1 && x2[1] == 0 && x2[2] == 1);
  free(x2);

  int p3[1] = {7};
  int *x3 = choix_glouton(1, 7, p3);
  assert(x3 != NULL && x3[0] == 1);
  free(x3);

  int *x4 = choix_glouton(1, 6, p3);
  assert(x4 != NULL && x4[0] == 0);
  free(x4);

  int p5[3] = {2, 3, 5};
  int *x5 = choix_glouton(3, 10, p5);
  assert(x5 != NULL);
  assert(x5[0] == 1 && x5[1] == 1 && x5[2] == 1);
  free(x5);
}

int main(int argc, char **argv) {
  const char *noms[] = {"choix_glouton_base", "choix_glouton_limites"};
  void (*fns[])(void) = {_tp_test_choix_glouton_base, _tp_test_choix_glouton_limites};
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
