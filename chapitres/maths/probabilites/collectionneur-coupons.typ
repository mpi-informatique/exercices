#import "/load.typ": exercice, question

#let ex = exercice(
  meta: (
    titre: "Le problème du collectionneur de coupons",
    chapitres: ("variables-aleatoires-discretes", "analyse-asymptotique"),
    matiere: "mathématiques",
    niveaux: ("MP",),
    difficulte: 2,
    duree: (0, 25),
    mots-cles: ("collectionneur de coupons", "loi géométrique", "série harmonique", "Bienaymé-Tchebychev"),
  ),
)[
  Une collection comporte $n ≥ 1$ vignettes distinctes, numérotées de $1$ à $n$. On achète successivement des vignettes de manière indépendante, chacune étant choisie uniformément au hasard parmi les $n$ vignettes.

  On note $T_n$ le nombre d'achats nécessaires pour réunir la collection complète. Pour tout $k ∈ ⟦1, n⟧$, on note $X_k$ le nombre d'achats supplémentaires nécessaires pour découvrir une $k$-ième vignette distincte après en avoir déjà obtenu $k - 1$. On admet que les variables aléatoires $X_1, …, X_n$ sont mutuellement indépendantes et que $T_n = ∑_(k = 1)^n X_k$.

  #question(label: <q-lois-attente>)[
    Pour tout $k ∈ ⟦1, n⟧$, déterminer la loi de $X_k$.
  ][
    Posons $p_k = (n - k + 1) / n$ pour tout $k ∈ ⟦1, n⟧$.

    - Pour $k = 1$, la première vignette achetée est nécessairement nouvelle, donc $X_1 = 1$ (ce qui correspond à la loi géométrique $cal(G)(1)$ de paramètre $p_1 = 1$).
    - Pour $k ∈ ⟦2, n⟧$, une fois $k - 1$ vignettes distinctes réunies, il reste $n - k + 1$ vignettes non encore obtenues. À chaque nouvel achat, indépendant des précédents, la probabilité d'obtenir l'une de ces vignettes est $p_k = (n - k + 1) / n$. La variable $X_k$ compte le nombre d'achats nécessaires pour obtenir un premier succès dans une suite d'épreuves de Bernoulli indépendantes de paramètre $p_k$ : elle suit donc la loi géométrique $cal(G)(p_k)$, c'est-à-dire
      $ ∀ j ∈ NN^*, quad bb(P)(X_k = j) = (1 - p_k)^(j - 1) p_k. $
  ]

  #question(label: <q-esperance-coupon>)[
    Exprimer $EE(T_n)$ à l'aide du nombre harmonique $H_n = ∑_(k = 1)^n 1 / k$, puis donner un équivalent de $EE(T_n)$ lorsque $n ⟶ +∞$.
  ][
    Chaque variable $X_k$ suit la loi géométrique $cal(G)(p_k)$, donc $EE(X_k) = 1 / p_k = n / (n - k + 1)$. Par linéarité de l'espérance et changement d'indice $m = n - k + 1$,
    $ EE(T_n) = ∑_(k = 1)^n EE(X_k) = ∑_(k = 1)^n n / (n - k + 1) = n ∑_(m = 1)^n 1 / m = n H_n. $

    La fonction $t ⟼ 1 / t$ est décroissante sur $]0, +∞[$. Pour tout $k ≥ 2$, on a $1 / k ≤ ∫_(k - 1)^k (dif t) / t$, et pour tout $k ≥ 1$, on a $∫_k^(k + 1) (dif t) / t ≤ 1 / k$. En sommant, il vient
    $ ln(n + 1) = ∫_1^(n + 1) (dif t) / t ≤ H_n ≤ 1 + ∫_1^n (dif t) / t = 1 + ln n. $
    Par encadrement, $H_n ∼ ln n$, puis $EE(T_n) ∼ n ln n$ lorsque $n ⟶ +∞$.
  ]

  #question[
    Calculer $"Var"(T_n)$ et montrer que $"Var"(T_n) ≤ 2 n^2$. En déduire que, pour tout $ε > 0$,
    $ bb(P)(abs(T_n / (EE(T_n)) - 1) ≥ ε) ⟶_(n → +∞) 0. $
  ][
    Comme les variables $X_1, …, X_n$ sont mutuellement indépendantes et admettent une variance $"Var"(X_k) = (1 - p_k) / p_k^2 = 1 / p_k^2 - 1 / p_k$, le même changement d'indice $m = n - k + 1$ donne
    $ "Var"(T_n) = ∑_(k = 1)^n "Var"(X_k) = ∑_(m = 1)^n (n^2 / m^2 - n / m) = n^2 ∑_(m = 1)^n 1 / m^2 - n H_n. $

    Or, pour tout $m ≥ 2$, on a $1 / m^2 ≤ 1 / (m(m - 1)) = 1 / (m - 1) - 1 / m$, d'où par télescopage
    $ ∑_(m = 1)^n 1 / m^2 ≤ 1 + ∑_(m = 2)^n (1 / (m - 1) - 1 / m) = 2 - 1 / n < 2. $
    Comme $n H_n ≥ 0$, on en déduit $"Var"(T_n) ≤ 2 n^2$ (on a même $"Var"(T_n) ∼ (π^2 / 6) n^2$).

    Soit $ε > 0$. L'inégalité de Bienaymé-Tchebychev fournit
    $
      bb(P)(abs(T_n / (EE(T_n)) - 1) ≥ ε) = bb(P)(abs(T_n - EE(T_n)) ≥ ε EE(T_n)) ≤ ("Var"(T_n)) / (ε^2 EE(T_n)^2) ≤ (2 n^2) / (ε^2 n^2 H_n^2) = 2 / (ε^2 H_n^2).
    $
    Comme $H_n ∼ ln n ⟶ +∞$, on conclut que $bb(P)(abs(T_n / (EE(T_n)) - 1) ≥ ε) ⟶_(n → +∞) 0$.
  ]

  #question[
    Soit $c > 0$. Montrer que, pour tout entier $n ≥ 2$ et tout entier $m ≥ n(ln n + c)$,
    $ bb(P)(T_n > m) ≤ e^(-c). $
  ][
    Pour chaque $i ∈ ⟦1, n⟧$, notons $B_i$ l'événement « la vignette $i$ n'apparaît pas parmi les $m$ premiers achats ». L'événement ${T_n > m}$ s'écrit $union.big_(i = 1)^n B_i$.

    Par indépendance et uniformité des $m$ premiers achats, on a $bb(P)(B_i) = (1 - 1 / n)^m$. Or $1 - x ≤ e^(-x)$ pour tout réel $x$ (par convexité de l'exponentielle), donc $1 - 1 / n ≤ e^(-1 / n)$ et $bb(P)(B_i) ≤ e^(-m / n)$.

    Par sous-additivité de la probabilité, on obtient
    $ bb(P)(T_n > m) = bb(P)(union.big_(i = 1)^n B_i) ≤ ∑_(i = 1)^n bb(P)(B_i) ≤ n e^(-m / n). $
    Comme $m ≥ n(ln n + c)$, on a $m / n ≥ ln n + c$, d'où $n e^(-m / n) ≤ n e^(-ln n - c) = e^(-c)$.

    _Remarque._ Cette majoration montre que les écarts au-dessus de $n ln n$ sont d'ordre $O(n)$, et décroissent exponentiellement avec le facteur $c$ (bien plus vite que la borne en $O(1 / c^2)$ issue de Bienaymé-Tchebychev). En informatique, ce phénomène apparaît par exemple pour le nombre de tirages aléatoires nécessaires pour couvrir $n$ états ou remplir toutes les alvéoles d'une table de hachage.
  ]
]
