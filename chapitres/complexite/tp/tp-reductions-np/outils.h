#ifndef OUTILS_H
#define OUTILS_H

#include <stdbool.h>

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
  bool *adj; /* matrice d'adjacence n*n linéarisée */
} graphe;

/* Utilitaires fournis (définis dans tests.c) */
fnc fnc_creer(int nb_var, int nb_clauses);
void fnc_ajouter_clause(fnc *f, int idx, const int *lits, int taille);
void fnc_detruire(fnc *f);

graphe graphe_creer(int n);
void graphe_detruire(graphe *g);
void graphe_ajouter_arete(graphe *g, int u, int v);
bool graphe_arete(const graphe *g, int u, int v);

bool resoudre_couverture(const graphe *g, int k, bool *couv_out);
bool resoudre_dominant(const graphe *g, int k, bool *dom_out);

/* Fonctions à implémenter dans tp-reductions-np.c */
bool verif_fnc(const fnc *f, const bool *val);
bool verif_stable(const graphe *g, int k, const bool *c);
bool verif_clique(const graphe *g, int k, const bool *c);
bool verif_couverture(const graphe *g, int k, const bool *c);
bool verif_dominant(const graphe *g, int k, const bool *c);

fnc reduire_fnc_vers_3sat(const fnc *f);
void traduire_3sat_vers_fnc(const fnc *f, const bool *val3, bool *val);

graphe reduire_3sat_vers_stable(const fnc *f, int *k_out);
void traduire_stable_vers_3sat(const fnc *f, const bool *stab, bool *val);

graphe reduire_stable_vers_couverture(const graphe *g, int k, int *k_out);
void traduire_couverture_vers_stable(int n, const bool *couv, bool *stab);
graphe reduire_stable_vers_clique(const graphe *g, int k, int *k_out);

bool resoudre_fnc_par_couverture(const fnc *f, bool *val);

graphe reduire_couverture_vers_dominant(const graphe *g, int k, int *k_out);
void traduire_dominant_vers_couverture(const graphe *g, const bool *dom, bool *couv);

#endif
