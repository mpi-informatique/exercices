#include <stdbool.h>
#include <stdio.h>
#include <stdlib.h>

typedef struct {
  int n;                // nombre de sommets
  int degre[100];       // degre[s] = degré sortant de s
  int voisins[100][10]; // voisins[s] contient les successeurs de s
} graphe;

graphe g_exemple = {
  .n = 9,
  .degre = {0, 2, 1, 2, 2, 3, 1, 1, 0},
  .voisins = {
    {-1},       // 0 (degré 0 : ignoré)
    {0, 4},     // 1
    {4},        // 2
    {0, 4},     // 3
    {6, 7},     // 4
    {2, 4, 8},  // 5
    {7},        // 6
    {8},        // 7
    {-1}        // 8 (degré 0 : ignoré)
  }
};

int degre_max(graphe *g, bool *partie) {
  /* TODO */
  (void)g;
  (void)partie;
  return 0;
}

bool *accessibles(graphe *g, int s) {
  /* TODO */
  (void)g;
  (void)s;
  return NULL;
}

int degre_etoile(graphe *g, int s) {
  /* TODO */
  (void)g;
  (void)s;
  return 0;
}

#ifndef TP_TEST
int main(void) {
  printf("d*(2) = %d (attendu : 2)\n", degre_etoile(&g_exemple, 2));
  return 0;
}
#endif
