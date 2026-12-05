#import "/load.typ": exercice, question, sep

#let ex = exercice(
  meta: (
    titre: "Série exponentielle et probabilité sur N",
    chapitres: ("probabilites", "series-numeriques"),
    matiere: "mathématiques",
    niveaux: ("MP",),
    difficulte: 1,
    duree: (0, 15),
    mots-cles: (
      "probabilité sur un univers dénombrable",
      "sigma-additivité",
      "continuité décroissante",
      "série exponentielle",
    ),
  ),
)[
  Soit $λ > 0$. On considère l'univers $Ω = NN$ muni de la tribu $cal(P)(NN)$.

  #question[
    Montrer qu'il existe une unique probabilité $bb(P)$ sur $(NN, cal(P)(NN))$ telle que
    $ ∀ n ∈ NN, quad bb(P)({n}) = e^(-λ) λ^n / n!. $
  ][
    Pour tout $n ∈ NN$, posons $p_n = e^(-λ) λ^n / n!$. On a $p_n ≥ 0$ pour tout $n ∈ NN$, et la série exponentielle donne
    $ ∑_(n = 0)^(+∞) p_n = e^(-λ) ∑_(n = 0)^(+∞) λ^n / n! = e^(-λ) e^λ = 1. $
    On définit donc une probabilité $bb(P)$ sur $(NN, cal(P)(NN))$ en posant $bb(P)(A) = ∑_(n ∈ A) p_n$ pour toute partie $A ⊂ NN$.

    Réciproquement, toute partie $A ⊂ NN$ est la réunion au plus dénombrable et disjointe $A = union.big_(n ∈ A) {n}$, donc toute probabilité $bb(P)$ vérifiant $bb(P)({n}) = p_n$ vérifie nécessairement $bb(P)(A) = ∑_(n ∈ A) p_n$ par $σ$-additivité. L'unicité en résulte.
  ]

  #question[
    Calculer les probabilités des événements $P$ (« l'entier tiré est pair ») et $I$ (« l'entier tiré est impair »), puis comparer $bb(P)(P)$ et $bb(P)(I)$.
  ][
    On a $P = union.big_(k = 0)^(+∞) {2 k}$, réunion dénombrable d'événements deux à deux incompatibles. Par $σ$-additivité,
    $
      bb(P)(P) = ∑_(k = 0)^(+∞) e^(-λ) λ^(2 k) / ((2 k)!) = e^(-λ) cosh(λ) = e^(-λ) · (e^λ + e^(-λ)) / 2 = (1 + e^(-2 λ)) / 2.
    $
    Comme $I = overline(P)$, on en déduit
    $ bb(P)(I) = 1 - bb(P)(P) = (1 - e^(-2 λ)) / 2 = e^(-λ) sinh(λ). $
    Puisque $e^(-2 λ) > 0$, on a toujours $bb(P)(P) > 1 / 2 > bb(P)(I)$ : il est strictement plus probable d'obtenir un entier pair qu'un entier impair (l'écart $e^(-2 λ)$ tend vers $0$ lorsque $λ ⟶ +∞$).
  ]

  #question[
    Pour tout $k ∈ NN$, on pose $A_k = {n ∈ NN mid(|) n ≥ k}$. Montrer que $bb(P)(A_k) ≤ λ^k / k!$, puis retrouver directement $lim_(k → +∞) bb(P)(A_k) = 0$ par continuité décroissante.
  ][
    Soit $k ∈ NN$. Par $σ$-additivité et changement d'indice $j = n - k$,
    $ bb(P)(A_k) = ∑_(n = k)^(+∞) e^(-λ) λ^n / n! = e^(-λ) λ^k ∑_(j = 0)^(+∞) λ^j / ((k + j)!). $
    Or, pour tous $k, j ∈ NN$, le coefficient binomial $binom(k + j, k) = ((k + j)!) / (k! thin j!)$ est supérieur ou égal à $1$, d'où $1 / ((k + j)!) ≤ 1 / (k! thin j!)$. On obtient donc
    $ bb(P)(A_k) ≤ e^(-λ) λ^k / k! ∑_(j = 0)^(+∞) λ^j / j! = e^(-λ) λ^k / k! e^λ = λ^k / k!. $

    De plus, la suite d'événements $(A_k)_(k ≥ 0)$ est décroissante pour l'inclusion ($A_(k + 1) ⊂ A_k$) et son intersection vaut $inter.big_(k = 0)^(+∞) A_k = ∅$ (aucun entier naturel n'est supérieur ou égal à tous les entiers). Par le théorème de continuité décroissante,
    $ lim_(k → +∞) bb(P)(A_k) = bb(P)(∅) = 0. $
  ]
]
