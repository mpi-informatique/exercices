#include "outils.h"

#include <assert.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* ========================================================================== */
/* Utilitaires sur les formules et les graphes                                */
/* ========================================================================== */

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
  g->adj[u + v * g->n] = true;
  g->adj[v + u * g->n] = true;
}

bool graphe_arete(const graphe *g, int u, int v) {
  return g->adj[u + v * g->n];
}

/* ========================================================================== */
/* Solveurs exacts pour tester les réductions                                 */
/* ========================================================================== */

bool tp_test_couverture_aux(const graphe *g, int k, bool *pris, int nb) {
  for (int u = 0; u < g->n; u++) {
    if (pris[u]) continue;
    for (int v = u + 1; v < g->n; v++) {
      if (!pris[v] && graphe_arete(g, u, v)) {
        if (nb == k) return false;
        pris[u] = true;
        if (tp_test_couverture_aux(g, k, pris, nb + 1)) return true;
        pris[u] = false;
        pris[v] = true;
        if (tp_test_couverture_aux(g, k, pris, nb + 1)) return true;
        pris[v] = false;
        return false;
      }
    }
  }
  return true;
}

bool resoudre_couverture(const graphe *g, int k) {
  if (k < 0) return false;
  bool *pris = calloc((size_t)(g->n > 0 ? g->n : 1), sizeof(bool));
  bool ok = tp_test_couverture_aux(g, k, pris, 0);
  free(pris);
  return ok;
}

bool tp_test_dominant_aux(const graphe *g, int k, bool *pris, int nb) {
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
      if (tp_test_dominant_aux(g, k, pris, nb + 1)) return true;
      pris[v] = false;
    }
  }
  return false;
}

bool resoudre_dominant(const graphe *g, int k) {
  if (k < 0) return false;
  bool *pris = calloc((size_t)(g->n > 0 ? g->n : 1), sizeof(bool));
  bool ok = tp_test_dominant_aux(g, k, pris, 0);
  free(pris);
  return ok;
}

bool tp_test_resoudre_stable(const graphe *g, int k) {
  if (k <= 0) return true;
  if (k > g->n) return false;
  return resoudre_couverture(g, g->n - k);
}

bool tp_test_resoudre_clique(const graphe *g, int k) {
  graphe comp = graphe_creer(g->n);
  for (int u = 0; u < g->n; u++) {
    for (int v = u + 1; v < g->n; v++) {
      if (!graphe_arete(g, u, v)) graphe_ajouter_arete(&comp, u, v);
    }
  }
  bool ok = tp_test_resoudre_stable(&comp, k);
  graphe_detruire(&comp);
  return ok;
}

bool tp_test_sat_brut(const fnc *f) {
  bool *val = calloc((size_t)(f->nb_var + 1), sizeof(bool));
  bool ok = false;
  for (int mask = 0; mask < (1 << f->nb_var); mask++) {
    for (int i = 1; i <= f->nb_var; i++) val[i] = (mask >> (i - 1)) & 1;
    if (verif_fnc(f, val)) {
      ok = true;
      break;
    }
  }
  free(val);
  return ok;
}

/* ========================================================================== */
/* Jeux de tests                                                              */
/* ========================================================================== */

void tp_test_verif_fnc(void) {
  int c0[] = {1, -2, 3, -4}, c1[] = {-1, 2}, c2[] = {4};
  clause cs[] = {{c0, 4}, {c1, 2}, {c2, 1}};
  fnc f = {4, 3, cs};
  bool v_ok[] = {false, true, true, false, true};
  bool v_ko[] = {false, true, false, false, true};
  assert(verif_fnc(&f, v_ok));
  assert(!verif_fnc(&f, v_ko));
}

graphe tp_test_graphe_ex(void) {
  graphe g = graphe_creer(4);
  int ar[][2] = {{0, 1}, {1, 2}, {0, 2}, {2, 3}};
  for (int i = 0; i < 4; i++) graphe_ajouter_arete(&g, ar[i][0], ar[i][1]);
  return g;
}

void tp_test_verif_stable(void) {
  graphe g = tp_test_graphe_ex();
  bool st[] = {true, false, false, true};
  assert(verif_stable(&g, 2, st) && !verif_stable(&g, 3, st));
  assert(!verif_stable(&g, 2, (bool[]){true, true, false, false}));
  graphe_detruire(&g);
}

void tp_test_verif_clique(void) {
  graphe g = tp_test_graphe_ex();
  bool cl[] = {true, true, true, false};
  bool st[] = {true, false, false, true};
  assert(verif_clique(&g, 3, cl) && !verif_clique(&g, 2, st));
  graphe_detruire(&g);
}

void tp_test_verif_couverture(void) {
  graphe g = tp_test_graphe_ex();
  bool couv[] = {true, false, true, false};
  assert(verif_couverture(&g, 2, couv) && !verif_couverture(&g, 1, (bool[]){false, false, true, false}));
  graphe_detruire(&g);
}

