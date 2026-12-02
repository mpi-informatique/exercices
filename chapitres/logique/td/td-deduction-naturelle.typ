#import "/load.typ": est-corrige, feuille
#import "/chapitres/logique/exercices/ccp-deduction.typ": ex as ccp
#import "/chapitres/logique/exercices/lois-de-morgan.typ": ex as morgan
#import "/chapitres/logique/exercices/quantificateurs.typ": ex as quantificateurs
#import "/chapitres/logique/exercices/completude.typ": ex as completude
#import "/chapitres/logique/exercices/compacite.typ": ex as compacite

#show: feuille.with(
  type: "td",
  titre: "TD – Déduction naturelle",
  niveau: "MPI",
  auteur: "Q. Fortier",
  exercices: (ccp, morgan, quantificateurs, completude, compacite),
  corrige: est-corrige(),
  nouvelle-page: false,
)
