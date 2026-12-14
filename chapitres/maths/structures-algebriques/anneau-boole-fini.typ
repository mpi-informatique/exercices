#import "/load.typ": exercice, question, sep

#let ex = exercice(
  meta: (
    titre: "Classification des anneaux de Boole finis",
    chapitres: ("structures-algebriques",),
    matiere: "mathématiques",
    niveaux: ("MP",),
    difficulte: 3,
    duree: (0, 25),
    mots-cles: (
      "anneau de Boole",
      "anneau intègre",
      "anneau produit",
      "isomorphisme d'anneaux",
    ),
  ),
)[
  On appelle _anneau de Boole_ tout anneau $(A, +, ×)$ tel que $x^2 = x$ pour tout $x ∈ A$. On note $0_A$ et $1_A$ les éléments neutres pour $+$ et $×$.

  Dans tout l'exercice, $A$ désigne un anneau de Boole non nul (c'est-à-dire $0_A ≠ 1_A$).

  #question[
    Montrer que $x + x = 0_A$ pour tout $x ∈ A$, puis en déduire que $A$ est commutatif.
  ][
    Soit $x ∈ A$. En appliquant l'hypothèse à $x + x$, on obtient
    $ x + x = (x + x)^2 = x^2 + x^2 + x^2 + x^2 = x + x + x + x. $
    En simplifiant par $x + x$ dans le groupe $(A, +)$, il vient $x + x = 0_A$, ce qui signifie aussi $-x = x$ pour tout $x ∈ A$.

    Soient $x, y ∈ A$. En appliquant l'hypothèse à $x + y$,
    $ x + y = (x + y)^2 = x^2 + x y + y x + y^2 = x + x y + y x + y. $
    Après simplification dans $(A, +)$, on obtient $x y + y x = 0_A$, donc $x y = -y x = y x$. L'anneau $A$ est donc commutatif.
  ]

  #question[
    Montrer que si $A$ est intègre alors $A$ est isomorphe à l'anneau $ZZ \/ 2 ZZ$.
  ][
    Supposons $A$ intègre. Pour tout $x ∈ A$, on a $x(x - 1_A) = x^2 - x = 0_A$. Par intégrité de $A$, cela entraîne $x = 0_A$ ou $x = 1_A$. Comme $A$ est non nul ($0_A ≠ 1_A$), on a $A = {0_A, 1_A}$.

    Considérons l'application $φ : ZZ \/ 2 ZZ ⟶ A$ définie par $φ(overline(0)) = 0_A$ et $φ(overline(1)) = 1_A$. Elle est clairement bijective, vérifie $φ(overline(1)) = 1_A$, et comme $1_A + 1_A = 0_A$, $1_A × 1_A = 1_A$, $0_A × 1_A = 0_A$, on vérifie immédiatement sur les quatre couples que $φ(u + v) = φ(u) + φ(v)$ et $φ(u v) = φ(u) φ(v)$ pour tous $u, v ∈ ZZ \/ 2 ZZ$. Ainsi $φ$ est un isomorphisme d'anneaux.
  ]

  #question[
    On suppose qu'il existe un élément $e ∈ A ∖ {0_A, 1_A}$, et l'on pose $f = 1_A - e$.
    + Vérifier que $e A$ et $f A$, munis des lois induites par celles de $A$, sont des anneaux de Boole non nuls d'éléments unités respectifs $e$ et $f$. Sont-ils des sous-anneaux de $A$ ?
    + Montrer que l'application
      $
        Φ : x & ⟼ (e x, f x) \
            A & ⟶ e A × f A
      $
      est un isomorphisme d'anneaux.
  ][
    + Observons d'abord que $f = 1_A - e ≠ 0_A$ (car $e ≠ 1_A$) et que
      $ e f = e(1_A - e) = e - e^2 = 0_A. $
      Comme $A$ est commutatif, $e A = {e a mid(|) a ∈ A}$ est un idéal de $A$ : il contient $0_A = e · 0_A$ et est stable par soustraction et multiplication. Les propriétés d'associativité, de commutativité et de distributivité sont héritées de celles de $A$.

      De plus, pour tout $x = e a ∈ e A$, on a $e x = e^2 a = e a = x$, donc $e$ est bien l'élément neutre multiplicatif de $e A$. Comme $e = e · 1_A ∈ e A$ et $e ≠ 0_A$, l'anneau $e A$ est non nul, et il est de Boole puisque $x^2 = x$ pour tout $x ∈ e A ⊂ A$.

      Par symétrie (car $f^2 = f$ et $f ∈ A ∖ {0_A, 1_A}$), $f A$ est également un anneau de Boole non nul d'élément unité $f$.

      En revanche, $e A$ et $f A$ ne sont pas des sous-anneaux de $A$, car ils ne contiennent pas $1_A$ : si $1_A = e a$ pour un $a ∈ A$, alors en multipliant par $f$ on obtiendrait $f = f e a = 0_A$, ce qui est absurde (et de même pour $f A$).
    + Vérifions que $Φ$ est un morphisme d'anneaux de $A$ dans l'anneau produit $e A × f A$ (d'élément unité $(e, f)$) :
      - $Φ(1_A) = (e · 1_A, f · 1_A) = (e, f)$
      - pour tous $x, y ∈ A$, $Φ(x + y) = (e(x + y), f(x + y)) = (e x + e y, f x + f y) = Φ(x) + Φ(y)$
      - pour tous $x, y ∈ A$, comme $e^2 = e$, $f^2 = f$ et $A$ est commutatif,
        $
          Φ(x y) = (e x y, f x y) = (e^2 x y, f^2 x y) = ((e x)(e y), (f x)(f y)) = Φ(x) Φ(y)
        $

      Montrons que $Φ$ est bijective en exhibant sa réciproque $Ψ : e A × f A ⟶ A$ définie par $Ψ(u, v) = u + v$.
      - Pour tout $x ∈ A$, $Ψ(Φ(x)) = e x + f x = (e + f) x = 1_A · x = x$.
      - Pour tout $(u, v) ∈ e A × f A$, écrivons $u = e a$ et $v = f b$ avec $a, b ∈ A$. Comme $e f = 0_A$, $e^2 = e$ et $f^2 = f$,
        $
          Φ(Ψ(u, v)) = (e(e a + f b), f(e a + f b)) = (e^2 a + e f b, f e a + f^2 b) = (e a, f b) = (u, v).
        $
      Ainsi $Φ$ est bijective, donc c'est un isomorphisme d'anneaux.
  ]

  #question[
    En déduire que tout anneau de Boole fini non nul est isomorphe à l'anneau produit $(ZZ \/ 2 ZZ)^n$ pour un certain $n ∈ NN^*$ (et qu'en particulier son cardinal est une puissance de $2$).

    _Indication._ Procéder par récurrence forte sur le cardinal de $A$.
  ][
    Montrons par récurrence forte sur l'entier $m ≥ 2$ la propriété $cal(P)(m)$ : « tout anneau de Boole de cardinal $m$ est isomorphe à $(ZZ \/ 2 ZZ)^n$ pour un certain $n ∈ NN^*$ ».

    - *Cas de base ($m = 2$).* Si $abs(A) = 2$, alors $A = {0_A, 1_A}$ est intègre (le seul élément non nul est $1_A$, et $1_A × 1_A = 1_A ≠ 0_A$). D'après la deuxième question, $A$ est isomorphe à $(ZZ \/ 2 ZZ)^1$.

    - *Hérédité.* Soit $m ≥ 3$ et supposons $cal(P)(k)$ vraie pour tout entier $k ∈ ⟦2, m - 1⟧$. Soit $A$ un anneau de Boole de cardinal $m$. Comme $m ≥ 3$, il existe un élément $e ∈ A ∖ {0_A, 1_A}$. En posant $f = 1_A - e$, la question précédente montre que $e A$ et $f A$ sont des anneaux de Boole finis non nuls et que $A$ est isomorphe à $e A × f A$.

      Par conséquent, $abs(e A) ≥ 2$, $abs(f A) ≥ 2$ et $m = abs(A) = abs(e A) · abs(f A)$, ce qui entraîne $2 ≤ abs(e A) < m$ et $2 ≤ abs(f A) < m$.

      Par hypothèse de récurrence forte, il existe $p, q ∈ NN^*$ tels que $e A$ soit isomorphe à $(ZZ \/ 2 ZZ)^p$ et $f A$ soit isomorphe à $(ZZ \/ 2 ZZ)^q$. On en déduit que $A$ est isomorphe à
      $ e A × f A ≃ (ZZ \/ 2 ZZ)^p × (ZZ \/ 2 ZZ)^q ≃ (ZZ \/ 2 ZZ)^(p + q), $
      ce qui établit $cal(P)(m)$.

    Par le principe de récurrence forte, tout anneau de Boole fini non nul est isomorphe à $(ZZ \/ 2 ZZ)^n$ pour un certain $n ∈ NN^*$, et son cardinal vaut $2^n$.
  ]
]
