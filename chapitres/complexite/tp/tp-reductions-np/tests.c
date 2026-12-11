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

bool resoudre_couverture(const graphe *g, int k, bool *couv_out) {
  if (k < 0) return false;
  for (int u = 0; u < g->n; u++) couv_out[u] = false;
  return tp_test_couverture_aux(g, k, couv_out, 0);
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

bool resoudre_dominant(const graphe *g, int k, bool *dom_out) {
  if (k < 0) return false;
  for (int u = 0; u < g->n; u++) dom_out[u] = false;
  return tp_test_dominant_aux(g, k, dom_out, 0);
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
  assert(f3.nb_var == 7 && f3.nb_clauses == 7);
  for (int i = 0; i < f3.nb_clauses; i++) assert(f3.clauses[i].taille <= 3);
  bool v3[] = {false, false, false, false, false, true, true, true};
  assert(verif_fnc(&f3, v3));
  bool v[6];
  traduire_3sat_vers_fnc(&f, v3, v);
  assert(verif_fnc(&f, v));
  fnc_detruire(&f3);
}

void tp_test_3sat_vers_stable(void) {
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

void tp_test_stable_vers_couverture(void) {
  graphe g = graphe_creer(5);
  for (int i = 0; i < 5; i++) graphe_ajouter_arete(&g, i, (i + 1) % 5);
  int k_vc = 0;
  graphe g_vc = reduire_stable_vers_couverture(&g, 2, &k_vc);
  bool couv[5], stab[5];
  assert(resoudre_couverture(&g_vc, k_vc, couv) && verif_couverture(&g_vc, k_vc, couv));
  traduire_couverture_vers_stable(g.n, couv, stab);
  assert(verif_stable(&g, 2, stab));
  graphe_detruire(&g_vc);
  graphe_detruire(&g);
}

void tp_test_stable_vers_clique(void) {
  graphe g = graphe_creer(5);
  for (int i = 0; i < 5; i++) graphe_ajouter_arete(&g, i, (i + 1) % 5);
  int k_cl = 0;
  graphe g_cl = reduire_stable_vers_clique(&g, 2, &k_cl);
  bool stab[] = {true, false, true, false, false};
  assert(verif_stable(&g, 2, stab) && verif_clique(&g_cl, k_cl, stab));
  graphe_detruire(&g_cl);
  graphe_detruire(&g);
}

void tp_test_chaine_fnc_couverture(void) {
  int c0[] = {1, 2, 3, 4}, c1[] = {-1, -2}, c2[] = {-3, -4}, c3[] = {1, -3}, c4[] = {-2, 4};
  clause cs[] = {{c0, 4}, {c1, 2}, {c2, 2}, {c3, 2}, {c4, 2}};
  fnc f_sat = {4, 5, cs};
  bool val[5];
  assert(resoudre_fnc_par_couverture(&f_sat, val) && verif_fnc(&f_sat, val));
  int u0[] = {1, 2}, u1[] = {1, -2}, u2[] = {-1, 2}, u3[] = {-1, -2};
  clause cu[] = {{u0, 2}, {u1, 2}, {u2, 2}, {u3, 2}};
  fnc f_unsat = {2, 4, cu};
  assert(!resoudre_fnc_par_couverture(&f_unsat, val));
}

void tp_test_couverture_vers_dominant(void) {
  graphe g = graphe_creer(6);
  int ar[][2] = {{0, 1}, {1, 2}, {0, 2}, {2, 3}};
  for (int i = 0; i < 4; i++) graphe_ajouter_arete(&g, ar[i][0], ar[i][1]);
  int k_d = 0;
  bool dom[16], couv[6];
  graphe gd = reduire_couverture_vers_dominant(&g, 2, &k_d);
  assert(resoudre_dominant(&gd, k_d, dom) && verif_dominant(&gd, k_d, dom));
  traduire_dominant_vers_couverture(&g, dom, couv);
  assert(verif_couverture(&g, 2, couv));
  graphe_detruire(&gd);
  gd = reduire_couverture_vers_dominant(&g, 1, &k_d);
  assert(!resoudre_dominant(&gd, k_d, dom));
  graphe_detruire(&gd);
  graphe_detruire(&g);
}

bool tp_test_sat_brut(const fnc *f) {
  bool val[10];
  for (int mask = 0; mask < (1 << f->nb_var); mask++) {
    for (int i = 1; i <= f->nb_var; i++) val[i] = (mask >> (i - 1)) & 1;
    if (verif_fnc(f, val)) return true;
  }
  return false;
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
    bool couv[64], stab[64];
    bool ok_vc = resoudre_couverture(&g_vc, k_vc, couv);
    assert(ok_vc == ref);
    if (ok_vc) {
      bool val[10];
      traduire_couverture_vers_stable(g_st.n, couv, stab);
      assert(verif_stable(&g_st, k_st, stab));
      traduire_stable_vers_3sat(&f, stab, val);
      assert(verif_fnc(&f, val));
    }
    if (g_vc.n <= 10 && k_vc <= 4) {
      graphe g_dom = reduire_couverture_vers_dominant(&g_vc, k_vc, &k_dom);
      bool dom[128], couv2[64];
      bool ok_dom = resoudre_dominant(&g_dom, k_dom, dom);
      assert(ok_dom == ref);
      if (ok_dom) {
        traduire_dominant_vers_couverture(&g_vc, dom, couv2);
        assert(verif_couverture(&g_vc, k_vc, couv2));
      }
      graphe_detruire(&g_dom);
    }
    graphe_detruire(&g_vc);
    graphe_detruire(&g_st);
    fnc_detruire(&f);
  }
  fnc f_vide_cl = fnc_creer(1, 1);
  fnc_ajouter_clause(&f_vide_cl, 0, NULL, 0);
  bool val0[2];
  assert(!resoudre_fnc_par_couverture(&f_vide_cl, val0));
  fnc_detruire(&f_vide_cl);
  graphe g0 = graphe_creer(3);
  int kd = 0;
  bool dom0[4], couv0[4];
  graphe gd0 = reduire_couverture_vers_dominant(&g0, 0, &kd);
  assert(resoudre_dominant(&gd0, kd, dom0));
  traduire_dominant_vers_couverture(&g0, dom0, couv0);
  assert(verif_couverture(&g0, 0, couv0));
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
    tp_test_fnc_vers_3sat();
    tp_test_3sat_vers_stable();
    tp_test_stable_vers_couverture();
    tp_test_stable_vers_clique();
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
  else if (strcmp(cmd, "reduire_fnc_vers_3sat") == 0 || strcmp(cmd, "traduire_3sat_vers_fnc") == 0) tp_test_fnc_vers_3sat();
  else if (strcmp(cmd, "reduire_3sat_vers_stable") == 0 || strcmp(cmd, "traduire_stable_vers_3sat") == 0) tp_test_3sat_vers_stable();
  else if (strcmp(cmd, "reduire_stable_vers_couverture") == 0 || strcmp(cmd, "traduire_couverture_vers_stable") == 0) tp_test_stable_vers_couverture();
  else if (strcmp(cmd, "reduire_stable_vers_clique") == 0) tp_test_stable_vers_clique();
  else if (strcmp(cmd, "resoudre_fnc_par_couverture") == 0) tp_test_chaine_fnc_couverture();
  else if (strcmp(cmd, "reduire_couverture_vers_dominant") == 0 || strcmp(cmd, "traduire_dominant_vers_couverture") == 0) tp_test_couverture_vers_dominant();
  else {
    fprintf(stderr, "Test inconnu : %s\n", cmd);
    return 1;
  }
  printf("Test %s réussi.\n", cmd);
  return 0;
}
