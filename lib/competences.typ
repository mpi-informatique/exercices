#import "document.typ": auteur-par-defaut, couleur-liens, document-pedagogique, lien
#import "meta.typ": competences-programme

#let exercices-par-competence = json("exercices-competences.json")

/// Décrit une compétence attendue avec sa définition ou son exemple.
/// Si `exercices` vaut `auto`, les exercices publics associés sont lus dans l'index généré.
///
/// - id (str): Identifiant unique de la compétence (déclaré dans `lib/meta.typ`).
/// - titre (content, str): Intitulé de la compétence.
/// - corps (content): Définition, méthode ou exemple illustrant la compétence.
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

/// Regroupe l'extrait du programme officiel et les compétences d'un cours.
///
/// - titre (str, none): Titre du cours (utilisé dans une feuille multi-cours).
/// - cours (str, none): Identifiant du cours sur le site (ex. `"cours-decidabilite"`).
/// - programme (content, none): Extrait du programme officiel.
/// - ..items (arguments): Compétences créées avec `competence`.
/// -> dictionary
#let competences-cours(titre: none, cours: none, programme: none, ..items) = {
  assert(items.named().len() == 0, message: "Arguments nommés inconnus dans competences-cours")
  let liste = items.pos()
  assert(liste.len() > 0, message: "competences-cours attend au moins une compétence")
  let vus = ()
  for item in liste {
    assert(type(item) == dictionary and "id" in item and "titre" in item and "corps" in item, message: "Utiliser competence(...) dans competences-cours")
    assert(item.id not in vus, message: "Compétence dupliquée : " + item.id)
    vus.push(item.id)
  }
  (titre: titre, cours: cours, programme: programme, liste: liste)
}

/// Extrait les identifiants des compétences d'une fiche (`()` si `none`).
///
/// - fiche (dictionary, none): Données retournées par `competences-cours`.
/// -> array
#let ids-competences(fiche) = {
  if fiche == none { () } else { fiche.liste.map(c => c.id) }
}

/// Met en forme un extrait du programme officiel (Notions / Commentaires / Mise en œuvre).
///
/// - reference (str, content, none): Section et page du programme officiel.
/// - intro (content, none): Texte introductif officiel.
/// - lignes (array): Couples `([Notions], [Commentaires])`.
/// - mise-en-oeuvre (content, none): Encadré « Mise en œuvre » éventuel.
/// -> content
#let extrait-programme(reference: none, intro: none, lignes: (), mise-en-oeuvre: none) = {
  block(
    width: 100%,
    fill: luma(97%),
    stroke: 0.5pt + luma(195),
    radius: 2pt,
    inset: 0.7em,
    above: 0.5em,
    below: 0.9em,
    {
      set text(size: 0.9em)
      set par(leading: 0.55em)
      block(sticky: true, below: 0.45em)[
        #text(weight: "bold", fill: couleur-liens)[Programme officiel#if reference != none [ -- #reference]]
      ]
      if intro != none {
        block(below: 0.5em, intro)
      }
      if lignes.len() > 0 or mise-en-oeuvre != none {
        table(
          columns: (1fr, 1.55fr),
          align: left + top,
          inset: (x: 0.5em, y: 0.35em),
          stroke: 0.4pt + luma(195),
          fill: (_, y) => if y == 0 { luma(92%) } else { white },
          table.header([*Notions*], [*Commentaires*]),
          ..lignes.flatten(),
          ..if mise-en-oeuvre != none {
            (
              table.cell(colspan: 2, fill: luma(95%))[
                *Mise en œuvre.* #mise-en-oeuvre
              ],
            )
          } else { () },
        )
      }
    },
  )
}

