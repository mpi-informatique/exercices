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

bool verif_fnc(const fnc *f, const bool *val) {
  /* TODO */
  return false;
}

void test_verif_sat(void) {
  int c0[] = {1, -2, 3, -4}, c1[] = {-1, 2}, c2[] = {4};
  clause cs[] = {{c0, 4}, {c1, 2}, {c2, 1}};
  fnc f = {4, 3, cs};
  bool v_ok[] = {false, true, true, false, true};
  bool v_ko[] = {false, true, false, false, true};
  assert(verif_fnc(&f, v_ok));
  assert(!verif_fnc(&f, v_ko));
}

bool verif_stable(const graphe *g, int k, const bool *c) {
  /* TODO */
  return false;
}

bool verif_clique(const graphe *g, int k, const bool *c) {
  /* TODO */
  return false;
}

bool verif_vc(const graphe *g, int k, const bool *c) {
  /* TODO */
  return false;
}

void test_verif_graphes(void) {
  graphe g = graphe_creer(4); /* triangle 0-1-2 + arête 2-3 */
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

bool verif_dom(const graphe *g, int k, const bool *c) {
  /* TODO */
  return false;
}

void test_verif_dom(void) {
  graphe g = graphe_creer(4); /* chemin 0-1-2-3 */
  for (int i = 0; i < 3; i++) graphe_ajouter_arete(&g, i, i + 1);
  assert(verif_dom(&g, 2, (bool[]){false, true, true, false}));
  assert(!verif_dom(&g, 1, (bool[]){false, true, false, false}));
  graphe_detruire(&g);
}

/* ========================================================================== */
/* Partie 2 : Chaîne FNC-SAT <=p 3-SAT <=p STABLE <=p VERTEX-COVER / CLIQUE   */
/* ========================================================================== */

fnc reduire_fnc_vers_3sat(const fnc *f) {
  /* TODO */
  return fnc_creer(0, 0);
}

void traduire_3sat_vers_fnc(const fnc *f, const bool *val3, bool *val) {
  /* TODO */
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

graphe reduire_3sat_vers_stable(const fnc *f, int *k_out) {
  /* TODO */
  *k_out = 0;
  return graphe_creer(0);
}

void traduire_stable_vers_3sat(const fnc *f, const bool *stab, bool *val) {
  /* TODO */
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

graphe reduire_stable_vers_vc(const graphe *g, int k, int *k_out) {
  /* TODO */
  *k_out = 0;
  return graphe_creer(0);
}

void traduire_vc_vers_stable(int n, const bool *vc, bool *stab) {
  /* TODO */
}

graphe reduire_stable_vers_clique(const graphe *g, int k, int *k_out) {
  /* TODO */
  *k_out = 0;
  return graphe_creer(0);
}

void test_stable_vc_clique(void) {
  graphe g = graphe_creer(5); /* cycle C5 */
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

bool resoudre_fnc_par_vc(const fnc *f, bool *val) {
  /* TODO */
  return false;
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

/* ========================================================================== */
/* Partie 3 : Réduction par gadget : VERTEX-COVER <=p DOMINATING-SET          */
/* ========================================================================== */

graphe reduire_vc_vers_dom(const graphe *g, int k, int *k_out) {
  /* TODO */
  *k_out = 0;
  return graphe_creer(0);
}

void traduire_dom_vers_vc(const graphe *g, const bool *dom, bool *vc) {
  /* TODO */
}

void test_vc_vers_dom(void) {
  graphe g = graphe_creer(6); /* triangle 0-1-2, arête 2-3, sommets isolés 4 et 5 */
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
