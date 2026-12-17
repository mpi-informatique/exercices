#import "/load.typ": est-corrige, feuille
#import "/chapitres/complexite/exercices/k-color.typ": ex as k-color
#import "/chapitres/complexite/exercices/cloture-p-np.typ": ex as cloture-p-np
#import "/chapitres/complexite/exercices/ensembles-dominants/ensembles-dominants.typ": ex as ensembles-dominants

#show: feuille.with(
  type: "td",
  titre: "TD – Complexité",
  niveau: "MPI",
  auteur: "Q. Fortier",
  exercices: (
    k-color,
    cloture-p-np,
    (..ensembles-dominants, nouvelle-page: not est-corrige()),
  ),
  corrige: est-corrige(),
  nouvelle-page: false,
)
