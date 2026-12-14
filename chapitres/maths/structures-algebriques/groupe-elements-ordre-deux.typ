#import "/load.typ": exercice, question, sep

#let ex = exercice(
  meta: (
    titre: "Groupes dont tout élément est d'ordre au plus 2",
    chapitres: ("structures-algebriques",),
    matiere: "mathématiques",
    niveaux: ("MP",),
    difficulte: 1,
    duree: (0, 20),
    mots-cles: (
      "groupe abélien",
      "ordre d'un élément",
      "théorème de Lagrange",
      "isomorphisme de groupes",
    ),
  ),
)[
  Soit $(G, ·)$ un groupe d'élément neutre $e$ tel que $x^2 = e$ pour tout $x ∈ G$.

  #question[
    Montrer que $x^(-1) = x$ pour tout $x ∈ G$, puis en déduire que $G$ est abélien.
  ][
    Pour tout $x ∈ G$, l'égalité $x · x = e$ montre, par unicité du symétrique, que $x^(-1) = x$.

    Soient $x, y ∈ G$. En appliquant cette propriété à $x$, $y$ et $x y$, on obtient
    $ x y = (x y)^(-1) = y^(-1) x^(-1) = y x. $
    Le groupe $G$ est donc abélien.
  ]

  #question[
    Vérifier que le groupe produit $((ZZ \/ 2 ZZ)^2, +)$ et le groupe des inversibles $((ZZ \/ 8 ZZ)^×, ×)$ satisfont l'hypothèse de l'énoncé.
  ][
    Dans $((ZZ \/ 2 ZZ)^2, +)$, pour tout couple $(overline(a), overline(b))$, on a
    $
      (overline(a), overline(b)) + (overline(a), overline(b)) = (overline(2 a), overline(2 b)) = (overline(0), overline(0)).
    $

    Les éléments inversibles de $ZZ \/ 8 ZZ$ sont les classes des entiers premiers avec $8$, donc
    $ (ZZ \/ 8 ZZ)^× = {overline(1), overline(3), overline(5), overline(7)}. $
    On vérifie directement que $overline(1)^2 = overline(1)$, $overline(3)^2 = overline(9) = overline(1)$, $overline(5)^2 = overline(25) = overline(1)$ et $overline(7)^2 = overline(49) = overline(1)$.
  ]

  #question[
    On suppose désormais que $G$ est fini de cardinal $n ≥ 2$.
    + Montrer que $n$ est pair.
    + On suppose de plus $n = 4$. Montrer que $G$ est isomorphe à $(ZZ \/ 2 ZZ)^2$, puis en déduire que $(ZZ \/ 8 ZZ)^×$ et $(ZZ \/ 2 ZZ)^2$ sont isomorphes.
  ][
    + Comme $n ≥ 2$, il existe un élément $a ∈ G ∖ {e}$. On a $a ≠ e$ et $a^2 = e$, donc $a$ est d'ordre $2$ dans $G$. D'après le théorème de Lagrange, l'ordre de $a$ divise le cardinal $n$ de $G$, donc $n$ est pair.
    + Supposons $n = 4$. Comme $G ∖ {e}$ contient $3$ éléments, on peut choisir deux éléments distincts $a, b ∈ G ∖ {e}$. Montrons que les quatre éléments $e, a, b, a b$ sont deux à deux distincts :
      - $a ≠ e$, $b ≠ e$ et $a ≠ b$ par choix de $a$ et $b$
      - si $a b = e$ alors $b = a^(-1) = a$, contradiction
      - si $a b = a$ alors $b = e$, contradiction
      - si $a b = b$ alors $a = e$, contradiction
      Comme $abs(G) = 4$, on en déduit que $G = {e, a, b, a b}$.

      Définissons $φ : (ZZ \/ 2 ZZ)^2 ⟶ G$ en posant $φ(overline(u), overline(v)) = a^u b^v$ pour $u, v ∈ ZZ$. Cette application est bien définie : si $u ≡ u' thick [2]$ et $v ≡ v' thick [2]$, alors $u - u' = 2 k$ et $v - v' = 2 ℓ$ avec $k, ℓ ∈ ZZ$, donc $a^u = a^(u') (a^2)^k = a^(u')$ et $b^v = b^(v')$.

      Pour tous $(overline(u), overline(v))$ et $(overline(u'), overline(v'))$ dans $(ZZ \/ 2 ZZ)^2$, comme $G$ est abélien d'après la première question,
      $
        φ(overline(u + u'), overline(v + v')) = a^(u + u') b^(v + v') = (a^u b^v)(a^(u') b^(v')) = φ(overline(u), overline(v)) · φ(overline(u'), overline(v')).
      $
      Ainsi $φ$ est un morphisme de groupes. Il prend les quatre valeurs distinctes $e, a, b, a b$, donc il est surjectif entre deux ensembles finis de même cardinal $4$ : c'est un isomorphisme.

      En particulier, $(ZZ \/ 8 ZZ)^×$ étant de cardinal $4$ et vérifiant $x^2 = overline(1)$ pour tout $x$, il est isomorphe à $(ZZ \/ 2 ZZ)^2$ (et n'est donc pas cyclique).
  ]
]
