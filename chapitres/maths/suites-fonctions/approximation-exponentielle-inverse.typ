#import "/load.typ": exercice, question

#let ex = exercice(meta: (
  titre: "Convergence uniforme vers l'exponentielle décroissante",
  chapitres: ("suites-et-series-de-fonctions",),
  matiere: "mathématiques",
  niveaux: ("MP",),
  difficulte: 2,
))[
  Pour $n ≥ 1$, soit $f_n : RR_+ ⟶ RR$ définie par $f_n (x) = (1 + x / n)^(-n)$.

  #question[Étudier la limite simple de $(f_n)$ sur $RR_+$ et montrer que pour tout $x ∈ RR_+$, $f_n (x) ≥ lim_(k ⟶ +∞) f_k (x)$.][
    Pour tout $x ∈ RR_+$,
    $ f_n (x) = exp(-n ln(1 + x / n)) = exp(-x + o(1)) ⟶ e^(-x). $
    La suite $(f_n)$ converge donc simplement sur $RR_+$ vers $f : x ↦ e^(-x)$.
    De plus, pour tout $t ≥ 0$, $ln(1 + t) ≤ t$, donc $-n ln(1 + x / n) ≥ -x$, d'où par croissance de l'exponentielle :
    $ ∀ x ∈ RR_+, quad f_n (x) ≥ e^(-x). $
  ]

  #question[En partant de l'encadrement $t - t^2 / 2 ≤ ln(1 + t) ≤ t$ valable pour tout $t ∈ RR_+$, justifier que $(f_n)$ converge uniformément sur tout segment $[0, a]$ avec $a > 0$.][
    En appliquant l'encadrement à $t = x / n ≥ 0$, on obtient :
    $ x / n - x^2 / (2 n^2) ≤ ln(1 + x / n) ≤ x / n, $
    puis, en multipliant par $-n$ et en composant par l'exponentielle :
    $ e^(-x) ≤ f_n (x) ≤ e^(-x + x^2 / (2 n)) = e^(-x) e^(x^2 / (2 n)). $
    Pour tout $x ∈ [0, a]$, on en déduit :
    $ 0 ≤ f_n (x) - e^(-x) ≤ e^(-x) (e^(x^2 / (2 n)) - 1) ≤ e^(a^2 / (2 n)) - 1. $
    Comme $e^(a^2 / (2 n)) - 1 ⟶ 0$ indépendamment de $x$, $(f_n)$ converge uniformément vers $f$ sur $[0, a]$.
  ]

  #question[Établir qu'en fait, la suite $(f_n)$ converge uniformément sur $RR_+$.][
    Soit $ε > 0$. Comme $e^(-a) ⟶ 0$ quand $a ⟶ +∞$, il existe $a > 0$ tel que $e^(-a) ≤ ε / 3$.
    Par convergence simple en $a$, $f_n (a) ⟶ e^(-a)$, donc il existe $N_1 ∈ NN^*$ tel que pour tout $n ≥ N_1$, $abs(f_n (a) - e^(-a)) ≤ ε / 3$.
    Comme chaque $f_n$ est décroissante et positive sur $RR_+$, pour tout $n ≥ N_1$ et tout $x ≥ a$ :
    $ 0 ≤ f_n (x) - e^(-x) ≤ f_n (x) ≤ f_n (a) ≤ abs(f_n (a) - e^(-a)) + e^(-a) ≤ (2 ε) / 3 ≤ ε. $
    Par ailleurs, d'après la question précédente, $(f_n)$ converge uniformément vers $f$ sur $[0, a]$, donc il existe $N_2 ∈ NN^*$ tel que pour tout $n ≥ N_2$ et tout $x ∈ [0, a]$, $abs(f_n (x) - e^(-x)) ≤ ε$.
    En posant $N = max(N_1, N_2)$, on a $abs(f_n (x) - e^(-x)) ≤ ε$ pour tout $n ≥ N$ et tout $x ∈ RR_+$. La convergence est donc uniforme sur $RR_+$.
  ]
]
