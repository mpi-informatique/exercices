#import "/load.typ": exercice, question, sep

#let ex = exercice(
  meta: (
    titre: "Ruine du joueur avec objectif de trois euros",
    chapitres: ("probabilites", "series-numeriques"),
    matiere: "mathématiques",
    niveaux: ("MP",),
    difficulte: 2,
    duree: (0, 25),
    mots-cles: ("sigma-additivité", "continuité décroissante", "probabilités totales", "série géométrique"),
  ),
)[
  Un joueur dispose d'une fortune initiale de $1$ euro et souhaite atteindre $3$ euros. Il joue une suite infinie de coups indépendants : à chaque coup, il gagne $1$ euro avec probabilité $p ∈ ]0, 1[$ et perd $1$ euro avec probabilité $q = 1 - p$. La partie s'arrête dès que sa fortune atteint $0$ euro (ruine) ou $3$ euros (victoire).

  Pour tout $n ∈ NN^*$, on note $R_n$ (respectivement $G_n$) l'événement « le joueur est ruiné (respectivement gagne) au $n$-ième coup ».

  #question[
    Justifier qu'une ruine ne peut survenir qu'à un coup de rang impair et une victoire qu'à un coup de rang pair. Calculer $bb(P)(R_(2 k - 1))$ et $bb(P)(G_(2 k))$ pour tout $k ∈ NN^*$.
  ][
    À chaque coup, la fortune change de parité. Tant que la partie continue, elle ne peut valoir que $1$ ou $2$ : elle vaut donc nécessairement $1$ après tout nombre pair de coups et $2$ après tout nombre impair de coups.

    - La fortune ne peut atteindre $0$ qu'en partant de $1$, donc à un coup de rang impair $2 k - 1$ ($k ≥ 1$).
    - La fortune ne peut atteindre $3$ qu'en partant de $2$, donc à un coup de rang pair $2 k$ ($k ≥ 1$).

    Pour continuer jusqu'au coup $2 k - 2$ sans s'arrêter, le joueur doit réaliser $k - 1$ allers-retours successifs $1 ⟶ 2 ⟶ 1$, c'est-à-dire gagner à chaque coup impair $2 j - 1$ et perdre à chaque coup pair $2 j$ pour tout $j ∈ ⟦1, k - 1⟧$.
    - Pour être ruiné au coup $2 k - 1$, il perd ensuite au coup $2 k - 1$. Par indépendance des coups,
      $ bb(P)(R_(2 k - 1)) = (p q)^(k - 1) q. $
    - Pour gagner au coup $2 k$, il gagne ensuite aux coups $2 k - 1$ et $2 k$. Par indépendance des coups,
      $ bb(P)(G_(2 k)) = (p q)^(k - 1) p^2. $
  ]

  #question[
    On note $R$ l'événement « le joueur est ruiné » et $G$ l'événement « le joueur gagne ». Calculer $bb(P)(R)$ et $bb(P)(G)$, puis en déduire que la partie se termine presque sûrement.
  ][
    Comme les coups d'arrêt sont deux à deux incompatibles, on a $R = union.big_(k = 1)^(+∞) R_(2 k - 1)$ et $G = union.big_(k = 1)^(+∞) G_(2 k)$. De plus, $0 < p q ≤ 1 / 4 < 1$. Par $σ$-additivité et somme d'une série géométrique,
    $
      bb(P)(R) = ∑_(k = 1)^(+∞) q (p q)^(k - 1) = q / (1 - p q), #sep bb(P)(G) = ∑_(k = 1)^(+∞) p^2 (p q)^(k - 1) = p^2 / (1 - p q).
    $
    Or $q + p^2 = (1 - p) + p^2 = 1 - p(1 - p) = 1 - p q$. Les événements $R$ et $G$ étant incompatibles, on obtient
    $ bb(P)(R ∪ G) = bb(P)(R) + bb(P)(G) = (q + p^2) / (1 - p q) = 1. $
    La partie se termine donc presque sûrement.
  ]

  #question[
    Retrouver directement par continuité décroissante que la probabilité que la partie ne se termine jamais est nulle.
  ][
    Pour tout $k ∈ NN^*$, notons $C_k$ l'événement « la partie n'est pas terminée après $2 k$ coups ». Cet événement correspond exactement à $k$ allers-retours $1 ⟶ 2 ⟶ 1$, donc $bb(P)(C_k) = (p q)^k$.

    L'événement $I$ (« la partie ne se termine jamais ») s'écrit $I = inter.big_(k = 1)^(+∞) C_k$, où la suite $(C_k)_(k ≥ 1)$ est décroissante pour l'inclusion. Par continuité décroissante,
    $ bb(P)(I) = lim_(k → +∞) bb(P)(C_k) = lim_(k → +∞) (p q)^k = 0, $
    car $0 < p q < 1$.
  ]

  #question[
    On suppose maintenant que le joueur démarre avec $2$ euros. À l'aide de la formule des probabilités totales, calculer sa nouvelle probabilité de victoire. Que valent les deux probabilités de victoire lorsque $p = 1 / 2$ ?
  ][
    Notons $G'$ l'événement « le joueur gagne en partant de $2$ euros », et $D_1$ l'événement « il gagne le premier coup ». Le couple $(D_1, overline(D_1))$ est un système complet d'événements :
    - sachant $D_1$ (probabilité $p$), la fortune passe immédiatement à $3$ euros, donc $bb(P)_(D_1) (G') = 1$
    - sachant $overline(D_1)$ (probabilité $q$), la fortune passe à $1$ euro et les coups suivants sont indépendants du premier, donc on est ramené à la situation initiale et $bb(P)_(overline(D_1)) (G') = bb(P)(G) = p^2 / (1 - p q)$

    Par la formule des probabilités totales,
    $ bb(P)(G') = p · 1 + q · p^2 / (1 - p q) = (p(1 - p q) + p^2 q) / (1 - p q) = p / (1 - p q). $
    Lorsque $p = q = 1 / 2$, on a $1 - p q = 3 / 4$, d'où $bb(P)(G) = 1 / 3$ (en partant de $1$ euro) et $bb(P)(G') = 2 / 3$ (en partant de $2$ euros).
  ]
]
