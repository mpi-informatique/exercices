#include <assert.h>
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static struct nb *_tp_creer_liste(const double *vals, int n) {
  struct nb *tete = NULL;
  for (int i = n - 1; i >= 0; i--) {
    struct nb *m = malloc(sizeof(struct nb));
    assert(m != NULL);
    m->x = vals[i];
    m->suivant = tete;
    tete = m;
  }
  return tete;
}

static void _tp_liberer_liste(struct nb *l) {
  while (l != NULL) {
    struct nb *suiv = l->suivant;
    free(l);
    l = suiv;
  }
}

static void _tp_test_epsilon(void) {
  assert(epsilon() == 52.0);
}

static void _tp_test_u(void) {
  assert(u(0) == 2.0);
  assert(u(1) == -4.0);
  assert(fabs(u(2) - 18.5) < 1e-9);
  assert(fabs(u(3) - 347.0 / 37.0) < 1e-9);
  double u21 = u(21);
  assert(u21 > 99.0 && u21 < 101.0);
}

static void _tp_test_somme(void) {
  assert(somme(NULL) == 0.0);

  double v1[1] = {42.5};
  struct nb *l1 = _tp_creer_liste(v1, 1);
  assert(somme(l1) == 42.5);
  _tp_liberer_liste(l1);

  double v2[3] = {1.0, 2.0, 10.0};
  struct nb *l2 = _tp_creer_liste(v2, 3);
  assert(somme(l2) == 13.0);
  _tp_liberer_liste(l2);

  double v3[3] = {-3.5, 1.5, 2.0};
  struct nb *l3 = _tp_creer_liste(v3, 3);
  assert(somme(l3) == 0.0);
  _tp_liberer_liste(l3);
}

static void _tp_test_somme2(void) {
  double v1[2] = {1.5, 2.5};
  assert(somme2(_tp_creer_liste(v1, 2)) == 4.0);

  double v2[3] = {1.0, 2.0, 10.0};
  assert(somme2(_tp_creer_liste(v2, 3)) == 13.0);

  double v3[4] = {1.0, 3.0, 5.0, 10.0};
  assert(somme2(_tp_creer_liste(v3, 4)) == 19.0);

  double v4[4] = {-10.0, -2.0, 1.0, 11.0};
  assert(somme2(_tp_creer_liste(v4, 4)) == 0.0);

  double v5[17];
  double petit = pow(2.0, -53);
  for (int i = 0; i < 16; i++) v5[i] = petit;
  v5[16] = 1.0;
  assert(somme2(_tp_creer_liste(v5, 17)) == 1.0 + pow(2.0, -49));
}

int main(int argc, char **argv) {
  const char *noms[] = {"epsilon", "u", "somme", "somme2"};
  void (*fns[])(void) = {_tp_test_epsilon, _tp_test_u, _tp_test_somme, _tp_test_somme2};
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
