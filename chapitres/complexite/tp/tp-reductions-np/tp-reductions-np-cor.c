#include "outils.h"

#include <stdlib.h>
#include <string.h>

/* ========================================================================== */
/* Partie 1 : Appartenance à NP et vérificateurs polynomiaux                  */
/* ========================================================================== */

bool lit_vrai(int lit, const bool *val) {
  return (lit > 0) ? val[lit] : !val[-lit];
}

bool verif_fnc(const fnc *f, const bool *val) {
  for (int i = 0; i < f->nb_clauses; i++) {
    bool sat = false;
    for (int j = 0; j < f->clauses[i].taille; j++)
      if (lit_vrai(f->clauses[i].lits[j], val)) {
        sat = true;
        break;
      }
    if (!sat) return false;
  }
  return true;
}

int compter(const bool *c, int n) {
  int nb = 0;
  for (int u = 0; u < n; u++) nb += c[u];
  return nb;
}

bool verif_stable(const instance *x, const bool *c) {
  const graphe *g = &x->g;
  if (compter(c, g->n) < x->k) return false;
  for (int u = 0; u < g->n; u++)
    for (int v = u + 1; v < g->n; v++)
      if (c[u] && c[v] && graphe_arete(g, u, v)) return false;
  return true;
}

bool verif_clique(const instance *x, const bool *c) {
  const graphe *g = &x->g;
  if (compter(c, g->n) < x->k) return false;
  for (int u = 0; u < g->n; u++)
    for (int v = u + 1; v < g->n; v++)
      if (c[u] && c[v] && !graphe_arete(g, u, v)) return false;
  return true;
}

bool verif_couverture(const instance *x, const bool *c) {
  const graphe *g = &x->g;
  if (x->k < 0 || compter(c, g->n) > x->k) return false;
  for (int u = 0; u < g->n; u++)
    for (int v = u + 1; v < g->n; v++)
      if (graphe_arete(g, u, v) && !c[u] && !c[v]) return false;
  return true;
}

bool verif_dominant(const instance *x, const bool *c) {
  const graphe *g = &x->g;
  if (x->k < 0 || compter(c, g->n) > x->k) return false;
  for (int u = 0; u < g->n; u++) {
    if (c[u]) continue;
    bool dom = false;
    for (int v = 0; !dom && v < g->n; v++)
      if (c[v] && graphe_arete(g, u, v)) dom = true;
    if (!dom) return false;
  }
  return true;
}

/* ========================================================================== */
/* Partie 2 : Chaîne FNC-SAT <=p 3-SAT <=p STABLE <=p COUVERTURE / CLIQUE     */
/* ========================================================================== */

instance reduire_stable_a_couverture(const instance *x) {
  const graphe *g = &x->g;
  if (x->k > g->n) {
    instance neg = {graphe_creer(2), 0};
    graphe_ajouter_arete(&neg.g, 0, 1);
    return neg;
  }
  instance r = {graphe_creer(g->n), (x->k < 0) ? g->n : g->n - x->k};
  if (g->n > 0) memcpy(r.g.adj, g->adj, (size_t)(g->n * g->n) * sizeof(bool));
  return r;
}

instance reduire_stable_a_clique(const instance *x) {
  const graphe *g = &x->g;
  instance r = {graphe_creer(g->n), x->k};
  for (int u = 0; u < g->n; u++)
    for (int v = u + 1; v < g->n; v++)
      if (!graphe_arete(g, u, v)) graphe_ajouter_arete(&r.g, u, v);
  return r;
}

fnc reduire_fnc_a_3sat(const fnc *f) {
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
    if (t <= 3) fnc_ajouter_clause(&f3, idx++, l, t);
    else {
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

instance reduire_3sat_a_stable(const fnc *f) {
  int n = 0;
  for (int i = 0; i < f->nb_clauses; i++) {
    if (f->clauses[i].taille == 0) return (instance){graphe_creer(0), 1}; /* clause vide : instance négative fixe */
    n += f->clauses[i].taille;
  }
  int *cl = malloc((size_t)(n > 0 ? n : 1) * sizeof(int));
  int *lit = malloc((size_t)(n > 0 ? n : 1) * sizeof(int));
  int s = 0;
  for (int i = 0; i < f->nb_clauses; i++)
    for (int j = 0; j < f->clauses[i].taille; j++) {
      cl[s] = i;
      lit[s++] = f->clauses[i].lits[j];
    }
  instance r = {graphe_creer(n), f->nb_clauses};
  for (int a = 0; a < n; a++)
    for (int b = a + 1; b < n; b++)
      if (cl[a] == cl[b] || lit[a] == -lit[b]) graphe_ajouter_arete(&r.g, a, b);
  free(cl);
  free(lit);
  return r;
}

bool resoudre_fnc_par_couverture(const fnc *f) {
  fnc f3 = reduire_fnc_a_3sat(f);
  instance st = reduire_3sat_a_stable(&f3);
  instance vc = reduire_stable_a_couverture(&st);
  bool ok = resoudre_couverture(&vc);
  graphe_detruire(&vc.g);
  graphe_detruire(&st.g);
  fnc_detruire(&f3);
  return ok;
}

/* ========================================================================== */
/* Partie 3 : Réduction par gadget : COUVERTURE <=p DOMINANT                  */
/* ========================================================================== */

instance reduire_couverture_a_dominant(const instance *x) {
  const graphe *g = &x->g;
  if (x->k < 0) return (instance){graphe_creer(1), 0}; /* instance négative fixe */
  int *id = malloc((size_t)(g->n > 0 ? g->n : 1) * sizeof(int));
  int n0 = 0, m = 0;
  for (int u = 0; u < g->n; u++) {
    bool deg = false;
    for (int v = 0; v < g->n; v++)
      if (graphe_arete(g, u, v)) {
        deg = true;
        if (u < v) m++;
      }
    id[u] = deg ? n0++ : -1;
  }
  if (m == 0) {
    free(id);
    return (instance){graphe_creer(1), 1}; /* aucune arête : instance positive fixe */
  }
  instance r = {graphe_creer(n0 + m), x->k};
  int w = n0;
  for (int u = 0; u < g->n; u++)
    for (int v = u + 1; v < g->n; v++)
      if (graphe_arete(g, u, v)) {
        graphe_ajouter_arete(&r.g, id[u], id[v]);
        graphe_ajouter_arete(&r.g, id[u], w);
        graphe_ajouter_arete(&r.g, id[v], w);
        w++;
      }
  free(id);
  return r;
}
