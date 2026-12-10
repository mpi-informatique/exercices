#include <assert.h>
#include <stdbool.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* ========================================================================== */
/* Structures de données et outils fournis                                    */
/* ========================================================================== */

typedef struct {
  int *lits;  /* tableau de taille littéraux */
  int taille;
} clause;

typedef struct {
  int nb_var;
  int nb_clauses;
  clause *clauses; /* tableau de nb_clauses clauses */
} fnc;

typedef struct {
  int n;     /* sommets 0 .. n - 1 */
  bool *adj; /* matrice d'adjacence n*n */
} graphe;

fnc fnc_creer(int nb_var, int nb_clauses) {
  fnc f = {nb_var, nb_clauses, calloc((size_t)(nb_clauses > 0 ? nb_clauses : 1), sizeof(clause))};
  return f;
}

void fnc_ajouter_clause(fnc *f, int idx, const int *lits, int taille) {
  f->clauses[idx].taille = taille;
  f->clauses[idx].lits = malloc((size_t)(taille > 0 ? taille : 1) * sizeof(int));
  if (taille > 0) memcpy(f->clauses[idx].lits, lits, (size_t)taille * sizeof(int));
}

void fnc_detruire(fnc *f) {
  for (int i = 0; i < f->nb_clauses; i++) free(f->clauses[i].lits);
  free(f->clauses);
  f->clauses = NULL;
  f->nb_clauses = 0;
  f->nb_var = 0;
}

graphe graphe_creer(int n) {
  graphe g = {n, calloc((size_t)(n > 0 ? n * n : 1), sizeof(bool))};
  return g;
}

void graphe_detruire(graphe *g) {
  free(g->adj);
  g->adj = NULL;
  g->n = 0;
}

void graphe_ajouter_arete(graphe *g, int u, int v) {
  if (u == v || u < 0 || u >= g->n || v < 0 || v >= g->n) return;
  g->adj[u * g->n + v] = true;
  g->adj[v * g->n + u] = true;
}

bool graphe_arete(const graphe *g, int u, int v) {
  return g->adj[u * g->n + v];
}

/* ========================================================================== */
/* Solveurs exacts fournis pour tester les réductions                         */
/* ========================================================================== */

static bool vc_aux(const graphe *g, int k, bool *pris, int nb) {
  for (int u = 0; u < g->n; u++) {
    if (pris[u]) continue;
    for (int v = u + 1; v < g->n; v++) {
      if (!pris[v] && graphe_arete(g, u, v)) {
        if (nb == k) return false;
        pris[u] = true;
        if (vc_aux(g, k, pris, nb + 1)) return true;
        pris[u] = false;
        pris[v] = true;
        if (vc_aux(g, k, pris, nb + 1)) return true;
        pris[v] = false;
        return false;
      }
    }
  }
  return true;
}

bool resoudre_vc(const graphe *g, int k, bool *vc_out) {
  if (k < 0) return false;
  for (int u = 0; u < g->n; u++) vc_out[u] = false;
  return vc_aux(g, k, vc_out, 0);
}

static bool dom_aux(const graphe *g, int k, bool *pris, int nb) {
  int cible = -1;
  for (int u = 0; u < g->n; u++) {
    bool ok = pris[u];
    for (int v = 0; !ok && v < g->n; v++) {
      if (pris[v] && graphe_arete(g, u, v)) ok = true;
    }
    if (!ok) {
      cible = u;
      break;
    }
  }
  if (cible == -1) return true;
  if (nb == k) return false;
  for (int v = 0; v < g->n; v++) {
    if (v == cible || graphe_arete(g, cible, v)) {
      pris[v] = true;
      if (dom_aux(g, k, pris, nb + 1)) return true;
      pris[v] = false;
    }
  }
  return false;
}

bool resoudre_dom(const graphe *g, int k, bool *dom_out) {
  if (k < 0) return false;
  for (int u = 0; u < g->n; u++) dom_out[u] = false;
  return dom_aux(g, k, dom_out, 0);
}

/* ========================================================================== */
/* Partie 1 : Appartenance à NP et vérificateurs polynomiaux                  */
/* ========================================================================== */

