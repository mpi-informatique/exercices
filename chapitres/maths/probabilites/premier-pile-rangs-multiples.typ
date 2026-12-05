#import "/load.typ": exercice, question, sep

#let ex = exercice(
  meta: (
    titre: "Premier Pile et rangs multiples",
    chapitres: ("probabilites", "series-numeriques"),
    matiere: "mathématiques",
    niveaux: ("MP",),
    difficulte: 1,
    duree: (0, 15),
    mots-cles: ("sigma-additivité", "continuité décroissante", "événement presque sûr", "série géométrique"),
  ),
)[
  On effectue une suite infinie de lancers indépendants d'une pièce truquée donnant Pile avec probabilité $p ∈ ]0, 1[$ et Face avec probabilité $q = 1 - p$.

  Pour tout $n ∈ NN^*$, on note $P_n$ l'événement « obtenir Pile au $n$-ième lancer » et $A_n$ l'événement « obtenir le premier Pile au $n$-ième lancer ».

  #question[
    Pour tout $n ∈ NN^*$, exprimer $A_n$ à l'aide des événements $P_k$, puis calculer $bb(P)(A_n)$.
  ][
    Pour $n = 1$, on a $A_1 = P_1$, donc $bb(P)(A_1) = p$.
    Pour $n ≥ 2$, obtenir le premier Pile au $n$-ième lancer signifie obtenir Face aux $n - 1$ premiers lancers et Pile au $n$-ième :
    $ A_n = overline(P_1) ∩ ⋯ ∩ overline(P_(n - 1)) ∩ P_n. $
    Les événements $(P_k)_(k ≥ 1)$ étant mutuellement indépendants et la négation conservant l'indépendance, les événements $overline(P_1), …, overline(P_(n - 1)), P_n$ sont mutuellement indépendants. On obtient donc pour tout $n ∈ NN^*$ :
    $ bb(P)(A_n) = q^(n - 1) p. $
  ]

  #question[
    Montrer que l'on obtient presque sûrement au moins un Pile.
  ][
    Notons $A$ l'événement « obtenir au moins un Pile ». Cet événement s'écrit $A = union.big_(n = 1)^(+∞) A_n$, et les événements $(A_n)_(n ≥ 1)$ sont deux à deux incompatibles (le premier Pile ne peut apparaître qu'à un unique rang). Par $σ$-additivité de la probabilité et somme d'une série géométrique de raison $q ∈ ]0, 1[$,
    $ bb(P)(A) = ∑_(n = 1)^(+∞) bb(P)(A_n) = p ∑_(n = 1)^(+∞) q^(n - 1) = p / (1 - q) = p / p = 1. $

    _Autre preuve._ L'événement contraire est $overline(A) = inter.big_(n = 1)^(+∞) overline(P_n) = inter.big_(N = 1)^(+∞) B_N$, où $B_N = inter.big_(n = 1)^N overline(P_n)$. La suite $(B_N)_(N ≥ 1)$ est décroissante pour l'inclusion, donc par continuité décroissante et indépendance,
    $ bb(P)(overline(A)) = lim_(N → +∞) bb(P)(B_N) = lim_(N → +∞) q^N = 0, $
    d'où $bb(P)(A) = 1 - bb(P)(overline(A)) = 1$.
  ]

  #question[
    Soit $d ∈ NN$ avec $d ≥ 2$. Calculer la probabilité que le premier Pile apparaisse à un rang multiple de $d$. Simplifier l'expression obtenue lorsque $d = 3$.
  ][
    Notons $M_d$ l'événement « le premier Pile apparaît à un rang multiple de $d$ ». On a
    $ M_d = union.big_(k = 1)^(+∞) A_(k d). $
    Les événements $(A_(k d))_(k ≥ 1)$ étant deux à deux incompatibles, la $σ$-additivité donne
    $ bb(P)(M_d) = ∑_(k = 1)^(+∞) bb(P)(A_(k d)) = ∑_(k = 1)^(+∞) p q^(k d - 1) = p q^(d - 1) ∑_(k = 0)^(+∞) (q^d)^k. $
    Comme $0 < q^d < 1$, cette série géométrique converge et
    $ bb(P)(M_d) = (p q^(d - 1)) / (1 - q^d). $
    Lorsque $d = 3$, l'identité $1 - q^3 = (1 - q)(1 + q + q^2) = p(1 + q + q^2)$ permet de simplifier par $p$ :
    $ bb(P)(M_3) = q^2 / (1 + q + q^2). $
  ]
]
