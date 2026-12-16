#include <assert.h>
#include <stdbool.h>
#include <stdio.h>
#include <stdlib.h>

struct Graphe {
  int V;
  int* adj;
};

struct Graphe alloue_graphe(int V) {
  int* adj = malloc(V * V * sizeof(int));
  struct Graphe g = {.V = V, .adj = adj};
  return g;
}

void libere_graphe(struct Graphe g) {
  free(g.adj);
}

struct Chemin {
  int longueur;
  int* l_sommets;
};

struct Chemin alloue_chemin(int longueur) {
  int* l_sommets = malloc(longueur * sizeof(int));
  struct Chemin c = {
    .longueur = longueur,
    .l_sommets = l_sommets,
  };
  return c;
}

void libere_chemin(struct Chemin c) {
  free(c.l_sommets);
}

int poids_chemin(struct Graphe g, struct Chemin c) {
  int total = 0;
  for (int k = 0; k < c.longueur - 1; k++) {
    int u = c.l_sommets[k];
    int v = c.l_sommets[k + 1];
    total += g.adj[u * g.V + v];
  }
  return total;
}

struct Arete {
  int s1;
  int s2;
  int p;
};

struct Arete* liste_aretes(struct Graphe g) {
  int n = g.V;
  int m = n * (n - 1) / 2;
  struct Arete* a = malloc(m * sizeof(struct Arete));
  int k = 0;
  for (int i = 0; i < n; i++) {
    for (int j = i + 1; j < n; j++) {
      a[k].s1 = i;
      a[k].s2 = j;
      a[k].p = g.adj[i * n + j];
      k++;
    }
  }
  return a;
}

static int cmp_arete(const void* x, const void* y) {
  int px = ((const struct Arete*)x)->p;
  int py = ((const struct Arete*)y)->p;
  return (px > py) - (px < py);
}

void tri_aretes(struct Arete a[], int k) {
  qsort(a, (size_t)k, sizeof(struct Arete), cmp_arete);
}

int trouver(int* parent, int x) {
  if (parent[x] != x) parent[x] = trouver(parent, parent[x]);
  return parent[x];
}

void unir(int* parent, int* rang, int x, int y) {
  int rx = trouver(parent, x);
  int ry = trouver(parent, y);
  if (rx == ry) return;
  if (rang[rx] < rang[ry]) parent[rx] = ry;
  else if (rang[rx] > rang[ry]) parent[ry] = rx;
  else {
    parent[ry] = rx;
    rang[rx]++;
  }
}

struct Graphe kruskal(struct Graphe g) {
  int n = g.V;
  int m = n * (n - 1) / 2;
  struct Graphe t = alloue_graphe(n);
  for (int i = 0; i < n * n; i++) t.adj[i] = 0;
  struct Arete* a = liste_aretes(g);
  tri_aretes(a, m);
  int* parent = malloc(n * sizeof(int));
  int* rang = malloc(n * sizeof(int));
  for (int i = 0; i < n; i++) {
    parent[i] = i;
    rang[i] = 0;
  }
  int nb = 0;
  for (int k = 0; k < m && nb < n - 1; k++) {
    int u = a[k].s1, v = a[k].s2;
    if (trouver(parent, u) != trouver(parent, v)) {
      t.adj[u * n + v] = 1;
      t.adj[v * n + u] = 1;
      unir(parent, rang, u, v);
      nb++;
    }
  }
  free(a);
  free(parent);
  free(rang);
  return t;
}

int degre(struct Graphe g, int i) {
  int d = 0;
  for (int j = 0; j < g.V; j++) {
    if (g.adj[i * g.V + j] != 0) d++;
  }
  return d;
}

int* sommets_impairs(struct Graphe g, int* nb_sommets) {
  int nb = 0;
  for (int i = 0; i < g.V; i++) {
    if (degre(g, i) % 2 == 1) nb++;
  }
  *nb_sommets = nb;
  int* imp = malloc(nb * sizeof(int));
  int k = 0;
  for (int i = 0; i < g.V; i++) {
    if (degre(g, i) % 2 == 1) imp[k++] = i;
  }
  return imp;
}

/* Fonctions fournies par l'énoncé (implémentées ici pour tester christofides). */

