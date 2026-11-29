#import "/load.typ": exercice, question

#let ex = exercice(meta: (
  titre: "Suite de fonctions décroissantes tendant vers zéro",
  chapitres: ("suites-et-series-de-fonctions",),
  matiere: "mathématiques",
  niveaux: ("MP",),
  difficulte: 1,
))[
  Soit $(f_n)$ une suite de fonctions décroissantes de $[0, 1]$ dans $RR$ convergeant simplement vers la fonction nulle.

  #question[Montrer que cette convergence est uniforme sur $[0, 1]$.][
    Pour tout $n ∈ NN$ et tout $x ∈ [0, 1]$, la décroissance de $f_n$ donne :
    $ f_n (1) ≤ f_n (x) ≤ f_n (0), $
    d'où $abs(f_n (x)) ≤ max(abs(f_n (0)), abs(f_n (1)))$.
    On en déduit :
    $ norm(f_n)_(∞, [0, 1]) ≤ max(abs(f_n (0)), abs(f_n (1))) ≤ abs(f_n (0)) + abs(f_n (1)). $
    Par convergence simple en $0$ et en $1$, $f_n (0) ⟶ 0$ et $f_n (1) ⟶ 0$, donc $norm(f_n)_(∞, [0, 1]) ⟶ 0$. La convergence est bien uniforme sur $[0, 1]$.
  ]

  #question[Donner un contre-exemple si les fonctions $f_n$ ne sont pas supposées décroissantes.][
    Considérons $f_n : [0, 1] ⟶ RR$ définie par $f_n (x) = n x e^(-n x)$ pour $n ≥ 1$.
    On a $f_n (0) = 0$ et, pour tout $x ∈ ]0, 1]$, $f_n (x) ⟶ 0$ par croissances comparées : $(f_n)$ converge donc simplement vers la fonction nulle sur $[0, 1]$.
    Cependant, $norm(f_n)_(∞, [0, 1]) ≥ f_n (1 / n) = e^(-1)$ ne tend pas vers $0$, donc la convergence n'est pas uniforme sur $[0, 1]$.
  ]
]
