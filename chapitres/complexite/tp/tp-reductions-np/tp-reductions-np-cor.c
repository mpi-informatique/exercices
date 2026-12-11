#include "outils.h"

#include <stdlib.h>
#include <string.h>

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

bool verif_couverture(const graphe *g, int k, const bool *c) {
  if (k < 0 || compter(c, g->n) > k) return false;
  for (int u = 0; u < g->n; u++) {
    for (int v = u + 1; v < g->n; v++) {
      if (graphe_arete(g, u, v) && !c[u] && !c[v]) return false;
    }
  }
  return true;
}

bool verif_dominant(const graphe *g, int k, const bool *c) {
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
/* Partie 2 : Chaîne FNC-SAT <=p 3-SAT <=p STABLE <=p COUVERTURE / CLIQUE     */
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

graphe reduire_stable_vers_couverture(const graphe *g, int k, int *k_out) {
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

void traduire_couverture_vers_stable(int n, const bool *couv, bool *stab) {
  for (int u = 0; u < n; u++) stab[u] = !couv[u];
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

bool resoudre_fnc_par_couverture(const fnc *f, bool *val) {
  fnc f3 = reduire_fnc_vers_3sat(f);
  int k_st = 0, k_vc = 0;
  graphe g_st = reduire_3sat_vers_stable(&f3, &k_st);
  graphe g_vc = reduire_stable_vers_couverture(&g_st, k_st, &k_vc);
  bool *couv = malloc((size_t)(g_vc.n > 0 ? g_vc.n : 1) * sizeof(bool));
  bool ok = resoudre_couverture(&g_vc, k_vc, couv);
  if (ok) {
    bool *stab = malloc((size_t)(g_st.n > 0 ? g_st.n : 1) * sizeof(bool));
    bool *val3 = malloc((size_t)(f3.nb_var + 1) * sizeof(bool));
    traduire_couverture_vers_stable(g_st.n, couv, stab);
    traduire_stable_vers_3sat(&f3, stab, val3);
    traduire_3sat_vers_fnc(f, val3, val);
    free(stab);
    free(val3);
  }
  free(couv);
  graphe_detruire(&g_vc);
  graphe_detruire(&g_st);
  fnc_detruire(&f3);
  return ok;
}

/* ========================================================================== */
/* Partie 3 : Réduction par gadget : COUVERTURE <=p DOMINANT                  */
/* ========================================================================== */

graphe reduire_couverture_vers_dominant(const graphe *g, int k, int *k_out) {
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

void traduire_dominant_vers_couverture(const graphe *g, const bool *dom, bool *couv) {
  for (int u = 0; u < g->n; u++) couv[u] = false;
  int n0 = 0;
  for (int u = 0; u < g->n; u++) {
    bool deg = false;
    for (int v = 0; v < g->n; v++) {
      if (graphe_arete(g, u, v)) deg = true;
    }
    if (deg) {
      if (dom[n0]) couv[u] = true;
      n0++;
    }
  }
  int w = n0;
  for (int u = 0; u < g->n; u++) {
    for (int v = u + 1; v < g->n; v++) {
      if (graphe_arete(g, u, v)) {
        if (dom[w]) couv[u] = true;
        w++;
      }
    }
  }
}