static bool lit_vrai(int lit, const bool *val) {
  return (lit > 0) ? val[lit] : !val[-lit];
}

bool verif_fnc(const fnc *f, const bool *val) {
  for (int i = 0; i < f->nb_clauses; i++) {
    bool sat = false;
    for (int j = 0; j < f->clauses[i].taille; j++) {
      if (lit_vrai(f->clauses[i].lits[j], val)) {
        sat = true;
        break;
      }
    }
    if (!sat) return false;
  }
  return true;
}

static int compter(const bool *c, int n) {
  int nb = 0;
  for (int u = 0; u < n; u++) nb += c[u];
  return nb;
}

bool verif_stable(const graphe *g, int k, const bool *c) {
  if (compter(c, g->n) < k) return false;
  for (int u = 0; u < g->n; u++) {
    for (int v = u + 1; v < g->n; v++) {
      if (c[u] && c[v] && graphe_arete(g, u, v)) return false;
    }
  }
  return true;
}

bool verif_clique(const graphe *g, int k, const bool *c) {
  if (compter(c, g->n) < k) return false;
  for (int u = 0; u < g->n; u++) {
    for (int v = u + 1; v < g->n; v++) {
      if (c[u] && c[v] && !graphe_arete(g, u, v)) return false;
    }
  }
  return true;
}

bool verif_vc(const graphe *g, int k, const bool *c) {
  if (k < 0 || compter(c, g->n) > k) return false;
  for (int u = 0; u < g->n; u++) {
    for (int v = u + 1; v < g->n; v++) {
      if (graphe_arete(g, u, v) && !c[u] && !c[v]) return false;
    }
  }
  return true;
}

bool verif_dom(const graphe *g, int k, const bool *c) {
  if (k < 0 || compter(c, g->n) > k) return false;
  for (int u = 0; u < g->n; u++) {
    if (c[u]) continue;
    bool dom = false;
    for (int v = 0; !dom && v < g->n; v++) {
      if (c[v] && graphe_arete(g, u, v)) dom = true;
    }
    if (!dom) return false;
  }
  return true;
}

/* ========================================================================== */
/* Partie 2 : Chaîne FNC-SAT <=p 3-SAT <=p STABLE <=p VERTEX-COVER / CLIQUE   */
/* ========================================================================== */

fnc reduire_fnc_vers_3sat(const fnc *f) {
  int nb_cl = 0, nb_var = f->nb_var;
  for (int i = 0; i < f->nb_clauses; i++) {
    int t = f->clauses[i].taille;
    if (t <= 3) nb_cl++;
    else {
      nb_cl += t - 2;
      nb_var += t - 3;
    }
  }
  fnc f3 = fnc_creer(nb_var, nb_cl);
  int idx = 0, next_v = f->nb_var + 1;
  for (int i = 0; i < f->nb_clauses; i++) {
    int t = f->clauses[i].taille;
    const int *l = f->clauses[i].lits;
    if (t <= 3) {
      fnc_ajouter_clause(&f3, idx++, l, t);
    } else {
      int z = next_v++;
      fnc_ajouter_clause(&f3, idx++, (int[]){l[0], l[1], z}, 3);
      for (int j = 2; j < t - 2; j++) {
        int z2 = next_v++;
        fnc_ajouter_clause(&f3, idx++, (int[]){-z, l[j], z2}, 3);
        z = z2;
      }
      fnc_ajouter_clause(&f3, idx++, (int[]){-z, l[t - 2], l[t - 1]}, 3);
    }
  }
  return f3;
}

void traduire_3sat_vers_fnc(const fnc *f, const bool *val3, bool *val) {
  for (int v = 1; v <= f->nb_var; v++) val[v] = val3[v];
}

