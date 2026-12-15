#import "/load.typ": exercice, question, sep

#let ex = exercice(
  meta: (
    titre: "Système de congruences et idempotents de Z/nZ",
    chapitres: ("structures-algebriques", "arithmetique"),
    matiere: "mathématiques",
    niveaux: ("MP",),
    difficulte: 1,
    duree: (0, 15),
    mots-cles: (
      "théorème chinois",
      "idempotent",
      "anneau produit",
      "anneau intègre",
    ),
  ),
)[
  #question[
    Résoudre dans $ZZ$ le système de congruences
    $ cases(x ≡ 3 thick [7], x ≡ 5 thick [11].) $
  ][
    Les entiers $7$ et $11$ sont premiers entre eux. L'algorithme d'Euclide donne $11 = 1 × 7 + 4$, $7 = 1 × 4 + 3$ et $4 = 1 × 3 + 1$, d'où la relation de Bézout :
    $ 1 = 4 - (7 - 4) = 2 × 4 - 7 = 2(11 - 7) - 7 = 2 × 11 - 3 × 7. $
    Notons $e_1 = 22 = 2 × 11$ et $e_2 = -21 = -3 × 7$. On a $e_1 ≡ 1 thick [7]$, $e_1 ≡ 0 thick [11]$, et $e_2 ≡ 0 thick [7]$, $e_2 ≡ 1 thick [11]$.

    Posons $x_0 = 3 e_1 + 5 e_2 = 66 - 105 = -39$. Comme $x_0 ≡ 3 × 1 + 5 × 0 = 3 thick [7]$ et $x_0 ≡ 3 × 0 + 5 × 1 = 5 thick [11]$, l'entier $x_0$ est une solution particulière du système, et $-39 ≡ 38 thick [77]$.

    Pour obtenir toutes les solutions, utilisons le théorème chinois : comme $op("PGCD")(7, 11) = 1$, en notant $overline(k)_n$ la classe de $k$ dans $ZZ \/ n ZZ$, l'application
    $
      Φ : overline(k)_77 & ⟼ (overline(k)_7, overline(k)_11) \
             ZZ \/ 77 ZZ & ⟶ ZZ \/ 7 ZZ × ZZ \/ 11 ZZ
    $
    est un isomorphisme d'anneaux, donc en particulier bijective. Un entier $x ∈ ZZ$ est solution du système si et seulement si $Φ(overline(x)_77) = (overline(3)_7, overline(5)_11) = Φ(overline(38)_77)$. Par injectivité de $Φ$, cela équivaut à $overline(x)_77 = overline(38)_77$, c'est-à-dire
    $ x ≡ 38 thick [77] $
    (vérification : $38 = 5 × 7 + 3$ et $38 = 3 × 11 + 5$).
  ]

  #question[
    Déterminer tous les éléments _idempotents_ de l'anneau $ZZ \/ 77 ZZ$, c'est-à-dire les éléments $x ∈ ZZ \/ 77 ZZ$ tels que $x^2 = x$.
  ][
    Reprenons l'isomorphisme d'anneaux $Φ : ZZ \/ 77 ZZ ⟶ ZZ \/ 7 ZZ × ZZ \/ 11 ZZ$ fourni par le théorème chinois.
    En notant $Φ(x) = (x_1, x_2)$, l'équation $x^2 = x$ dans $ZZ \/ 77 ZZ$ équivaut à $Φ(x)^2 = Φ(x)$, soit
    $
      x_1^2 = x_1 " dans " ZZ \/ 7 ZZ #sep "et" #sep x_2^2 = x_2 " dans " ZZ \/ 11 ZZ.
    $
    Or $7$ et $11$ sont premiers, donc $ZZ \/ 7 ZZ$ et $ZZ \/ 11 ZZ$ sont des corps (en particulier intègres). Dans un anneau intègre, $t^2 = t <==> t(t - 1) = 0 <==> t ∈ {0, 1}$.

    Il y a donc exactement $2 × 2 = 4$ couples solutions $(x_1, x_2) ∈ {overline(0), overline(1)} × {overline(0), overline(1)}$, correspondant via $Φ^(-1)$ aux quatre idempotents de $ZZ \/ 77 ZZ$ :
    - $(overline(0), overline(0))$ donne $overline(0)$
    - $(overline(1), overline(1))$ donne $overline(1)$
    - $(overline(1), overline(0))$ donne $overline(e_1) = overline(22)$ (car $22 ≡ 1 thick [7]$ et $22 ≡ 0 thick [11]$)
    - $(overline(0), overline(1))$ donne $overline(e_2) = overline(-21) = overline(56)$ (car $56 ≡ 0 thick [7]$ et $56 ≡ 1 thick [11]$)

    Les idempotents de $ZZ \/ 77 ZZ$ sont donc $overline(0)$, $overline(1)$, $overline(22)$ et $overline(56)$ (on vérifie $22^2 = 484 = 6 × 77 + 22$ et $56^2 = 3136 = 40 × 77 + 56$).

    #underline[Remarque] : dans l'anneau non intègre $ZZ \/ 77 ZZ$, une équation polynomiale de degré $2$ comme $x^2 - x = 0$ peut ainsi posséder strictement plus de $2$ racines.
  ]

  #question[
    Plus généralement, si $n = p_1 p_2 ⋯ p_r$ est le produit de $r ≥ 1$ nombres premiers deux à deux distincts, combien l'anneau $ZZ \/ n ZZ$ possède-t-il d'éléments idempotents ?
  ][
    Par récurrence immédiate à l'aide du théorème chinois, les entiers $p_1, …, p_r$ étant premiers entre eux deux à deux, l'anneau $ZZ \/ n ZZ$ est isomorphe à l'anneau produit
    $ ZZ \/ p_1 ZZ × ZZ \/ p_2 ZZ × ⋯ × ZZ \/ p_r ZZ. $
    Un $r$-uplet $(x_1, …, x_r)$ de cet anneau produit est idempotent si et seulement si $x_i^2 = x_i$ dans le corps $ZZ \/ p_i ZZ$ pour chaque $i ∈ ⟦1, r⟧$, c'est-à-dire $x_i ∈ {overline(0), overline(1)}$ pour tout $i$.

    Il y a donc exactement $2^r$ éléments idempotents dans $ZZ \/ n ZZ$.
  ]
]
