#import "options.typ": est-competences, est-corrige, est-presentation
#import "blocs.typ": composer-solution, solution
#import "competences.typ": cours-competences, ids-competences
#import "document.typ": auteur-par-defaut, document-pedagogique
#import "meta.typ": chapitres-programme

/// Applique la mise en page d'un cours A4 et publie `<document-meta>`.
/// L'entrée système `corrige=true` active le corrigé et complète le titre.
/// L'entrée système `format=competences` compose la fiche de compétences du cours.
///
/// - titre (str): Titre du cours.
/// - niveau (str, none): Niveau affiché.
/// - auteur (str, none): Auteur.
/// - taille (length): Taille du texte.
/// - competences (dictionary, none): Compétences produites par `competences-cours`.
/// - chapitres (array): Chapitres du programme couverts par le cours (issus de `chapitres-programme`).
/// - body (content): Contenu du cours.
/// -> content
#let cours(titre: "Cours", niveau: none, auteur: auteur-par-defaut, taille: 10pt, competences: none, chapitres: (), body) = {
  assert(
    type(chapitres) == array and chapitres.all(c => c in chapitres-programme),
    message: "chapitres doit contenir uniquement des valeurs de chapitres-programme",
  )
  if est-competences() {
    return cours-competences(competences, titre: titre, niveau: niveau, auteur: auteur, taille: taille)
  }
  let corrige = est-corrige()
  show: document-pedagogique.with(
    titre: titre + if corrige { " – Corrigé" } else { "" },
    niveau: niveau,
    auteur: auteur,
    taille: taille,
  )
  // Sans Touying, composer directement les solutions encore présentes sous forme de marques.
  show metadata: it => if type(it.value) == dictionary and it.value.at("fn", default: none) == composer-solution {
    composer-solution(..it.value.args)
  } else {
    it
  }
  [#metadata((type: "cours", titre: titre, niveau: niveau, corrige: corrige, competences: ids-competences(competences), chapitres: chapitres)) <document-meta>]
  body
}

/// Force un saut de page uniquement dans le cours non corrigé.
/// Sans effet dans le corrigé et dans la présentation.
///
/// -> content, none
#let saut-page-cours() = {
  if not est-presentation() and not est-corrige() { pagebreak() }
}