graphe reduire_3sat_vers_stable(const fnc *f, int *k_out) {
  int n = 0;
  for (int i = 0; i < f->nb_clauses; i++) {
    if (f->clauses[i].taille == 0) {
      *k_out = 1;
      return graphe_creer(0); /* clause vide : instance négative fixe */
    }
    n += f->clauses[i].taille;
  }
  int *cl = malloc((size_t)(n > 0 ? n : 1) * sizeof(int));
  int *lit = malloc((size_t)(n > 0 ? n : 1) * sizeof(int));
  int s = 0;
  for (int i = 0; i < f->nb_clauses; i++) {
    for (int j = 0; j < f->clauses[i].taille; j++) {
      cl[s] = i;
      lit[s++] = f->clauses[i].lits[j];
    }
  }
  graphe g = graphe_creer(n);
  for (int a = 0; a < n; a++) {
    for (int b = a + 1; b < n; b++) {
      if (cl[a] == cl[b] || lit[a] == -lit[b]) graphe_ajouter_arete(&g, a, b);
    }
  }
  free(cl);
  free(lit);
  *k_out = f->nb_clauses;
  return g;
}

void traduire_stable_vers_3sat(const fnc *f, const bool *stab, bool *val) {
  for (int v = 1; v <= f->nb_var; v++) val[v] = false;
  int s = 0;
  for (int i = 0; i < f->nb_clauses; i++) {
    for (int j = 0; j < f->clauses[i].taille; j++, s++) {
      if (stab[s]) {
        int l = f->clauses[i].lits[j];
        if (l > 0) val[l] = true;
        else val[-l] = false;
      }
    }
  }
}

graphe reduire_stable_vers_vc(const graphe *g, int k, int *k_out) {
  if (k > g->n) {
    graphe neg = graphe_creer(2);
    graphe_ajouter_arete(&neg, 0, 1);
    *k_out = 0;
    return neg;
  }
  graphe c = graphe_creer(g->n);
  if (g->n > 0) memcpy(c.adj, g->adj, (size_t)(g->n * g->n) * sizeof(bool));
  *k_out = (k < 0) ? g->n : g->n - k;
  return c;
}

void traduire_vc_vers_stable(int n, const bool *vc, bool *stab) {
  for (int u = 0; u < n; u++) stab[u] = !vc[u];
}

graphe reduire_stable_vers_clique(const graphe *g, int k, int *k_out) {
  graphe comp = graphe_creer(g->n);
  for (int u = 0; u < g->n; u++) {
    for (int v = u + 1; v < g->n; v++) {
      if (!graphe_arete(g, u, v)) graphe_ajouter_arete(&comp, u, v);
    }
  }
  *k_out = k;
  return comp;
}

bool resoudre_fnc_par_vc(const fnc *f, bool *val) {
  fnc f3 = reduire_fnc_vers_3sat(f);
  int k_st = 0, k_vc = 0;
  graphe g_st = reduire_3sat_vers_stable(&f3, &k_st);
  graphe g_vc = reduire_stable_vers_vc(&g_st, k_st, &k_vc);
  bool *vc = malloc((size_t)(g_vc.n > 0 ? g_vc.n : 1) * sizeof(bool));
  bool ok = resoudre_vc(&g_vc, k_vc, vc);
  if (ok) {
    bool *stab = malloc((size_t)(g_st.n > 0 ? g_st.n : 1) * sizeof(bool));
    bool *val3 = malloc((size_t)(f3.nb_var + 1) * sizeof(bool));
    traduire_vc_vers_stable(g_st.n, vc, stab);
    traduire_stable_vers_3sat(&f3, stab, val3);
    traduire_3sat_vers_fnc(f, val3, val);
    free(stab);
    free(val3);
  }
  free(vc);
  graphe_detruire(&g_vc);
  graphe_detruire(&g_st);
  fnc_detruire(&f3);
  return ok;
}

/* ========================================================================== */
/* Partie 3 : Réduction par gadget : VERTEX-COVER <=p DOMINATING-SET          */
/* ========================================================================== */

