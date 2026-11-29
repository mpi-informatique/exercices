#import "/load.typ": exercice, question

#let ex = exercice(meta: (
  titre: "Une somme périodique de moyenne nulle",
  chapitres: ("suites-et-series-de-fonctions",),
  matiere: "mathématiques",
  niveaux: ("MP",),
  difficulte: 1,
))[

  Pour $x ∈ RR$, on pose $S(x) = ∑_(n = 1)^(+∞) cos(n x) / 2^n$.
  #question[Montrer que $S$ est bien définie, continue et $2π$-périodique.][$abs(cos(n x) / 2^n) ≤ 2^(-n)$ donne la convergence normale sur $RR$. La somme de fonctions continues est donc continue. La périodicité de chaque terme se conserve par passage à la limite dans les sommes partielles.]
  #question[Calculer $S(0)$, $S(π)$ et $∫_0^(2π) S(x) dif x$. En déduire l'existence d'un zéro dans $]0, π[$.][
    On reconnaît des séries géométriques de raison $1/2$ et $-1/2$ :
    $ S(0) = ∑_(n = 1)^(+∞) 1 / 2^n = (1 / 2) / (1 - 1 / 2) = 1, $
    $ S(π) = ∑_(n = 1)^(+∞) (-1)^n / 2^n = ∑_(n = 1)^(+∞) (-1 / 2)^n = (-1 / 2) / (1 - (-1 / 2)) = (-1 / 2) / (3 / 2) = -1 / 3. $
    La convergence normale sur $RR$ entraîne la convergence uniforme sur $[0, 2π]$, ce qui autorise l'intégration terme à terme :
    $ ∫_0^(2π) S(x) dif x = ∑_(n = 1)^(+∞) 1 / 2^n ∫_0^(2π) cos(n x) dif x = ∑_(n = 1)^(+∞) 1 / 2^n [sin(n x) / n]_0^(2π) = 0. $
    Enfin, $S$ est continue sur $[0, π]$ avec $S(0) = 1 > 0$ et $S(π) = -1 / 3 < 0$, donc $S$ s'annule dans $]0, π[$ par le théorème des valeurs intermédiaires.
  ]

]
