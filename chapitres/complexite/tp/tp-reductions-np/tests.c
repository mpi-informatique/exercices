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
  g->adj[u * g->n + v] = true;
  g->adj[v * g->n + u] = true;
}

bool graphe_arete(const graphe *g, int u, int v) {
  return g->adj[u * g->n + v];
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

bool resoudre_couverture(const instance *x) {
  if (x->k < 0) return false;
  bool *pris = calloc((size_t)(x->g.n > 0 ? x->g.n : 1), sizeof(bool));
  bool ok = tp_test_couverture_aux(&x->g, x->k, pris, 0);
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

bool resoudre_dominant(const instance *x) {
  if (x->k < 0) return false;
  bool *pris = calloc((size_t)(x->g.n > 0 ? x->g.n : 1), sizeof(bool));
  bool ok = tp_test_dominant_aux(&x->g, x->k, pris, 0);
  free(pris);
  return ok;
}

bool tp_test_resoudre_stable(const instance *x) {
  if (x->k <= 0) return true;
  if (x->k > x->g.n) return false;
  instance vc = {x->g, x->g.n - x->k};
  return resoudre_couverture(&vc);
}

bool tp_test_resoudre_clique(const instance *x) {
  int n = x->g.n;
  instance comp = {graphe_creer(n), x->k};
  for (int u = 0; u < n; u++) {
    for (int v = u + 1; v < n; v++) {
      if (!graphe_arete(&x->g, u, v)) graphe_ajouter_arete(&comp.g, u, v);
    }
  }
  bool ok = tp_test_resoudre_stable(&comp);
  graphe_detruire(&comp.g);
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
  instance x = {tp_test_graphe_ex(), 2}, y = {x.g, 3};
  bool st[] = {true, false, false, true};
  assert(verif_stable(&x, st) && !verif_stable(&y, st));
  assert(!verif_stable(&x, (bool[]){true, true, false, false}));
  graphe_detruire(&x.g);
}

void tp_test_verif_clique(void) {
  instance x = {tp_test_graphe_ex(), 3}, y = {x.g, 2};
  bool cl[] = {true, true, true, false};
  bool st[] = {true, false, false, true};
  assert(verif_clique(&x, cl) && !verif_clique(&y, st));
  graphe_detruire(&x.g);
}

void tp_test_verif_couverture(void) {
  instance x = {tp_test_graphe_ex(), 2}, y = {x.g, 1};
  bool couv[] = {true, false, true, false};
  assert(verif_couverture(&x, couv) && !verif_couverture(&y, (bool[]){false, false, true, false}));
  graphe_detruire(&x.g);
}

void tp_test_verif_dominant(void) {
  instance x = {graphe_creer(4), 2}, y = {x.g, 1};
  for (int i = 0; i < 3; i++) graphe_ajouter_arete(&x.g, i, i + 1);
  assert(verif_dominant(&x, (bool[]){false, true, true, false}));
  assert(!verif_dominant(&y, (bool[]){false, true, false, false}));
  graphe_detruire(&x.g);
}

void tp_test_fnc_a_3sat(void) {
  int c0[] = {1, 2, 3, 4, 5}, c1[] = {-1}, c2[] = {-2}, c3[] = {-3}, c4[] = {-4};
  clause cs[] = {{c0, 5}, {c1, 1}, {c2, 1}, {c3, 1}, {c4, 1}};
  fnc f = {5, 5, cs};
  fnc f3 = reduire_fnc_a_3sat(&f);
  for (int i = 0; i < f3.nb_clauses; i++) assert(f3.clauses[i].taille <= 3);
  assert(tp_test_sat_brut(&f3));
  fnc_detruire(&f3);

  int u0[] = {1, 2, 3, 4}, u1[] = {-1}, u2[] = {-2}, u3[] = {-3}, u4[] = {-4};
  clause cu[] = {{u0, 4}, {u1, 1}, {u2, 1}, {u3, 1}, {u4, 1}};
  fnc fu = {4, 5, cu};
  fnc fu3 = reduire_fnc_a_3sat(&fu);
  for (int i = 0; i < fu3.nb_clauses; i++) assert(fu3.clauses[i].taille <= 3);
  assert(!tp_test_sat_brut(&fu3));
  fnc_detruire(&fu3);
}

void tp_test_3sat_a_stable(void) {
  int c0[] = {-1, 2, -3}, c1[] = {1, -2, 3}, c2[] = {1, 2, 3}, c3[] = {-1, -2};
  clause cs[] = {{c0, 3}, {c1, 3}, {c2, 3}, {c3, 2}};
  fnc f = {3, 4, cs};
  instance r = reduire_3sat_a_stable(&f);
  assert(tp_test_resoudre_stable(&r));
  graphe_detruire(&r.g);

  int u0[] = {1, 2}, u1[] = {1, -2}, u2[] = {-1, 2}, u3[] = {-1, -2};
  clause cu[] = {{u0, 2}, {u1, 2}, {u2, 2}, {u3, 2}};
  fnc fu = {2, 4, cu};
  r = reduire_3sat_a_stable(&fu);
  assert(!tp_test_resoudre_stable(&r));
  graphe_detruire(&r.g);

  fnc fv = fnc_creer(1, 1);
  fnc_ajouter_clause(&fv, 0, NULL, 0);
  r = reduire_3sat_a_stable(&fv);
  assert(!tp_test_resoudre_stable(&r));
  graphe_detruire(&r.g);
  fnc_detruire(&fv);
}

graphe tp_test_cycle5(void) {
  graphe g = graphe_creer(5);
  for (int i = 0; i < 5; i++) graphe_ajouter_arete(&g, i, (i + 1) % 5);
  return g;
}

void tp_test_stable_a_couverture(void) {
  graphe g = tp_test_cycle5();
  int ks[] = {2, 3, 6, -1};
  bool att[] = {true, false, false, true};
  for (int i = 0; i < 4; i++) {
    instance x = {g, ks[i]};
    instance r = reduire_stable_a_couverture(&x);
    assert(resoudre_couverture(&r) == att[i]);
    graphe_detruire(&r.g);
  }
  graphe_detruire(&g);
}

void tp_test_stable_a_clique(void) {
  graphe g = tp_test_cycle5();
  int ks[] = {2, 3};
  bool att[] = {true, false};
  for (int i = 0; i < 2; i++) {
    instance x = {g, ks[i]};
    instance r = reduire_stable_a_clique(&x);
    assert(tp_test_resoudre_clique(&r) == att[i]);
    graphe_detruire(&r.g);
  }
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

void tp_test_couverture_a_dominant(void) {
  graphe g = graphe_creer(6);
  int ar[][2] = {{0, 1}, {1, 2}, {0, 2}, {2, 3}};
  for (int i = 0; i < 4; i++) graphe_ajouter_arete(&g, ar[i][0], ar[i][1]);
  int ks[] = {2, 1, -1};
  bool att[] = {true, false, false};
  for (int i = 0; i < 3; i++) {
    instance x = {g, ks[i]};
    instance r = reduire_couverture_a_dominant(&x);
    assert(resoudre_dominant(&r) == att[i]);
    graphe_detruire(&r.g);
  }
  graphe_detruire(&g);

  instance x0 = {graphe_creer(3), 0};
  instance r = reduire_couverture_a_dominant(&x0);
  assert(resoudre_dominant(&r));
  graphe_detruire(&r.g);
  graphe_detruire(&x0.g);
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
    instance st = reduire_3sat_a_stable(&f);
    instance vc = reduire_stable_a_couverture(&st);
    assert(resoudre_couverture(&vc) == ref);
    if (vc.g.n <= 10 && vc.k <= 4) {
      instance dom = reduire_couverture_a_dominant(&vc);
      assert(resoudre_dominant(&dom) == ref);
      graphe_detruire(&dom.g);
    }
    graphe_detruire(&vc.g);
    graphe_detruire(&st.g);
    fnc_detruire(&f);
  }
  fnc f_vide_cl = fnc_creer(1, 1);
  fnc_ajouter_clause(&f_vide_cl, 0, NULL, 0);
  assert(!resoudre_fnc_par_couverture(&f_vide_cl));
  fnc_detruire(&f_vide_cl);
}

int main(int argc, char **argv) {
  if (argc < 2) {
    tp_test_verif_fnc();
    tp_test_verif_stable();
    tp_test_verif_clique();
    tp_test_verif_couverture();
    tp_test_verif_dominant();
    tp_test_stable_a_couverture();
    tp_test_stable_a_clique();
    tp_test_fnc_a_3sat();
    tp_test_3sat_a_stable();
    tp_test_chaine_fnc_couverture();
    tp_test_couverture_a_dominant();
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
  else if (strcmp(cmd, "reduire_fnc_a_3sat") == 0) tp_test_fnc_a_3sat();
  else if (strcmp(cmd, "reduire_3sat_a_stable") == 0) tp_test_3sat_a_stable();
  else if (strcmp(cmd, "reduire_stable_a_couverture") == 0) tp_test_stable_a_couverture();
  else if (strcmp(cmd, "reduire_stable_a_clique") == 0) tp_test_stable_a_clique();
  else if (strcmp(cmd, "resoudre_fnc_par_couverture") == 0) tp_test_chaine_fnc_couverture();
  else if (strcmp(cmd, "reduire_couverture_a_dominant") == 0) tp_test_couverture_a_dominant();
  else {
    fprintf(stderr, "Test inconnu : %s\n", cmd);
    return 1;
  }
  printf("Test %s réussi.\n", cmd);
  return 0;
}
