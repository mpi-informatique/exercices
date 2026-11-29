#import "/load.typ": exercice, question

#let ex = exercice(meta: (
  titre: "Convergence uniforme des taux d'accroissement",
  chapitres: ("suites-et-series-de-fonctions",),
  matiere: "mathématiques",
  niveaux: ("MP",),
  difficulte: 1,
))[
  Soit $f : RR ⟶ RR$ une fonction deux fois dérivable dont la dérivée seconde $f''$ est bornée sur $RR$. Pour tout $n ≥ 1$, on pose $g_n (x) = n (f(x + 1 / n) - f(x))$.

  #question[Montrer que la suite $(g_n)$ converge uniformément vers $f'$ sur $RR$.][
    Posons $M = sup_(t ∈ RR) abs(f''(t))$. Pour tout $x ∈ RR$ et tout $n ≥ 1$, l'inégalité de Taylor-Lagrange appliquée à $f$ sur $[x, x + 1 / n]$ donne :
    $ abs(f(x + 1 / n) - f(x) - 1 / n f'(x)) ≤ M / (2 n^2). $
    En multipliant par $n$, on obtient pour tout $x ∈ RR$ :
    $ abs(g_n (x) - f'(x)) ≤ M / (2 n). $
    Ainsi $norm(g_n - f')_(∞, RR) ≤ M / (2 n) ⟶ 0$, ce qui prouve la convergence uniforme de $(g_n)$ vers $f'$ sur $RR$.
  ]
]