graphe reduire_vc_vers_dom(const graphe *g, int k, int *k_out) {
  if (k < 0) {
    *k_out = 0;
    return graphe_creer(1); /* instance négative fixe */
  }
  int *id = malloc((size_t)(g->n > 0 ? g->n : 1) * sizeof(int));
  int n0 = 0, m = 0;
  for (int u = 0; u < g->n; u++) {
    bool deg = false;
    for (int v = 0; v < g->n; v++) {
      if (graphe_arete(g, u, v)) {
        deg = true;
        if (u < v) m++;
      }
    }
    id[u] = deg ? n0++ : -1;
  }
  if (m == 0) {
    free(id);
    *k_out = 1;
    return graphe_creer(1); /* aucune arête : instance positive fixe */
  }
  graphe gd = graphe_creer(n0 + m);
  int w = n0;
  for (int u = 0; u < g->n; u++) {
    for (int v = u + 1; v < g->n; v++) {
      if (graphe_arete(g, u, v)) {
        graphe_ajouter_arete(&gd, id[u], id[v]);
        graphe_ajouter_arete(&gd, id[u], w);
        graphe_ajouter_arete(&gd, id[v], w);
        w++;
      }
    }
  }
  free(id);
  *k_out = k;
  return gd;
}

void traduire_dom_vers_vc(const graphe *g, const bool *dom, bool *vc) {
  for (int u = 0; u < g->n; u++) vc[u] = false;
  int n0 = 0;
  for (int u = 0; u < g->n; u++) {
    bool deg = false;
    for (int v = 0; v < g->n; v++) {
      if (graphe_arete(g, u, v)) deg = true;
    }
    if (deg) {
      if (dom[n0]) vc[u] = true;
      n0++;
    }
  }
  int w = n0;
  for (int u = 0; u < g->n; u++) {
    for (int v = u + 1; v < g->n; v++) {
      if (graphe_arete(g, u, v)) {
        if (dom[w]) vc[u] = true;
        w++;
      }
    }
  }
}

/* ========================================================================== */
/* Tests                                                                      */
/* ========================================================================== */

void test_verif_sat(void) {
  int c0[] = {1, -2, 3, -4}, c1[] = {-1, 2}, c2[] = {4};
  clause cs[] = {{c0, 4}, {c1, 2}, {c2, 1}};
  fnc f = {4, 3, cs};
  bool v_ok[] = {false, true, true, false, true};
  bool v_ko[] = {false, true, false, false, true};
  assert(verif_fnc(&f, v_ok));
  assert(!verif_fnc(&f, v_ko));
}

void test_verif_graphes(void) {
  graphe g = graphe_creer(4);
  int ar[][2] = {{0, 1}, {1, 2}, {0, 2}, {2, 3}};
  for (int i = 0; i < 4; i++) graphe_ajouter_arete(&g, ar[i][0], ar[i][1]);
  bool st[] = {true, false, false, true};
  bool cl[] = {true, true, true, false};
  bool vc[] = {true, false, true, false};
  assert(verif_stable(&g, 2, st) && !verif_stable(&g, 3, st));
  assert(verif_clique(&g, 3, cl) && !verif_clique(&g, 2, st));
  assert(verif_vc(&g, 2, vc) && !verif_vc(&g, 1, (bool[]){false, false, true, false}));
  graphe_detruire(&g);
}

void test_verif_dom(void) {
  graphe g = graphe_creer(4);
  for (int i = 0; i < 3; i++) graphe_ajouter_arete(&g, i, i + 1);
  assert(verif_dom(&g, 2, (bool[]){false, true, true, false}));
  assert(!verif_dom(&g, 1, (bool[]){false, true, false, false}));
  graphe_detruire(&g);
}

void test_fnc_vers_3sat(void) {
  int c0[] = {1, 2, 3, 4, 5}, c1[] = {-1}, c2[] = {-2}, c3[] = {-3}, c4[] = {-4};
  clause cs[] = {{c0, 5}, {c1, 1}, {c2, 1}, {c3, 1}, {c4, 1}};
  fnc f = {5, 5, cs};
  fnc f3 = reduire_fnc_vers_3sat(&f);
  assert(f3.nb_var == 7 && f3.nb_clauses == 7);
  for (int i = 0; i < f3.nb_clauses; i++) assert(f3.clauses[i].taille <= 3);
  bool v3[] = {false, false, false, false, false, true, true, true};
  assert(verif_fnc(&f3, v3));
  bool v[6];
  traduire_3sat_vers_fnc(&f, v3, v);
  assert(verif_fnc(&f, v));
  fnc_detruire(&f3);
}

