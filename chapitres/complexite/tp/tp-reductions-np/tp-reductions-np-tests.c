#include "outils.h"

#include <assert.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* ========================================================================== */
/* Utilitaires fournis (déclarés dans outils.h)                               */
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

static bool _tp_couverture_aux(const graphe *g, int k, bool *pris, int nb) {
  for (int u = 0; u < g->n; u++) {
    if (pris[u]) continue;
    for (int v = u + 1; v < g->n; v++) {
      if (!pris[v] && graphe_arete(g, u, v)) {
        if (nb == k) return false;
        pris[u] = true;
        if (_tp_couverture_aux(g, k, pris, nb + 1)) return true;
        pris[u] = false;
        pris[v] = true;
        if (_tp_couverture_aux(g, k, pris, nb + 1)) return true;
        pris[v] = false;
        return false;
      }
    }
  }
  return true;
}

bool resoudre_couverture(instance x) {
  if (x.k < 0) return false;
  bool *pris = calloc((size_t)(x.g.n > 0 ? x.g.n : 1), sizeof(bool));
  bool ok = _tp_couverture_aux(&x.g, x.k, pris, 0);
  free(pris);
  return ok;
}

static bool _tp_dominant_aux(const graphe *g, int k, bool *pris, int nb) {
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
      if (_tp_dominant_aux(g, k, pris, nb + 1)) return true;
      pris[v] = false;
    }
  }
  return false;
}

bool resoudre_dominant(instance x) {
  if (x.k < 0) return false;
  bool *pris = calloc((size_t)(x.g.n > 0 ? x.g.n : 1), sizeof(bool));
  bool ok = _tp_dominant_aux(&x.g, x.k, pris, 0);
  free(pris);
  return ok;
}

static bool _tp_resoudre_stable(instance x) {
  if (x.k <= 0) return true;
  if (x.k > x.g.n) return false;
  instance vc = {x.g, x.g.n - x.k};
  return resoudre_couverture(vc);
}

static bool _tp_resoudre_clique(instance x) {
  int n = x.g.n;
  instance comp = {graphe_creer(n), x.k};
  for (int u = 0; u < n; u++) {
    for (int v = u + 1; v < n; v++) {
      if (!graphe_arete(&x.g, u, v)) graphe_ajouter_arete(&comp.g, u, v);
    }
  }
  bool ok = _tp_resoudre_stable(comp);
  graphe_detruire(&comp.g);
  return ok;
}

static bool _tp_verif_fnc_ref(const fnc *f, const bool *val) {
  for (int i = 0; i < f->nb_clauses; i++) {
    bool sat = false;
    for (int j = 0; j < f->clauses[i].taille; j++) {
      int lit = f->clauses[i].lits[j];
      if ((lit > 0) ? val[lit] : !val[-lit]) {
        sat = true;
        break;
      }
    }
    if (!sat) return false;
  }
  return true;
}

