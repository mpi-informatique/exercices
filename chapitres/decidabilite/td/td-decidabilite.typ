#import "/load.typ": est-corrige, feuille
#import "/chapitres/decidabilite/exercices/decidable-ou-indecidable.typ": ex as decidable-ou-indecidable
#import "/chapitres/decidabilite/exercices/arret-universel-existentiel.typ": ex as arret-universel-existentiel
#import "/chapitres/decidabilite/exercices/stabilites-et-enumerations.typ": ex as stabilites-et-enumerations
#import "/chapitres/decidabilite/exercices/correspondance-de-post.typ": ex as correspondance-de-post
#import "/chapitres/decidabilite/exercices/castor-affaire.typ": ex as castor-affaire

#show: feuille.with(
  type: "td",
  titre: "TD – Décidabilité",
  niveau: "MPI",
  auteur: "Q. Fortier",
  exercices: (
    decidable-ou-indecidable,
    arret-universel-existentiel,
    stabilites-et-enumerations,
    correspondance-de-post,
    castor-affaire,
  ),
  corrige: est-corrige(),
  nouvelle-page: false,
)
