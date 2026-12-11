#include "outils.h"

#include <stdlib.h>
#include <string.h>

/* ========================================================================== */
/* Partie 1 : Appartenance à NP et vérificateurs polynomiaux                  */
/* ========================================================================== */

bool verif_fnc(const fnc *f, const bool *val) {
  /* TODO */
  return false;
}

bool verif_stable(const graphe *g, int k, const bool *c) {
  /* TODO */
  return false;
}

bool verif_clique(const graphe *g, int k, const bool *c) {
  /* TODO */
  return false;
}

bool verif_couverture(const graphe *g, int k, const bool *c) {
  /* TODO */
  return false;
}

bool verif_dominant(const graphe *g, int k, const bool *c) {
  /* TODO */
  return false;
}

/* ========================================================================== */
/* Partie 2 : Chaîne FNC-SAT <=p 3-SAT <=p STABLE <=p COUVERTURE / CLIQUE     */
/* ========================================================================== */

fnc reduire_fnc_vers_3sat(const fnc *f) {
  /* TODO */
  return fnc_creer(0, 0);
}

void traduire_3sat_vers_fnc(const fnc *f, const bool *val3, bool *val) {
  /* TODO */
}

graphe reduire_3sat_vers_stable(const fnc *f, int *k_out) {
  /* TODO */
  *k_out = 0;
  return graphe_creer(0);
}

void traduire_stable_vers_3sat(const fnc *f, const bool *stab, bool *val) {
  /* TODO */
}

graphe reduire_stable_vers_couverture(const graphe *g, int k, int *k_out) {
  /* TODO */
  *k_out = 0;
  return graphe_creer(0);
}

void traduire_couverture_vers_stable(int n, const bool *couv, bool *stab) {
  /* TODO */
}

graphe reduire_stable_vers_clique(const graphe *g, int k, int *k_out) {
  /* TODO */
  *k_out = 0;
  return graphe_creer(0);
}

bool resoudre_fnc_par_couverture(const fnc *f, bool *val) {
  /* TODO */
  return false;
}

/* ========================================================================== */
/* Partie 3 : Réduction par gadget : COUVERTURE <=p DOMINANT                  */
/* ========================================================================== */

graphe reduire_couverture_vers_dominant(const graphe *g, int k, int *k_out) {
  /* TODO */
  *k_out = 0;
  return graphe_creer(0);
}

void traduire_dominant_vers_couverture(const graphe *g, const bool *dom, bool *couv) {
  /* TODO */
}
