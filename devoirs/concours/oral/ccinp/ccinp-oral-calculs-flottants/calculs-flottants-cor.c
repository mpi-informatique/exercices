#include <assert.h>
#include <math.h>
#include <stdio.h>
#include <stdlib.h>

struct nb {
  double x;
  struct nb* suivant;
};

double epsilon(void) {
  int n = 1;
  while (1.0 + pow(2.0, -n) != 1.0) {
    n++;
  }
  return (double)(n - 1);
}

double u(int n) {
  if (n == 0) return 2.0;
  if (n == 1) return -4.0;
  double u_prec2 = 2.0;
  double u_prec1 = -4.0;
  double u_cour = 0.0;
  for (int k = 2; k <= n; k++) {
    u_cour = 111.0 - 1130.0 / u_prec1 + 3000.0 / (u_prec1 * u_prec2);
    u_prec2 = u_prec1;
    u_prec1 = u_cour;
  }
  return u_cour;
}

double somme(struct nb* tab) {
  double total = 0.0;
  for (struct nb* p = tab; p != NULL; p = p->suivant) {
    total += p->x;
  }
  return total;
}

struct nb* inserer_trie(struct nb* l, double s) {
  struct nb* nouveau = malloc(sizeof(struct nb));
  nouveau->x = s;
  if (l == NULL || s <= l->x) {
    nouveau->suivant = l;
    return nouveau;
  }
  struct nb* cur = l;
  while (cur->suivant != NULL && cur->suivant->x < s) {
    cur = cur->suivant;
  }
  nouveau->suivant = cur->suivant;
  cur->suivant = nouveau;
  return l;
}

double somme2(struct nb* l) {
  while (l != NULL && l->suivant != NULL) {
    struct nb* premier = l;
    struct nb* second = l->suivant;
    double s = premier->x + second->x;
    l = second->suivant;
    free(premier);
    free(second);
    l = inserer_trie(l, s);
  }
  double res = l->x;
  free(l);
  return res;
}

int main(void) {
  double a = 1e16, b = -1e16, c = 1.0;
  assert((a + b) + c == 1.0);
  assert(a + (b + c) == 0.0);

  assert(epsilon() == 52.0);
  assert(u(0) == 2.0);
  assert(u(1) == -4.0);
  assert(u(21) > 99.0);

  struct nb* l = NULL;
  l = inserer_trie(l, 10.0);
  l = inserer_trie(l, 2.0);
  l = inserer_trie(l, 1.0);
  assert(somme(l) == 13.0);
  assert(somme2(l) == 13.0);
  return 0;
}
