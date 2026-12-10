#import "/load.typ": exercice, pb, question, theoremes
#import theoremes: probleme

#let ex = exercice(
  meta: (
    titre: "Terminaison existentielle et universelle",
    chapitres: ("decidabilite-et-classes-de-complexite",),
    competences: ("reduction-indecidabilite",),
    difficulte: 3,
    niveaux: ("MPI",),
    duree: (0, 30),
  ),
)[
  On s'intéresse à deux variantes quantifiées du problème de l'arrêt. On suppose que les entrées possibles d'un programme peuvent être énumérées par une suite $x_0, x_1, x_2, …$ (par exemple par longueur croissante puis ordre lexicographique).

  #grid(
    columns: (1fr, 1fr),
    column-gutter: 1em,
    align: top,
    [
      #probleme[$pb("ARRET")_∃$][
        - Instance : le code d'une fonction $f$.
        - Question : existe-t-il une entrée $x$ telle que l'exécution de $f(x)$ se termine ?
      ]
    ],
    [
      #probleme[$pb("ARRET")_∀$][
        - Instance : le code d'une fonction $f$.
        - Question : pour toute entrée $x$, l'exécution de $f(x)$ se termine-t-elle ?
      ]
    ],
  )

  #question[
    Montrer que $pb("ARRET") ≤_m pb("ARRET")_∃$ et en déduire que $pb("ARRET")_∃$ est indécidable.
  ][
    Supposons disposer d'une fonction `arret_existe` décidant $pb("ARRET")_∃$. On définit alors :
    ```ocaml
    let arret f x =
      let g _ = f x in
      arret_existe g
    ```
    La fonction `g` ignore son argument, donc il existe une entrée sur laquelle `g` termine si et seulement si `f x` termine. La transformation $(f, x) ⟼ g$ est calculable et préserve la réponse, d'où $pb("ARRET") ≤_m pb("ARRET")_∃$. Comme #pb("ARRET") est indécidable, $pb("ARRET")_∃$ l'est aussi.
  ]

  #question[
    Montrer que $pb("ARRET")_∃$ est semi-décidable.
  ][
    On ne peut pas tester les entrées $x_0, x_1, …$ l'une après l'autre car $f(x_0)$ peut ne pas terminer alors que $f(x_1)$ termine. On procède donc par simulation entrelacée :
    - pour $t = 0, 1, 2, …$, on simule $f(x_k)$ pendant $t$ étapes pour chaque $k ∈ ⟦0, t⟧$
    - dès qu'une de ces simulations termine, on renvoie `true`

    S'il existe $k ∈ NN$ tel que $f(x_k)$ termine en $s$ étapes, alors l'algorithme termine et renvoie `true` au plus tard à l'itération $t = max(k, s)$. Sinon, l'algorithme ne termine jamais.
  ]

  #question[
    Le problème complémentaire $overline(pb("ARRET")_∃)$ est-il semi-décidable ?
  ][
    Non. Comme $pb("ARRET")_∃$ est semi-décidable mais indécidable, son complémentaire $overline(pb("ARRET")_∃)$ ne peut pas être semi-décidable (sinon $pb("ARRET")_∃$ serait décidable).
  ]

  #question[
    Montrer que $pb("ARRET")_∀$ est indécidable.
  ][
    Si `arret_tout` décide $pb("ARRET")_∀$, alors `let arret f x = arret_tout (fun _ -> f x)` décide #pb("ARRET") par réduction many-one ($pb("ARRET") ≤_m pb("ARRET")_∀$), car `fun _ -> f x` termine sur toute entrée si et seulement si `f x` termine. Donc $pb("ARRET")_∀$ est indécidable. (On peut aussi observer que l'indécidabilité de $pb("ARRET")_∃$ et $pb("ARRET")_∀$ découle immédiatement du théorème de Rice, mais les réductions explicites restent indispensables pour les questions suivantes sur la semi-décidabilité.)
  ]

  #question[
    Montrer que $overline(pb("ARRET")_∀)$ n'est pas semi-décidable.
  ][
    La même transformation $(f, x) ⟼ (y ⟼ f(x))$ réalise $overline(pb("ARRET")) ≤_m overline(pb("ARRET")_∀)$ : en effet, $(f, x) ∈ overline(pb("ARRET"))^+$ ($f(x)$ ne termine pas) si et seulement si $g : y ⟼ f(x)$ ne termine pas sur au moins une entrée, c'est-à-dire $g ∈ overline(pb("ARRET")_∀)^+$. Comme $overline(pb("ARRET"))$ n'est pas semi-décidable, le transfert de semi-décidabilité par $≤_m$ montre que $overline(pb("ARRET")_∀)$ ne l'est pas non plus.
  ]

  #question[
    Montrer que $pb("ARRET")_∀$ n'est pas semi-décidable. Que peut-on en conclure ?
  ][
    Montrons que $overline(pb("ARRET")) ≤_m pb("ARRET")_∀$. À partir d'une instance $(f, x)$ de $overline(pb("ARRET"))$, on construit le programme $g$ qui prend en entrée une chaîne $y$ et :
    - simule les $|y|$ premières étapes du calcul de $f(x)$
    - si la simulation termine dans ce délai, boucle indéfiniment
    - sinon, termine immédiatement

    Vérifions l'équivalence :
    - si $f(x)$ ne termine pas, alors pour toute entrée $y$, la simulation de $|y|$ étapes ne termine jamais, donc $g(y)$ termine pour tout $y$
    - si $f(x)$ termine en $s$ étapes, alors pour toute entrée $y$ de longueur $|y| ≥ s$, $g(y)$ boucle indéfiniment, donc $g$ ne termine pas sur toute entrée

    La transformation $(f, x) ⟼ g$ est calculable, d'où $overline(pb("ARRET")) ≤_m pb("ARRET")_∀$. Comme $overline(pb("ARRET"))$ n'est pas semi-décidable, $pb("ARRET")_∀$ ne l'est pas non plus. On obtient ainsi un problème explicite qui n'est ni semi-décidable, ni de complémentaire semi-décidable.
  ]
]
