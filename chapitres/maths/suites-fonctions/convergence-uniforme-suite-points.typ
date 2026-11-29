#import "/load.typ": exercice, question

#let ex = exercice(meta: (
  titre: "Convergence uniforme le long d'une suite de points",
  chapitres: ("suites-et-series-de-fonctions",),
  matiere: "mathématiques",
  niveaux: ("MP",),
  difficulte: 1,
))[
  On suppose qu'une suite de fonctions $(f_n)$ de $[a, b]$ vers $RR$ converge uniformément vers une fonction continue $f : [a, b] ⟶ RR$, et on considère une suite $(x_n)$ d'éléments de $[a, b]$ convergeant vers $x ∈ [a, b]$.

  #question[Montrer que $f_n (x_n) ⟶ f(x)$ lorsque $n ⟶ +∞$.][
    Pour tout $n ∈ NN$, l'inégalité triangulaire donne :
    $ abs(f_n (x_n) - f(x)) ≤ abs(f_n (x_n) - f(x_n)) + abs(f(x_n) - f(x)) ≤ norm(f_n - f)_(∞, [a, b]) + abs(f(x_n) - f(x)). $
    Or $norm(f_n - f)_(∞, [a, b]) ⟶ 0$ par convergence uniforme de $(f_n)$ vers $f$ sur $[a, b]$, et $abs(f(x_n) - f(x)) ⟶ 0$ par continuité de $f$ en $x$.
    Par encadrement, $f_n (x_n) ⟶ f(x)$.
  ]
]
