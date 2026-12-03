#import "/load.typ": competence, competences-cours, extrait-programme, feuille-competences, public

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
      programme: extrait-programme(
        reference: "§ 6.1, p. 15",
        lignes: (([Notion du programme.], [Commentaire associé.]),),
      ),
      competence(
        "exemple-competence",
        [Formuler une compétence attendue],
        [Définition courte ou exemple illustrant ce qui est attendu en devoir.],
        exercices: (),
      ),
    ),
  )
}

#show: feuille-competences.with(
  titre: sys.inputs.at("titre", default: "Compétences attendues"),
  niveau: sys.inputs.at("niveau", default: "MPI"),
  inclure-programme: sys.inputs.at("programme", default: "true") == "true",
  selection: if "selection" in sys.inputs { json(bytes(sys.inputs.selection)) } else { none },
  cours: fiches,
)
