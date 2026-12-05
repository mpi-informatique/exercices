#import "/load.typ": exercice, question, sep

#let ex = exercice(
  meta: (
    titre: "Intersection dénombrable d'événements",
    chapitres: ("probabilites", "series-numeriques"),
    matiere: "mathématiques",
    niveaux: ("MP",),
    difficulte: 1,
    duree: (0, 15),
    mots-cles: ("événement presque sûr", "sous-additivité", "continuité décroissante", "produit télescopique"),
  ),
)[
  Soit $(A_n)_(n ≥ 1)$ une suite d'événements d'un espace probabilisé $(Ω, cal(A), bb(P))$.

  #question[
    On suppose que $bb(P)(A_n) = 1$ pour tout $n ∈ NN^*$. Montrer que $bb(P)(inter.big_(n = 1)^(+∞) A_n) = 1$.
  ][
    Passons au complémentaire :
    $ overline(inter.big_(n = 1)^(+∞) A_n) = union.big_(n = 1)^(+∞) overline(A_n). $
    Pour tout $n ∈ NN^*$, on a $bb(P)(overline(A_n)) = 1 - bb(P)(A_n) = 0$. Par sous-additivité dénombrable,
    $ 0 ≤ bb(P)(union.big_(n = 1)^(+∞) overline(A_n)) ≤ ∑_(n = 1)^(+∞) bb(P)(overline(A_n)) = 0. $
    On en déduit que $bb(P)(union.big_(n = 1)^(+∞) overline(A_n)) = 0$, donc
    $ bb(P)(inter.big_(n = 1)^(+∞) A_n) = 1 - bb(P)(union.big_(n = 1)^(+∞) overline(A_n)) = 1. $
    Une intersection dénombrable d'événements presque sûrs est donc presque sûre.
  ]

  #question[
    On ne suppose plus $bb(P)(A_n) = 1$, mais seulement que $bb(P)(A_n) ≥ 1 - 1 / 2^(n + 1)$ pour tout $n ∈ NN^*$. Montrer que $bb(P)(inter.big_(n = 1)^(+∞) A_n) ≥ 1 / 2$.
  ][
    Pour tout $n ∈ NN^*$, on a $bb(P)(overline(A_n)) = 1 - bb(P)(A_n) ≤ 1 / 2^(n + 1)$. Par sous-additivité dénombrable et somme d'une série géométrique,
    $
      bb(P)(union.big_(n = 1)^(+∞) overline(A_n)) ≤ ∑_(n = 1)^(+∞) bb(P)(overline(A_n)) ≤ ∑_(n = 1)^(+∞) 1 / 2^(n + 1) = (1 / 4) / (1 - 1 / 2) = 1 / 2.
    $
    En passant au complémentaire, on obtient
    $ bb(P)(inter.big_(n = 1)^(+∞) A_n) = 1 - bb(P)(union.big_(n = 1)^(+∞) overline(A_n)) ≥ 1 - 1 / 2 = 1 / 2. $
  ]

  #question[
    On suppose désormais que les événements $(A_n)_(n ≥ 1)$ sont mutuellement indépendants et vérifient $bb(P)(A_n) = 1 - 1 / (n + 1)^2$ pour tout $n ∈ NN^*$. Calculer $bb(P)(inter.big_(n = 1)^(+∞) A_n)$.
  ][
    Pour tout $N ∈ NN^*$, posons $B_N = inter.big_(n = 1)^N A_n$. La suite $(B_N)_(N ≥ 1)$ est décroissante pour l'inclusion et vérifie $inter.big_(N = 1)^(+∞) B_N = inter.big_(n = 1)^(+∞) A_n$. Par continuité décroissante et indépendance mutuelle,
    $ bb(P)(inter.big_(n = 1)^(+∞) A_n) = lim_(N → +∞) bb(P)(B_N) = lim_(N → +∞) ∏_(n = 1)^N (1 - 1 / (n + 1)^2). $
    Factorisons le terme général pour faire apparaître un produit télescopique :
    $ 1 - 1 / (n + 1)^2 = ((n + 1)^2 - 1) / (n + 1)^2 = (n(n + 2)) / (n + 1)^2 = n / (n + 1) · (n + 2) / (n + 1). $
    Pour tout $N ∈ NN^*$, on obtient
    $
      ∏_(n = 1)^N (1 - 1 / (n + 1)^2) = (∏_(n = 1)^N n / (n + 1)) (∏_(n = 1)^N (n + 2) / (n + 1)) = 1 / (N + 1) · (N + 2) / 2 = (N + 2) / (2(N + 1)).
    $
    En passant à la limite lorsque $N ⟶ +∞$, on conclut que
    $ bb(P)(inter.big_(n = 1)^(+∞) A_n) = 1 / 2. $
  ]
]
