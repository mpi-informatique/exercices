#import "/load.typ": feuille
#import "preliminaires.typ": ex as prelim
#import "machines-turing-preuve.typ": ex as turing

#let sujet = (
  titre: "Logique et machines de Turing",
  exercices: (prelim, turing),
  bareme: none,
)
#let corrige = sys.inputs.at("corrige", default: "false") == "true"

#show: feuille.with(
  type: "devoir",
  titre: sujet.titre,
  niveau: "MPI",
  auteur: "Q. Fortier",
  duree: (4, 0),
  exercices: sujet.exercices,
  bareme: sujet.bareme,
  espacement: if corrige { 0.85em } else { 1.15em },
  corrige: corrige,
)
