#import "/load.typ": double-implication, exercice, question, sep

#let ex = exercice(
  meta: (
    titre: "Rationnels à dénominateur impair",
    chapitres: ("structures-algebriques", "arithmetique"),
    matiere: "mathématiques",
    niveaux: ("MP",),
    difficulte: 2,
    duree: (0, 20),
    mots-cles: (
      "sous-anneau",
      "groupe des inversibles",
      "idéal principal",
      "anneau intègre",
    ),
  ),
)[
  On considère l'ensemble
  $ A = {a / b ∈ QQ mid(|) a ∈ ZZ, #sep b ∈ ZZ " impair"}. $

  #question[
    Montrer que $A$ est un sous-anneau commutatif et intègre de $(QQ, +, ×)$.
  ][
    On a $A ⊂ QQ$ et $1 = 1 / 1 ∈ A$ (car $1$ est impair). Soient $x = a / b$ et $y = c / d$ deux éléments de $A$, avec $a, c ∈ ZZ$ et $b, d ∈ ZZ$ impairs. Le produit $b d$ est impair, et
    $ x - y = (a d - b c) / (b d) ∈ A, #sep x y = (a c) / (b d) ∈ A. $
    Donc $A$ est un sous-anneau de $(QQ, +, ×)$. Comme $(QQ, +, ×)$ est un corps (en particulier commutatif et intègre), son sous-anneau $A$ est également commutatif et intègre.
  ]

  #question[
    Déterminer le groupe $A^×$ des éléments inversibles de $A$.
  ][
    Montrons que $A^×$ est l'ensemble des rationnels s'écrivant sous la forme $p / q$ avec $p$ et $q$ impairs.

    Soit $x ∈ A$. Si $x = 0$, alors $x$ n'est pas inversible. Supposons $x ≠ 0$ et écrivons $x = p / q$ sous forme irréductible, avec $p ∈ ZZ^*$, $q ∈ NN^*$ et $op("PGCD")(p, q) = 1$. Comme $x ∈ A$, il existe $a ∈ ZZ$ et $b$ impair tels que $p / q = a / b$, soit $p b = a q$. Par le lemme de Gauss, puisque $op("PGCD")(p, q) = 1$, $q$ divise $b$ et donc $q$ est impair.

    #double-implication[
      Si $x ∈ A^×$, son inverse dans $A$ coïncide avec son inverse $q / p$ dans $QQ$, donc $q / p ∈ A$. Il existe $u ∈ ZZ$ et $v$ impair tels que $q / p = u / v$, soit $q v = p u$. Comme $op("PGCD")(p, q) = 1$, le lemme de Gauss implique que $p$ divise $v$, donc $p$ est impair.
    ][
      Si $p$ et $q$ sont impairs, alors $q / p ∈ A$ et $(p / q) · (q / p) = 1$, donc $x ∈ A^×$.
    ]

    Ainsi $A^× = {p / q ∈ QQ mid(|) p, q ∈ ZZ " impairs"}$.
  ]

  #question[
    Soit $I = A ∖ A^×$ l'ensemble des éléments non inversibles de $A$. Montrer que $I = 2 A$ et en déduire que $I$ est un idéal de $A$.
  ][
    On a $0 = 2 × 0 ∈ 2 A$, et $0 ∉ A^×$. Pour $x ∈ A ∖ {0}$, écrivons $x = p / q$ sous forme irréductible (donc $q$ est impair) :
    - Si $x ∈ I = A ∖ A^×$, alors d'après la question précédente $p$ est pair : $p = 2 p'$ avec $p' ∈ ZZ$, donc $x = 2 (p' / q) ∈ 2 A$.
    - Réciproquement, si $x = 2 y$ avec $y ∈ A$, alors $x$ ne peut pas appartenir à $A^×$ : sinon $2 = x y^(-1)$ appartiendrait à $A^×$, ce qui contredirait $2 = 2 / 1 ∉ A^×$. Donc $x ∈ I$.

    On a donc $I = 2 A$, qui est l'idéal principal engendré par $2$ dans l'anneau commutatif $A$.

    #underline[Remarque] : le fait que l'ensemble des éléments non inversibles soit un idéal est une propriété remarquable, qui est fausse dans $ZZ$ (par exemple $2$ et $3$ ne sont pas inversibles dans $ZZ$, mais $3 - 2 = 1 ∈ ZZ^×$).
  ]

  #question[
    Montrer que tout idéal non nul $J$ de $A$ est de la forme $2^k A$ pour un unique entier $k ∈ NN$.

    _Indication._ Montrer d'abord que tout élément non nul $x ∈ A$ s'écrit de manière unique $x = 2^m u$ avec $m ∈ NN$ et $u ∈ A^×$.
  ][
    Soit $x ∈ A ∖ {0}$, écrit $x = p / q$ sous forme irréductible ($q$ impair). En extrayant la plus grande puissance de $2$ qui divise $p$, on écrit $p = 2^m p'$ avec $m ∈ NN$ et $p'$ impair. Alors $x = 2^m u$ avec $u = p' / q ∈ A^×$. Si $2^m u = 2^(m') u'$ avec $m ≤ m'$ et $u, u' ∈ A^×$, alors par intégrité de $A$ on obtient $u = 2^(m' - m) u'$, donc $2^(m' - m) = u (u')^(-1) ∈ A^×$. Comme $2 ∈ I = A ∖ A^×$, cela impose $m' - m = 0$, puis $u = u'$.

    Soit maintenant $J$ un idéal non nul de $A$. L'ensemble
    $ E = {m ∈ NN mid(|) ∃ u ∈ A^×, thick 2^m u ∈ J} $
    est une partie non vide de $NN$, donc admet un plus petit élément $k ∈ NN$. Il existe $u_0 ∈ A^×$ tel que $2^k u_0 ∈ J$. Comme $J$ est un idéal et $u_0^(-1) ∈ A$, on a $2^k = u_0^(-1) (2^k u_0) ∈ J$, d'où $2^k A ⊂ J$.

    Réciproquement, pour tout $x ∈ J ∖ {0}$, écrivons $x = 2^m u$ avec $m ∈ NN$ et $u ∈ A^×$. Par définition de $k$, on a $m ≥ k$, donc $x = 2^k (2^(m - k) u) ∈ 2^k A$. Comme $0 ∈ 2^k A$, on obtient $J ⊂ 2^k A$, puis $J = 2^k A$.

    Enfin, si $2^k A = 2^ℓ A$ avec $k ≤ ℓ$, alors $2^k ∈ 2^ℓ A$, donc il existe $a ∈ A$ tel que $2^k = 2^ℓ a$, soit $1 = 2^(ℓ - k) a$ par intégrité. Ainsi $2^(ℓ - k) ∈ A^×$, ce qui impose $ℓ = k$.
  ]
]
