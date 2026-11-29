#import "/load.typ": exercice, question, sep

#let ex = exercice(
  meta: (
    titre: "Intégration terme à terme d'un logarithme",
    chapitres: ("suites-et-series-de-fonctions", "integration-sur-un-intervalle-quelconque"),
    matiere: "mathématiques",
    niveaux: ("MP",),
    difficulte: 2,
    duree: (0, 35),
    mots-cles: ("intégration terme à terme", "intégrale généralisée", "série de Riemann"),
  ),
)[
  On considère les deux intégrales
  $ J = ∫_0^1 (ln t) / (1 - t) dif t, #sep K = ∫_0^1 (ln t) / (1 + t) dif t. $

  #question[
    Justifier la convergence des intégrales $J$ et $K$.
  ][
    La fonction $g : t ⟼ (ln t) / (1 - t)$ est continue sur $]0, 1[$.
    - En $0^+$ : $g(t) ∼ ln t = o(1 / sqrt(t))$ car $sqrt(t) ln t ⟶ 0$, et $t ⟼ 1 / sqrt(t)$ est intégrable sur $]0, 1]$. Donc $g$ est intégrable au voisinage de $0$.
    - En $1^-$ : en posant $t = 1 - u$, on a $g(1 - u) = (ln(1 - u)) / u ⟶ -1$ lorsque $u ⟶ 0^+$. La fonction $g$ se prolonge donc par continuité en $1$.

    Ainsi $g$ est intégrable sur $]0, 1[$ et $J$ converge.

    De même, $h : t ⟼ (ln t) / (1 + t)$ est continue sur $]0, 1]$, équivalente à $ln t = o(1 / sqrt(t))$ en $0^+$, donc intégrable sur $]0, 1]$ et $K$ converge.
  ]

  #question[
    Pour tout entier $n ≥ 0$, calculer $a_n = ∫_0^1 t^n ln t dif t$.
  ][
    Fixons $n ≥ 0$. La fonction $t ⟼ t^n ln t$ est continue sur $]0, 1]$ et négligeable devant $1 / sqrt(t)$ en $0^+$ (elle se prolonge même par continuité en $0$ pour $n ≥ 1$), donc $a_n$ converge. Pour tout $ε ∈ ]0, 1[$, une intégration par parties sur $[ε, 1]$ avec $u(t) = ln t$ et $v'(t) = t^n$ donne
    $ ∫_ε^1 t^n ln t dif t = [t^(n + 1) / (n + 1) ln t]_ε^1 - ∫_ε^1 t^n / (n + 1) dif t = -ε^(n + 1) / (n + 1) ln ε - (1 - ε^(n + 1)) / (n + 1)^2. $
    Lorsque $ε ⟶ 0^+$, on a $ε^(n + 1) ln ε ⟶ 0$ par croissances comparées et $ε^(n + 1) ⟶ 0$, d'où
    $ a_n = -1 / (n + 1)^2. $
  ]

  #question[
    En développant $1 / (1 - t)$ en série géométrique sur $]0, 1[$, montrer que $J = -∑_(n = 1)^(+∞) 1 / n^2$.
  ][
    Pour tout $t ∈ ]0, 1[$, on a $1 / (1 - t) = ∑_(n = 0)^(+∞) t^n$, donc
    $ -(ln t) / (1 - t) = ∑_(n = 0)^(+∞) u_n (t), #sep "où" u_n (t) = -t^n ln t. $
    Pour chaque $n ≥ 0$, la fonction $u_n$ est continue, positive et intégrable sur $]0, 1[$, avec $∫_0^1 u_n (t) dif t = -a_n = 1 / (n + 1)^2$. La série $∑ u_n$ converge simplement sur $]0, 1[$ vers la fonction continue $t ⟼ -(ln t) / (1 - t)$, et la série $∑_(n ≥ 0) ∫_0^1 u_n (t) dif t = ∑_(n = 1)^(+∞) 1 / n^2$ converge (série de Riemann d'exposant $2 > 1$).

    D'après le théorème d'intégration terme à terme pour les fonctions positives,
    $ -J = ∫_0^1 (-(ln t) / (1 - t)) dif t = ∑_(n = 0)^(+∞) ∫_0^1 u_n (t) dif t = ∑_(n = 1)^(+∞) 1 / n^2, $
    d'où $J = -∑_(n = 1)^(+∞) 1 / n^2$.
  ]

  #question[
    En adaptant la méthode, exprimer $K$ sous forme d'une somme de série, puis montrer que $K = J / 2$.
  ][
    Pour tout $t ∈ ]0, 1[$, on a $1 / (1 + t) = ∑_(n = 0)^(+∞) (-1)^n t^n$, donc
    $ (ln t) / (1 + t) = ∑_(n = 0)^(+∞) v_n (t), #sep "où" v_n (t) = (-1)^n t^n ln t. $
    Chaque $v_n$ est continue et intégrable sur $]0, 1[$, la série $∑ v_n$ converge simplement vers la fonction continue $t ⟼ (ln t) / (1 + t)$, et la série des intégrales des valeurs absolues converge :
    $ ∑_(n = 0)^(+∞) ∫_0^1 abs(v_n (t)) dif t = ∑_(n = 0)^(+∞) 1 / (n + 1)^2 < +∞. $
    D'après le théorème d'intégration terme à terme (cas général),
    $ K = ∑_(n = 0)^(+∞) (-1)^n a_n = ∑_(n = 0)^(+∞) (-1)^(n + 1) / (n + 1)^2 = -∑_(m = 1)^(+∞) (-1)^(m - 1) / m^2. $
    Notons $S = ∑_(m = 1)^(+∞) 1 / m^2 = -J$. La série étant absolument convergente, on peut séparer termes pairs et impairs :
    $ ∑_(m = 1)^(+∞) (-1)^(m - 1) / m^2 = S - 2 ∑_(k = 1)^(+∞) 1 / (2 k)^2 = S - 2 / 4 S = S / 2. $
    On en déduit $K = -S / 2 = J / 2$.
  ]
]
