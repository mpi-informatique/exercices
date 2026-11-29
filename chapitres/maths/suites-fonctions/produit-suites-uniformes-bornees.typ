#import "/load.typ": exercice, question

#let ex = exercice(meta: (
  titre: "Produit de deux suites uniformément convergentes",
  chapitres: ("suites-et-series-de-fonctions",),
  matiere: "mathématiques",
  niveaux: ("MP",),
  difficulte: 1,
))[
  Soient $(f_n)$ et $(g_n)$ deux suites de fonctions définies sur un même intervalle $I$ et à valeurs dans $RR$. On suppose que $(f_n)$ et $(g_n)$ convergent uniformément sur $I$ respectivement vers $f$ et $g$, et que $f$ et $g$ sont bornées sur $I$.

  #question[Montrer que la suite de fonctions $(f_n g_n)$ converge uniformément vers $f g$ sur $I$.][
    Pour tout $x ∈ I$ et tout $n ∈ NN$,
    $ abs(f_n (x) g_n (x) - f(x) g(x)) = abs(f_n (x) (g_n (x) - g(x)) + (f_n (x) - f(x)) g(x)) ≤ abs(f_n (x)) abs(g_n (x) - g(x)) + abs(g(x)) abs(f_n (x) - f(x)). $
    Comme $(f_n)$ converge uniformément vers la fonction bornée $f$, chaque $f_n$ est bornée à partir d'un certain rang et
    $ norm(f_n)_∞ ≤ norm(f_n - f)_∞ + norm(f)_∞, $
    donc la suite $(norm(f_n)_∞)$ est bornée (elle converge même vers $norm(f)_∞$). On obtient alors, à partir de ce rang :
    $ norm(f_n g_n - f g)_∞ ≤ norm(f_n)_∞ norm(g_n - g)_∞ + norm(g)_∞ norm(f_n - f)_∞ ⟶ 0, $
    car $norm(f_n - f)_∞ ⟶ 0$ et $norm(g_n - g)_∞ ⟶ 0$. La suite $(f_n g_n)$ converge donc uniformément vers $f g$ sur $I$.
  ]
]
