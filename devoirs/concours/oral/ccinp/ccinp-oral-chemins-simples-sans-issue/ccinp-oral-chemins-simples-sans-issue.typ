#import "/load.typ": code, est-corrige, exercice, feuille, question, sep, telecharger
#import code: code-extrait

#let ocaml = read("chemins-simples-sans-issue-cor.ml")

#let ex = exercice(
  meta: (
    titre: "Chemins simples sans issue",
    chapitres: ("graphes", "algorithmique"),
    algorithmes: ("parcours-en-profondeur", "retour-sur-trace"),
    structures: ("graphe", "liste", "tableau"),
    langages: ("OCaml",),
    difficulte: 2,
    niveaux: ("MP2I", "MPI"),
    concours: (nom: "CCINP", annee: 2023, filiere: "MPI", oral: true),
  ),
  corrections: [
    - Question 4 : dans l'énoncé d'origine, la phrase « où `est_chemin g l` est égal à `true` » comportait une coquille pour `est_chemin_simple_sans_issue g l`.
  ],
)[
  _Consignes : cet exercice est à traiter en OCaml. Le fichier #telecharger("https://mpi-informatique.github.io/exercices/banque/devoirs/concours/oral/ccinp/ccinp-oral-chemins-simples-sans-issue/chemins_simples.ml")[`chemins_simples.ml`] est fourni avec ce sujet et est à compléter en y implémentant les fonctions demandées._

  L'objectif de cet exercice est de programmer une fonction générant la liste des chemins simples sans issue d'un graphe.
  On rappelle les définitions d'un graphe, d'un chemin, et on donne leur représentation en OCaml.

  Un _graphe orienté_ est un couple $(S, A)$ où $S$ est un ensemble fini (ensemble des sommets) et $A ⊆ S × S$ est un ensemble d'arcs tel que tout élément $(v_1, v_2) ∈ A$ vérifie $v_1 ≠ v_2$.

  Étant donné un graphe $G = (S, A)$, un _chemin non vide_ de $G$ est une suite finie $s_0, …, s_n$ de sommets de $S$ avec $n ≥ 0$ telle que $∀ i ∈ {0, …, n - 1}, #sep (s_i, s_(i + 1)) ∈ A$.
  On dit que ce chemin est _simple_ si $s_0, …, s_n$ sont deux à deux distincts.
  On dit qu'il est _sans issue_ si, pour tout sommet $s_(n + 1)$ tel que $(s_n, s_(n + 1)) ∈ A$, on a $s_(n + 1) ∈ {s_0, …, s_n}$.

  Dans la suite, les graphes considérés sont définis sur un ensemble de sommets de la forme ${0, 1, …, n - 1}$.
  Pour représenter un graphe en OCaml, on utilise le type suivant, qui correspond à un encodage par un tableau de listes d'adjacence :
  #code-extrait(ocaml, "graphe")

  Par exemple, le graphe
  $ G_1 = ({0, 1, 2, 3}, {(0, 1), (0, 3), (2, 0), (2, 1), (2, 3), (3, 1)}) $
  est représenté par le tableau `[|[1; 3]; []; [0; 1; 3]; [1]|]`.
  L'ordre dans lequel sont écrits les éléments dans les listes importe peu, mais l'emplacement des listes dans le tableau est important.
  Par exemple, `[|[]; [0]; [0; 3; 1]; [1]|]` représente le graphe
  $ G_2 = ({0, 1, 2, 3}, {(1, 0), (2, 0), (2, 1), (2, 3), (3, 1)}). $

  On rappelle différentes fonctions pouvant être utiles (l'utilisation d'autres fonctions de la bibliothèque que celles mentionnées est à reprogrammer) :
  - `List.filter : ('a -> bool) -> 'a list -> 'a list` renvoie la liste obtenue en gardant uniquement les éléments vérifiant le prédicat
  - `List.iter : ('a -> unit) -> 'a list -> unit` applique une fonction à chaque élément d'une liste dans l'ordre
  - `List.rev : 'a list -> 'a list` renvoie la liste retournée
  - `Array.length : 'a array -> int` renvoie la taille d'un tableau

  #question(
    jury: [Le candidat ne doit pas oublier de tester la positivité de l'entier en entrée.],
  )[
    Écrire une fonction `est_sommet : graphe -> int -> bool` où `est_sommet g a` vaut `true` si `a` est un sommet du graphe `g` et `false` sinon.
  ][
    #code-extrait(ocaml, "est_sommet")
  ]

  #question(
    jury: [Le jury s'attend à une solution récursive. Dans cet exercice, une approche impérative n'est néanmoins pas pénalisée.],
  )[
    Écrire une fonction `appartient : 'a list -> 'a -> bool` où `appartient l x` vaut `true` si `x` est un élément de `l` et `false` sinon.
  ][
    #code-extrait(ocaml, "appartient")
  ]

  #question(
    jury: [Même remarque que pour la question précédente.],
  )[
    Écrire une fonction `est_chemin : graphe -> int list -> bool` où `est_chemin g l` vaut `true` si `l` est un chemin de `g` et `false` sinon.
    On suppose que la liste vide représente le chemin vide, qui est bien un chemin, et que les éléments de `l` sont bien des sommets du graphe `g`.
  ][
    #code-extrait(ocaml, "est_chemin")
  ]

  #question(
    jury: [Plusieurs variantes de réponses à cette question sont possibles.],
  )[
    Compléter la fonction `est_chemin_simple_sans_issue : graphe -> int list -> bool` où `est_chemin_simple_sans_issue g l` vaut `true` si `l` est un chemin simple sans issue de `g` et `false` sinon.
    On supposera que les éléments de `l` sont des sommets du graphe `g` et que le chemin vide n'est pas simple sans issue.
  ][
    #code-extrait(ocaml, "est_chemin_simple_sans_issue")
  ]

  #question(
    jury: [Le jury s'attend à ce que les ajouts dans une liste soient faits en tête, quitte à renverser la liste à la fin.],
  )[
    On cherche à écrire une fonction qui construit la liste des chemins simples sans issue d'un graphe.
    Pour cela, on procède à l'aide de parcours en profondeur et d'un algorithme de retour sur trace.
    Compléter le code de la fonction `genere_chemins_simples_sans_issue` présente dans le fichier `chemins_simples.ml` qui permet de générer la liste des chemins simples sans issue d'un graphe.
  ][
    #code-extrait(ocaml, "genere_chemins_simples_sans_issue")
  ]

  #question(
    jury: [Le jury souhaite voir le résultat des tests demandés dans cette question : les candidats qui souhaitent compiler leur code doivent donc coder des fonctions d'affichage pertinentes pour obtenir tous les points ici.],
  )[
    Écrire des expressions donnant les listes des chemins simples sans issue pour les deux graphes $G_1$ et $G_2$.
  ][
    #code-extrait(ocaml, ("g1", "g2", "liste1", "liste2"))
  ]

  #question(
    jury: [Le jury attend une borne précise sur ces complexités. Si le candidat propose une borne en $cal(O)(|l| |A|)$ pour `est_chemin_simple_sans_issue`, il est invité à l'affiner.],
  )[
    Expliciter la complexité des fonctions `appartient` et `est_chemin_simple_sans_issue`.
  ][
    - La complexité de `appartient l x` est en $cal(O)(|l|)$ : on effectue au pire un parcours complet de la liste `l`.
    - Pour `est_chemin_simple_sans_issue g l`, l'initialisation du tableau `visites` coûte $cal(O)(|S|)$. Ensuite, pour chaque sommet $s$ de la liste $l$ tant qu'aucune répétition n'est rencontrée, on parcourt au plus une fois sa liste d'adjacence `g.(s)` (soit via `appartient`, soit via `List.filter` sur le dernier sommet), pour un coût en $cal(O)(1 + |g.(s)|)$.
      Comme chaque sommet distinct de $G$ est ainsi traité au plus une fois avant un éventuel arrêt dès la première répétition, la somme des tailles des listes d'adjacence parcourues est majorée par $|A|$ (et le nombre d'étapes par $|l|$).
      La complexité totale est donc en $cal(O)(|S| + |l| + |A|)$, soit $cal(O)(|S| + |A|)$ puisque l'on s'arrête au plus tard après $|S| + 1$ sommets.
  ]
]

#show: feuille.with(
  type: "tp",
  titre: ex.meta.titre,
  niveau: "MPI",
  concours: ex.meta.concours,
  exercices: (ex,),
  tp: (
    ouvrir: "chemins_simples.ml",
    squelette: ((source: "chemins_simples.ml"),),
    corrige: ((source: "chemins-simples-sans-issue-cor.ml"),),
    tests: ((source: "chemins-simples-sans-issue-tests.ml"),),
  ),
  corrige: est-corrige(),
)
