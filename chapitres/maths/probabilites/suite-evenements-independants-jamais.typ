#import "/load.typ": exercice, question, sep

#let ex = exercice(
  meta: (
    titre: "Probabilité qu'aucun événement d'une suite ne se réalise",
    chapitres: ("probabilites", "series-numeriques"),
    matiere: "mathématiques",
    niveaux: ("MP",),
    difficulte: 3,
    duree: (0, 30),
    mots-cles: ("indépendance", "continuité décroissante", "séries à termes positifs", "événement négligeable"),
  ),
)[
  Soit $(A_n)_(n ≥ 1)$ une suite d'événements mutuellement indépendants d'un espace probabilisé $(Ω, cal(A), bb(P))$. Pour tout $n ∈ NN^*$, on pose $p_n = bb(P)(A_n)$ et on suppose $p_n ∈ ]0, 1[$.

  On note $E = inter.big_(n = 1)^(+∞) overline(A_n)$ l'événement « aucun des événements $A_n$ ne se réalise » et $F = union.big_(n = 1)^(+∞) A_n$ l'événement « au moins un des événements $A_n$ se réalise ».

  #question[
    Montrer que
    $ bb(P)(E) = lim_(N → +∞) ∏_(n = 1)^N (1 - p_n). $
  ][
    Pour tout $N ∈ NN^*$, posons $E_N = inter.big_(n = 1)^N overline(A_n)$. La suite d'événements $(E_N)_(N ≥ 1)$ est décroissante pour l'inclusion et vérifie $inter.big_(N = 1)^(+∞) E_N = E$.

    Comme la négation conserve l'indépendance, les événements $overline(A_1), …, overline(A_N)$ sont mutuellement indépendants, donc
    $ bb(P)(E_N) = ∏_(n = 1)^N bb(P)(overline(A_n)) = ∏_(n = 1)^N (1 - p_n). $
    Le théorème de continuité décroissante conclut alors que $bb(P)(E) = lim_(N → +∞) ∏_(n = 1)^N (1 - p_n)$.
  ]

  #question(label: <q-div>)[
    À l'aide de l'inégalité $1 - x ≤ e^(-x)$ valable pour tout $x ∈ RR$, montrer que si la série $∑ p_n$ diverge alors $bb(P)(E) = 0$ (et donc $bb(P)(F) = 1$).
  ][
    Pour tout $n ∈ NN^*$, on a $0 < 1 - p_n ≤ e^(-p_n)$. En multipliant ces inégalités à termes positifs pour $n$ allant de $1$ à $N$, on obtient
    $ 0 ≤ ∏_(n = 1)^N (1 - p_n) ≤ ∏_(n = 1)^N e^(-p_n) = exp(-∑_(n = 1)^N p_n). $
    Comme la série à termes positifs $∑ p_n$ diverge, ses sommes partielles tendent vers $+∞$, donc $exp(-∑_(n = 1)^N p_n) ⟶ 0$ lorsque $N ⟶ +∞$. Par encadrement, $bb(P)(E) = 0$, puis $bb(P)(F) = 1 - bb(P)(E) = 1$.
  ]

  #question(label: <q-conv>)[
    On suppose réciproquement que la série $∑ p_n$ converge.
    + Justifier que la série $∑ ln(1 - p_n)$ converge.
    + En déduire que $bb(P)(E) > 0$.

    _Indication._ Utiliser un équivalent de $-ln(1 - p_n)$ lorsque $n ⟶ +∞$, puis écrire le produit partiel à l'aide de l'exponentielle.
  ][
    + Comme la série $∑ p_n$ converge, son terme général tend vers $0$. Pour tout $n ≥ 1$, $p_n ∈ ]0, 1[$, donc $-ln(1 - p_n) > 0$, et lorsque $n ⟶ +∞$ on a
      $ -ln(1 - p_n) ∼ p_n. $
      Par critère de comparaison par équivalence pour les séries à termes positifs, la série $∑ (-ln(1 - p_n))$ converge, et donc la série $∑ ln(1 - p_n)$ converge vers un réel $S ∈ RR$.

    + Pour tout $N ∈ NN^*$, comme $1 - p_n > 0$ pour tout $n ≥ 1$, on peut écrire
      $ ∏_(n = 1)^N (1 - p_n) = exp(∑_(n = 1)^N ln(1 - p_n)). $
      Par continuité de la fonction exponentielle,
      $ bb(P)(E) = lim_(N → +∞) exp(∑_(n = 1)^N ln(1 - p_n)) = e^S > 0. $
  ]

  #question[
    Application. On lance une suite infinie de dés équilibrés indépendants, le $n$-ième dé possédant $d_n ≥ 2$ faces numérotées de $1$ à $d_n$. Dire si l'événement « ne jamais obtenir la face $1$ » est négligeable ou de probabilité strictement positive dans les deux cas suivants :
    + $d_n = n + 1$ pour tout $n ∈ NN^*$
    + $d_n = n^2 + 1$ pour tout $n ∈ NN^*$
  ][
    Notons $A_n$ l'événement « obtenir la face $1$ au $n$-ième lancer ». Les événements $(A_n)_(n ≥ 1)$ sont mutuellement indépendants et $p_n = bb(P)(A_n) = 1 / d_n ∈ ]0, 1[$. L'événement étudié est $E = inter.big_(n = 1)^(+∞) overline(A_n)$.
    + Pour $d_n = n + 1$, on a $p_n = 1 / (n + 1)$. La série harmonique $∑ 1 / (n + 1)$ diverge, donc d'après la @q-div, $bb(P)(E) = 0$ : l'événement est négligeable.
    + Pour $d_n = n^2 + 1$, on a $0 < p_n = 1 / (n^2 + 1) ≤ 1 / n^2$. La série de Riemann $∑ 1 / n^2$ converge, donc $∑ p_n$ converge. D'après la @q-conv, $bb(P)(E) > 0$.
  ]
]
