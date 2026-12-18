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

typedef struct {
  graphe g;
  int k;
} instance; /* instance (G, k) d'un problème de graphe */

/* Utilitaires fournis (définis dans tests.c) */
fnc fnc_creer(int nb_var, int nb_clauses);
void fnc_ajouter_clause(fnc *f, int idx, const int *lits, int taille);
void fnc_detruire(fnc *f);

graphe graphe_creer(int n);
void graphe_detruire(graphe *g);
void graphe_ajouter_arete(graphe *g, int u, int v);
bool graphe_arete(const graphe *g, int u, int v);

bool resoudre_couverture(instance x);
bool resoudre_dominant(instance x);

/* Fonctions à implémenter dans tp-reductions-np.c */
bool verif_fnc(const fnc *f, const bool *val);
bool verif_stable(instance x, const bool *c);
bool verif_clique(instance x, const bool *c);
bool verif_couverture(instance x, const bool *c);
bool verif_dominant(instance x, const bool *c);

instance reduire_stable_a_couverture(instance x);
instance reduire_stable_a_clique(instance x);

fnc reduire_fnc_a_3sat(const fnc *f);

instance reduire_3sat_a_stable(const fnc *f);

bool resoudre_fnc_par_couverture(const fnc *f);

instance reduire_couverture_a_dominant(instance x);

#endif
