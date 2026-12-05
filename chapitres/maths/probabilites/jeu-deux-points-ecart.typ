#import "/load.typ": exercice, question, sep

#let ex = exercice(
  meta: (
    titre: "Match en deux points d'écart",
    chapitres: ("probabilites", "series-numeriques"),
    matiere: "mathématiques",
    niveaux: ("MP",),
    difficulte: 2,
    duree: (0, 25),
    mots-cles: ("sigma-additivité", "continuité décroissante", "indépendance", "série géométrique"),
  ),
)[
  Deux joueurs $A$ et $B$ s'affrontent dans une suite infinie de manches indépendantes. À chaque manche, $A$ gagne avec probabilité $p ∈ ]0, 1[$ et $B$ gagne avec probabilité $q = 1 - p$. La partie s'arrête dès qu'un joueur mène de deux manches d'écart (ce qui ne peut donc se produire qu'à un rang pair), et ce joueur remporte alors la partie.

  On regroupe les manches par paires : pour tout $k ∈ NN^*$, on considère la $k$-ième paire (les manches $2 k - 1$ et $2 k$) et on note :
  - $V_k$ l'événement « $A$ gagne les deux manches de la $k$-ième paire »
  - $W_k$ l'événement « $B$ gagne les deux manches de la $k$-ième paire »
  - $E_k$ l'événement « $A$ et $B$ gagnent chacun une manche lors de la $k$-ième paire »

  #question[
    Calculer $bb(P)(V_k)$, $bb(P)(W_k)$ et $bb(P)(E_k)$ pour tout $k ∈ NN^*$. En déduire, pour tout $k ∈ NN^*$, la probabilité de l'événement $G_k$ (« $A$ remporte la partie à l'issue de la $k$-ième paire »).
  ][
    À chaque paire, les deux manches sont indépendantes. On obtient donc pour tout $k ∈ NN^*$ :
    $ bb(P)(V_k) = p^2, #sep bb(P)(W_k) = q^2, #sep bb(P)(E_k) = 2 p q, $
    le facteur $2$ correspondant aux deux ordres possibles ($A$ puis $B$, ou $B$ puis $A$).

    Le joueur $A$ remporte la partie à l'issue de la $k$-ième paire si et seulement si le score revient à égalité après chacune des $k - 1$ premières paires, puis $A$ gagne les deux manches de la $k$-ième paire :
    $ G_k = E_1 ∩ ⋯ ∩ E_(k - 1) ∩ V_k $
    (avec $G_1 = V_1$). Les paires portant sur des manches disjointes, les événements $E_1, …, E_(k - 1), V_k$ sont mutuellement indépendants, d'où
    $ bb(P)(G_k) = (2 p q)^(k - 1) p^2. $
  ]

  #question[
    On note $G$ l'événement « $A$ remporte la partie » et $H$ l'événement « $B$ remporte la partie ». Calculer $bb(P)(G)$ et $bb(P)(H)$, puis en déduire que la partie se termine presque sûrement.
  ][
    On a $G = union.big_(k = 1)^(+∞) G_k$, où les événements $(G_k)_(k ≥ 1)$ sont deux à deux incompatibles.

    De plus, $1 - 2 p q = (p + q)^2 - 2 p q = p^2 + q^2 > 0$, donc $0 < 2 p q < 1$. Par $σ$-additivité et somme d'une série géométrique,
    $
      bb(P)(G) = ∑_(k = 1)^(+∞) bb(P)(G_k) = p^2 ∑_(k = 1)^(+∞) (2 p q)^(k - 1) = p^2 / (1 - 2 p q) = p^2 / (p^2 + q^2).
    $
    En échangeant les rôles de $A$ et $B$ (donc de $p$ et $q$), on obtient de même
    $ bb(P)(H) = q^2 / (p^2 + q^2). $
    Les événements $G$ et $H$ étant incompatibles, la probabilité que la partie se termine vaut
    $ bb(P)(G ∪ H) = bb(P)(G) + bb(P)(H) = (p^2 + q^2) / (p^2 + q^2) = 1. $
    La partie se termine donc presque sûrement.
  ]

  #question[
    Exprimer l'événement $I$ (« la partie ne se termine jamais ») comme une intersection dénombrable et retrouver directement $bb(P)(I) = 0$ par continuité décroissante.
  ][
    La partie ne se termine jamais si et seulement si chaque paire se conclut sur une égalité :
    $ I = inter.big_(k = 1)^(+∞) E_k = inter.big_(n = 1)^(+∞) C_n, #sep "où" C_n = inter.big_(k = 1)^n E_k. $
    La suite d'événements $(C_n)_(n ≥ 1)$ est décroissante pour l'inclusion. Par continuité décroissante et indépendance mutuelle des $(E_k)_(k ≥ 1)$,
    $ bb(P)(I) = lim_(n → +∞) bb(P)(C_n) = lim_(n → +∞) (2 p q)^n = 0, $
    puisque $0 < 2 p q < 1$.
  ]

  #question[
    Comparer $bb(P)(G)$ et $p$ lorsque $p = 2 / 3$. Comment interpréter ce résultat ?
  ][
    Pour $p = 2 / 3$ et $q = 1 / 3$, on trouve
    $ bb(P)(G) = (4 / 9) / (4 / 9 + 1 / 9) = 4 / 5 > 2 / 3. $
    L'exigence de deux manches d'écart amplifie l'avantage du joueur le plus fort : sa probabilité de remporter la partie passe d'environ 66,7 % sur une manche isolée à 80 %.
  ]
]
