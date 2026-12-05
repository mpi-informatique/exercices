#import "/load.typ": exercice, question, sep

#let ex = exercice(
  meta: (
    titre: "Suite infinie d'urnes et formule de Bayes",
    chapitres: ("probabilites", "series-numeriques"),
    matiere: "mathématiques",
    niveaux: ("MP",),
    difficulte: 2,
    duree: (0, 20),
    mots-cles: ("probabilités totales", "formule de Bayes", "continuité décroissante", "série géométrique"),
  ),
)[
  On dispose d'une suite infinie d'urnes $(U_n)_(n ≥ 1)$ telles que, pour tout $n ∈ NN^*$, l'urne $U_n$ contient $1$ boule blanche et $2^n - 1$ boules noires.

  On choisit d'abord une urne au hasard : pour tout $n ∈ NN^*$, l'événement $C_n$ (« l'urne $U_n$ est choisie ») a pour probabilité $bb(P)(C_n) = 1 / 2^n$. On effectue ensuite dans l'urne choisie une suite infinie de tirages indépendants avec remise d'une boule.

  Pour tout $k ∈ NN^*$, on note $B_k$ l'événement « les $k$ premiers tirages donnent une boule blanche ».

  #question[
    Vérifier que la famille $(C_n)_(n ≥ 1)$ est un système quasi-complet d'événements, puis calculer $bb(P)(B_k)$ pour tout $k ∈ NN^*$.
  ][
    Les événements $(C_n)_(n ≥ 1)$ sont deux à deux incompatibles (une seule urne est choisie) et
    $ ∑_(n = 1)^(+∞) bb(P)(C_n) = ∑_(n = 1)^(+∞) 1 / 2^n = (1 / 2) / (1 - 1 / 2) = 1. $
    La famille $(C_n)_(n ≥ 1)$ est donc un système quasi-complet d'événements (et même complet), avec $bb(P)(C_n) > 0$ pour tout $n ≥ 1$.

    Soit $k ∈ NN^*$. Conditionnellement à $C_n$, les $k$ premiers tirages sont indépendants et chacun donne une boule blanche avec probabilité $1 / 2^n$, donc
    $ bb(P)_(C_n) (B_k) = (1 / 2^n)^k = 1 / 2^(k n). $
    D'après la formule des probabilités totales,
    $
      bb(P)(B_k) = ∑_(n = 1)^(+∞) bb(P)(C_n) bb(P)_(C_n) (B_k) = ∑_(n = 1)^(+∞) 1 / 2^n · 1 / 2^(k n) = ∑_(n = 1)^(+∞) (1 / 2^(k + 1))^n.
    $
    Comme $0 < 1 / 2^(k + 1) < 1$, la somme de cette série géométrique vaut
    $ bb(P)(B_k) = (1 / 2^(k + 1)) / (1 - 1 / 2^(k + 1)) = 1 / (2^(k + 1) - 1). $
  ]

  #question[
    Sachant que les $k$ premiers tirages ont donné une boule blanche, quelle est la probabilité d'avoir choisi l'urne $U_1$ ? Déterminer la limite de cette probabilité lorsque $k ⟶ +∞$ et l'interpréter.
  ][
    Comme $bb(P)(B_k) = 1 / (2^(k + 1) - 1) > 0$, la formule de Bayes donne
    $
      bb(P)_(B_k) (C_1) = (bb(P)(C_1) bb(P)_(C_1) (B_k)) / (bb(P)(B_k)) = (1 / 2 · 1 / 2^k) / (1 / (2^(k + 1) - 1)) = (2^(k + 1) - 1) / 2^(k + 1) = 1 - 1 / 2^(k + 1).
    $
    Lorsque $k ⟶ +∞$, cette probabilité tend vers $1$. C'est cohérent : $U_1$ est l'urne qui contient la plus grande proportion de boules blanches ($1 / 2$, contre au plus $1 / 4$ pour les autres), donc observer une longue série de boules blanches rend le choix initial de $U_1$ de plus en plus probable.
  ]

  #question[
    Calculer la probabilité de l'événement $B$ : « tous les tirages donnent une boule blanche ».
  ][
    On a $B = inter.big_(k = 1)^(+∞) B_k$. De plus, pour tout $k ∈ NN^*$, $B_(k + 1) ⊂ B_k$, donc la suite d'événements $(B_k)_(k ≥ 1)$ est décroissante pour l'inclusion. Par le théorème de continuité décroissante,
    $ bb(P)(B) = lim_(k → +∞) bb(P)(B_k) = lim_(k → +∞) 1 / (2^(k + 1) - 1) = 0. $
    L'événement $B$ est donc négligeable.
  ]
]
