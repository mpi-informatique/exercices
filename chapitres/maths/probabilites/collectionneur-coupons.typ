#import "/load.typ": exercice, question

#let ex = exercice(
  meta: (
    titre: "Le problème du collectionneur de coupons",
    chapitres: ("variables-aleatoires-discretes", "analyse-asymptotique"),
    matiere: "mathématiques",
    niveaux: ("MP",),
    difficulte: 3,
    duree: (0, 35),
    mots-cles: ("collectionneur de coupons", "loi géométrique", "série harmonique", "Bienaymé-Tchebychev"),
  ),
)[
  Une collection comporte $n ≥ 1$ vignettes distinctes, numérotées de $1$ à $n$. On effectue une suite infinie d'achats indépendants : pour chaque $m ≥ 1$, la variable aléatoire $U_m$ désigne le numéro de la vignette obtenue au $m$-ième achat et suit la loi uniforme sur $⟦1, n⟧$.

  On note $T_n = inf {m ≥ 1 mid(|) {U_1, …, U_m} = ⟦1, n⟧}$ le nombre d'achats nécessaires pour réunir la collection complète (avec $T_n = +∞$ si une vignette n'apparaît jamais). Pour tout $k ∈ ⟦1, n⟧$, on pose $S_k = inf {m ≥ 1 mid(|) abs({U_1, …, U_m}) = k}$ et $S_0 = 0$, puis $X_k = S_k - S_(k - 1)$ lorsque $S_k < +∞$, soit le nombre d'achats supplémentaires nécessaires pour découvrir une $k$-ième vignette distincte après en avoir déjà obtenu $k - 1$.

  #question(label: <q-lois-attente>)[
    Pour tout $n$-uplet d'entiers $(j_1, …, j_n) ∈ (NN^*)^n$, calculer $bb(P)(inter.big_(k = 1)^n {X_k = j_k})$. En déduire que $T_n$ est presque sûrement fini, que $T_n = ∑_(k = 1)^n X_k$ presque sûrement, et que les variables $X_1, …, X_n$ sont mutuellement indépendantes de lois géométriques $cal(G)(p_k)$ dont on précisera le paramètre $p_k$.

    _Indication._ On pourra poser $N = j_1 + ⋯ + j_n$ et dénombrer les $N$-uplets $(u_1, …, u_N) ∈ ⟦1, n⟧^N$ qui réalisent l'événement.
  ][
    Posons $p_k = (n - k + 1) / n$ pour tout $k ∈ ⟦1, n⟧$, de sorte que $1 - p_k = (k - 1) / n$. On adopte la convention $0^0 = 1$.

    Si $j_1 ≥ 2$, l'événement ${X_1 = j_1}$ est vide puisque $S_1 = 1$, donc la probabilité vaut $0 = (1 - p_1)^(j_1 - 1) p_1$. Supposons désormais $j_1 = 1$ et posons $N = j_1 + ⋯ + j_n$. L'événement $A = inter.big_(k = 1)^n {X_k = j_k}$ ne dépend que des $N$ premiers achats $(U_1, …, U_N)$ : pour chaque $k ∈ ⟦1, n⟧$, une fois les $k - 1$ premières vignettes distinctes obtenues, les $j_k - 1$ achats suivants tombent parmi ces $k - 1$ vignettes déjà connues ($(k - 1)^(j_k - 1)$ choix), puis le suivant tombe parmi les $n - k + 1$ vignettes non encore obtenues ($n - k + 1$ choix).

    Le nombre de $N$-uplets $(u_1, …, u_N) ∈ ⟦1, n⟧^N$ réalisant $A$ vaut donc $∏_(k = 1)^n (k - 1)^(j_k - 1) (n - k + 1)$. Comme les $N$ premiers achats sont indépendants et uniformes sur $⟦1, n⟧$, chacun de ces $N$-uplets a pour probabilité $n^(-N) = ∏_(k = 1)^n n^(-j_k)$, d'où
    $
      bb(P)(inter.big_(k = 1)^n {X_k = j_k}) = ∏_(k = 1)^n ((k - 1) / n)^(j_k - 1) (n - k + 1) / n = ∏_(k = 1)^n (1 - p_k)^(j_k - 1) p_k.
    $

    Cette formule est donc valable pour tout $(j_1, …, j_n) ∈ (NN^*)^n$. L'événement ${T_n < +∞}$ est la réunion disjointe des événements $inter.big_(k = 1)^n {X_k = j_k}$ lorsque $(j_1, …, j_n)$ parcourt $(NN^*)^n$. Par sommabilité des familles positives (chaque série géométrique $∑_(j ≥ 1) (1 - p_k)^(j - 1) p_k$ converge et vaut $1$), on obtient
    $
      bb(P)(T_n < +∞) = ∑_((j_1, …, j_n) ∈ (NN^*)^n) ∏_(k = 1)^n (1 - p_k)^(j_k - 1) p_k = ∏_(k = 1)^n (∑_(j_k = 1)^(+∞) (1 - p_k)^(j_k - 1) p_k) = 1.
    $

    Ainsi $T_n$ (et chaque $X_k$) est presque sûrement fini, et sur ${T_n < +∞}$ la somme télescopique donne $T_n = S_n - S_0 = ∑_(k = 1)^n X_k$. En utilisant $bb(P)(T_n < +∞) = 1$ et en sommant la probabilité jointe sur tous les $j_r ∈ NN^*$ pour $r ≠ k$, on obtient $bb(P)(X_k = j_k) = (1 - p_k)^(j_k - 1) p_k$, donc $X_k ∼ cal(G)(p_k)$ (en particulier $X_1 = 1$ presque sûrement). Enfin,
    $ bb(P)(inter.big_(k = 1)^n {X_k = j_k}) = ∏_(k = 1)^n bb(P)(X_k = j_k), $
    ce qui établit l'indépendance mutuelle de $X_1, …, X_n$.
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
    $ bb(P)(abs(T_n / (n ln n) - 1) ≥ ε) ⟶_(n → +∞) 0. $
  ][
    Comme les variables $X_1, …, X_n$ sont mutuellement indépendantes et admettent une variance $"Var"(X_k) = (1 - p_k) / p_k^2 = 1 / p_k^2 - 1 / p_k$, le même changement d'indice $m = n - k + 1$ donne
    $ "Var"(T_n) = ∑_(k = 1)^n "Var"(X_k) = ∑_(m = 1)^n (n^2 / m^2 - n / m) = n^2 ∑_(m = 1)^n 1 / m^2 - n H_n. $

    Or, pour tout $m ≥ 2$, on a $1 / m^2 ≤ 1 / (m(m - 1)) = 1 / (m - 1) - 1 / m$, d'où par télescopage
    $ ∑_(m = 1)^n 1 / m^2 ≤ 1 + ∑_(m = 2)^n (1 / (m - 1) - 1 / m) = 2 - 1 / n < 2. $
    Comme $n H_n ≥ 0$, on en déduit $"Var"(T_n) ≤ 2 n^2$ (on a même $"Var"(T_n) ∼ (π^2 / 6) n^2$).

    Soit $ε > 0$. D'après la @q-esperance-coupon, $0 ≤ H_n - ln n ≤ 1$ pour tout $n ≥ 2$, donc $abs(H_n / (ln n) - 1) ≤ 1 / (ln n) ⟶ 0$. Il existe donc un rang $n_0 ≥ 2$ tel que $abs(H_n / (ln n) - 1) ≤ ε / 2$ pour tout $n ≥ n_0$. Par inégalité triangulaire, pour $n ≥ n_0$, l'événement ${abs(T_n / (n ln n) - 1) ≥ ε}$ est inclus dans
    $ {abs((T_n - n H_n) / (n ln n)) ≥ ε / 2} = {abs(T_n - EE(T_n)) ≥ ε / 2 n ln n}. $
    L'inégalité de Bienaymé-Tchebychev fournit alors
    $
      bb(P)(abs(T_n / (n ln n) - 1) ≥ ε) ≤ ("Var"(T_n)) / ((ε / 2 n ln n)^2) ≤ (2 n^2) / ((ε^2 / 4) n^2 (ln n)^2) = 8 / (ε^2 (ln n)^2) ⟶_(n → +∞) 0.
    $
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
