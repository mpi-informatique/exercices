#import "/load.typ": exercice, question, sep

#let ex = exercice(
  meta: (
    titre: "Intégration terme à terme et comportement asymptotique",
    chapitres: ("suites-et-series-de-fonctions", "integration-sur-un-intervalle-quelconque", "analyse-asymptotique"),
    matiere: "mathématiques",
    niveaux: ("MP",),
    difficulte: 3,
    duree: (0, 35),
    mots-cles: ("intégration terme à terme", "série de Riemann", "équivalent asymptotique"),
  ),
)[
  Pour tout entier $p ≥ 1$, on considère les intégrales
  $ I_p = ∫_0^(+∞) t^p / (e^t - 1) dif t, #sep J_p = ∫_0^(+∞) t^p / (e^t + 1) dif t. $

  #question[
    Justifier la convergence de $I_p$ et $J_p$ pour tout entier $p ≥ 1$.
  ][
    La fonction $f_p : t ⟼ t^p / (e^t - 1)$ est continue sur $]0, +∞[$.
    - En $0^+$ : $e^t - 1 ∼ t$, donc $f_p (t) ∼ t^(p - 1)$. Comme $p ≥ 1$, $f_p$ se prolonge par continuité en $0$ (par $1$ si $p = 1$, par $0$ si $p ≥ 2$).
    - En $+∞$ : $f_p (t) ∼ t^p e^(-t) = o(1 / t^2)$ par croissances comparées, et $t ⟼ 1 / t^2$ est intégrable sur $[1, +∞[$.

    Ainsi $f_p$ est intégrable sur $]0, +∞[$ et $I_p$ converge.

    La fonction $g_p : t ⟼ t^p / (e^t + 1)$ est continue sur $[0, +∞[$ et vérifie $0 ≤ g_p (t) ≤ f_p (t)$ pour tout $t > 0$, donc $J_p$ converge également.
  ]

  #question[
    Pour tout entier $n ≥ 1$ et tout entier $p ≥ 0$, montrer que
    $ ∫_0^(+∞) t^p e^(-n t) dif t = (p!) / n^(p + 1). $
  ][
    Par le changement de variable $u = n t$ (de classe $cal(C)^1$ et bijectif sur $[0, +∞[$), on a
    $ ∫_0^(+∞) t^p e^(-n t) dif t = 1 / n^(p + 1) ∫_0^(+∞) u^p e^(-u) dif u. $
    Notons $Γ_p = ∫_0^(+∞) u^p e^(-u) dif u$ (convergente par croissances comparées). Montrons par récurrence sur $p ≥ 0$ que $Γ_p = p!$.
    - *Cas de base ($p = 0$)* : $Γ_0 = ∫_0^(+∞) e^(-u) dif u = [-e^(-u)]_0^(+∞) = 1 = 0!$.
    - *Hérédité* : soit $p ≥ 0$ tel que $Γ_p = p!$. Pour tout $A > 0$, une intégration par parties sur $[0, A]$ donne
      $ ∫_0^A u^(p + 1) e^(-u) dif u = [-u^(p + 1) e^(-u)]_0^A + (p + 1) ∫_0^A u^p e^(-u) dif u = -A^(p + 1) e^(-A) + (p + 1) ∫_0^A u^p e^(-u) dif u. $
      En faisant tendre $A$ vers $+∞$ (avec $A^(p + 1) e^(-A) ⟶ 0$), on obtient $Γ_(p + 1) = (p + 1) Γ_p = (p + 1)!$.

    On conclut que $∫_0^(+∞) t^p e^(-n t) dif t = p! / n^(p + 1)$.
  ]

  #question(label: <q-ip-serie>)[
    En écrivant $1 / (e^t - 1) = e^(-t) / (1 - e^(-t))$ pour $t > 0$, montrer que
    $ I_p = p! ∑_(n = 1)^(+∞) 1 / n^(p + 1). $
  ][
    Pour tout $t > 0$, on a $0 < e^(-t) < 1$, donc la somme de la série géométrique donne
    $ t^p / (e^t - 1) = (t^p e^(-t)) / (1 - e^(-t)) = ∑_(n = 1)^(+∞) u_n (t), #sep "où" u_n (t) = t^p e^(-n t). $
    Chaque fonction $u_n$ est continue, positive et intégrable sur $]0, +∞[$, avec $∫_0^(+∞) u_n (t) dif t = p! / n^(p + 1)$. La série $∑ u_n$ converge simplement sur $]0, +∞[$ vers la fonction continue $t ⟼ t^p / (e^t - 1)$, et la série $∑_(n ≥ 1) ∫_0^(+∞) u_n (t) dif t = p! ∑_(n = 1)^(+∞) 1 / n^(p + 1)$ converge car $p + 1 ≥ 2$.

    D'après le théorème d'intégration terme à terme pour les fonctions positives,
    $ I_p = ∑_(n = 1)^(+∞) ∫_0^(+∞) t^p e^(-n t) dif t = p! ∑_(n = 1)^(+∞) 1 / n^(p + 1). $
  ]

  #question[
    Exprimer de même $J_p$ sous forme d'une somme de série, puis montrer que $J_p = (1 - 2^(-p)) I_p$.
  ][
    Pour tout $t > 0$, on a $t^p / (e^t + 1) = (t^p e^(-t)) / (1 + e^(-t)) = ∑_(n = 1)^(+∞) v_n (t)$, où $v_n (t) = (-1)^(n - 1) t^p e^(-n t)$.
    Chaque $v_n$ est continue et intégrable sur $]0, +∞[$, la série $∑ v_n$ converge simplement vers la fonction continue $t ⟼ t^p / (e^t + 1)$, et
    $ ∑_(n = 1)^(+∞) ∫_0^(+∞) abs(v_n (t)) dif t = p! ∑_(n = 1)^(+∞) 1 / n^(p + 1) < +∞. $
    Par le théorème d'intégration terme à terme (cas général),
    $ J_p = p! ∑_(n = 1)^(+∞) (-1)^(n - 1) / n^(p + 1). $
    La série étant absolument convergente, en séparant termes pairs et impairs,
    $ J_p = p! (∑_(n = 1)^(+∞) 1 / n^(p + 1) - 2 ∑_(k = 1)^(+∞) 1 / (2 k)^(p + 1)) = (1 - 2 / 2^(p + 1)) p! ∑_(n = 1)^(+∞) 1 / n^(p + 1) = (1 - 2^(-p)) I_p. $
  ]

  #question[
    Déterminer la limite de $I_p / p!$ lorsque $p ⟶ +∞$, puis un équivalent de $I_p / p! - 1$ lorsque $p ⟶ +∞$.

    _Indication._ Majorer le reste $∑_(n = 3)^(+∞) 1 / n^(p + 1)$ par comparaison série-intégrale.
  ][
    D'après la @q-ip-serie,
    $ I_p / p! - 1 = 1 / 2^(p + 1) + R_p, #sep "où" R_p = ∑_(n = 3)^(+∞) 1 / n^(p + 1). $
    La fonction $t ⟼ 1 / t^(p + 1)$ étant décroissante sur $[2, +∞[$, on a pour tout $n ≥ 3$ : $1 / n^(p + 1) ≤ ∫_(n - 1)^n (dif t) / t^(p + 1)$. En sommant pour $n ≥ 3$ (ou en isolant $n = 3$ pour obtenir une base $3$ au dénominateur),
    $ 0 ≤ R_p = 1 / 3^(p + 1) + ∑_(n = 4)^(+∞) 1 / n^(p + 1) ≤ 1 / 3^(p + 1) + ∫_3^(+∞) (dif t) / t^(p + 1) = 1 / 3^(p + 1) + 1 / (p · 3^p). $
    On en déduit
    $ 0 ≤ 2^(p + 1) R_p ≤ 2 / 3 (2 / 3)^p + 2 / p (2 / 3)^p ⟶_(p → +∞) 0. $
    Ainsi $R_p = o(2^(-(p + 1)))$, donc $I_p / p! - 1 ∼ 1 / 2^(p + 1)$ et en particulier $I_p / p! ⟶ 1$ lorsque $p ⟶ +∞$.
  ]
]