static bool _tp_sat_brut(const fnc *f) {
  bool *val = calloc((size_t)(f->nb_var + 1), sizeof(bool));
  bool ok = false;
  for (int mask = 0; mask < (1 << f->nb_var); mask++) {
    for (int i = 1; i <= f->nb_var; i++) val[i] = (mask >> (i - 1)) & 1;
    if (_tp_verif_fnc_ref(f, val)) {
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

static graphe _tp_graphe_ex(void) {
  graphe g = graphe_creer(4);
  int ar[][2] = {{0, 1}, {1, 2}, {0, 2}, {2, 3}};
  for (int i = 0; i < 4; i++) graphe_ajouter_arete(&g, ar[i][0], ar[i][1]);
  return g;
}

static graphe _tp_cycle5(void) {
  graphe g = graphe_creer(5);
  for (int i = 0; i < 5; i++) graphe_ajouter_arete(&g, i, (i + 1) % 5);
  return g;
}

static void _tp_test_verif_fnc(void) {
  int c0[] = {1, -2, 3, -4}, c1[] = {-1, 2}, c2[] = {4};
  clause cs[] = {{c0, 4}, {c1, 2}, {c2, 1}};
  fnc f = {4, 3, cs};
  bool v_ok[] = {false, true, true, false, true};
  bool v_ko[] = {false, true, false, false, true};
  assert(verif_fnc(&f, v_ok));
  assert(!verif_fnc(&f, v_ko));
}

static void _tp_test_verif_stable(void) {
  instance x = {_tp_graphe_ex(), 2}, y = {x.g, 3};
  bool st[] = {true, false, false, true};
  assert(verif_stable(x, st) && !verif_stable(y, st));
  assert(!verif_stable(x, (bool[]){true, true, false, false}));
  graphe_detruire(&x.g);
}

static void _tp_test_verif_clique(void) {
  instance x = {_tp_graphe_ex(), 3}, y = {x.g, 2};
  bool cl[] = {true, true, true, false};
  bool st[] = {true, false, false, true};
  assert(verif_clique(x, cl) && !verif_clique(y, st));
  graphe_detruire(&x.g);
}

static void _tp_test_verif_couverture(void) {
  instance x = {_tp_graphe_ex(), 2}, y = {x.g, 1};
  bool couv[] = {true, false, true, false};
  assert(verif_couverture(x, couv) && !verif_couverture(y, (bool[]){false, false, true, false}));
  graphe_detruire(&x.g);
}

static void _tp_test_verif_dominant(void) {
  instance x = {graphe_creer(4), 2}, y = {x.g, 1};
  for (int i = 0; i < 3; i++) graphe_ajouter_arete(&x.g, i, i + 1);
  assert(verif_dominant(x, (bool[]){false, true, true, false}));
  assert(!verif_dominant(y, (bool[]){false, true, false, false}));
  graphe_detruire(&x.g);
}

static void _tp_test_stable_a_couverture(void) {
  graphe g = _tp_cycle5();
  int ks[] = {2, 3, 6, -1};
  bool att[] = {true, false, false, true};
  for (int i = 0; i < 4; i++) {
    instance x = {g, ks[i]};
    instance r = reduire_stable_a_couverture(x);
    assert(resoudre_couverture(r) == att[i]);
    graphe_detruire(&r.g);
  }
  graphe_detruire(&g);
}

static void _tp_test_stable_a_clique(void) {
  graphe g = _tp_cycle5();
  int ks[] = {2, 3};
  bool att[] = {true, false};
  for (int i = 0; i < 2; i++) {
    instance x = {g, ks[i]};
    instance r = reduire_stable_a_clique(x);
    assert(_tp_resoudre_clique(r) == att[i]);
    graphe_detruire(&r.g);
  }
  graphe_detruire(&g);
}

static void _tp_test_fnc_a_3sat(void) {
  int c0[] = {1, 2, 3, 4, 5}, c1[] = {-1}, c2[] = {-2}, c3[] = {-3}, c4[] = {-4};
  clause cs[] = {{c0, 5}, {c1, 1}, {c2, 1}, {c3, 1}, {c4, 1}};
  fnc f = {5, 5, cs};
  fnc f3 = reduire_fnc_a_3sat(&f);
  assert(f3.nb_clauses > 0);
  for (int i = 0; i < f3.nb_clauses; i++) assert(f3.clauses[i].taille <= 3);
  assert(_tp_sat_brut(&f3));
  fnc_detruire(&f3);

  int u0[] = {1, 2, 3, 4}, u1[] = {-1}, u2[] = {-2}, u3[] = {-3}, u4[] = {-4};
  clause cu[] = {{u0, 4}, {u1, 1}, {u2, 1}, {u3, 1}, {u4, 1}};
  fnc fu = {4, 5, cu};
  fnc fu3 = reduire_fnc_a_3sat(&fu);
  assert(fu3.nb_clauses > 0);
  for (int i = 0; i < fu3.nb_clauses; i++) assert(fu3.clauses[i].taille <= 3);
  assert(!_tp_sat_brut(&fu3));
  fnc_detruire(&fu3);
}

static void _tp_test_3sat_a_stable(void) {
  int c0[] = {-1, 2, -3}, c1[] = {1, -2, 3}, c2[] = {1, 2, 3}, c3[] = {-1, -2};
  clause cs[] = {{c0, 3}, {c1, 3}, {c2, 3}, {c3, 2}};
  fnc f = {3, 4, cs};
  instance r = reduire_3sat_a_stable(&f);
  assert(r.g.n > 0);
  assert(_tp_resoudre_stable(r));
  graphe_detruire(&r.g);

  int u0[] = {1, 2}, u1[] = {1, -2}, u2[] = {-1, 2}, u3[] = {-1, -2};
  clause cu[] = {{u0, 2}, {u1, 2}, {u2, 2}, {u3, 2}};
  fnc fu = {2, 4, cu};
  r = reduire_3sat_a_stable(&fu);
  assert(!_tp_resoudre_stable(r));
  graphe_detruire(&r.g);

  fnc fv = fnc_creer(1, 1);
  fnc_ajouter_clause(&fv, 0, NULL, 0);
  r = reduire_3sat_a_stable(&fv);
  assert(!_tp_resoudre_stable(r));
  graphe_detruire(&r.g);
  fnc_detruire(&fv);
}

static void _tp_test_chaine_fnc_couverture(void) {
  int c0[] = {1, 2, 3, 4}, c1[] = {-1, -2}, c2[] = {-3, -4}, c3[] = {1, -3}, c4[] = {-2, 4};
  clause cs[] = {{c0, 4}, {c1, 2}, {c2, 2}, {c3, 2}, {c4, 2}};
  fnc f_sat = {4, 5, cs};
  assert(resoudre_fnc_par_couverture(&f_sat));
  int u0[] = {1, 2}, u1[] = {1, -2}, u2[] = {-1, 2}, u3[] = {-1, -2};
  clause cu[] = {{u0, 2}, {u1, 2}, {u2, 2}, {u3, 2}};
  fnc f_unsat = {2, 4, cu};
  assert(!resoudre_fnc_par_couverture(&f_unsat));
}

static void _tp_test_couverture_a_dominant(void) {
  graphe g = graphe_creer(6);
  int ar[][2] = {{0, 1}, {1, 2}, {0, 2}, {2, 3}};
  for (int i = 0; i < 4; i++) graphe_ajouter_arete(&g, ar[i][0], ar[i][1]);
  int ks[] = {2, 1, -1};
  bool att[] = {true, false, false};
  for (int i = 0; i < 3; i++) {
    instance x = {g, ks[i]};
    instance r = reduire_couverture_a_dominant(x);
    assert(resoudre_dominant(r) == att[i]);
    graphe_detruire(&r.g);
  }
  graphe_detruire(&g);

  instance x0 = {graphe_creer(3), 0};
  instance r = reduire_couverture_a_dominant(x0);
  assert(resoudre_dominant(r));
  graphe_detruire(&r.g);
  graphe_detruire(&x0.g);
}

static void _tp_test_croises(void) {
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
    bool ref = _tp_sat_brut(&f);
    instance st = reduire_3sat_a_stable(&f);
    instance vc = reduire_stable_a_couverture(st);
    assert(resoudre_couverture(vc) == ref);
    if (vc.g.n <= 10 && vc.k <= 4) {
      instance dom = reduire_couverture_a_dominant(vc);
      assert(resoudre_dominant(dom) == ref);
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
  const char *noms[] = {
    "verif_fnc",
    "verif_stable",
    "verif_clique",
    "verif_couverture",
    "verif_dominant",
    "reduire_stable_a_couverture",
    "reduire_stable_a_clique",
    "reduire_fnc_a_3sat",
    "reduire_3sat_a_stable",
    "resoudre_fnc_par_couverture",
    "reduire_couverture_a_dominant",
    "croises",
  };
  void (*fns[])(void) = {
    _tp_test_verif_fnc,
    _tp_test_verif_stable,
    _tp_test_verif_clique,
    _tp_test_verif_couverture,
    _tp_test_verif_dominant,
    _tp_test_stable_a_couverture,
    _tp_test_stable_a_clique,
    _tp_test_fnc_a_3sat,
    _tp_test_3sat_a_stable,
    _tp_test_chaine_fnc_couverture,
    _tp_test_couverture_a_dominant,
    _tp_test_croises,
  };
  int nb = (int)(sizeof(noms) / sizeof(noms[0]));
  if (argc == 2 && strcmp(argv[1], "--list") == 0) {
    for (int i = 0; i < nb; i++) printf("%s\n", noms[i]);
    return 0;
  }
  int debut = argc == 2 ? atoi(argv[1]) : 0;
  int fin = argc == 2 ? debut + 1 : nb;
  if (debut < 0 || fin > nb) return 2;
  for (int i = debut; i < fin; i++) {
    fns[i]();
    printf("[TEST] PASS %s\n", noms[i]);
  }
  return 0;
}