void test_3sat_vers_stable(void) {
  int c0[] = {-1, 2, -3}, c1[] = {1, -2, 3}, c2[] = {1, 2, 3}, c3[] = {-1, -2};
  clause cs[] = {{c0, 3}, {c1, 3}, {c2, 3}, {c3, 2}};
  fnc f = {3, 4, cs};
  int k = 0;
  graphe g = reduire_3sat_vers_stable(&f, &k);
  assert(g.n == 11 && k == 4);
  bool stab[11] = {false};
  stab[2] = stab[3] = stab[6] = stab[10] = true;
  assert(verif_stable(&g, k, stab));
  bool val[4];
  traduire_stable_vers_3sat(&f, stab, val);
  assert(verif_fnc(&f, val));
  graphe_detruire(&g);
}

void test_stable_vc_clique(void) {
  graphe g = graphe_creer(5);
  for (int i = 0; i < 5; i++) graphe_ajouter_arete(&g, i, (i + 1) % 5);
  int k_vc = 0, k_cl = 0;
  graphe g_vc = reduire_stable_vers_vc(&g, 2, &k_vc);
  graphe g_cl = reduire_stable_vers_clique(&g, 2, &k_cl);
  bool vc[5], stab[5];
  assert(resoudre_vc(&g_vc, k_vc, vc) && verif_vc(&g_vc, k_vc, vc));
  traduire_vc_vers_stable(g.n, vc, stab);
  assert(verif_stable(&g, 2, stab));
  assert(verif_clique(&g_cl, k_cl, stab));
  graphe_detruire(&g_vc);
  graphe_detruire(&g_cl);
  graphe_detruire(&g);
}

void test_chaine_fnc_vc(void) {
  int c0[] = {1, 2, 3, 4}, c1[] = {-1, -2}, c2[] = {-3, -4}, c3[] = {1, -3}, c4[] = {-2, 4};
  clause cs[] = {{c0, 4}, {c1, 2}, {c2, 2}, {c3, 2}, {c4, 2}};
  fnc f_sat = {4, 5, cs};
  bool val[5];
  assert(resoudre_fnc_par_vc(&f_sat, val) && verif_fnc(&f_sat, val));
  int u0[] = {1, 2}, u1[] = {1, -2}, u2[] = {-1, 2}, u3[] = {-1, -2};
  clause cu[] = {{u0, 2}, {u1, 2}, {u2, 2}, {u3, 2}};
  fnc f_unsat = {2, 4, cu};
  assert(!resoudre_fnc_par_vc(&f_unsat, val));
}

void test_vc_vers_dom(void) {
  graphe g = graphe_creer(6);
  int ar[][2] = {{0, 1}, {1, 2}, {0, 2}, {2, 3}};
  for (int i = 0; i < 4; i++) graphe_ajouter_arete(&g, ar[i][0], ar[i][1]);
  int k_d = 0;
  bool dom[16], vc[6];
  graphe gd = reduire_vc_vers_dom(&g, 2, &k_d);
  assert(resoudre_dom(&gd, k_d, dom) && verif_dom(&gd, k_d, dom));
  traduire_dom_vers_vc(&g, dom, vc);
  assert(verif_vc(&g, 2, vc));
  graphe_detruire(&gd);
  gd = reduire_vc_vers_dom(&g, 1, &k_d);
  assert(!resoudre_dom(&gd, k_d, dom));
  graphe_detruire(&gd);
  graphe_detruire(&g);
}

static bool sat_brut(const fnc *f) {
  bool val[10];
  for (int mask = 0; mask < (1 << f->nb_var); mask++) {
    for (int i = 1; i <= f->nb_var; i++) val[i] = (mask >> (i - 1)) & 1;
    if (verif_fnc(f, val)) return true;
  }
  return false;
}

