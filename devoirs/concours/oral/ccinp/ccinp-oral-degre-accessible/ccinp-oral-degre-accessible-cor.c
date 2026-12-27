#include <stdbool.h>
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
  int dmax = 0;
  for (int i = 0; i < g->n; i++)
    if (partie[i] && g->degre[i] > dmax) dmax = g->degre[i];
  return dmax;
}

void dfs(graphe *g, int s, bool *vus) {
  vus[s] = true;
  for (int i = 0; i < g->degre[s]; i++) {
    int v = g->voisins[s][i];
    if (!vus[v]) dfs(g, v, vus);
  }
}

bool *accessibles(graphe *g, int s) {
  bool *vus = malloc(g->n * sizeof(bool));
  for (int i = 0; i < g->n; i++) vus[i] = false;
  dfs(g, s, vus);
  return vus;
}

int degre_etoile(graphe *g, int s) {
  bool *acc = accessibles(g, s);
  int res = degre_max(g, acc);
  free(acc);
  return res;
}

#ifdef TEST
#include <assert.h>

int main(void) {
  // Vérification sur g_exemple : A(2) = {2, 4, 6, 7, 8}, d*(2) = 2
  bool *a2 = accessibles(&g_exemple, 2);
  bool attendu2[9] = {false, false, true, false, true, false, true, true, true};
  for (int i = 0; i < 9; i++) assert(a2[i] == attendu2[i]);
  free(a2);

  int attendu_d[9] = {0, 2, 2, 2, 2, 3, 1, 1, 0};
  for (int s = 0; s < 9; s++)
    assert(degre_etoile(&g_exemple, s) == attendu_d[s]);

  // Partie vide
  bool vide[9] = {false};
  assert(degre_max(&g_exemple, vide) == 0);

  // Graphe avec cycle (0 -> 1 -> 2 -> 0, 1 -> 3, 2 -> 3)
  graphe g_cyc = {
    .n = 4,
    .degre = {1, 2, 2, 0},
    .voisins = {{1}, {2, 3}, {0, 3}, {-1}}
  };
  assert(degre_etoile(&g_cyc, 0) == 2);
  assert(degre_etoile(&g_cyc, 1) == 2);
  assert(degre_etoile(&g_cyc, 2) == 2);
  assert(degre_etoile(&g_cyc, 3) == 0);

  return 0;
}
#endif
