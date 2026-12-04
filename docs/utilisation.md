# Utiliser la banque

## Démarrage

Les [commandes essentielles](../README.md#démarrer) se lancent depuis la racine, dans `nix develop .`. `flake.lock` verrouille les outils et les packages Typst.

Le [socle OCaml/C](https://github.com/mpi-informatique/tp-environnement) est partagé avec la bibliothèque et les TP ; ce dépôt ajoute les outils Typst. La fonction `lib.typst system` expose ces outils, les polices et les packages aux autres environnements, notamment au profil `enseignant` du dépôt privé. Pour actualiser le socle : `nix flake update environnement`.

Sans ouvrir le terminal Nix, préfixer la commande par `nix develop . -c`. Les [scripts Python](../scripts/README.md) fonctionnent aussi sans Just. Hors de Nix, installer Typst, Python 3.11+, OCaml, `ocamlfind` et la [bibliothèque MPI](https://github.com/mpi-informatique/lib#utilisation), ainsi que Just si souhaité.

Nix inclut les fichiers suivis avec leurs modifications locales : ajouter les nouveaux fichiers nécessaires avec `git add` avant de compiler. Éviter `path:.` en usage courant, car il inclut aussi les sorties ignorées. Pour plusieurs commandes, garder le même terminal Nix.

## Package et dépendances

Dans les contenus et modèles, importer les fonctions utiles depuis `/load.typ`. Le dépôt privé utilise ce même chemin comme relais vers le package public.

Dans un autre dépôt, verrouiller cette banque comme entrée Nix et utiliser sa sortie `packages.<system>.typst-packages`. Pour réutiliser un contenu public :

```typst
#import "@mpi-informatique/exercices:0.1.0": feuille, public
#let sujet = public("devoirs/concours/19/mines-ponts-2019-mp-informatique/mines-ponts-2019-mp-informatique.typ").sujet
#show: feuille.with(titre: sujet.titre, exercices: sujet.exercices)
```

`just install` installe facultativement une copie pour Tinymist et les outils hors de Nix. Réinstaller après modification ; changer la version pour conserver une ancienne installation.

Pour ajouter un package Typst, fixer sa version dans l'import et enregistrer son archive, son empreinte et ses dépendances dans [nix/typst-packages.json](../nix/typst-packages.json), puis vérifier avec `nix flake check path:.`.

## Exercices et parties

```typst
#import "/load.typ": exercice, partie, question

#let ex = exercice(meta: (titre: "Exemple", chapitres: ("automates-finis",), difficulte: 2))[
  Une introduction.

  #partie("Premiers exemples")[
    #question(bareme: 1, label: <q-exemple>)[
      Déterminer le langage reconnu.
    ][
      Une solution.
    ]
  ]
]
```

Le second bloc de `question` est facultatif. Les parties suivent la hiérarchie `I`, `I.A`, `I.A.1` ; `numero: "III.B"` permet de conserver un repère. Les numéros sont fixés à la construction, avant le filtrage des corrections. Les données de l'exercice restent disponibles dans `ex.contenu` pour les outils.

Pour un extrait partagé, `donnees(partie-exportee)` récupère explicitement le dictionnaire de la partie. Un corps calculé peut être fourni comme argument positionnel sous forme de tableau, par exemple `exercice(meta: ..., rappels + partie.contenu)`. La mise en forme générale appartient au modèle du document ; les styles locaux se placent dans le texte de l'énoncé ou de la solution.

## Cours et présentations

Partir des modèles [cours A4](../templates/cours.typ), [présentation](../templates/presentation.typ) ou [source commune](../templates/cours-presentation.typ). Nommer les sources `cours-<nom>.typ` : elles produisent le cours, son corrigé et, si disponible, `presentation-<nom>.pdf`.

```typst
#import "/load.typ": cours-et-presentation, pause, solution, slides-only
#import "/load.typ": theoremes
#import theoremes: definition, exercice

#show: cours-et-presentation.with(titre: "Titre du cours", niveau: "MPI")

= Section
== Notion
#definition[
  Première propriété.
  #pause
  Deuxième propriété.
]
#slides-only[== Application]
#exercice[Résoudre le problème.]
#solution[Résolution et justification.]
```

Les titres `=` structurent les parties ; `==` ouvre une diapositive. Réserver les sous-sections du polycopié aux regroupements utiles. `article-only` et `slides-only` isolent les contenus propres à un format.

Consulter les commentaires `///` de [lib/presentation.typ](../lib/presentation.typ) pour les sauts, animations, colonnes et options du thème, et [lib/cours.typ](../lib/cours.typ) pour la mise en page du cours.

## Compétences

Chaque cours peut déclarer `#let competences = competences-cours(titre: ..., cours: ..., competence(...), ...)` directement en tête de fichier ([lib/competences.typ](../lib/competences.typ)), puis passer `titre: competences.titre, competences: competences` à `cours` ou `cours-et-presentation`. La compilation produit alors aussi `competences-<nom>.pdf` (affiché dans l'onglet *Compétences* du lecteur web).

Les identifiants autorisés sont listés dans [lib/meta.typ](../lib/meta.typ) (`competences-programme`). Les exercices s'y rattachent via `meta.competences` ; après ajout ou modification, exécuter `just competences --index` pour mettre à jour [lib/exercices-competences.json](../lib/exercices-competences.json).

Pour générer un PDF regroupant les compétences de plusieurs cours ou dossiers de chapitres (avec un lien automatique vers les exercices filtrés sur le site) :

```sh
just competences logique decidabilite
```

Par défaut, le PDF est écrit dans `build/competences-<arguments>.pdf` (options `--titre`, `--sortie`, `--url`, `--sans-url`). On peut aussi composer un document Typst personnalisé avec `#show: feuille-competences.with(titre: ..., cours: (...))` en important `competences` depuis les cours concernés (modèle [templates/competences.typ](../templates/competences.typ)).

## Algorithmes

Les listes imbriquées de `theoremes.algorithme` représentent les blocs du pseudocode :

```typst
#algorithme[
  + $s ← 0$
  + *Pour chaque* $x ∈ X$ :
    + $s ← s + x$
  + *Renvoyer* $s$.
]
```

## Renvois aux blocs et aux questions

Utiliser des étiquettes stables et les références natives :

```typst
#theoreme[Énoncé.] <thm-concatenation>
D'après le @thm-concatenation…
```

Pour une question, passer `label: <q-algorithme>` à `question(...)`, puis écrire `@q-algorithme`. L'étiquette doit être unique et sa cible présente dans la variante compilée. `lien(<q-algorithme>)[cet algorithme]` ou la fonction native `link` personnalise le texte du lien.

## Références

Les commentaires `///` de [lib/](../lib/) décrivent les fonctions et sont accessibles au survol dans Tinymist. Les valeurs autorisées des métadonnées sont dans [lib/meta.typ](../lib/meta.typ). Les choix pédagogiques et éditoriaux sont dans le skill commun [redaction-pedagogique](../.agents/skills/redaction-pedagogique/SKILL.md) et les skills [creation-exercice](../.agents/skills/creation-exercice/SKILL.md), [relecture-contenu](../.agents/skills/relecture-contenu/SKILL.md) et [conversion-cours](../.agents/skills/conversion-cours/SKILL.md).