/* Tests croisés sur formules aléatoires et cas limites (vérif. corrigé) */
static void test_croises(void) {
  srand(42);
  for (int t = 0; t < 15; t++) {
    int v = 3;
    int m = 3 + (rand() % 3);
    fnc f = fnc_creer(v, m);
    for (int i = 0; i < m; i++) {
      int sz = 1 + (rand() % 3);
      int buf[3];
      for (int j = 0; j < sz; j++) {
        int var = 1 + (rand() % v);
        buf[j] = (rand() % 2) ? var : -var;
      }
      fnc_ajouter_clause(&f, i, buf, sz);
    }
    bool ref = sat_brut(&f);

    int k_st = 0, k_vc = 0, k_dom = 0;
    graphe g_st = reduire_3sat_vers_stable(&f, &k_st);
    graphe g_vc = reduire_stable_vers_vc(&g_st, k_st, &k_vc);
    bool vc[64], stab[64];
    bool ok_vc = resoudre_vc(&g_vc, k_vc, vc);
    assert(ok_vc == ref);
    if (ok_vc) {
      bool val[10];
      traduire_vc_vers_stable(g_st.n, vc, stab);
      assert(verif_stable(&g_st, k_st, stab));
      traduire_stable_vers_3sat(&f, stab, val);
      assert(verif_fnc(&f, val));
    }
    if (g_vc.n <= 10 && k_vc <= 4) {
      graphe g_dom = reduire_vc_vers_dom(&g_vc, k_vc, &k_dom);
      bool dom[128], vc2[64];
      bool ok_dom = resoudre_dom(&g_dom, k_dom, dom);
      assert(ok_dom == ref);
      if (ok_dom) {
        traduire_dom_vers_vc(&g_vc, dom, vc2);
        assert(verif_vc(&g_vc, k_vc, vc2));
      }
      graphe_detruire(&g_dom);
    }
    graphe_detruire(&g_vc);
    graphe_detruire(&g_st);
    fnc_detruire(&f);
  }

  /* Cas limites : clause vide, graphe sans arête */
  fnc f_vide_cl = fnc_creer(1, 1);
  fnc_ajouter_clause(&f_vide_cl, 0, NULL, 0);
  bool val0[2];
  assert(!resoudre_fnc_par_vc(&f_vide_cl, val0));
  fnc_detruire(&f_vide_cl);

  graphe g0 = graphe_creer(3);
  int kd = 0;
  bool dom0[4], vc0[4];
  graphe gd0 = reduire_vc_vers_dom(&g0, 0, &kd);
  assert(resoudre_dom(&gd0, kd, dom0));
  traduire_dom_vers_vc(&g0, dom0, vc0);
  assert(verif_vc(&g0, 0, vc0));
  graphe_detruire(&gd0);
  graphe_detruire(&g0);
}

int main(int argc, char **argv) {
  if (argc < 2) {
    test_verif_sat();
    test_verif_graphes();
    test_verif_dom();
    test_fnc_vers_3sat();
    test_3sat_vers_stable();
    test_stable_vc_clique();
    test_chaine_fnc_vc();
    test_vc_vers_dom();
    test_croises();
    printf("Tous les tests ont réussi.\n");
    return 0;
  }
  const char *cmd = argv[1];
  if (strcmp(cmd, "verif_sat") == 0) test_verif_sat();
  else if (strcmp(cmd, "verif_graphes") == 0) test_verif_graphes();
  else if (strcmp(cmd, "verif_dom") == 0) test_verif_dom();
  else if (strcmp(cmd, "fnc_3sat") == 0) test_fnc_vers_3sat();
  else if (strcmp(cmd, "3sat_stable") == 0) test_3sat_vers_stable();
  else if (strcmp(cmd, "stable_vc") == 0) test_stable_vc_clique();
  else if (strcmp(cmd, "chaine_vc") == 0) test_chaine_fnc_vc();
  else if (strcmp(cmd, "vc_dom") == 0) test_vc_vers_dom();
  else {
    fprintf(stderr, "Test inconnu : %s\n", cmd);
    return 1;
  }
  printf("Test %s réussi.\n", cmd);
  return 0;
}
