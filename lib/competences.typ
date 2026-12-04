#import "document.typ": auteur-par-defaut, couleur-liens, document-pedagogique, icone-lien, lien

#let exercices-par-competence = json("exercices-competences.json")
#let url-site = "https://mpi-informatique.github.io/exercices/"

/// Construit l'URL du site filtrée sur un ensemble de compétences.
///
/// - ids (array): Identifiants de compétences.
/// - types (array, none): Types de ressources à conserver (`none` pour tous).
/// -> str
#let url-competences(ids, types: ("exercice", "td", "concours")) = {
  let params = ()
  if types != none and types.len() > 0 {
    params.push("type=" + types.join(","))
  }
  if ids.len() > 0 {
    params.push("competences=" + ids.join(","))
  }
  if params.len() == 0 { url-site } else { url-site + "?" + params.join("&") }
}

#let symbole-lien = [#sym.wj#h(0.15em)#icone-lien]

#let titre-avec-lien(titre, url) = if url != none {
  link(url, text(fill: couleur-liens)[#titre#symbole-lien])
} else {
  titre
}

/// Décrit une compétence attendue avec une méthode, un piège ou un court exemple.
/// Si `exercices` vaut `auto`, les exercices publics associés sont lus dans l'index généré.
///
/// - id (str): Identifiant unique de la compétence (déclaré dans `lib/meta.typ`).
/// - titre (content, str): Intitulé de la compétence.
/// - corps (content): Méthode, piège classique ou exemple concis.
/// - exercices (array, auto): Liste manuelle de couples `(id: ..., titre: ...)` ou `auto`.
/// -> dictionary
#let competence(id, titre, corps, exercices: auto) = {
  assert(type(id) == str and id != "", message: "L'identifiant d'une compétence doit être une chaîne non vide")
  assert(type(titre) in (content, str), message: "Le titre d'une compétence doit être du texte ou du contenu Typst")
  assert(type(corps) == content, message: "Le corps d'une compétence doit être un bloc Typst")
  assert(
    exercices == auto or type(exercices) == array,
    message: "exercices doit valoir auto ou un tableau de couples (id, titre)",
  )
  (id: id, titre: titre, corps: corps, exercices: exercices)
}

/// Regroupe les compétences d'un cours.
///
/// - titre (str, none): Titre du cours (réutilisable dans `cours-et-presentation` et `feuille-competences`).
/// - cours (str, none): Identifiant du cours sur le site (ex. `"cours-decidabilite"`).
/// - ..items (arguments): Compétences créées avec `competence`.
/// -> dictionary
#let competences-cours(titre: none, cours: none, ..items) = {
  assert(items.named().len() == 0, message: "Arguments nommés inconnus dans competences-cours")
  let liste = items.pos()
  assert(liste.len() > 0, message: "competences-cours attend au moins une compétence")
  let vus = ()
  for item in liste {
    assert(
      type(item) == dictionary and "id" in item and "titre" in item and "corps" in item,
      message: "Utiliser competence(...) dans competences-cours",
    )
    assert(item.id not in vus, message: "Compétence dupliquée : " + item.id)
    vus.push(item.id)
  }
  (titre: titre, cours: cours, liste: liste)
}

/// Extrait les identifiants des compétences d'une fiche (`()` si `none`).
///
/// - fiche (dictionary, none): Données retournées par `competences-cours`.
/// -> array
#let ids-competences(fiche) = {
  if fiche == none { () } else { fiche.liste.map(c => c.id) }
}