void tp_test_verif_dominant(void) {
  graphe g = graphe_creer(4);
  for (int i = 0; i < 3; i++) graphe_ajouter_arete(&g, i, i + 1);
  assert(verif_dominant(&g, 2, (bool[]){false, true, true, false}));
  assert(!verif_dominant(&g, 1, (bool[]){false, true, false, false}));
  graphe_detruire(&g);
}

void tp_test_fnc_vers_3sat(void) {
  int c0[] = {1, 2, 3, 4, 5}, c1[] = {-1}, c2[] = {-2}, c3[] = {-3}, c4[] = {-4};
  clause cs[] = {{c0, 5}, {c1, 1}, {c2, 1}, {c3, 1}, {c4, 1}};
  fnc f = {5, 5, cs};
  fnc f3 = reduire_fnc_vers_3sat(&f);
  for (int i = 0; i < f3.nb_clauses; i++) assert(f3.clauses[i].taille <= 3);
  assert(tp_test_sat_brut(&f3));
  fnc_detruire(&f3);

  int u0[] = {1, 2, 3, 4}, u1[] = {-1}, u2[] = {-2}, u3[] = {-3}, u4[] = {-4};
  clause cu[] = {{u0, 4}, {u1, 1}, {u2, 1}, {u3, 1}, {u4, 1}};
  fnc fu = {4, 5, cu};
  fnc fu3 = reduire_fnc_vers_3sat(&fu);
  for (int i = 0; i < fu3.nb_clauses; i++) assert(fu3.clauses[i].taille <= 3);
  assert(!tp_test_sat_brut(&fu3));
  fnc_detruire(&fu3);
}

void tp_test_3sat_vers_stable(void) {
  int c0[] = {-1, 2, -3}, c1[] = {1, -2, 3}, c2[] = {1, 2, 3}, c3[] = {-1, -2};
  clause cs[] = {{c0, 3}, {c1, 3}, {c2, 3}, {c3, 2}};
  fnc f = {3, 4, cs};
  int k = 0;
  graphe g = reduire_3sat_vers_stable(&f, &k);
  assert(tp_test_resoudre_stable(&g, k));
  graphe_detruire(&g);

  int u0[] = {1, 2}, u1[] = {1, -2}, u2[] = {-1, 2}, u3[] = {-1, -2};
  clause cu[] = {{u0, 2}, {u1, 2}, {u2, 2}, {u3, 2}};
  fnc fu = {2, 4, cu};
  g = reduire_3sat_vers_stable(&fu, &k);
  assert(!tp_test_resoudre_stable(&g, k));
  graphe_detruire(&g);

  fnc fv = fnc_creer(1, 1);
  fnc_ajouter_clause(&fv, 0, NULL, 0);
  g = reduire_3sat_vers_stable(&fv, &k);
  assert(!tp_test_resoudre_stable(&g, k));
  graphe_detruire(&g);
  fnc_detruire(&fv);
}

void tp_test_stable_vers_couverture(void) {
  graphe g = graphe_creer(5);
  for (int i = 0; i < 5; i++) graphe_ajouter_arete(&g, i, (i + 1) % 5);
  int k_vc = 0;
  graphe g_vc = reduire_stable_vers_couverture(&g, 2, &k_vc);
  assert(resoudre_couverture(&g_vc, k_vc));
  graphe_detruire(&g_vc);

  g_vc = reduire_stable_vers_couverture(&g, 3, &k_vc);
  assert(!resoudre_couverture(&g_vc, k_vc));
  graphe_detruire(&g_vc);

  g_vc = reduire_stable_vers_couverture(&g, 6, &k_vc);
  assert(!resoudre_couverture(&g_vc, k_vc));
  graphe_detruire(&g_vc);

  g_vc = reduire_stable_vers_couverture(&g, -1, &k_vc);
  assert(resoudre_couverture(&g_vc, k_vc));
  graphe_detruire(&g_vc);
  graphe_detruire(&g);
}

void tp_test_stable_vers_clique(void) {
  graphe g = graphe_creer(5);
  for (int i = 0; i < 5; i++) graphe_ajouter_arete(&g, i, (i + 1) % 5);
  int k_cl = 0;
  graphe g_cl = reduire_stable_vers_clique(&g, 2, &k_cl);
  assert(tp_test_resoudre_clique(&g_cl, k_cl));
  graphe_detruire(&g_cl);

  g_cl = reduire_stable_vers_clique(&g, 3, &k_cl);
  assert(!tp_test_resoudre_clique(&g_cl, k_cl));
  graphe_detruire(&g_cl);
  graphe_detruire(&g);
}

void tp_test_chaine_fnc_couverture(void) {
  int c0[] = {1, 2, 3, 4}, c1[] = {-1, -2}, c2[] = {-3, -4}, c3[] = {1, -3}, c4[] = {-2, 4};
  clause cs[] = {{c0, 4}, {c1, 2}, {c2, 2}, {c3, 2}, {c4, 2}};
  fnc f_sat = {4, 5, cs};
  assert(resoudre_fnc_par_couverture(&f_sat));
  int u0[] = {1, 2}, u1[] = {1, -2}, u2[] = {-1, 2}, u3[] = {-1, -2};
  clause cu[] = {{u0, 2}, {u1, 2}, {u2, 2}, {u3, 2}};
  fnc f_unsat = {2, 4, cu};
  assert(!resoudre_fnc_par_couverture(&f_unsat));
}

