#import "/load.typ": exercice, question

#let ex = exercice(
  meta: (
    titre: "Cycles d'une permutation aléatoire",
    chapitres: ("probabilites", "groupe-symetrique", "denombrement", "analyse-asymptotique"),
    matiere: "mathématiques",
    niveaux: ("MPSI",),
    difficulte: 4,
    duree: (0, 40),
    mots-cles: (
      "permutation aléatoire",
      "cycles",
      "série harmonique",
      "linéarité de l'espérance",
      "Bienaymé-Tchebychev",
    ),
  ),
)[
  Pour tout entier $n ≥ 1$, on munit le groupe symétrique $frak(S)_n$ des permutations de $⟦1, n⟧$ de la probabilité uniforme $bb(P)$. Toute permutation $σ ∈ frak(S)_n$ se décompose de manière unique (à l'ordre près) en un produit de cycles à supports deux à deux disjoints, en comptant les points fixes comme des cycles de longueur $1$.

  On note $C_n (σ)$ le nombre total de cycles de $σ$ et, pour tout $i ∈ ⟦1, n⟧$, on note $L_i (σ)$ la longueur du cycle de $σ$ contenant $i$.

  #question(label: <q-somme-inverses>)[
    Montrer que $C_n = ∑_(i = 1)^n 1 / L_i$.
  ][
    Fixons une permutation $σ ∈ frak(S)_n$ et notons $O_1, …, O_r$ les supports de ses cycles (avec $r = C_n (σ)$). Ces ensembles partitionnent $⟦1, n⟧$, et pour chaque $i ∈ O_j$, on a $L_i (σ) = abs(O_j)$. En regroupant les termes par cycle, on obtient
    $ ∑_(i = 1)^n 1 / (L_i (σ)) = ∑_(j = 1)^r ∑_(i ∈ O_j) 1 / abs(O_j) = ∑_(j = 1)^r 1 = r = C_n (σ). $
  ]

  #question(label: <q-loi-longueur>)[
    Déterminer la loi de $L_1$, puis celle de $L_i$ pour tout $i ∈ ⟦1, n⟧$. En déduire la valeur de $EE(C_n)$ à l'aide du nombre harmonique $H_n = ∑_(k = 1)^n 1 / k$, ainsi qu'un équivalent lorsque $n ⟶ +∞$.
  ][
    Soit $k ∈ ⟦1, n⟧$. Déterminons le nombre de permutations $σ ∈ frak(S)_n$ telles que $L_1 (σ) = k$.

    Construire une telle permutation revient à :
    - choisir les $k - 1$ éléments successifs $σ(1), σ^2 (1), …, σ^(k - 1) (1)$ deux à deux distincts dans $⟦2, n⟧$, ce qui fixe le cycle de $1$ (puisque $σ^k (1) = 1$) et laisse $(n - 1)(n - 2) ⋯ (n - k + 1) = (n - 1)! / (n - k)!$ choix
    - choisir librement la restriction de $σ$ aux $n - k$ éléments restants, ce qui laisse $(n - k)!$ choix

    Il y a donc $((n - 1)! / (n - k)!) ⋅ (n - k)! = (n - 1)!$ permutations telles que $L_1 (σ) = k$. La probabilité étant uniforme sur $frak(S)_n$, on obtient pour tout $k ∈ ⟦1, n⟧$ :
    $ bb(P)(L_1 = k) = ((n - 1)!) / (n!) = 1 / n. $
    Ainsi $L_1$ suit la loi uniforme sur $⟦1, n⟧$.

    Pour tout $i ∈ ⟦2, n⟧$, la conjugaison par la transposition $τ = (1 thin i)$ est une bijection de $frak(S)_n$ vérifiant $L_i (τ ∘ σ ∘ τ) = L_1 (σ)$, donc $L_i$ suit la même loi uniforme sur $⟦1, n⟧$.

    D'après la @q-somme-inverses et la linéarité de l'espérance (sans hypothèse d'indépendance sur les $L_i$),
    $ EE(C_n) = ∑_(i = 1)^n EE(1 / L_i) = ∑_(i = 1)^n (1 / n ∑_(k = 1)^n 1 / k) = ∑_(k = 1)^n 1 / k = H_n. $
    Par comparaison série-intégrale avec $t ⟼ 1 / t$ décroissante sur $]0, +∞[$, on a $ln(n + 1) ≤ H_n ≤ 1 + ln n$, donc $EE(C_n) = H_n ∼ ln n$ lorsque $n ⟶ +∞$.
  ]

  Pour $n ≥ 2$, on définit l'application $Φ : frak(S)_(n - 1) × ⟦1, n⟧ ⟶ frak(S)_n$ qui, à un couple $(τ, r)$, associe la permutation $σ = Φ(τ, r)$ définie par :
  - si $r = n$ alors $σ(n) = n$ et $σ(i) = τ(i)$ pour tout $i ∈ ⟦1, n - 1⟧$
  - si $r ∈ ⟦1, n - 1⟧$ alors $σ(r) = n$, $σ(n) = τ(r)$ et $σ(i) = τ(i)$ pour tout $i ∈ ⟦1, n - 1⟧ ∖ {r}$

  #question(label: <q-bijection-insertion>)[
    Vérifier que $Φ$ est bien définie et bijective, puis exprimer $C_n (Φ(τ, r))$ en fonction de $C_(n - 1) (τ)$ et de $r$.
  ][
    Pour $r = n$, $σ$ prolonge la bijection $τ$ par $σ(n) = n$, donc $σ ∈ frak(S)_n$. Pour $r ∈ ⟦1, n - 1⟧$, on a $σ(⟦1, n - 1⟧ ∖ {r}) = τ(⟦1, n - 1⟧ ∖ {r}) = ⟦1, n - 1⟧ ∖ {τ(r)}$, $σ(n) = τ(r)$ et $σ(r) = n$, donc $σ$ est surjective (et donc bijective) sur $⟦1, n⟧$. Ainsi $Φ$ est bien définie.

    Exhibons sa réciproque. Soit $σ ∈ frak(S)_n$.
    - Si $σ(n) = n$ alors $r = n$ et $τ = σ|_(⟦1, n - 1⟧) ∈ frak(S)_(n - 1)$ est l'unique antécédent.
    - Si $σ(n) ≠ n$ alors $r = σ^(-1) (n) ∈ ⟦1, n - 1⟧$, et l'application $τ$ définie sur $⟦1, n - 1⟧$ par $τ(r) = σ(n)$ et $τ(i) = σ(i)$ pour $i ≠ r$ appartient à $frak(S)_(n - 1)$ (son image est $⟦1, n - 1⟧$ par injectivité de $σ$) et vérifie $Φ(τ, r) = σ$.

    Inversement, $τ$ et $r$ sont entièrement déterminés par $σ$ dans les deux cas, donc $Φ$ est bijective.

    Examinons les cycles de $σ = Φ(τ, r)$ :
    - si $r = n$, les cycles de $σ$ sont ceux de $τ$ auxquels s'ajoute le point fixe $(n)$, donc $C_n (σ) = C_(n - 1) (τ) + 1$
    - si $r ∈ ⟦1, n - 1⟧$, dans le cycle de $τ$ contenant $r$, la flèche $r ⟼ τ(r)$ est remplacée par $r ⟼ n ⟼ τ(r)$ tandis que les autres cycles sont inchangés, donc $C_n (σ) = C_(n - 1) (τ)$

    Dans tous les cas, $C_n (Φ(τ, r)) = C_(n - 1) (τ) + bb(1)_(r = n)$.
  ]

  #question(label: <q-bernoulli-variance>)[
    En déduire que $C_n$ a même loi qu'une somme $∑_(k = 1)^n B_k$ de variables de Bernoulli mutuellement indépendantes de paramètres respectifs $1 / k$. Calculer $"Var"(C_n)$ et en donner un équivalent lorsque $n ⟶ +∞$.
  ][
    Montrons par récurrence sur $n ≥ 1$ la propriété $cal(P)(n)$ : $C_n$ a même loi que $S_n = ∑_(k = 1)^n B_k$, où $B_1, …, B_n$ sont des variables de Bernoulli mutuellement indépendantes avec $B_k ∼ cal(B)(1 / k)$.

    - *Cas de base ($n = 1$)* : $frak(S)_1 = {"id"}$, donc $C_1 = 1$ presque sûrement, ce qui est la loi de $B_1 ∼ cal(B)(1)$.
    - *Hérédité* : soit $n ≥ 2$ et supposons $cal(P)(n - 1)$ vraie. Munissons $frak(S)_(n - 1) × ⟦1, n⟧$ de la probabilité uniforme et notons $(τ, R)$ le couple aléatoire identité : $τ$ suit la loi uniforme sur $frak(S)_(n - 1)$, $R$ suit la loi uniforme sur $⟦1, n⟧$, et $τ$ et $R$ sont indépendantes. Comme $Φ$ est bijective, $σ = Φ(τ, R)$ suit la loi uniforme sur $frak(S)_n$. D'après la @q-bijection-insertion, $C_n$ a donc même loi que $C_(n - 1) (τ) + bb(1)_(R = n)$.

      Or $C_(n - 1) (τ)$ et $bb(1)_(R = n)$ sont indépendantes (fonctions des variables indépendantes $τ$ et $R$), $bb(1)_(R = n) ∼ cal(B)(1 / n)$, et $C_(n - 1) (τ)$ a même loi que $S_(n - 1) = ∑_(k = 1)^(n - 1) B_k$ par hypothèse de récurrence. En prenant $B_n ∼ cal(B)(1 / n)$ indépendante de $(B_1, …, B_(n - 1))$, on obtient pour tout entier $m$ :
      $
        bb(P)(C_n = m) = (n - 1) / n bb(P)(C_(n - 1) (τ) = m) + 1 / n bb(P)(C_(n - 1) (τ) = m - 1) = bb(P)(S_(n - 1) + B_n = m),
      $
      ce qui établit $cal(P)(n)$.

    La variance ne dépendant que de la loi, l'indépendance des $B_k$ donne
    $ "Var"(C_n) = ∑_(k = 1)^n "Var"(B_k) = ∑_(k = 1)^n 1 / k (1 - 1 / k) = H_n - ∑_(k = 1)^n 1 / k^2. $
    Comme la série $∑_(k ≥ 1) 1 / k^2$ converge (et $0 ≤ ∑_(k = 1)^n 1 / k^2 ≤ 2$) tandis que $H_n ∼ ln n ⟶ +∞$, on conclut que $"Var"(C_n) ∼ ln n$.

    _Remarque._ Cette décomposition fournit aussi immédiatement la fonction génératrice de $C_n$ : $EE(x^(C_n)) = ∏_(k = 1)^n (k - 1 + x) / k$, et une seconde preuve de $EE(C_n) = H_n$.
  ]

  #question[
    Montrer que, pour tout $ε > 0$,
    $ bb(P)(abs(C_n / (ln n) - 1) ≥ ε) ⟶_(n → +∞) 0. $
  ][
    Soit $ε > 0$. D'après la @q-loi-longueur, on a $0 ≤ H_n - ln n ≤ 1$ pour tout $n ≥ 2$, donc $abs(H_n / (ln n) - 1) ≤ 1 / (ln n) ⟶ 0$. Il existe un rang $n_0 ≥ 2$ tel que $abs(H_n / (ln n) - 1) ≤ ε / 2$ pour tout $n ≥ n_0$.

    Pour $n ≥ n_0$, par inégalité triangulaire, l'événement ${abs(C_n / (ln n) - 1) ≥ ε}$ est inclus dans
    $ {abs((C_n - H_n) / (ln n)) ≥ ε / 2} = {abs(C_n - EE(C_n)) ≥ ε / 2 ln n}. $
    L'inégalité de Bienaymé-Tchebychev et la @q-bernoulli-variance (qui donne $"Var"(C_n) ≤ H_n$) entraînent alors
    $ 0 ≤ bb(P)(abs(C_n / (ln n) - 1) ≥ ε) ≤ ("Var"(C_n)) / ((ε / 2 ln n)^2) ≤ (4 H_n) / (ε^2 (ln n)^2). $
    Or $(4 H_n) / (ε^2 (ln n)^2) ∼ 4 / (ε^2 ln n) ⟶_(n → +∞) 0$, donc par encadrement $bb(P)(abs(C_n / (ln n) - 1) ≥ ε) ⟶_(n → +∞) 0$.

    _Remarque._ La décomposition de $C_n$ comme somme de variables $cal(B)(1 / k)$ indépendantes se retrouve en informatique dans l'analyse en moyenne de la recherche du maximum dans un tableau contenant une permutation aléatoire de $⟦1, n⟧$ : le $k$-ième élément bat le maximum courant avec probabilité $1 / k$, indépendamment des étapes précédentes, si bien que le nombre de mises à jour du maximum suit exactement la même loi que $C_n$ (ce qu'explique la bijection de Foata entre cycles et records).
  ]
]
