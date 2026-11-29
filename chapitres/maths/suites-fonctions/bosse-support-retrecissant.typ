#import "/load.typ": exercice, question

#let ex = exercice(meta: (
  titre: "Une bosse sur un support qui rétrécit",
  chapitres: ("suites-et-series-de-fonctions",),
  matiere: "mathématiques",
  niveaux: ("MP",),
  difficulte: 1,
))[
  Pour $n ≥ 1$, soit $f_n : [0, 1] ⟶ RR$ définie par
  $ f_n (x) = cases(n^2 x (1 - n x) &"si" x ∈ [0, 1 / n], 0 &"sinon.") $

  #question[Étudier la limite simple de la suite $(f_n)$ sur $[0, 1]$.][
    Pour $x = 0$, $f_n (0) = 0$ pour tout $n ≥ 1$.
    Pour $x ∈ ]0, 1]$, on a $1 / n < x$ dès que $n > 1 / x$, donc $f_n (x) = 0$ à partir d'un certain rang.
    La suite $(f_n)$ converge donc simplement vers la fonction nulle sur $[0, 1]$.
  ]

  #question[Calculer $∫_0^1 f_n (t) dif t$. Y a-t-il convergence uniforme de la suite $(f_n)$ sur $[0, 1]$ ?][
    En effectuant le changement de variable $u = n t$ (soit $dif t = dif u / n$) :
    $ ∫_0^1 f_n (t) dif t = ∫_0^(1 / n) n^2 t (1 - n t) dif t = ∫_0^1 u (1 - u) dif u = [u^2 / 2 - u^3 / 3]_0^1 = 1 / 6. $
    Si $(f_n)$ convergeait uniformément vers $0$ sur le segment $[0, 1]$, la suite des intégrales convergerait vers $∫_0^1 0 dif t = 0$. Comme elle vaut constamment $1 / 6$, il n'y a pas convergence uniforme sur $[0, 1]$.
  ]

  #question[Étudier la convergence uniforme sur $[a, 1]$ avec $a ∈ ]0, 1]$.][
    Dès que $n > 1 / a$, on a $1 / n < a$, donc $f_n$ est identiquement nulle sur $[a, 1]$ et $norm(f_n)_(∞, [a, 1]) = 0$.
    La suite $(f_n)$ converge donc uniformément vers la fonction nulle sur $[a, 1]$.
  ]
]
