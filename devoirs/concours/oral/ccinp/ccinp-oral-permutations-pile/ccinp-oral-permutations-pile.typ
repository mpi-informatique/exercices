#import "/load.typ": cetz, code, est-corrige, exercice, feuille, question, sep, telecharger
#import code: code-extrait

#let ocaml = read("permutations-pile-cor.ml")

#let dessiner-arbre-a(etiquettes, legende) = align(center)[
  #cetz.canvas(length: 0.56cm, {
    import cetz.draw: circle, content, line
    let pos = (
      r: (0, 0),
      g: (-2.2, -1.2),
      d: (2.2, -1.2),
      gg: (-3.3, -2.4),
      ggd: (-2.5, -3.6),
      dg: (1.1, -2.4),
      dd: (3.3, -2.4),
      ddg: (2.5, -3.6),
    )
    let aretes = (
      ("r", "g"),
      ("r", "d"),
      ("g", "gg"),
      ("gg", "ggd"),
      ("d", "dg"),
      ("d", "dd"),
      ("dd", "ddg"),
    )
    for (u, v) in aretes {
      line(pos.at(u), pos.at(v), stroke: 0.6pt)
    }
    for (nom, p) in pos {
      circle(p, radius: 0.42, fill: white, stroke: 0.6pt)
      let etq = etiquettes.at(nom, default: none)
      if etq != none {
        content(p, text(size: 0.85em, etq))
      }
    }
  })
  #v(0.15em)
  #text(size: 0.88em, legende)
]

#let dessiner-arbre-c(etiquettes, legende) = align(center)[
  #cetz.canvas(length: 0.56cm, {
    import cetz.draw: circle, content, line
    let pos = (
      r: (0, 0),
      g: (-2.2, -1.2),
      d: (2.2, -1.2),
      gg: (-3.3, -2.4),
      gd: (-1.1, -2.4),
      gdg: (-1.9, -3.6),
      dd: (3.3, -2.4),
      ddg: (2.5, -3.6),
    )
    let aretes = (
      ("r", "g"),
      ("r", "d"),
      ("g", "gg"),
      ("g", "gd"),
      ("gd", "gdg"),
      ("d", "dd"),
      ("dd", "ddg"),
    )
    for (u, v) in aretes {
      line(pos.at(u), pos.at(v), stroke: 0.6pt)
    }
    for (nom, p) in pos {
      circle(p, radius: 0.42, fill: white, stroke: 0.6pt)
      let etq = etiquettes.at(nom, default: none)
      if etq != none {
        content(p, text(size: 0.85em, etq))
      }
    }
  })
  #v(0.15em)
  #text(size: 0.88em, legende)
]

