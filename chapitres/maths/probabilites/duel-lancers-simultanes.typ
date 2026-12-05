#import "/load.typ": exercice, question, sep

#let ex = exercice(
  meta: (
    titre: "Duel de lancers indépendants",
    chapitres: ("probabilites", "familles-sommables", "series-numeriques"),
    matiere: "mathématiques",
    niveaux: ("MP",),
    difficulte: 3,
    duree: (0, 25),
    mots-cles: ("familles sommables", "système quasi-complet", "sigma-additivité", "probabilités conditionnelles"),
  ),
)[
  Alice et Bob lancent chacun indéfiniment une pièce, tous les lancers des deux joueurs étant mutuellement indépendants. La pièce d'Alice donne Pile avec probabilité $p ∈ ]0, 1[$ ($q = 1 - p$), et celle de Bob donne Pile avec probabilité $r ∈ ]0, 1[$ ($s = 1 - r$).

  Pour tout $n ∈ NN^*$, on note $A_n$ l'événement « Alice obtient son premier Pile au $n$-ième lancer » et $B_n$ l'événement « Bob obtient son premier Pile au $n$-ième lancer ».

  #question[
    Calculer $bb(P)(A_m ∩ B_n)$ pour tout $(m, n) ∈ (NN^*)^2$ et justifier que la famille $(A_m ∩ B_n)_((m, n) ∈ (NN^*)^2)$ est un système quasi-complet d'événements.
  ][
    Pour tous $m, n ∈ NN^*$, les lancers d'Alice et de Bob étant indépendants, $A_m$ et $B_n$ sont indépendants, donc
    $ bb(P)(A_m ∩ B_n) = bb(P)(A_m) bb(P)(B_n) = p q^(m - 1) r s^(n - 1). $
    Les événements $A_m ∩ B_n$ sont deux à deux incompatibles (le couple de rangs des premiers Piles est unique s'il existe). Par produit de deux séries géométriques convergentes à termes positifs, la famille $(bb(P)(A_m ∩ B_n))_((m, n) ∈ (NN^*)^2)$ est sommable et
    $
      ∑_((m, n) ∈ (NN^*)^2) bb(P)(A_m ∩ B_n) = (∑_(m = 1)^(+∞) p q^(m - 1)) (∑_(n = 1)^(+∞) r s^(n - 1)) = p / (1 - q) · r / (1 - s) = 1.
    $
    La famille $(A_m ∩ B_n)_((m, n) ∈ (NN^*)^2)$ est donc un système quasi-complet d'événements.
  ]

  #question[
    Calculer la probabilité de l'événement $E$ (« Alice et Bob obtiennent leur premier Pile au même rang ») et celle de l'événement $F$ (« Alice obtient son premier Pile strictement avant Bob »).
  ][
    L'événement $E$ est la réunion disjointe $union.big_(n = 1)^(+∞) (A_n ∩ B_n)$. Comme $0 < q s < 1$, la $σ$-additivité donne
    $ bb(P)(E) = ∑_(n = 1)^(+∞) bb(P)(A_n ∩ B_n) = p r ∑_(n = 1)^(+∞) (q s)^(n - 1) = (p r) / (1 - q s). $

    De même, $F = union.big_(m = 1)^(+∞) union.big_(n = m + 1)^(+∞) (A_m ∩ B_n)$ est une réunion dénombrable d'événements deux à deux incompatibles. Par sommation par paquets pour les familles sommables de réels positifs,
    $
      bb(P)(F) = ∑_(m = 1)^(+∞) (∑_(n = m + 1)^(+∞) p q^(m - 1) r s^(n - 1)) = ∑_(m = 1)^(+∞) p q^(m - 1) · (r s^m) / (1 - s) = p s ∑_(m = 1)^(+∞) (q s)^(m - 1) = (p s) / (1 - q s).
    $

    _Remarque._ Par symétrie, l'événement $G$ (« Bob obtient son premier Pile strictement avant Alice ») a pour probabilité $(q r) / (1 - q s)$. On vérifie que $p r + p s + q r = p(r + s) + q r = p + r - p r = 1 - (1 - p)(1 - r) = 1 - q s$, donc $bb(P)(E) + bb(P)(F) + bb(P)(G) = 1$.
  ]

  #question[
    Sachant qu'Alice a obtenu son premier Pile strictement avant Bob, quelle est la probabilité qu'elle l'ait obtenu dès le premier lancer ?
  ][
    L'événement $F ∩ A_1$ s'écrit $union.big_(n = 2)^(+∞) (A_1 ∩ B_n)$, réunion disjointe de probabilité
    $ bb(P)(F ∩ A_1) = ∑_(n = 2)^(+∞) p r s^(n - 1) = p · (r s) / (1 - s) = p s. $
    Comme $bb(P)(F) = (p s) / (1 - q s) > 0$, la définition de la probabilité conditionnelle donne
    $ bb(P)_F (A_1) = (bb(P)(F ∩ A_1)) / (bb(P)(F)) = (p s) / ((p s) / (1 - q s)) = 1 - q s. $
  ]

  #question[
    On suppose désormais que les deux pièces sont équilibrées ($p = r = 1 / 2$). On note $D$ l'événement « le rang du premier Pile d'Alice divise celui de Bob ». Exprimer $D$ comme une réunion dénombrable d'événements incompatibles, puis montrer que
    $ bb(P)(D) = ∑_(m = 1)^(+∞) 1 / (2^m (2^m - 1)). $
  ][
    Dire que le rang $m$ d'Alice divise le rang $n$ de Bob signifie qu'il existe $k ∈ NN^*$ tel que $n = k m$. Ainsi
    $ D = union.big_(m = 1)^(+∞) union.big_(k = 1)^(+∞) (A_m ∩ B_(k m)), $
    réunion dénombrable d'événements deux à deux incompatibles (le couple $(m, k m)$ détermine de manière unique $(m, k)$).

    Pour $p = r = 1 / 2$, on a $bb(P)(A_m ∩ B_(k m)) = 1 / 2^m · 1 / 2^(k m)$. Par sommation par paquets de cette famille à termes positifs,
    $
      bb(P)(D) = ∑_(m = 1)^(+∞) 1 / 2^m (∑_(k = 1)^(+∞) (1 / 2^m)^k) = ∑_(m = 1)^(+∞) 1 / 2^m · (1 / 2^m) / (1 - 1 / 2^m) = ∑_(m = 1)^(+∞) 1 / (2^m (2^m - 1)).
    $
  ]
]