struct Graphe graphe_induit(struct Graphe g, int nb_sommets, int* liste_sommets) {
  struct Graphe h = alloue_graphe(nb_sommets);
  for (int i = 0; i < nb_sommets; i++) {
    for (int j = 0; j < nb_sommets; j++) {
      h.adj[i * nb_sommets + j] = g.adj[liste_sommets[i] * g.V + liste_sommets[j]];
    }
  }
  return h;
}

static void chercher_couplage(struct Graphe g, bool* pris, int* cur, int* best, int cout, int* best_cout) {
  int i = 0;
  while (i < g.V && pris[i]) i++;
  if (i == g.V) {
    if (cout < *best_cout) {
      *best_cout = cout;
      for (int k = 0; k < g.V; k++) best[k] = cur[k];
    }
    return;
  }
  pris[i] = true;
  for (int j = i + 1; j < g.V; j++) {
    if (!pris[j]) {
      pris[j] = true;
      cur[i] = j;
      cur[j] = i;
      chercher_couplage(g, pris, cur, best, cout + g.adj[i * g.V + j], best_cout);
      pris[j] = false;
    }
  }
  pris[i] = false;
}

struct Graphe couplage(struct Graphe g) {
  struct Graphe m = alloue_graphe(g.V);
  for (int i = 0; i < g.V * g.V; i++) m.adj[i] = 0;
  if (g.V == 0) return m;
  bool* pris = calloc((size_t)g.V, sizeof(bool));
  int* cur = malloc((size_t)g.V * sizeof(int));
  int* best = malloc((size_t)g.V * sizeof(int));
  int best_cout = 1000000000;
  chercher_couplage(g, pris, cur, best, 0, &best_cout);
  for (int i = 0; i < g.V; i++) m.adj[i * g.V + best[i]] = 1;
  free(pris);
  free(cur);
  free(best);
  return m;
}

struct Multigraphe {
  int V;
  int* mult;
};

struct Multigraphe multigraphe(struct Graphe g1, struct Graphe g2) {
  int n = g1.V;
  int* mult = malloc((size_t)n * (size_t)n * sizeof(int));
  for (int i = 0; i < n * n; i++) {
    mult[i] = (g1.adj[i] != 0 ? 1 : 0) + (g2.adj[i] != 0 ? 1 : 0);
  }
  struct Multigraphe h = {.V = n, .mult = mult};
  return h;
}

void libere_multigraphe(struct Multigraphe h) {
  free(h.mult);
}

struct Chemin eulerien(struct Multigraphe h) {
  int n = h.V;
  int* copie = malloc((size_t)n * (size_t)n * sizeof(int));
  int nb_aretes = 0;
  for (int i = 0; i < n * n; i++) {
    copie[i] = h.mult[i];
    nb_aretes += copie[i];
  }
  nb_aretes /= 2;

  int* pile = malloc((size_t)(nb_aretes + 1) * sizeof(int));
  int* cycle = malloc((size_t)(nb_aretes + 1) * sizeof(int));
  int sp = 0, sc = 0;
  pile[sp++] = 0;
  while (sp > 0) {
    int u = pile[sp - 1];
    int v = 0;
    while (v < n && copie[u * n + v] == 0) v++;
    if (v < n) {
      copie[u * n + v]--;
      copie[v * n + u]--;
      pile[sp++] = v;
    } else {
      cycle[sc++] = u;
      sp--;
    }
  }

  struct Chemin c = alloue_chemin(sc);
  for (int i = 0; i < sc; i++) c.l_sommets[i] = cycle[sc - 1 - i];
  free(copie);
  free(pile);
  free(cycle);
  return c;
}

struct Chemin euler_to_hamilton(struct Chemin c) {
  if (c.longueur == 0) return alloue_chemin(0);
  int vmax = 0;
  for (int i = 0; i < c.longueur; i++) {
    if (c.l_sommets[i] > vmax) vmax = c.l_sommets[i];
  }
  bool* vu = malloc((vmax + 1) * sizeof(bool));
  for (int i = 0; i <= vmax; i++) vu[i] = false;
  int nb = 0;
  for (int i = 0; i < c.longueur; i++) {
    int s = c.l_sommets[i];
    if (!vu[s]) {
      vu[s] = true;
      nb++;
    }
  }
  struct Chemin res = alloue_chemin(nb + 1);
  for (int i = 0; i <= vmax; i++) vu[i] = false;
  int k = 0;
  for (int i = 0; i < c.longueur; i++) {
    int s = c.l_sommets[i];
    if (!vu[s]) {
      vu[s] = true;
      res.l_sommets[k++] = s;
    }
  }
  res.l_sommets[k] = c.l_sommets[0];
  free(vu);
  return res;
}

