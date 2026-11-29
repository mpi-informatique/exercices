#import "/load.typ": exercice, question, sep

#let ex = exercice(
  meta: (
    titre: "Choix d'une urne et tirages successifs",
    chapitres: ("probabilites",),
    matiere: "mathématiques",
    niveaux: ("MPSI",),
    difficulte: 1,
    duree: (0, 30),
    mots-cles: ("probabilités conditionnelles", "probabilités totales", "formule de Bayes", "espérance", "variance"),
  ),
)[
  Soit $n ≥ 2$. On dispose de $n$ urnes numérotées de $1$ à $n$. Pour tout $k ∈ ⟦1, n⟧$, l'urne $k$ contient $k$ boules blanches et $n - k$ boules noires. On choisit une urne $U$ uniformément au hasard parmi les $n$, puis on effectue dans cette urne deux tirages successifs d'une boule.

  On note $B_1$ (respectivement $B_2$) l'événement « la première (respectivement la seconde) boule tirée est blanche ».

  #question(label: <q-avec-remise>)[
    Dans cette question, les deux tirages dans l'urne choisie se font *avec remise*.
    + Calculer $bb(P)(B_1)$ et $bb(P)(B_1 ∩ B_2)$. Les événements $B_1$ et $B_2$ sont-ils indépendants ?
    + Sachant que l'on a obtenu deux boules blanches, quelle est la probabilité d'avoir choisi l'urne $k$ ?
  ][
    + Les événements ${U = k}$ pour $k ∈ ⟦1, n⟧$ forment un système complet d'événements de probabilité $1 / n$ chacun. Par la formule des probabilités totales,
      $ bb(P)(B_1) = ∑_(k = 1)^n bb(P)(U = k) bb(P)_(U = k)(B_1) = 1 / n ∑_(k = 1)^n k / n = 1 / n^2 · (n(n + 1)) / 2 = (n + 1) / (2 n). $
      Conditionnellement à ${U = k}$, les deux tirages avec remise sont indépendants, donc $bb(P)_(U = k)(B_1 ∩ B_2) = (k / n)^2$. La formule des probabilités totales donne
      $ bb(P)(B_1 ∩ B_2) = 1 / n ∑_(k = 1)^n (k / n)^2 = 1 / n^3 · (n(n + 1)(2 n + 1)) / 6 = ((n + 1)(2 n + 1)) / (6 n^2). $
      Par symétrie des tirages, $bb(P)(B_2) = bb(P)(B_1) = (n + 1) / (2 n)$. Or
      $ bb(P)(B_1 ∩ B_2) - bb(P)(B_1) bb(P)(B_2) = ((n + 1)(2 n + 1)) / (6 n^2) - (n + 1)^2 / (4 n^2) = ((n + 1)(n - 1)) / (12 n^2) > 0 $
      car $n ≥ 2$. Les événements $B_1$ et $B_2$ ne sont donc pas indépendants : obtenir une première boule blanche rend plus probables les urnes riches en boules blanches.

    + D'après la formule de Bayes, pour tout $k ∈ ⟦1, n⟧$,
      $ bb(P)_(B_1 ∩ B_2)(U = k) = (bb(P)(U = k) bb(P)_(U = k)(B_1 ∩ B_2)) / (bb(P)(B_1 ∩ B_2)) = (k^2 / n^3) / (((n + 1)(2 n + 1)) / (6 n^2)) = (6 k^2) / (n(n + 1)(2 n + 1)). $
  ]

  #question(label: <q-sans-remise>)[
    On suppose désormais que les deux tirages dans l'urne choisie se font *sans remise*.
    + Calculer $bb(P)(B_1 ∩ B_2)$ et $bb(P)(B_2)$.
    + On note $X$ le nombre de boules blanches obtenues à l'issue des deux tirages sans remise. Déterminer la loi de $X$, puis calculer $EE(X)$ et $"Var"(X)$.
  ][
    + Pour tout $k ∈ ⟦1, n⟧$, dans l'urne $k$ il y a $k$ boules blanches sur $n$ au premier tirage, puis $k - 1$ boules blanches sur $n - 1$ au second tirage (formule valable aussi pour $k = 1$ où la probabilité est nulle) :
      $ bb(P)_(U = k)(B_1 ∩ B_2) = k / n · (k - 1) / (n - 1). $
      Par la formule des probabilités totales et l'identité $∑_(k = 1)^n k(k - 1) = ∑_(k = 1)^n k^2 - ∑_(k = 1)^n k = ((n - 1) n (n + 1)) / 3$,
      $ bb(P)(B_1 ∩ B_2) = 1 / (n^2 (n - 1)) ∑_(k = 1)^n k(k - 1) = (n + 1) / (3 n). $
      Pour $B_2$, conditionnellement à ${U = k}$, chaque boule de l'urne a la même probabilité d'être tirée en deuxième position, donc $bb(P)_(U = k)(B_2) = k / n$ (que l'on peut aussi retrouver en sommant $bb(P)_(U = k)(B_1 ∩ B_2)$ et $bb(P)_(U = k)(overline(B_1) ∩ B_2) = ((n - k) k) / (n(n - 1))$). Par probabilités totales, $bb(P)(B_2) = (n + 1) / (2 n) = bb(P)(B_1)$.

    + La variable $X$ prend ses valeurs dans ${0, 1, 2}$, et s'écrit $X = bb(1)_(B_1) + bb(1)_(B_2)$.
      On a déjà $bb(P)(X = 2) = bb(P)(B_1 ∩ B_2) = (n + 1) / (3 n)$.
      De plus,
      $ bb(P)(X = 1) = bb(P)(B_1 ∖ B_2) + bb(P)(B_2 ∖ B_1) = bb(P)(B_1) + bb(P)(B_2) - 2 bb(P)(B_1 ∩ B_2) = (n + 1) / n - (2(n + 1)) / (3 n) = (n + 1) / (3 n). $
      Par complémentaire,
      $ bb(P)(X = 0) = 1 - bb(P)(X = 1) - bb(P)(X = 2) = 1 - (2(n + 1)) / (3 n) = (n - 2) / (3 n). $
      On en déduit l'espérance (que l'on retrouve aussi par linéarité $EE(X) = bb(P)(B_1) + bb(P)(B_2)$) :
      $ EE(X) = 1 · (n + 1) / (3 n) + 2 · (n + 1) / (3 n) = (n + 1) / n. $
      Puis $EE(X^2) = 1 · (n + 1) / (3 n) + 4 · (n + 1) / (3 n) = (5(n + 1)) / (3 n)$, d'où par la formule de König-Huygens :
      $ "Var"(X) = EE(X^2) - EE(X)^2 = (5(n + 1)) / (3 n) - (n + 1)^2 / n^2 = ((n + 1)(2 n - 3)) / (3 n^2). $
  ]
]
