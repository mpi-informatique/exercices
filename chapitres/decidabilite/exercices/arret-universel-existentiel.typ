#import "/load.typ": double-implication, exercice, pb, question, theoremes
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
    On définit la fonction $ρ$ qui, à une instance $(f, x)$ de #pb("ARRET"), associe le code de la fonction `g` suivante :
    ```ocaml
    let g _ = f x
    ```
    La fonction $ρ$ est calculable car construire le code source de `g` à partir de $(f, x)$ n'exécute pas `f x` et termine toujours. De plus, `g` ignore son argument, donc il existe une entrée sur laquelle `g` termine si et seulement si `f x` termine, autrement dit :
    $ (f, x) ∈ pb("ARRET")^+ <==> ρ(f, x) ∈ (pb("ARRET")_∃)^+ $
    On a donc $pb("ARRET") ≤_m pb("ARRET")_∃$. Comme #pb("ARRET") est indécidable, $pb("ARRET")_∃$ l'est aussi.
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
    On reprend la fonction calculable $ρ : (f, x) ⟼ g$ de la première question (où ```ocaml let g _ = f x```). Comme `g` ignore son argument, `g` termine sur toute entrée si et seulement si `f x` termine, autrement dit :
    $ (f, x) ∈ pb("ARRET")^+ <==> ρ(f, x) ∈ (pb("ARRET")_∀)^+ $
    Ainsi $pb("ARRET") ≤_m pb("ARRET")_∀$. Comme #pb("ARRET") est indécidable, $pb("ARRET")_∀$ l'est aussi. (On peut aussi déduire l'indécidabilité de $pb("ARRET")_∃$ et $pb("ARRET")_∀$ du théorème de Rice, mais ces réductions many-one servent directement pour les questions suivantes.)
  ]

  #question[
    Montrer que $overline(pb("ARRET")_∀)$ n'est pas semi-décidable.
  ][
    La même fonction calculable $ρ$ réalise $overline(pb("ARRET")) ≤_m overline(pb("ARRET")_∀)$ : pour toute instance $(f, x)$, on a par passage à la négation :
    $ (f, x) ∈ overline(pb("ARRET"))^+ <==> (f, x) ∉ pb("ARRET")^+ <==> ρ(f, x) ∉ (pb("ARRET")_∀)^+ <==> ρ(f, x) ∈ overline(pb("ARRET")_∀)^+ $
    Comme $overline(pb("ARRET"))$ n'est pas semi-décidable, le transfert de semi-décidabilité par $≤_m$ montre que $overline(pb("ARRET")_∀)$ ne l'est pas non plus.
  ]

  #question[
    Montrer que $pb("ARRET")_∀$ n'est pas semi-décidable. Que peut-on en conclure ?

    _Indication._ Réduire $overline(pb("ARRET"))$ à $pb("ARRET")_∀$ en remarquant que $f(x)$ ne termine pas si et seulement si, pour tout $t ∈ NN$, $f(x)$ ne termine pas en au plus $t$ étapes (et faire jouer à la taille de l'entrée $y$ le rôle de $t$).
  ][
    Montrons que $overline(pb("ARRET")) ≤_m pb("ARRET")_∀$. On définit la fonction $ρ'$ qui, à une instance $(f, x)$ de $overline(pb("ARRET"))$, associe le code du programme `g` qui prend en entrée une chaîne $y$ et :
    - simule les $|y|$ premières étapes du calcul de $f(x)$ à l'aide d'une machine universelle
    - si la simulation termine sans erreur dans ce délai, boucle indéfiniment
    - sinon, termine immédiatement

    La fonction $ρ'$ est calculable car construire le code source de `g` à partir de $(f, x)$ n'exécute pas $f(x)$ et termine toujours. Vérifions l'équivalence $(f, x) ∈ overline(pb("ARRET"))^+ <==> ρ'(f, x) ∈ (pb("ARRET")_∀)^+$ :
    #double-implication[
      Si $f(x)$ ne termine pas (sans erreur) alors pour toute entrée $y$, la simulation de $|y|$ étapes ne termine pas sans erreur, donc $g(y)$ termine pour tout $y$.
    ][
      Par contraposée, si $f(x)$ termine sans erreur en $s$ étapes alors pour toute entrée $y$ de taille $|y| ≥ s$, la simulation termine dans ce délai et $g(y)$ boucle indéfiniment, donc $g$ ne termine pas sur toute entrée.
    ]

    On a bien $overline(pb("ARRET")) ≤_m pb("ARRET")_∀$. Comme $overline(pb("ARRET"))$ n'est pas semi-décidable, $pb("ARRET")_∀$ ne l'est pas non plus. On obtient ainsi un problème explicite qui n'est ni semi-décidable, ni de complémentaire semi-décidable.
  ]
]
