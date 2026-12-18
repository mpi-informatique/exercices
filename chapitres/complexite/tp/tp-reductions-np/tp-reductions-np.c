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

bool verif_stable(const instance *x, const bool *c) {
  /* TODO */
  return false;
}

bool verif_clique(const instance *x, const bool *c) {
  /* TODO */
  return false;
}

bool verif_couverture(const instance *x, const bool *c) {
  /* TODO */
  return false;
}

bool verif_dominant(const instance *x, const bool *c) {
  /* TODO */
  return false;
}

/* ========================================================================== */
/* Partie 2 : Chaîne FNC-SAT <=p 3-SAT <=p STABLE <=p COUVERTURE / CLIQUE     */
/* ========================================================================== */

instance reduire_stable_a_couverture(const instance *x) {
  /* TODO */
  return (instance){graphe_creer(0), 0};
}

instance reduire_stable_a_clique(const instance *x) {
  /* TODO */
  return (instance){graphe_creer(0), 0};
}

fnc reduire_fnc_a_3sat(const fnc *f) {
  /* TODO */
  return fnc_creer(0, 0);
}

instance reduire_3sat_a_stable(const fnc *f) {
  /* TODO */
  return (instance){graphe_creer(0), 0};
}

bool resoudre_fnc_par_couverture(const fnc *f) {
  /* TODO */
  return false;
}

/* ========================================================================== */
/* Partie 3 : Réduction par gadget : COUVERTURE <=p DOMINANT                  */
/* ========================================================================== */

instance reduire_couverture_a_dominant(const instance *x) {
  /* TODO */
  return (instance){graphe_creer(0), 0};
}
