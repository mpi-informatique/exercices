#import "/load.typ": competence, competences-cours, feuille-competences, public

#let chemins = if "cours" in sys.inputs {
  json(bytes(sys.inputs.cours))
} else {
  ()
}
#let fiches = if chemins.len() > 0 {
  chemins.map(chemin => public(chemin).competences)
} else {
  (
    competences-cours(
      titre: "Exemple de cours",
      competence(
        "exemple-competence",
        [Formuler une compétence attendue],
        [Méthode courte ou exemple illustrant ce qui est attendu en devoir.],
        exercices: (),
      ),
    ),
  )
}

#show: feuille-competences.with(
  titre: sys.inputs.at("titre", default: "Compétences attendues"),
  niveau: sys.inputs.at("niveau", default: "MPI"),
  selection: if "selection" in sys.inputs { json(bytes(sys.inputs.selection)) } else { none },
  url: if "url" in sys.inputs { if sys.inputs.url == "" { none } else { sys.inputs.url } } else { auto },
  cours: fiches,
)
