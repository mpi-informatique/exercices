#include <math.h>
#include <stdio.h>
#include <stdlib.h>

struct nb {
  double x;
  struct nb* suivant;
};

double epsilon(void) {
  /* TODO */
  return 0.0;
}

double u(int n) {
  /* TODO */
  (void)n;
  return 0.0;
}

double somme(struct nb* tab) {
  /* TODO */
  (void)tab;
  return 0.0;
}

double somme2(struct nb* l) {
  while (l != NULL && l->suivant != NULL) {
    double s = l->x + l->suivant->x;
    struct nb* premier = l;
    struct nb* second = l->suivant;
    l = second->suivant;
    free(premier);
    free(second);

    struct nb* nouveau = malloc(sizeof(struct nb));
    nouveau->x = s;
    nouveau->suivant = NULL;

    /* TODO : insérer nouveau dans l de sorte que l reste triée */
    (void)nouveau;
  }
  double res = l->x;
  free(l);
  return res;
}

int main(void) {
  double a = 1e16, b = -1e16, c = 1.0;
  /* TODO (Q1) : afficher (a + b) + c et a + (b + c) */
  (void)a;
  (void)b;
  (void)c;

  /* TODO (Q4) : afficher les 22 premiers termes de la suite u */

  return 0;
}
