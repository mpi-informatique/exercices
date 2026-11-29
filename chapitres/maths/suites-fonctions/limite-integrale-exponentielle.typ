#import "/load.typ": exercice, question, sep

#let ex = exercice(
  meta: (
    titre: "Limite d'une intégrale par convergence dominée",
    chapitres: ("suites-et-series-de-fonctions", "integration-sur-un-intervalle-quelconque"),
    matiere: "mathématiques",
    niveaux: ("MP",),
    difficulte: 2,
    duree: (0, 35),
    mots-cles: ("convergence dominée", "limite d'intégrales", "exponentielle"),
  ),
)[
  Pour tout réel $α$ et tout entier $n ≥ 1$, on considère l'intégrale
  $ I_n (α) = ∫_0^n (1 - t / n)^n e^(α t) dif t. $

  #question[
    Montrer que pour tout $n ≥ 1$ et tout $t ∈ [0, n]$, on a $0 ≤ (1 - t / n)^n ≤ e^(-t)$.
  ][
    Pour tout $t ∈ [0, n]$, on a $0 ≤ 1 - t / n ≤ 1$, donc $(1 - t / n)^n ≥ 0$.
    Par convexité de la fonction exponentielle, on a $1 + x ≤ e^x$ pour tout réel $x$. En appliquant cette inégalité à $x = -t / n$, on obtient $0 ≤ 1 - t / n ≤ e^(-t / n)$. En élevant à la puissance $n$ (les deux membres étant positifs), il vient
    $ 0 ≤ (1 - t / n)^n ≤ e^(-t). $
  ]

  #question[
    Pour tout $n ≥ 1$, on définit $f_n : [0, +∞[ ⟶ RR$ par $f_n (t) = (1 - t / n)^n e^(α t)$ si $t ∈ [0, n]$ et $f_n (t) = 0$ si $t > n$. Étudier la convergence simple de la suite de fonctions $(f_n)$ sur $[0, +∞[$.
  ][
    Fixons $t ≥ 0$. Pour tout entier $n > t$, on a $t ∈ [0, n[$ et
    $ f_n (t) = exp(n ln(1 - t / n)) e^(α t). $
    Lorsque $n ⟶ +∞$, $t / n ⟶ 0$, donc $ln(1 - t / n) = -t / n + o(1 / n)$, puis $n ln(1 - t / n) ⟶ -t$. Par continuité de l'exponentielle,
    $ f_n (t) ⟶_(n → +∞) e^((α - 1) t). $
    La suite $(f_n)$ converge donc simplement sur $[0, +∞[$ vers la fonction $f : t ⟼ e^((α - 1) t)$.
  ]

  #question[
    On suppose $α < 1$. Déterminer la limite de $I_n (α)$ lorsque $n ⟶ +∞$.
  ][
    Pour tout $n ≥ 1$, la fonction $f_n$ est continue sur $[0, +∞[$ (car $f_n (n) = 0$ pour $n ≥ 1$) et $I_n (α) = ∫_0^(+∞) f_n (t) dif t$.
    La suite $(f_n)$ converge simplement sur $[0, +∞[$ vers $f : t ⟼ e^((α - 1) t)$, qui est continue.
    De plus, d'après la première question, pour tout $n ≥ 1$ et tout $t ≥ 0$,
    $ abs(f_n (t)) = f_n (t) ≤ e^((α - 1) t) = φ(t). $
    Comme $α - 1 < 0$, la fonction $φ : t ⟼ e^((α - 1) t)$ est continue et intégrable sur $[0, +∞[$. D'après le théorème de convergence dominée,
    $ lim_(n → +∞) I_n (α) = ∫_0^(+∞) e^((α - 1) t) dif t = [e^((α - 1) t) / (α - 1)]_0^(+∞) = 1 / (1 - α). $
  ]

  #question[
    On suppose $α ≥ 1$. Déterminer la limite de $I_n (α)$ lorsque $n ⟶ +∞$.

    _Indication._ Minorer $I_n (α)$ par l'intégrale sur un segment $[0, A]$ fixé, puis utiliser la convergence dominée sur $[0, A]$.
  ][
    Fixons un réel $A > 0$. Pour tout $n ≥ A$, la positivité de $f_n$ donne
    $ I_n (α) ≥ ∫_0^A (1 - t / n)^n e^(α t) dif t. $
    Sur le segment $[0, A]$, les fonctions $t ⟼ (1 - t / n)^n e^(α t)$ sont continues, convergent simplement vers $t ⟼ e^((α - 1) t)$, et sont dominées par la fonction continue (donc intégrable sur $[0, A]$) $t ⟼ e^((α - 1) t)$. Par le théorème de convergence dominée sur $[0, A]$,
    $ ∫_0^A (1 - t / n)^n e^(α t) dif t ⟶_(n → +∞) ∫_0^A e^((α - 1) t) dif t. $
    Or $α - 1 ≥ 0$, donc $e^((α - 1) t) ≥ 1$ sur $[0, A]$ et $∫_0^A e^((α - 1) t) dif t ≥ A$. Ainsi, pour tout $A > 0$, il existe un rang $N$ tel que pour tout $n ≥ N$, $I_n (α) ≥ A / 2$. Cela prouve que $I_n (α) ⟶ +∞$ lorsque $n ⟶ +∞$.
  ]
]
