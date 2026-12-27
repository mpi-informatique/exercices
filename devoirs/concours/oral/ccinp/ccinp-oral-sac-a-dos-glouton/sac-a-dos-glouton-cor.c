#include <stdio.h>
#include <stdlib.h>

typedef struct {
  int n;
  int p_max;
  int* valeurs; // valeurs[i] = v_i
  int* poids;   // poids[i] = p_i
  int* choix;   // choix[i] = x_i dans {0, 1}
} sac_a_dos;

int* choix_glouton(int n, int p_max, const int* poids) {
  int* x = malloc((size_t)n * sizeof(int));
  int reste = p_max;
  for (int i = 0; i < n; i++) {
    if (poids[i] <= reste) {
      x[i] = 1;
      reste -= poids[i];
    } else {
      x[i] = 0;
    }
  }
  return x;
}

#ifndef TEST
int main(void) {
  sac_a_dos s;
  if (scanf("%d %d", &s.n, &s.p_max) != 2 || s.n < 1 || s.p_max < 0) return 1;
  s.valeurs = malloc((size_t)s.n * sizeof(int));
  s.poids = malloc((size_t)s.n * sizeof(int));
  for (int i = 0; i < s.n; i++)
    if (scanf("%d", &s.valeurs[i]) != 1) return 1;
  for (int i = 0; i < s.n; i++)
    if (scanf("%d", &s.poids[i]) != 1) return 1;

  s.choix = choix_glouton(s.n, s.p_max, s.poids);

  int val_totale = 0;
  int poids_total = 0;
  printf("Indicateurs :");
  for (int i = 0; i < s.n; i++) {
    printf(" %d", s.choix[i]);
    if (s.choix[i]) {
      val_totale += s.valeurs[i];
      poids_total += s.poids[i];
    }
  }
  printf("\nValeur : %d\nPoids : %d\n", val_totale, poids_total);

  free(s.valeurs);
  free(s.poids);
  free(s.choix);
  return 0;
}
#else
#include <assert.h>

int main(void) {
  int p1[3] = {6, 5, 5};
  int* x1 = choix_glouton(3, 10, p1);
  assert(x1[0] == 1 && x1[1] == 0 && x1[2] == 0);
  free(x1);

  int p2[4] = {4, 7, 3, 3};
  int* x2 = choix_glouton(4, 10, p2);
  assert(x2[0] == 1 && x2[1] == 0 && x2[2] == 1 && x2[3] == 1);
  free(x2);

  int p3[2] = {5, 10};
  int* x3 = choix_glouton(2, 0, p3);
  assert(x3[0] == 0 && x3[1] == 0);
  free(x3);

  return 0;
}
#endif