struct Chemin christofides(struct Graphe g) {
  struct Graphe t = kruskal(g);
  int nb = 0;
  int* imp = sommets_impairs(t, &nb);
  struct Graphe gi = graphe_induit(g, nb, imp);
  struct Graphe mi = couplage(gi);

  // Report des arêtes du couplage sur les sommets d'origine de g.
  struct Graphe m = alloue_graphe(g.V);
  for (int i = 0; i < g.V * g.V; i++) m.adj[i] = 0;
  for (int i = 0; i < nb; i++) {
    for (int j = i + 1; j < nb; j++) {
      if (mi.adj[i * nb + j] != 0) {
        int u = imp[i];
        int v = imp[j];
        m.adj[u * g.V + v] = 1;
        m.adj[v * g.V + u] = 1;
      }
    }
  }

  struct Multigraphe h = multigraphe(t, m);
  struct Chemin ce = eulerien(h);
  struct Chemin ch = euler_to_hamilton(ce);

  free(imp);
  libere_graphe(t);
  libere_graphe(gi);
  libere_graphe(mi);
  libere_graphe(m);
  libere_multigraphe(h);
  libere_chemin(ce);
  return ch;
}

static void verifier_circuit_hamiltonien(struct Graphe g, struct Chemin c) {
  assert(c.longueur == g.V + 1);
  assert(c.l_sommets[0] == c.l_sommets[g.V]);
  bool* vu = calloc((size_t)g.V, sizeof(bool));
  for (int i = 0; i < g.V; i++) {
    int s = c.l_sommets[i];
    assert(s >= 0 && s < g.V);
    assert(!vu[s]);
    vu[s] = true;
  }
  free(vu);
}

int main(void) {
  // Figure 1 : A=0, B=1, C=2, D=3
  int w1[4][4] = {
    {0, 2, 1, 1},
    {2, 0, 1, 2},
    {1, 1, 0, 3},
    {1, 2, 3, 0},
  };
  struct Graphe g1 = alloue_graphe(4);
  for (int i = 0; i < 4; i++)
    for (int j = 0; j < 4; j++) g1.adj[i * 4 + j] = w1[i][j];

  struct Graphe t1 = kruskal(g1);
  assert(degre(t1, 0) == 2 && degre(t1, 1) == 1 && degre(t1, 2) == 2 && degre(t1, 3) == 1);
  int nb1 = 0;
  int* imp1 = sommets_impairs(t1, &nb1);
  assert(nb1 == 2 && imp1[0] == 1 && imp1[1] == 3);
  free(imp1);
  libere_graphe(t1);

  struct Chemin ch1 = christofides(g1);
  verifier_circuit_hamiltonien(g1, ch1);
  assert(poids_chemin(g1, ch1) == 5);
  libere_chemin(ch1);

  // Contre-exemple Q30 : BD = 100 (optimal 7, Christofides 103 > 10.5)
  g1.adj[1 * 4 + 3] = 100;
  g1.adj[3 * 4 + 1] = 100;
  struct Chemin ch_ce = christofides(g1);
  verifier_circuit_hamiltonien(g1, ch_ce);
  assert(poids_chemin(g1, ch_ce) == 103);
  libere_chemin(ch_ce);
  libere_graphe(g1);

  // Graphe métrique à 6 sommets (distances Manhattan sur 6 points du plan)
  int pts[6][2] = {{0, 0}, {2, 0}, {4, 0}, {4, 2}, {2, 2}, {0, 2}};
  struct Graphe g2 = alloue_graphe(6);
  for (int i = 0; i < 6; i++) {
    for (int j = 0; j < 6; j++) {
      int dx = abs(pts[i][0] - pts[j][0]);
      int dy = abs(pts[i][1] - pts[j][1]);
      g2.adj[i * 6 + j] = dx + dy;
    }
  }
  struct Chemin ch2 = christofides(g2);
  verifier_circuit_hamiltonien(g2, ch2);
  // Optimal = 12, garantie 3/2 * 12 = 18
  assert(poids_chemin(g2, ch2) <= 18);
  libere_chemin(ch2);
  libere_graphe(g2);

  return 0;
}
