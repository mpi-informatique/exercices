#import "/load.typ": exercice, question, sep

#let ex = exercice(
  meta: (
    titre: "Complexité de l'algorithme d'Euclide",
    chapitres: ("arithmetique", "structures-algebriques"),
    matiere: "mathématiques",
    niveaux: ("MP",),
    difficulte: 2,
    duree: (0, 20),
    mots-cles: (
      "algorithme d'Euclide",
      "complexité",
      "suite de Fibonacci",
      "théorème de Lamé",
    ),
  ),
)[
  Soient $a, b ∈ NN^*$ tels que $a > b$. On définit la suite des restes de l'algorithme d'Euclide par $r_0 = a$, $r_1 = b$ et, tant que $r_k > 0$, $r_(k + 1)$ est le reste de la division euclidienne de $r_(k - 1)$ par $r_k$ :
  $ r_(k - 1) = q_k r_k + r_(k + 1), #sep 0 ≤ r_(k + 1) < r_k. $
  On note $N ∈ NN^*$ le nombre de divisions euclidiennes effectuées jusqu'à obtenir $r_(N + 1) = 0$ (de sorte que $r_N > 0$ et $r_(N + 1) = 0$).

  #question[
    Justifier brièvement la terminaison de l'algorithme et l'égalité $r_N = op("PGCD")(a, b)$, puis montrer que pour tout $k ∈ ⟦0, N - 1⟧$,
    $ r_(k + 2) < r_k / 2. $
  ][
    La suite des restes $(r_k)_(k ≥ 0)$ est une suite strictement décroissante d'entiers naturels, donc elle atteint nécessairement $0$ en un nombre fini d'étapes $N ≥ 1$. À chaque étape, $op("PGCD")(r_(k - 1), r_k) = op("PGCD")(r_k, r_(k + 1))$, d'où de proche en proche
    $
      op("PGCD")(a, b) = op("PGCD")(r_0, r_1) = ⋯ = op("PGCD")(r_N, r_(N + 1)) = op("PGCD")(r_N, 0) = r_N.
    $

    Fixons $k ∈ ⟦0, N - 1⟧$. On a $r_k > r_(k + 1) > 0$ et $r_k = q_(k + 1) r_(k + 1) + r_(k + 2)$ avec $0 ≤ r_(k + 2) < r_(k + 1)$ et $q_(k + 1) ≥ 1$. Distinguons deux cas :
    - Si $r_(k + 1) ≤ r_k / 2$, alors $r_(k + 2) < r_(k + 1) ≤ r_k / 2$.
    - Si $r_(k + 1) > r_k / 2$, alors $r_(k + 1) < r_k < 2 r_(k + 1)$, donc le quotient $q_(k + 1)$ vaut nécessairement $1$, et par suite
      $ r_(k + 2) = r_k - r_(k + 1) < r_k - r_k / 2 = r_k / 2. $
    Dans les deux cas, $r_(k + 2) < r_k / 2$ : le reste est strictement divisé par $2$ toutes les deux étapes.
  ]

  #question[
    En déduire que le nombre de divisions vérifie
    $ N ≤ 2 log_2 (b) + 1. $
  ][
    Par récurrence immédiate à partir de la question précédente, pour tout entier $m ≥ 0$ tel que $2 m + 1 ≤ N$, on a
    $ r_(2 m + 1) ≤ r_1 / 2^m = b / 2^m. $
    Distinguons selon la parité de $N$ :
    - Si $N = 2 m + 1$ ($m ∈ NN$), alors $1 ≤ r_N = r_(2 m + 1) ≤ b / 2^m$, donc $2^m ≤ b$, d'où $m ≤ log_2 (b)$ et $N = 2 m + 1 ≤ 2 log_2 (b) + 1$.
    - Si $N = 2 m + 2$ ($m ∈ NN$), alors $r_(2 m + 1) = r_(N - 1) > r_N ≥ 1$, donc $r_(2 m + 1) ≥ 2$. Il vient $2 ≤ b / 2^m$, soit $2^(m + 1) ≤ b$, d'où $m + 1 ≤ log_2 (b)$ et $N = 2 m + 2 ≤ 2 log_2 (b) < 2 log_2 (b) + 1$.

    Dans tous les cas, $N ≤ 2 log_2 (b) + 1 = cal(O)(log b)$.
  ]

  #question[
    On définit la suite de Fibonacci $(F_n)_(n ≥ 0)$ par $F_0 = 0$, $F_1 = 1$ et $F_(n + 2) = F_(n + 1) + F_n$ pour tout $n ∈ NN$.
    + Montrer par récurrence forte que pour tout $k ∈ ⟦0, N⟧$, on a $r_(N - k) ≥ F_(k + 2)$ (en particulier $b ≥ F_(N + 1)$).
    + Pour tout entier $n ≥ 1$, déterminer le nombre de divisions effectuées par l'algorithme d'Euclide sur le couple $(F_(n + 2), F_(n + 1))$.
    + En posant $φ = (1 + sqrt(5)) / 2$, montrer que $F_(n + 1) ≥ φ^(n - 1)$ pour tout $n ≥ 1$. En déduire une majoration plus fine de $N$ en fonction de $log_2 (b)$ et la comparer à la borne de la question précédente.
  ][
    + Montrons par récurrence forte sur $k ∈ ⟦0, N⟧$ la propriété $cal(P)(k) : r_(N - k) ≥ F_(k + 2)$.
      - Pour $k = 0$, $r_N ≥ 1 = F_2$.
      - Pour $k = 1$, comme $r_(N - 1) > r_N ≥ 1$ (y compris si $N = 1$, puisque $a > b$), on a $r_(N - 1) ≥ 2 = F_3$.
      - Soit $k ∈ ⟦2, N⟧$ tel que $cal(P)(k - 1)$ et $cal(P)(k - 2)$ soient vraies. Comme $r_(N - k) > r_(N - k + 1)$, le quotient $q_(N - k + 1)$ vérifie $q_(N - k + 1) ≥ 1$, donc
        $
          r_(N - k) = q_(N - k + 1) r_(N - k + 1) + r_(N - k + 2) ≥ r_(N - k + 1) + r_(N - k + 2) ≥ F_(k + 1) + F_k = F_(k + 2).
        $
      Pour $k = N - 1$, on obtient en particulier $b = r_1 ≥ F_(N + 1)$ (et pour $k = N$, $a = r_0 ≥ F_(N + 2)$).

    + Soit $n ≥ 1$. On a $F_(n + 2) > F_(n + 1) ≥ 1$. Pour chaque $k ∈ ⟦1, n - 1⟧$, l'identité $F_(n + 3 - k) = 1 · F_(n + 2 - k) + F_(n + 1 - k)$ avec $0 < F_(n + 1 - k) < F_(n + 2 - k)$ (car $n + 1 - k ≥ 2$) est la division euclidienne de $F_(n + 3 - k)$ par $F_(n + 2 - k)$. On obtient donc par récurrence $r_k = F_(n + 2 - k)$ pour tout $k ∈ ⟦0, n⟧$.

      À l'étape $n$, $r_(n - 1) = F_3 = 2$ et $r_n = F_2 = 1$, donc la $n$-ième division est $2 = 2 × 1 + 0$ et donne $r_(n + 1) = 0$. L'algorithme effectue donc exactement $N = n$ divisions : les couples de nombres de Fibonacci consécutifs $(F_(n + 2), F_(n + 1))$ réalisent le pire cas.

    + Montrons par récurrence forte que $F_(n + 1) ≥ φ^(n - 1)$ pour tout $n ≥ 1$. On rappelle que $φ > 0$ vérifie $φ^2 = φ + 1$.
      - Pour $n = 1$, $F_2 = 1 ≥ φ^0 = 1$.
      - Pour $n = 2$, $F_3 = 2 ≥ (1 + sqrt(5)) / 2 = φ^1$ (car $sqrt(5) < 3$).
      - Si la propriété est vraie aux rangs $n$ et $n + 1$ ($n ≥ 1$), alors
        $
          F_(n + 3) = F_(n + 2) + F_(n + 1) ≥ φ^n + φ^(n - 1) = φ^(n - 1) (φ + 1) = φ^(n - 1) · φ^2 = φ^(n + 1).
        $

      D'après la première sous-question, on a donc $b ≥ F_(N + 1) ≥ φ^(N - 1)$. En passant au logarithme en base $2$,
      $
        N - 1 ≤ (log_2 (b)) / (log_2 (φ)), #sep "soit" #sep N ≤ 1 / (log_2 (φ)) log_2 (b) + 1.
      $
      Comme $1 / (log_2 (φ)) = (ln 2) / (ln φ) ≈ 1,44 < 2$, cette majoration améliore la constante multiplicative de la question 2 (et elle est asymptotiquement optimale puisque $F_n ∼ φ^n / sqrt(5)$).

      #underline[Remarque] : comme $log_10 (φ) ≈ 0,209 > 1 / 5$, cette inégalité implique aussi le _théorème de Lamé_ : le nombre de divisions de l'algorithme d'Euclide est inférieur à cinq fois le nombre de chiffres décimaux de $b$.
  ]
]