#let ex = exercice(
  meta: (
    titre: "Arbres binaires et permutations triables par une pile",
    chapitres: ("arbres", "structures", "recursivite-et-induction"),
    algorithmes: ("parcours-prefixe", "parcours-infixe"),
    structures: ("arbre-binaire", "pile", "liste"),
    langages: ("OCaml",),
    difficulte: 3,
    niveaux: ("MP2I", "MPI"),
    concours: (nom: "CCINP", annee: 2022, filiere: "MPI", oral: true),
    mots-cles: ("permutation", "tri par pile", "arbre binaire", "parcours préfixe", "parcours infixe", "bijection"),
  ),
  corrections: [
    - Question 7(b) : dans l'énoncé d'origine, l'indication mentionnait « les $σ_0 - 1$ éléments » au lieu des $σ_0$ éléments (d'étiquettes $0, …, σ_0 - 1$) pour le fils gauche.
  ],
)[
  _Consignes : l'exercice est à traiter en OCaml en s'interdisant les traits impératifs (références, tableaux, champs mutables, etc.). Le fichier #telecharger("https://mpi-informatique.github.io/exercices/banque/devoirs/concours/oral/ccinp/ccinp-oral-permutations-pile/exercice_b_2.ml")[`exercice_b_2.ml`] qui implémente les exemples est fourni et à compléter._

  On représente en OCaml une permutation $σ$ de $⟦0, n - 1⟧$ par la liste d'entiers `[σ_0; σ_1; ...; σ_{n-1}]`. Un arbre binaire étiqueté est soit un arbre vide, soit un nœud formé d'un sous-arbre gauche, d'une étiquette et d'un sous-arbre droit :
  #code-extrait(ocaml, "arbre")

  On représente un arbre binaire non étiqueté par un arbre binaire étiqueté en ignorant simplement les étiquettes. On étiquette un arbre binaire non étiqueté à $n$ nœuds par $⟦0, n - 1⟧$ en suivant l'_ordre infixe_ de son parcours en profondeur. La permutation associée à cet arbre est donnée par le parcours en profondeur par _ordre préfixe_. Les schémas ci-dessous proposent un exemple (on ne dessine pas les arbres vides) :

  #block(
    breakable: false,
    grid(
      columns: (1fr, 1fr, 1fr),
      column-gutter: 0.5em,
      align: center + bottom,
      dessiner-arbre-a((:), [(a)]),
      dessiner-arbre-a((r: $3$, g: $2$, d: $5$, gg: $0$, ggd: $1$, dg: $4$, dd: $7$, ddg: $6$), [(b)]),
      dessiner-arbre-c((:), [(c)]),
    ),
  )

  L'arbre (b) est l'étiquetage infixe de l'arbre (a), et la permutation associée est `[3; 2; 0; 1; 5; 4; 7; 6]`.

  #question(label: <q-pile-c>)[
    Étiqueter l'arbre (c) ci-dessus et donner la permutation associée.
  ][
    En étiquetant les nœuds dans l'ordre infixe de $0$ à $7$, on obtient l'arbre suivant :
    #dessiner-arbre-c((r: $4$, g: $1$, d: $5$, gg: $0$, gd: $3$, gdg: $2$, dd: $7$, ddg: $6$), [Étiquetage infixe de (c)])
    Le parcours préfixe donne alors la permutation `[4; 1; 0; 3; 2; 5; 7; 6]`.
  ]

  #question[
    Écrire une fonction ```ocaml parcours_prefixe : arbre -> int list``` qui renvoie la liste des étiquettes d'un arbre dans l'ordre préfixe de son parcours en profondeur. On pourra utiliser l'opérateur `@` et on ne cherchera pas nécessairement à proposer une solution linéaire en la taille de l'arbre.
  ][
    #code-extrait(ocaml, "parcours_prefixe")
  ]

  #question[
    Écrire une fonction ```ocaml etiquette : arbre -> arbre``` qui prend en paramètre un arbre dont on ignore les étiquettes et qui renvoie un arbre identique mais étiqueté par les entiers de $⟦0, n - 1⟧$ en suivant l'ordre infixe d'un parcours en profondeur.

    #underline[Indication] : utiliser une fonction auxiliaire de type ```ocaml arbre -> int -> arbre * int``` qui prend en paramètres un arbre et la prochaine étiquette à mettre et renvoie le couple formé par l'arbre étiqueté et la nouvelle prochaine étiquette à mettre.
  ][
    #code-extrait(ocaml, "etiquette")
  ]

  Une permutation $σ$ de $⟦0, n - 1⟧$ est _triable avec une pile_ s'il est possible de trier la liste `[σ_0; σ_1; ...; σ_{n-1}]` en utilisant uniquement une structure de pile comme espace de stockage interne. On considère l'algorithme suivant, énoncé ici dans un style impératif :
  - initialiser une pile vide
  - pour chaque élément en entrée :
    - tant que l'élément est plus grand que le sommet de la pile, dépiler le sommet de la pile vers la sortie
    - empiler l'élément en entrée dans la pile
  - dépiler tous les éléments restant dans la pile vers la sortie

  Par exemple, pour la permutation `[3; 2; 0; 1; 5; 4; 7; 6]`, on empile $3, 2, 0$, on dépile $0$, on empile $1$, on dépile $1, 2, 3$, on empile $5, 4$, on dépile $4, 5$, on empile $7, 6$, on dépile $6, 7$. On obtient la liste triée `[7; 6; 5; 4; 3; 2; 1; 0]` en supposant avoir ajouté en sortie les éléments dans une liste. On admet qu'une permutation est triable par pile si et seulement si cet algorithme permet de la trier correctement.

  #question[
    Dérouler l'exécution de cet algorithme sur la permutation associée à l'arbre (c) (@q-pile-c) et vérifier qu'elle est bien triable par pile.
  ][
    Sur la permutation `[4; 1; 0; 3; 2; 5; 7; 6]` :
    - on lit $4, 1, 0$ : la pile contient $0, 1, 4$ (sommet $0$)
    - on lit $3$ : on dépile $0$ puis $1$ vers la sortie, puis on empile $3$ (pile $3, 4$, sortie `[1; 0]`)
    - on lit $2$ : on empile $2$ (pile $2, 3, 4$)
    - on lit $5$ : on dépile $2, 3, 4$ vers la sortie, puis on empile $5$ (pile $5$, sortie `[4; 3; 2; 1; 0]`)
    - on lit $7$ : on dépile $5$ vers la sortie, puis on empile $7$ (pile $7$, sortie `[5; 4; 3; 2; 1; 0]`)
    - on lit $6$ : on empile $6$ (pile $6, 7$)
    - fin de l'entrée : on dépile $6$ puis $7$, ce qui donne la sortie `[7; 6; 5; 4; 3; 2; 1; 0]`

    La sortie est bien triée : la permutation est triable par pile.
  ]

  #question[
    Écrire une fonction ```ocaml trier : int list -> int list``` qui implémente cet algorithme dans un style fonctionnel. Par exemple, `trier [3; 2; 0; 1; 5; 4; 7; 6]` doit s'évaluer en la liste `[7; 6; 5; 4; 3; 2; 1; 0]`. On utilisera directement une liste pour implémenter une pile.

    #underline[Indication] : écrire une fonction auxiliaire de type ```ocaml int list -> int list -> int list -> int list``` qui prend en paramètres une liste d'entrée, une pile et une liste de sortie, et applique une étape élémentaire avant de procéder récursivement.
  ][
    #code-extrait(ocaml, "trier")
  ]

  #question(label: <q-pile-motif>)[
    Montrer que s'il existe $0 ≤ i < j < k ≤ n - 1$ tels que $σ_k < σ_i < σ_j$, alors $σ$ n'est pas triable par une pile.
  ][
    Supposons qu'il existe $0 ≤ i < j < k ≤ n - 1$ tels que $σ_k < σ_i < σ_j$. Pour que la sortie soit triée dans l'ordre croissant (du premier au dernier élément dépilé), $σ_k$ doit être dépilé avant $σ_i$, et $σ_i$ avant $σ_j$. Or $σ_i$ est lu avant $σ_j$, qui est lu avant $σ_k$.
    - Lorsque $σ_j$ arrive à l'entrée, $σ_k$ n'a pas encore été lu, donc $σ_i$ ne peut pas encore avoir été dépilé (sinon $σ_i$ sortirait avant $σ_k$). Ainsi $σ_i$ est encore dans la pile au moment où $σ_j$ est empilé au-dessus de lui.
    - Comme la pile est LIFO, $σ_j$ se trouve alors au-dessus de $σ_i$, donc $σ_j$ doit nécessairement être dépilé avant $σ_i$ : c'est absurde puisque $σ_i < σ_j$.

    La permutation $σ$ n'est donc pas triable par pile.
  ]

  #question[
    On se propose de montrer que les permutations de $⟦0, n - 1⟧$ triables par une pile sont en bijection avec les arbres binaires non étiquetés à $n$ nœuds.
    + Montrer que la permutation associée à un arbre binaire est triable par pile. On pourra remarquer le lien entre le parcours préfixe et l'opération empiler d'une part, et le parcours infixe et l'opération dépiler d'autre part.
    + Montrer qu'une permutation triable par pile est une permutation associée à un arbre binaire.

      #underline[Indication] : on peut prendre $σ_0$ comme racine, puis procéder récursivement avec les $σ_0$ éléments suivants pour construire le fils gauche et avec le reste pour le fils droit.
  ][
    + Soit $T$ un arbre binaire à $n$ nœuds étiqueté dans l'ordre infixe par $⟦0, n - 1⟧$, et $σ$ son parcours préfixe. Par construction de l'étiquetage infixe, pour tout nœud $x$ de $T$, toutes les étiquettes du sous-arbre gauche de $x$ sont strictement inférieures à $x$, et toutes celles du sous-arbre droit sont strictement supérieures à $x$.

      Montrons par induction structurelle sur $T$ que l'algorithme de tri par pile exécuté sur le parcours préfixe d'un sous-arbre $T'$ (dont les étiquettes forment un intervalle $⟦a, b⟧$ et dont l'état initial de la pile ne contient que des éléments strictement supérieurs à $b$) dépile exactement les étiquettes de $T'$ dans l'ordre croissant $a, a + 1, …, b$ et laisse la pile dans son état initial.
      - Si $T'$ est vide, rien n'est lu ni dépilé.
      - Si $T' = (g, r, d)$ avec étiquettes dans $⟦a, b⟧$, le parcours préfixe commence par $r$, suivi du parcours préfixe de $g$ (étiquettes dans $⟦a, r - 1⟧$), puis de celui de $d$ (étiquettes dans $⟦r + 1, b⟧$). Comme tous les éléments présents dans la pile sont $> b ≥ r$, $r$ est empilé sans rien dépiler. Ensuite, par hypothèse d'induction appliquée à $g$ (avec $r$ au sommet de la pile, qui est $> r - 1$), les éléments de $g$ sortent dans l'ordre $a, …, r - 1$ et $r$ revient au sommet de la pile. Si $d$ est non vide, son premier élément est $> r$, ce qui déclenche le dépilage de $r$ (alors que tous les éléments en dessous dans la pile sont $> b$, donc restent en place), puis l'hypothèse d'induction sur $d$ sort $r + 1, …, b$ et restitue la pile initiale. Si $d$ est vide, $r$ est dépilé au premier élément suivant (qui est $> b ≥ r$) ou à la fin de l'entrée.

      Pour $T' = T$ (avec pile initiale vide), on obtient exactement $0, 1, …, n - 1$ en sortie (dans l'ordre inverse `[n - 1; ...; 0]` en tête de liste), donc $σ$ est triable par pile.

    + Montrons par récurrence forte sur $n ≥ 0$ que toute permutation $σ$ de $⟦0, n - 1⟧$ triable par pile est la permutation associée à un unique arbre binaire à $n$ nœuds.
      - Pour $n = 0$, la permutation vide correspond à l'unique arbre vide.
      - Pour $n ≥ 1$, soit $σ = (σ_0, …, σ_(n - 1))$ une permutation triable par pile. D'après la @q-pile-motif, il n'existe pas d'indices $0 < j < k$ tels que $σ_k < σ_0 < σ_j$ : autrement dit, aucun élément strictement inférieur à $σ_0$ ne peut apparaître après un élément strictement supérieur à $σ_0$. Les $σ_0$ éléments de $⟦0, σ_0 - 1⟧$ apparaissent donc tous immédiatement après $σ_0$, aux positions $1, …, σ_0$, formant une permutation $σ_g$ de $⟦0, σ_0 - 1⟧$, et les $n - 1 - σ_0$ éléments de $⟦σ_0 + 1, n - 1⟧$ apparaissent aux positions $σ_0 + 1, …, n - 1$, formant (après translation de $-(σ_0 + 1)$) une permutation $σ_d$ de $⟦0, n - 2 - σ_0⟧$.

        Comme $σ$ est triable par pile, les sous-suites $σ_g$ et $σ_d$ évitent aussi le motif de la @q-pile-motif (elles sont donc triables par pile — ce que l'on voit aussi directement en observant le tri de $σ$, où $σ_0$ reste au fond pendant le tri de $σ_g$ puis est dépilé avant le tri de $σ_d$). Par hypothèse de récurrence, $σ_g$ est associée à un arbre binaire $T_g$ à $σ_0$ nœuds et $σ_d$ à un arbre binaire $T_d$ à $n - 1 - σ_0$ nœuds. L'arbre $T = (T_g, r, T_d)$ reçoit alors l'étiquette $σ_0$ à sa racine lors de l'étiquetage infixe, et son parcours préfixe est exactement $σ$.

      Comme $σ_0$ détermine de façon unique la taille du sous-arbre gauche, la correspondance entre arbres binaires non étiquetés à $n$ nœuds et permutations de $⟦0, n - 1⟧$ triables par pile est injective et surjective, donc bijective.
  ]
]

#show: feuille.with(
  type: "tp",
  titre: ex.meta.titre,
  niveau: "MPI",
  concours: ex.meta.concours,
  exercices: (ex,),
  tp: (
    ouvrir: "exercice_b_2.ml",
    squelette: ((source: "exercice_b_2.ml"),),
    corrige: ((source: "permutations-pile-cor.ml"),),
    tests: ((source: "permutations-pile-tests.ml"),),
  ),
  corrige: est-corrige(),
)
