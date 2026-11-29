#import "/load.typ": exercice, question

#let ex = exercice(meta: (
  titre: "Limite uniforme de fonctions polynomiales sur R",
  chapitres: ("suites-et-series-de-fonctions",),
  matiere: "mathématiques",
  niveaux: ("MP",),
  difficulte: 2,
))[
  Soit $(P_n)$ une suite de fonctions polynômes de $RR$ dans $RR$. On suppose que cette suite converge uniformément sur $RR$ vers une fonction $f$.

  #question[Montrer que la fonction $f$ est polynomiale.][
    Par convergence uniforme de $(P_n)$ vers $f$ sur $RR$, il existe pour $ε = 1$ un rang $N ∈ NN$ tel que :
    $ ∀ n ≥ N, quad norm(P_n - f)_(∞, RR) ≤ 1. $
    Pour tout $n ≥ N$, le polynôme $P_n - P_N = (P_n - f) - (P_N - f)$ vérifie :
    $ norm(P_n - P_N)_(∞, RR) ≤ norm(P_n - f)_(∞, RR) + norm(P_N - f)_(∞, RR) ≤ 2. $
    Un polynôme borné sur $RR$ étant constant, il existe pour tout $n ≥ N$ un réel $c_n$ tel que $P_n - P_N = c_n$.
    Or la suite $(P_n - P_N)_(n ≥ N)$ converge uniformément (et donc simplement) vers $f - P_N$. En évaluant en $0$, la suite $(c_n)$ converge vers un réel $c$, et pour tout $x ∈ RR$,
    $ f(x) = P_N (x) + c. $
    La fonction $f$ est donc polynomiale.
  ]
]
