#import "/load.typ": exercice, question, sep

#let ex = exercice(
  meta: (
    titre: "Éléments d'ordre 2 et théorème de Wilson",
    chapitres: ("structures-algebriques", "arithmetique"),
    matiere: "mathématiques",
    niveaux: ("MP",),
    difficulte: 2,
    duree: (0, 20),
    mots-cles: (
      "groupe fini",
      "relation d'équivalence",
      "élément d'ordre 2",
      "théorème de Wilson",
    ),
  ),
)[
  Soit $(G, ·)$ un groupe fini d'élément neutre $e$. On note $S = {x ∈ G mid(|) x^2 = e}$ l'ensemble des éléments de $G$ égaux à leur propre inverse.

  #question[
    Montrer que la relation $cal(R)$ définie sur $G$ par
    $ x space cal(R) space y <==> (x = y " ou " x = y^(-1)) $
    est une relation d'équivalence sur $G$, et préciser le cardinal de chaque classe d'équivalence.
  ][
    Observons que pour tous $x, y ∈ G$,
    $ x space cal(R) space y <==> {x, x^(-1)} = {y, y^(-1)}. $
    En effet, si $x = y$ ou $x = y^(-1)$ alors $x^(-1) = y^(-1)$ ou $x^(-1) = y$, donc ${x, x^(-1)} = {y, y^(-1)}$. Réciproquement, si ${x, x^(-1)} = {y, y^(-1)}$ alors $x ∈ {y, y^(-1)}$, donc $x = y$ ou $x = y^(-1)$.

    L'égalité de deux ensembles étant réflexive, symétrique et transitive, $cal(R)$ est une relation d'équivalence sur $G$.

    La classe d'équivalence d'un élément $x ∈ G$ est la paire ${x, x^(-1)}$ :
    - si $x ∈ S$ (c'est-à-dire $x = x^(-1)$), sa classe est le singleton ${x}$, de cardinal $1$
    - si $x ∉ S$ (c'est-à-dire $x ≠ x^(-1)$), sa classe est ${x, x^(-1)}$, de cardinal $2$
  ]

  #question[
    On suppose que $abs(G)$ est pair. En déduire que $G$ possède un nombre impair d'éléments d'ordre $2$, et en particulier au moins un élément d'ordre $2$.
  ][
    Les classes d'équivalence de $cal(R)$ forment une partition de $G$. En notant $m$ le nombre de classes de cardinal $2$, le nombre de classes de cardinal $1$ est $abs(S)$ et l'on obtient
    $ abs(G) = abs(S) + 2 m. $
    Comme $abs(G)$ est pair, $abs(S)$ est également pair. Or $e ∈ S$, et les éléments de $S ∖ {e}$ sont exactement les éléments $x ∈ G$ tels que $x ≠ e$ et $x^2 = e$, c'est-à-dire les éléments d'ordre $2$ de $G$. Leur nombre vaut $abs(S) - 1$, qui est impair et donc supérieur ou égal à $1$.
  ]

  #question[
    On suppose désormais que $G$ est abélien et l'on pose $P = ∏_(x ∈ G) x$.
    + Montrer que $P = ∏_(x ∈ S) x$, puis que $P^2 = e$.
    + En appliquant ce résultat au groupe $G = ((ZZ \/ p ZZ)^×, ×)$ pour un nombre premier impair $p$, démontrer le _théorème de Wilson_ :
      $ (p - 1)! ≡ -1 thick [p]. $
  ][
    + Le groupe $G$ étant abélien, on peut regrouper les facteurs de $P$ par classes d'équivalence pour $cal(R)$. Chaque classe de cardinal $2$, de la forme ${x, x^(-1)}$, contribue au produit par $x · x^(-1) = e$. Il ne reste donc que les classes de cardinal $1$, c'est-à-dire les éléments de $S$ :
      $ P = ∏_(x ∈ S) x. $
      En élevant au carré (toujours par commutativité de $G$), on obtient
      $ P^2 = ∏_(x ∈ S) x^2 = ∏_(x ∈ S) e = e. $
    + Soit $p$ un nombre premier impair. Comme $p$ est premier, $ZZ \/ p ZZ$ est un corps, et le groupe multiplicatif $G = (ZZ \/ p ZZ)^× = {overline(1), overline(2), …, overline(p - 1)}$ est un groupe abélien fini.

      Déterminons l'ensemble $S = {x ∈ G mid(|) x^2 = overline(1)}$. Dans le corps $ZZ \/ p ZZ$,
      $
        x^2 = overline(1) <==> (x - overline(1))(x + overline(1)) = overline(0) <==> x = overline(1) " ou " x = overline(-1).
      $
      Comme $p ≥ 3$ est impair, $overline(1) ≠ overline(-1)$ (sinon $p$ diviserait $2$). Ainsi $S = {overline(1), overline(-1)}$. D'après la question précédente,
      $
        overline((p - 1)!) = ∏_(x ∈ G) x = ∏_(x ∈ S) x = overline(1) × overline(-1) = overline(-1),
      $
      ce qui signifie exactement $(p - 1)! ≡ -1 thick [p]$.

      #underline[Remarque] : la congruence reste vraie pour $p = 2$, puisque $(2 - 1)! = 1 ≡ -1 thick [2]$.
  ]
]
