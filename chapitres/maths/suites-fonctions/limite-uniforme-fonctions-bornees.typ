#import "/load.typ": exercice, question

#let ex = exercice(meta: (
  titre: "Limite uniforme de fonctions bornées",
  chapitres: ("suites-et-series-de-fonctions",),
  matiere: "mathématiques",
  niveaux: ("MP",),
  difficulte: 1,
))[
  Soit $(f_n)$ une suite de fonctions bornées de $RR$ dans $RR$. On suppose que la suite $(f_n)$ converge uniformément sur $RR$ vers une fonction $f$.

  #question[Montrer que $f$ est bornée sur $RR$.][
    Par convergence uniforme de $(f_n)$ vers $f$ sur $RR$, il existe pour $ε = 1$ un rang $N ∈ NN$ tel que :
    $ ∀ x ∈ RR, quad abs(f(x) - f_N (x)) ≤ 1. $
    Comme $f_N$ est bornée sur $RR$, l'inégalité triangulaire donne pour tout $x ∈ RR$ :
    $ abs(f(x)) ≤ abs(f(x) - f_N (x)) + abs(f_N (x)) ≤ 1 + norm(f_N)_(∞, RR). $
    La fonction $f$ est donc bornée sur $RR$.
  ]

  #question[Le résultat persiste-t-il si l'on suppose uniquement la convergence simple ?][
    Non. Par exemple, la suite de fonctions continues et bornées $f_n : x ↦ min(abs(x), n)$ converge simplement sur $RR$ vers $x ↦ abs(x)$ (car $f_n (x) = abs(x)$ dès que $n ≥ abs(x)$), qui n'est pas bornée sur $RR$.
  ]
]