void tp_test_couverture_vers_dominant(void) {
  graphe g = graphe_creer(6);
  int ar[][2] = {{0, 1}, {1, 2}, {0, 2}, {2, 3}};
  for (int i = 0; i < 4; i++) graphe_ajouter_arete(&g, ar[i][0], ar[i][1]);
  int k_d = 0;
  graphe gd = reduire_couverture_vers_dominant(&g, 2, &k_d);
  assert(resoudre_dominant(&gd, k_d));
  graphe_detruire(&gd);

  gd = reduire_couverture_vers_dominant(&g, 1, &k_d);
  assert(!resoudre_dominant(&gd, k_d));
  graphe_detruire(&gd);

  gd = reduire_couverture_vers_dominant(&g, -1, &k_d);
  assert(!resoudre_dominant(&gd, k_d));
  graphe_detruire(&gd);
  graphe_detruire(&g);

  graphe g0 = graphe_creer(3);
  gd = reduire_couverture_vers_dominant(&g0, 0, &k_d);
  assert(resoudre_dominant(&gd, k_d));
  graphe_detruire(&gd);
  graphe_detruire(&g0);
}

void tp_test_croises(void) {
  srand(42);
  for (int t = 0; t < 15; t++) {
    int v = 3, m = 3 + (rand() % 3);
    fnc f = fnc_creer(v, m);
    for (int i = 0; i < m; i++) {
      int sz = 1 + (rand() % 3), buf[3];
      for (int j = 0; j < sz; j++) {
        int var = 1 + (rand() % v);
        buf[j] = (rand() % 2) ? var : -var;
      }
      fnc_ajouter_clause(&f, i, buf, sz);
    }
    bool ref = tp_test_sat_brut(&f);
    int k_st = 0, k_vc = 0, k_dom = 0;
    graphe g_st = reduire_3sat_vers_stable(&f, &k_st);
    graphe g_vc = reduire_stable_vers_couverture(&g_st, k_st, &k_vc);
    assert(resoudre_couverture(&g_vc, k_vc) == ref);
    if (g_vc.n <= 10 && k_vc <= 4) {
      graphe g_dom = reduire_couverture_vers_dominant(&g_vc, k_vc, &k_dom);
      assert(resoudre_dominant(&g_dom, k_dom) == ref);
      graphe_detruire(&g_dom);
    }
    graphe_detruire(&g_vc);
    graphe_detruire(&g_st);
    fnc_detruire(&f);
  }
  fnc f_vide_cl = fnc_creer(1, 1);
  fnc_ajouter_clause(&f_vide_cl, 0, NULL, 0);
  assert(!resoudre_fnc_par_couverture(&f_vide_cl));
  fnc_detruire(&f_vide_cl);
  graphe g0 = graphe_creer(3);
  int kd = 0;
  graphe gd0 = reduire_couverture_vers_dominant(&g0, 0, &kd);
  assert(resoudre_dominant(&gd0, kd));
  graphe_detruire(&gd0);
  graphe_detruire(&g0);
}

int main(int argc, char **argv) {
  if (argc < 2) {
    tp_test_verif_fnc();
    tp_test_verif_stable();
    tp_test_verif_clique();
    tp_test_verif_couverture();
    tp_test_verif_dominant();
    tp_test_stable_vers_couverture();
    tp_test_stable_vers_clique();
    tp_test_fnc_vers_3sat();
    tp_test_3sat_vers_stable();
    tp_test_chaine_fnc_couverture();
    tp_test_couverture_vers_dominant();
    tp_test_croises();
    printf("Tous les tests ont réussi.\n");
    return 0;
  }
  const char *cmd = argv[1];
  if (strcmp(cmd, "verif_fnc") == 0) tp_test_verif_fnc();
  else if (strcmp(cmd, "verif_stable") == 0) tp_test_verif_stable();
  else if (strcmp(cmd, "verif_clique") == 0) tp_test_verif_clique();
  else if (strcmp(cmd, "verif_couverture") == 0) tp_test_verif_couverture();
  else if (strcmp(cmd, "verif_dominant") == 0) tp_test_verif_dominant();
  else if (strcmp(cmd, "reduire_fnc_vers_3sat") == 0) tp_test_fnc_vers_3sat();
  else if (strcmp(cmd, "reduire_3sat_vers_stable") == 0) tp_test_3sat_vers_stable();
  else if (strcmp(cmd, "reduire_stable_vers_couverture") == 0) tp_test_stable_vers_couverture();
  else if (strcmp(cmd, "reduire_stable_vers_clique") == 0) tp_test_stable_vers_clique();
  else if (strcmp(cmd, "resoudre_fnc_par_couverture") == 0) tp_test_chaine_fnc_couverture();
  else if (strcmp(cmd, "reduire_couverture_vers_dominant") == 0) tp_test_couverture_vers_dominant();
  else {
    fprintf(stderr, "Test inconnu : %s\n", cmd);
    return 1;
  }
  printf("Test %s réussi.\n", cmd);
  return 0;
}
