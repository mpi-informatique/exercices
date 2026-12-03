#import "/load.typ": exercice, logique, question
#import logique: arbre
#import "@preview/curryst:0.6.0": prooftree, rule

#let ex = exercice(meta: (
  titre: "Introduction à la logique de Hoare",
  chapitres: ("logique", "methodes-de-programmation"),
  competences: ("systeme-formel",),
  difficulte: 2,
  niveaux: ("MPI",),
  source: "Exercice ajouté au TD, inspiré de exos-src/exos/logic/proof/hoare/hoare.tex, questions 1 et 2",
))[
  On souhaite prouver formellement la correction de programmes informatiques. Un _triplet de Hoare_ ${P} C {Q}$ est un jugement dont $P$ est la _précondition_, $C$ le programme et $Q$ la _postcondition_. Il est _valide_ si, lorsque $P$ est vraie avant l'exécution de $C$ et que cette exécution termine, $Q$ est vraie après l'exécution.

  On utilisera les règles suivantes, où la notation $Q[x := e]$ désigne le remplacement des occurrences libres de $x$ par $e$ dans $Q$, en évitant les captures.

  #grid(
    columns: (1fr, 1fr),
    column-gutter: 1em,
    [Affectation :
      #arbre[#prooftree(rule(name: [aff], [${Q[x := e]} quad x := e quad {Q}$]))]
    ],
    [Composition :
      #arbre[#prooftree(rule(name: [comp], [${P} C_1 {R}$], [${R} C_2 {Q}$], [${P} C_1; C_2 {Q}$]))]
    ],
  )

  Conséquence, où $P ==> P'$ et $Q' ==> Q$ sont des implications qui doivent être vraies pour toutes les valeurs des variables, dans les mathématiques usuelles (sans construire d'arbre de preuve) :
  #arbre[#prooftree(rule(name: [cons], [$P ==> P'$], [${P'} C {Q'}$], [$Q' ==> Q$], [${P} C {Q}$]))]

  Boucle, où $I$ est un invariant et $b$ une condition booléenne :
  #arbre[#prooftree(rule(
    name: [tant que],
    [${I ∧ b} C {I}$],
    [${I} upright("tant que") b upright("faire") C {I ∧ ¬ b}$],
  ))]

  #question[
    Déterminer la postcondition $Q$ portant sur les variables $x$ et $y$ la plus forte possible (au sens de l'implication) pour que le triplet ${y = 3} quad x := 1; y := y + 1 quad {Q}$ soit valide.
  ][
    On obtient $Q = (x = 1 ∧ y = 4)$. Ces deux égalités caractérisent exactement l'état final des variables $x$ et $y$ lorsque $y = 3$ initialement.
  ]

  #question[
    Construire un arbre de preuve du triplet précédent en utilisant les règles d'affectation, de composition et de conséquence.
  ][
    Comme la règle d'affectation calcule la précondition à partir de la postcondition, on remonte le programme de la fin vers le début : on pose $Q = (x = 1 ∧ y = 4)$, puis $R = Q[y := y + 1] = (x = 1 ∧ y + 1 = 4)$ et $P' = R[x := 1] = (1 = 1 ∧ y + 1 = 4)$. On assemble ensuite les deux affectations avec comp, puis on raccorde à la précondition $y = 3$ avec cons puisque $y = 3 ==> P'$ :
    #arbre[#prooftree(rule(
      name: [cons],
      [$y = 3 ==> P'$],
      rule(
        name: [comp],
        rule(name: [aff], [${P'} quad x := 1 quad {R}$]),
        rule(name: [aff], [${R} quad y := y + 1 quad {Q}$]),
        [${P'} quad x := 1; y := y + 1 quad {Q}$],
      ),
      [$Q ==> Q$],
      [${y = 3} quad x := 1; y := y + 1 quad {Q}$],
    ))]
  ]

  #block(breakable: false)[
    On considère désormais le programme suivant, où $n$ est un entier qui n'est pas modifié :
    ```text
    i := 0;
    f := 1;
    tant que i < n faire
      i := i + 1;
      f := i * f
    ```
  ]

  #question[
    Proposer un invariant $I$ et construire l'arbre de preuve du triplet dont la précondition est $n ≥ 0$ et la postcondition $f = n!$. On pourra nommer les sous-programmes et les assertions intermédiaires pour décomposer l'arbre en sous-arbres.
  ][
    On choisit $I = (0 ≤ i ≤ n ∧ f = i!)$, et on note $C_"init"$ l'initialisation `i := 0; f := 1`, $C_"corps"$ le corps de la boucle `i := i + 1; f := i * f` et $C_"boucle"$ la boucle complète.

    Pour l'initialisation, on remonte les deux affectations à partir de $I$ :
    $ I_1 = I[f := 1] = (0 ≤ i ≤ n ∧ 1 = i!), quad I_0 = I_1[i := 0] = (0 ≤ 0 ≤ n ∧ 1 = 0!). $
    Comme $n ≥ 0 ==> I_0$, on obtient :
    #arbre[#prooftree(rule(
      name: [cons],
      [$n ≥ 0 ==> I_0$],
      rule(
        name: [comp],
        rule(name: [aff], [${I_0} quad i := 0 quad {I_1}$]),
        rule(name: [aff], [${I_1} quad f := 1 quad {I}$]),
        [${I_0} quad C_"init" quad {I}$],
      ),
      [$I ==> I$],
      [${n ≥ 0} quad C_"init" quad {I}$],
    ))]

    Pour le corps de la boucle, on remonte de même à partir de $I$ :
    - avant `f := i * f`, l'assertion est $J_1 = I[f := i × f] = (0 ≤ i ≤ n ∧ i × f = i!)$ ;
    - avant `i := i + 1`, l'assertion est $J_0 = J_1[i := i + 1] = (0 ≤ i + 1 ≤ n ∧ (i + 1) × f = (i + 1)!)$.

    Or $I ∧ (i < n)$ implique $0 ≤ i + 1 ≤ n$ (puisque $i$ et $n$ sont entiers) et $(i + 1) × f = (i + 1) × i! = (i + 1)!$, donc $I ∧ (i < n) ==> J_0$, d'où :
    #arbre[#prooftree(rule(
      name: [cons],
      [$I ∧ i < n ==> J_0$],
      rule(
        name: [comp],
        rule(name: [aff], [${J_0} quad i := i + 1 quad {J_1}$]),
        rule(name: [aff], [${J_1} quad f := i × f quad {I}$]),
        [${J_0} quad C_"corps" quad {I}$],
      ),
      [$I ==> I$],
      [${I ∧ i < n} quad C_"corps" quad {I}$],
    ))]

    Enfin, $I ∧ ¬ (i < n)$ impose $i ≤ n$ et $i ≥ n$, donc $i = n$ et $f = n!$. En combinant les deux sous-arbres précédents :
    #arbre[#prooftree(rule(
      name: [comp],
      [${n ≥ 0} quad C_"init" quad {I}$],
      rule(
        name: [cons],
        [$I ==> I$],
        rule(
          name: [tant que],
          [${I ∧ i < n} quad C_"corps" quad {I}$],
          [${I} quad C_"boucle" quad {I ∧ ¬ (i < n)}$],
        ),
        [$I ∧ ¬ (i < n) ==> f = n!$],
        [${I} quad C_"boucle" quad {f = n!}$],
      ),
      [${n ≥ 0} quad C_"init"; C_"boucle" quad {f = n!}$],
    ))]
  ]

  #question[
    La validité du triplet précédent suffit-elle à prouver que le programme termine ? Donner un variant pour obtenir une preuve de correction totale. Donner enfin un programme $C$ qui ne termine pas tel que le triplet ${⊤} C {⊥}$ soit valide, et le prouver avec les règles ci-dessus.
  ][
    Non : un triplet de correction partielle n'affirme rien sur la terminaison. Ici, $n - i$ est un entier naturel lorsque $I$ est vraie et diminue strictement à chaque tour de boucle (car $i$ augmente de $1$). La boucle termine donc et le programme calcule bien $n!$ pour tout $n ≥ 0$.

    Pour le programme $C =$ `tant que vrai faire x := x`, la règle aff donne ${⊤} x := x {⊤}$, d'où ${⊤ ∧ ⊤} x := x {⊤}$ par cons (puisque $⊤ ∧ ⊤ ==> ⊤$). La règle tant que donne alors ${⊤} C {⊤ ∧ ¬ ⊤}$, et comme $⊤ ∧ ¬ ⊤ ==> ⊥$, la règle cons conclut ${⊤} C {⊥}$.
  ]
]