/// Affiche les compétences d'un cours, son extrait du programme et les liens vers les exercices.
///
/// - fiche (dictionary): Données produites par `competences-cours`.
/// - afficher-titre (bool): Afficher un titre de section pour le cours.
/// - inclure-programme (bool): Inclure l'extrait du programme officiel.
/// - selection (array, none): Identifiants à conserver (`none` pour tout afficher).
/// - exercices-index (dictionary, auto): Index `{id: ((id, titre), ...)}` ; `auto` lit l'index de la banque.
/// -> content
#let afficher-competences(
  fiche,
  afficher-titre: false,
  inclure-programme: true,
  selection: none,
  exercices-index: auto,
) = {
  let index = if exercices-index == auto { exercices-par-competence } else { exercices-index }
  let items = if selection == none { fiche.liste } else { fiche.liste.filter(c => c.id in selection) }
  if items.len() == 0 { return [] }
  if afficher-titre and fiche.titre != none {
    heading(level: 1, numbering: none)[
      #if fiche.cours != none { lien(fiche.cours)[#fiche.titre] } else { fiche.titre }
    ]
  }
  if inclure-programme and fiche.programme != none {
    fiche.programme
  }
  for item in items {
    let exos = if item.exercices == auto { index.at(item.id, default: ()) } else { item.exercices }
    block(width: 100%, breakable: false, above: 0.8em, below: 0.6em, {
      block(sticky: true, below: 0.35em)[
        #text(fill: couleur-liens, weight: "bold")[#box(baseline: 0.05em, text(size: 0.95em)[$square.stroked$]) #h(0.25em) #item.titre]
      ]
      block(
        width: 100%,
        inset: (left: 0.75em, top: 0.1em, bottom: 0.15em),
        stroke: (left: 1.2pt + luma(205)),
        {
          item.corps
          if exos.len() > 0 {
            block(above: 0.45em, below: 0pt, text(size: 0.92em)[
              *Exercices :* #exos.map(ex => lien(ex.id)[#ex.titre]).join([ · ])
            ])
          }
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
/// -> content
#let cours-competences(fiche, titre: "Cours", niveau: none, auteur: auteur-par-defaut, taille: 10pt) = {
  assert(fiche != none, message: "Ce cours ne définit pas de compétences")
  show: document-pedagogique.with(
    titre: titre + " – Compétences",
    niveau: niveau,
    auteur: auteur,
    taille: taille,
  )
  [#metadata((type: "cours", titre: titre, niveau: niveau, corrige: false, competences: ids-competences(fiche))) <document-meta>]
  afficher-competences(fiche, afficher-titre: false, inclure-programme: true)
}

/// Compose un document réunissant les compétences de plusieurs cours, par exemple en vue d'un devoir.
///
/// - titre (str): Titre du document.
/// - niveau (str, none): Niveau affiché dans l'en-tête.
/// - auteur (str, none): Auteur.
/// - taille (length): Taille du texte.
/// - inclure-programme (bool): Inclure les extraits du programme officiel de chaque cours.
/// - selection (array, none): Identifiants de compétences à retenir (`none` pour toutes).
/// - cours (array): Liste de fiches produites par `competences-cours`.
/// - body (content): Introduction ou remarques éventuelles affichées avant les compétences.
/// -> content
#let feuille-competences(
  titre: "Compétences",
  niveau: "MPI",
  auteur: auteur-par-defaut,
  taille: 10pt,
  inclure-programme: true,
  selection: none,
  cours: (),
  body,
) = {
  assert(type(cours) == array and cours.len() > 0, message: "feuille-competences attend au moins une fiche de compétences")
  let ids = cours.map(ids-competences).flatten()
  let ids-filtres = if selection == none { ids } else { ids.filter(id => id in selection) }
  show: document-pedagogique.with(
    titre: titre,
    niveau: niveau,
    auteur: auteur,
    taille: taille,
  )
  [#metadata((type: "competences", titre: titre, niveau: niveau, competences: ids-filtres)) <document-meta>]
  body
  for fiche in cours {
    afficher-competences(fiche, afficher-titre: true, inclure-programme: inclure-programme, selection: selection)
  }
}