/// Affiche les compétences d'un cours et les liens vers les exercices publics associés.
///
/// - fiche (dictionary): Données produites par `competences-cours`.
/// - afficher-titre (bool): Afficher un titre de section pour le cours.
/// - selection (array, none): Identifiants à conserver (`none` pour tout afficher).
/// - exercices-index (dictionary, auto): Index `{id: ((id, titre), ...)}` ; `auto` lit l'index de la banque.
/// -> content
#let afficher-competences(
  fiche,
  afficher-titre: false,
  selection: none,
  exercices-index: auto,
) = {
  let index = if exercices-index == auto { exercices-par-competence } else { exercices-index }
  let items = if selection == none { fiche.liste } else { fiche.liste.filter(c => c.id in selection) }
  if items.len() == 0 { return [] }
  if afficher-titre and fiche.titre != none {
    heading(level: 1, numbering: none)[
      #link(url-competences(items.map(c => c.id)), text(fill: couleur-liens)[#fiche.titre#symbole-lien])
      #if fiche.cours != none {
        [#h(0.4em)#text(size: 0.8em, weight: "regular")[(#lien(fiche.cours)[cours#symbole-lien])]]
      }
    ]
  }
  for item in items {
    let exos = if item.exercices == auto { index.at(item.id, default: ()) } else { item.exercices }
    block(width: 100%, breakable: false, above: 0.7em, below: 1em, {
      block(sticky: true, below: .75em)[
        - #link(url-competences((item.id,)), text(fill: couleur-liens, weight: "bold")[#item.titre#symbole-lien])
      ]
      block(
        width: 100%,
        inset: (left: 0.75em, top: 0.05em, bottom: 0.1em),
        stroke: (left: 1.2pt + luma(205)),
        {
          item.corps
          // if exos.len() > 0 {
          //   block(above: 0.75em, below: 0pt, text(size: 0.92em)[
          //     *Exercices :* #exos.map(ex => lien(ex.id)[#ex.titre]).join([ · ])
          //   ])
          // }
        },
      )
    })
  }
}

/// Met en page la fiche de compétences d'un unique cours en A4 et publie `<document-meta>`.
///
/// - fiche (dictionary): Données produites par `competences-cours`.
/// - titre (str): Titre du cours.
/// - niveau (str, none): Niveau affiché.
/// - auteur (str, none): Auteur.
/// - taille (length): Taille du texte.
/// - url (str, auto, none): Lien vers la sélection d'exercices (`auto` génère l'URL filtrée sur les compétences).
/// -> content
#let cours-competences(fiche, titre: "Cours", niveau: none, auteur: auteur-par-defaut, taille: 10pt, url: auto) = {
  assert(fiche != none, message: "Ce cours ne définit pas de compétences")
  let ids = ids-competences(fiche)
  let cible = if url == auto { if ids.len() > 0 { url-competences(ids) } else { none } } else { url }
  show: document-pedagogique.with(
    titre: titre + " – Compétences",
    titre-entete: titre-avec-lien(titre + " – Compétences", cible),
    niveau: niveau,
    auteur: auteur,
    taille: taille,
  )
  [#metadata((
    type: "cours",
    titre: titre,
    niveau: niveau,
    corrige: false,
    competences: ids,
  )) <document-meta>]
  afficher-competences(fiche, afficher-titre: false)
}

/// Compose un document réunissant les compétences de plusieurs cours, par exemple en vue d'un devoir.
///
/// - titre (str): Titre du document.
/// - niveau (str, none): Niveau affiché dans l'en-tête.
/// - auteur (str, none): Auteur.
/// - taille (length): Taille du texte.
/// - selection (array, none): Identifiants de compétences à retenir (`none` pour toutes).
/// - url (str, auto, none): Lien vers la sélection d'exercices (`auto` génère l'URL filtrée sur les compétences).
/// - cours (array): Liste de fiches produites par `competences-cours`.
/// - body (content): Introduction ou remarques éventuelles affichées avant les compétences.
/// -> content
#let feuille-competences(
  titre: "Compétences",
  niveau: "MPI",
  auteur: auteur-par-defaut,
  taille: 10pt,
  selection: none,
  url: auto,
  cours: (),
  body,
) = {
  assert(
    type(cours) == array and cours.len() > 0,
    message: "feuille-competences attend au moins une fiche de compétences",
  )
  let ids = cours.map(ids-competences).flatten()
  let ids-filtres = if selection == none { ids } else { ids.filter(id => id in selection) }
  let cible = if url == auto { if ids-filtres.len() > 0 { url-competences(ids-filtres) } else { none } } else { url }
  show: document-pedagogique.with(
    titre: titre,
    titre-entete: titre-avec-lien(titre, cible),
    niveau: niveau,
    auteur: auteur,
    taille: taille,
  )
  [#metadata((type: "competences", titre: titre, niveau: niveau, competences: ids-filtres)) <document-meta>]
  body
  for fiche in cours {
    afficher-competences(fiche, afficher-titre: true, selection: selection)
  }
}
