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
    + *@pb-arret-soi — Indécidable.* Montrons $pb("ARRET-VIDE") ≤_m #[@pb-arret-soi]$. On définit la fonction $ρ$ qui, au code d'une fonction `f` (instance de #pb("ARRET-VIDE")), associe le code de la fonction `g` suivante :
      ```ocaml
      let g _ = f ()
      ```
      La fonction $ρ$ est calculable car elle construit uniquement le code source de `g` à partir de celui de `f`, sans exécuter `f ()`, et termine donc sur toute instance. De plus, `g` ignore son argument, donc `g g` termine si et seulement si `f ()` termine, autrement dit $f ∈ pb("ARRET-VIDE")^+ <==> ρ(f) ∈ #[@pb-arret-soi]^+$. On a bien $pb("ARRET-VIDE") ≤_m #[@pb-arret-soi]$. Comme #pb("ARRET-VIDE") est indécidable, @pb-arret-soi l'est aussi.
    + *@pb-zero — Indécidable.* Montrons $pb("ARRET") ≤_m #[@pb-zero]$. On définit la fonction $ρ$ qui, à une instance $(f, x)$ de #pb("ARRET"), associe l'instance $(g, x)$ de @pb-zero, où `g` est le code de la fonction :
      ```ocaml
      let g _ = ignore (f x); 0
      ```
      La fonction $ρ$ est calculable car la construction du code source de `g` à partir de $(f, x)$ n'exécute pas `f x` et termine toujours. De plus, `g x` exécute `f x`, ignore sa valeur puis renvoie `0`, donc `g x` termine en renvoyant $0$ si et seulement si `f x` termine sans erreur, autrement dit $(f, x) ∈ pb("ARRET")^+ <==> ρ(f, x) ∈ #[@pb-zero]^+$. On a bien $pb("ARRET") ≤_m #[@pb-zero]$. Comme #pb("ARRET") est indécidable, @pb-zero l'est aussi.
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
