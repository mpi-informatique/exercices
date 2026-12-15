#import "/load.typ": exercice, question, sep

#let ex = exercice(
  meta: (
    titre: "Inversibles et puissances dans Z/nZ",
    chapitres: ("structures-algebriques", "arithmetique"),
    matiere: "mathématiques",
    niveaux: ("MP",),
    difficulte: 1,
    duree: (0, 15),
    mots-cles: (
      "inversibles",
      "algorithme d'Euclide",
      "ordre d'un élément",
      "indicatrice d'Euler",
    ),
  ),
)[
  #question[
    Déterminer si $overline(18)$ est inversible dans $ZZ \/ 49 ZZ$ et, le cas échéant, calculer son inverse. Même question pour $overline(42)$ dans $ZZ \/ 135 ZZ$.
  ][
    Appliquons l'algorithme d'Euclide à $49$ et $18$ :
    $
      49 = 2 × 18 + 13, #sep 18 = 1 × 13 + 5, #sep 13 = 2 × 5 + 3, #sep 5 = 1 × 3 + 2, #sep 3 = 1 × 2 + 1.
    $
    On a $op("PGCD")(18, 49) = 1$, donc $overline(18)$ est inversible dans $ZZ \/ 49 ZZ$. En remontant l'algorithme d'Euclide :
    $
      1 & = 3 - 2 = 3 - (5 - 3) = 2 × 3 - 5 \
        & = 2(13 - 2 × 5) - 5 = 2 × 13 - 5 × 5 \
        & = 2 × 13 - 5(18 - 13) = 7 × 13 - 5 × 18 \
        & = 7(49 - 2 × 18) - 5 × 18 = 7 × 49 - 19 × 18.
    $
    En réduisant modulo $49$, on obtient $overline(18) × overline(-19) = overline(1)$, donc l'inverse de $overline(18)$ dans $ZZ \/ 49 ZZ$ est $overline(-19) = overline(30)$ (vérification : $18 × 30 = 540 = 11 × 49 + 1$).

    Pour $overline(42)$ dans $ZZ \/ 135 ZZ$, on observe que $42 = 3 × 14$ et $135 = 3 × 45$. Ainsi $3$ divise $op("PGCD")(42, 135)$ (en fait $op("PGCD")(42, 135) = 3 ≠ 1$), donc $overline(42)$ n'est pas inversible dans $ZZ \/ 135 ZZ$.
  ]

  #question[
    Calculer $overline(18)^2$ et $overline(18)^3$ dans $ZZ \/ 49 ZZ$. En déduire l'ordre de $overline(18)$ dans le groupe $((ZZ \/ 49 ZZ)^×, ×)$, puis le reste de la division euclidienne de $18^2026$ par $49$.
  ][
    On a $18^2 = 324 = 6 × 49 + 30$, donc $overline(18)^2 = overline(30) = overline(18)^(-1)$. En multipliant par $overline(18)$, il vient
    $ overline(18)^3 = overline(18) × overline(30) = overline(1). $
    Comme $overline(18) ≠ overline(1)$ et $overline(18)^2 = overline(30) ≠ overline(1)$, l'ordre de $overline(18)$ dans $(ZZ \/ 49 ZZ)^×$ est égal à $3$.

    La division euclidienne de $2026$ par $3$ donne $2026 = 3 × 675 + 1$. Par conséquent,
    $
      overline(18)^2026 = (overline(18)^3)^675 × overline(18) = overline(1)^675 × overline(18) = overline(18).
    $
    Le reste de la division euclidienne de $18^2026$ par $49$ est donc $18$.
  ]

  #question[
    Calculer $φ(49)$ et vérifier la cohérence avec le théorème de Lagrange. L'élément $overline(18)$ est-il un générateur du groupe $(ZZ \/ 49 ZZ)^×$ ?
  ][
    Comme $49 = 7^2$ avec $7$ premier, le cardinal du groupe $(ZZ \/ 49 ZZ)^×$ vaut
    $ φ(49) = 7^2 - 7 = 42. $
    L'ordre $3$ de $overline(18)$ divise bien $42$ ($42 = 3 × 14$), conformément au théorème de Lagrange. Comme $3 < 42$, le sous-groupe engendré par $overline(18)$ ne compte que $3$ éléments, donc $overline(18)$ n'est pas générateur de $(ZZ \/ 49 ZZ)^×$.

    #underline[Remarque] : le théorème d'Euler aurait donné $18^42 ≡ 1 thick [49]$, puis $2026 = 42 × 48 + 10$ aurait seulement ramené le calcul à $18^10$. Déterminer directement l'ordre (qui peut être un diviseur strict de $φ(n)$) simplifie nettement le calcul.
  ]
]
