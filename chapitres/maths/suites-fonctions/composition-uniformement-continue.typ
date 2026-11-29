#import "/load.typ": exercice, question

#let ex = exercice(meta: (
  titre: "Composition avec une fonction uniformément continue",
  chapitres: ("suites-et-series-de-fonctions",),
  matiere: "mathématiques",
  niveaux: ("MP",),
  difficulte: 1,
))[
  Soient $(f_n)$ une suite de fonctions d'un intervalle $I$ dans $RR$ convergeant uniformément sur $I$ vers une fonction $f$, et $g : RR ⟶ RR$ une fonction uniformément continue.

  #question[Montrer que la suite de fonctions $(g ∘ f_n)$ converge uniformément vers $g ∘ f$ sur $I$.][
    Soit $ε > 0$. Par uniforme continuité de $g$ sur $RR$, il existe $α > 0$ tel que :
    $ ∀ (u, v) ∈ RR^2, quad abs(u - v) ≤ α ⟹ abs(g(u) - g(v)) ≤ ε. $
    Par convergence uniforme de $(f_n)$ vers $f$ sur $I$, il existe un rang $N ∈ NN$ tel que :
    $ ∀ n ≥ N, quad ∀ x ∈ I, quad abs(f_n (x) - f(x)) ≤ α. $
    On en déduit que pour tout $n ≥ N$ et tout $x ∈ I$,
    $ abs(g(f_n (x)) - g(f(x))) ≤ ε. $
    Ainsi, $(g ∘ f_n)$ converge uniformément vers $g ∘ f$ sur $I$.
  ]
]
