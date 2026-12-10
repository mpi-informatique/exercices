#import "/load.typ": exercice, pb, question, theoremes
#import theoremes: probleme

#let ex = exercice(
  meta: (
    titre: "Décidable ou indécidable ?",
    chapitres: ("decidabilite-et-classes-de-complexite",),
    competences: ("probleme-decision-decidabilite", "reduction-indecidabilite"),
    difficulte: 2,
    niveaux: ("MPI",),
    duree: (0, 30),
  ),
)[
  #question[
    Pour chacun des problèmes ci-dessous, déterminer s'il est décidable ou indécidable et le justifier. On dispose d'une machine universelle permettant de simuler une exécution pas à pas.

    #grid(
      columns: (1fr, 1fr),
      column-gutter: 1em,
      row-gutter: 0.6em,
      align: top,
      [
        #probleme[ARRET-N][
          - Instance : code d'une fonction $f$, argument $x$ et $n ∈ NN$.
          - Question : $f(x)$ termine en au plus $n$ opérations élémentaires ?
        ] <pb-arret-n>
      ],
      [
        #probleme[ARRET-MÉMOIRE-FINIE][
          - Instance : code d'une fonction $f$ et argument $x$.
          - Question : $f(x)$ termine sur un ordinateur ayant une mémoire fixée de $M$ bits ?
        ] <pb-arret-mem>
      ],

      [
        #probleme[ARRET-SOI][
          - Instance : code d'une fonction $f$.
          - Question : $f(f)$ termine ?
        ] <pb-arret-soi>
      ],
      [
        #probleme[ZERO][
          - Instance : code d'une fonction $f$ et argument $x$.
          - Question : $f(x)$ termine en renvoyant $0$ ?
        ] <pb-zero>
      ],
    )
  ][
    + *@pb-arret-n — Décidable.* On simule l'exécution de $f(x)$ à l'aide d'une machine universelle en comptant les opérations élémentaires. On s'arrête au bout de $n$ opérations au plus : on renvoie `true` si le calcul s'est terminé dans ce délai, et `false` sinon.
    + *@pb-arret-mem — Décidable.* L'état complet de la machine (mémoire, registres et compteur ordinal) ne peut prendre qu'un nombre fini $K ≤ 2^M$ de configurations distinctes. Comme l'exécution est déterministe, si elle ne termine pas en au plus $K$ étapes, elle passe deux fois par la même configuration et boucle indéfiniment. Il suffit donc de simuler $f(x)$ pendant au plus $K$ étapes (ou de détecter un cycle de configurations) pour décider le problème. L'hypothèse de mémoire illimitée est donc essentielle pour l'indécidabilité de #pb("ARRET").
    + *@pb-arret-soi — Indécidable.* Montrons $pb("ARRET-VIDE") ≤_m #[@pb-arret-soi]$. Si `arret_soi` décide @pb-arret-soi, la fonction suivante décide #pb("ARRET-VIDE") :
      ```ocaml
      let arret_vide f =
        let g _ = f () in
        arret_soi g
      ```
      En effet, `g` ignore son argument, donc `g g` termine si et seulement si `f ()` termine. Comme #pb("ARRET-VIDE") est indécidable, @pb-arret-soi l'est aussi.
    + *@pb-zero — Indécidable.* Montrons $pb("ARRET") ≤_m #[@pb-zero]$. Si `zero` décide @pb-zero, alors la fonction suivante décide #pb("ARRET") :
      ```ocaml
      let arret f x =
        let g y = ignore (f x); 0 in
        zero g x
      ```
      En effet, `g x` termine et renvoie $0$ si et seulement si `f x` termine. Comme #pb("ARRET") est indécidable, @pb-zero l'est aussi.
  ]

  // #question[
  //   Montrer réciproquement que $pb("ZERO") ≤_m pb("ARRET")$.
  // ][
  //   Si `arret` décide #pb("ARRET"), alors la fonction suivante décide #pb("ZERO") par réduction many-one :
  //   ```ocaml
  //   let zero f x =
  //     let g y =
  //       if f y <> 0 then while true do () done
  //     in
  //     arret g x
  //   ```
  //   Si `f x` termine et renvoie $0$, alors `g x` termine. Si `f x` renvoie une autre valeur ou ne termine pas, alors `g x` ne termine pas. Ainsi $(f, x) ⟼ (g, x)$ est une réduction many-one de #pb("ZERO") à #pb("ARRET").
  // ]

  // #question[
  //   #probleme[$pb("ARRET")_f$ (où $f$ est une fonction fixée)][
  //     - Instance : un argument $x$.
  //     - Question : l'exécution de $f(x)$ se termine-t-elle ?
  //   ]
  // ][
  //   Cela dépend de la fonction $f$ choisie :
  //   - si $f$ est la fonction `fun x -> x`, elle termine toujours et l'algorithme qui renvoie constamment `true` décide $pb("ARRET")_f$
  //   - si $f$ est une machine universelle prenant un couple `(g, y)` et simulant `g y`, alors $pb("ARRET")_f$ n'est autre que #pb("ARRET"), qui est indécidable
  // ]
]
