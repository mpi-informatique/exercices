#import "/load.typ": double-implication, exercice, question, sep

#let ex = exercice(
  meta: (
    titre: "Équations linéaires dans Z/nZ",
    chapitres: ("structures-algebriques", "arithmetique"),
    matiere: "mathématiques",
    niveaux: ("MP",),
    difficulte: 1,
    duree: (0, 15),
    mots-cles: (
      "anneau Z/nZ",
      "inversibles",
      "identité de Bézout",
      "équation de congruence",
    ),
  ),
)[
  Pour tout entier $n ≥ 2$ et tout $k ∈ ZZ$, on note $overline(k)$ la classe de $k$ dans l'anneau $(ZZ \/ n ZZ, +, ×)$.

  #question[
    Déterminer si $overline(7)$ est inversible dans $ZZ \/ 37 ZZ$ et, le cas échéant, calculer son inverse. En déduire les solutions de l'équation $overline(7) x = overline(2)$ dans $ZZ \/ 37 ZZ$.
  ][
    Appliquons l'algorithme d'Euclide à $37$ et $7$ :
    $ 37 = 5 × 7 + 2, #sep 7 = 3 × 2 + 1. $
    Donc $op("PGCD")(7, 37) = 1$, ce qui montre que $overline(7)$ est inversible dans $ZZ \/ 37 ZZ$. En remontant les divisions euclidiennes, on obtient une relation de Bézout :
    $ 1 = 7 - 3 × 2 = 7 - 3(37 - 5 × 7) = 16 × 7 - 3 × 37. $
    En passant modulo $37$, il vient $overline(16) × overline(7) = overline(1)$, donc $overline(7)^(-1) = overline(16)$.

    En multipliant l'équation $overline(7) x = overline(2)$ par $overline(16)$, on obtient par équivalence
    $
      overline(7) x = overline(2) <==> x = overline(16) × overline(2) = overline(32).
    $
    L'équation admet donc une unique solution dans $ZZ \/ 37 ZZ$, à savoir $x = overline(32)$.
  ]

  #question[
    Résoudre dans $ZZ \/ 34 ZZ$ les équations $overline(10) x = overline(6)$ puis $overline(10) x = overline(5)$.
  ][
    Comme $op("PGCD")(10, 34) = 2 ≠ 1$, l'élément $overline(10)$ n'est pas inversible dans $ZZ \/ 34 ZZ$. Revenons aux entiers en posant $x = overline(k)$ avec $k ∈ ZZ$.

    Pour la première équation,
    $
      overline(10) overline(k) = overline(6) <==> ∃ q ∈ ZZ, thick 10 k - 34 q = 6 <==> ∃ q ∈ ZZ, thick 5 k - 17 q = 3 <==> 5 k ≡ 3 thick [17].
    $
    L'algorithme d'Euclide donne $17 = 3 × 5 + 2$ et $5 = 2 × 2 + 1$, d'où
    $ 1 = 5 - 2(17 - 3 × 5) = 7 × 5 - 2 × 17. $
    Ainsi $7 × 5 ≡ 1 thick [17]$. En multipliant la congruence $5 k ≡ 3 thick [17]$ par $7$ (et réciproquement par $5$), on obtient
    $ 5 k ≡ 3 thick [17] <==> k ≡ 21 ≡ 4 thick [17]. $
    Les entiers $k$ solutions sont donc ceux de la forme $4 + 17 j$ avec $j ∈ ZZ$. Modulo $34$, cela donne exactement deux solutions distinctes dans $ZZ \/ 34 ZZ$ : $x = overline(4)$ et $x = overline(21)$.

    Pour la seconde équation, $overline(10) overline(k) = overline(5)$ équivaut à l'existence d'un entier $q ∈ ZZ$ tel que $10 k - 34 q = 5$, soit $2(5 k - 17 q) = 5$. C'est impossible car $2$ ne divise pas $5$. L'équation $overline(10) x = overline(5)$ n'a donc aucune solution dans $ZZ \/ 34 ZZ$.
  ]

  #question[
    Plus généralement, soient $n ≥ 2$, $a, b ∈ ZZ$ et $d = op("PGCD")(a, n)$. Montrer que l'équation $overline(a) x = overline(b)$ admet au moins une solution dans $ZZ \/ n ZZ$ si et seulement si $d ∣ b$, et préciser le nombre de solutions dans ce cas.
  ][
    #double-implication[
      S'il existe $k ∈ ZZ$ tel que $overline(a) overline(k) = overline(b)$, alors il existe $q ∈ ZZ$ tel que $a k - n q = b$. Comme $d$ divise $a$ et $n$, $d$ divise $b$.
    ][
      Supposons $d ∣ b$ et écrivons $a = d a'$, $n = d n'$ et $b = d b'$, où $a', n', b' ∈ ZZ$ avec $n' ≥ 1$ et $op("PGCD")(a', n') = 1$. Pour tout $k ∈ ZZ$,
      $
        overline(a) overline(k) = overline(b) " dans " ZZ \/ n ZZ <==> ∃ q ∈ ZZ, thick a k - n q = b <==> ∃ q ∈ ZZ, thick a' k - n' q = b' <==> a' k ≡ b' thick [n'].
      $
      Comme $op("PGCD")(a', n') = 1$, la classe de $a'$ est inversible dans $ZZ \/ n' ZZ$. Il existe donc un unique $k_0 ∈ ⟦0, n' - 1⟧$ tel que $a' k ≡ b' thick [n']$ équivaille à $k ≡ k_0 thick [n']$. Les solutions dans $ZZ$ sont les entiers $k_0 + j n'$ ($j ∈ ZZ$), qui forment exactement $d$ classes distinctes modulo $n = d n'$ : les classes $overline(k_0 + j n')$ pour $j ∈ ⟦0, d - 1⟧$.
    ]

    #underline[Remarque] : dans un corps comme $ZZ \/ 37 ZZ$, l'équation $overline(a) x = overline(b)$ ($overline(a) ≠ overline(0)$) a toujours une unique solution. Dans un anneau non intègre $ZZ \/ n ZZ$, elle a soit $0$, soit $d = op("PGCD")(a, n)$ solutions.
  ]
]
