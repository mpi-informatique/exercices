#import "/load.typ": automate, exercice, question
#import automate: LA

#let ex = exercice(
  meta: (
    titre: "Taille discriminante",
    chapitres: ("automates-finis", "langages-reguliers"),
    algorithmes: ("parcours-en-largeur", "determinisation"),
    structures: ("graphe", "file"),
    difficulte: 3,
    niveaux: ("MPI",),
  ),
)[
  Les automates sont sans transitions $ε$.

  #question[Soit $A$ un automate. Décrire un algorithme pour déterminer la plus petite taille d'un mot reconnu par $A$ et préciser sa complexité.][
    Effectuer un parcours en largeur depuis tous les états initiaux, à distance $0$.
    La première distance d'un état final est la taille cherchée ; si aucun n'est atteint, le langage est vide.
    Avec des listes d'adjacence, chaque état et chaque transition sont traités au plus une fois :
    temps $cal(O)(n+p)$ pour $n$ états et $p$ transitions, espace auxiliaire $cal(O)(n)$.
  ]

  #question(label: <q-vide>)[Soit $A$ un automate à $n$ états et de langage $LA$.
    Montrer que $LA=∅$ si et seulement si $LA$ ne contient aucun mot de taille strictement inférieure à $n$.][
    $==>$ : immédiat.

    $⇐$ : supposons $LA≠∅$ et choisissons un mot accepté $m$ de taille minimale.
    Si $abs(m)≥n$, son chemin acceptant passe par au moins $n+1$ occurrences d'états.
    Deux sont égales par le principe des tiroirs. Supprimer le cycle entre elles donne un chemin acceptant de longueur strictement plus petite, contradiction.
    Ainsi $abs(m)<n$. Si $n=0$, il n'existe aucun chemin acceptant et le résultat reste valable.
  ]

  #question(label: <q-adc-diff>)[
    Soient $A_1=(Σ,Q_1,i_1,F_1,δ_1)$ et $A_2=(Σ,Q_2,i_2,F_2,δ_2)$ deux ADC à $n_1$ et $n_2$ états, de langages $L_1≠L_2$.
    Notons $l(L_1,L_2)$ la plus petite taille d'un mot appartenant à l'un des deux langages mais pas à l'autre.
    Montrer que $l(L_1,L_2)<n_1 n_2$.
  ][
    Le produit d'états $Q_1×Q_2$, initial $(i_1,i_2)$, de transition $δ((q_1,q_2),a)=(δ_1(q_1,a),δ_2(q_2,a))$ et de finaux $(F_1×(Q_2∖F_2))∪((Q_1∖F_1)×F_2)$ reconnaît $L_1 △ L_2$.
    Ce langage est non vide et le produit possède $n_1 n_2$ états.
    La @q-vide donne un mot distinguant de taille strictement inférieure à $n_1 n_2$.
  ]

  On dit qu'un automate $A$ sur un alphabet $Σ$ est _universel_ si $LA = Σ^*$.

  #question(label: <q-univ-adc>)[
    Soit $A$ un ADC à $n$ états sur $Σ$. Montrer que $A$ est universel si et seulement si $LA$ contient tous les mots de taille strictement inférieure à $n$.
  ][
    L'automate complémentaire $overline(A) = (Σ, Q, i, Q ∖ F, δ)$ possède $n$ états et reconnaît $Σ^* ∖ LA$.
    Or $LA = Σ^*$ équivaut à $Σ^* ∖ LA = ∅$. D'après la @q-vide appliquée à $overline(A)$, cela équivaut au fait que $Σ^* ∖ LA$ ne contient aucun mot de taille strictement inférieure à $n$, c'est-à-dire que $LA$ contient tous les mots de taille strictement inférieure à $n$.

    _Autre preuve._ On applique la @q-adc-diff à $A$ et à un ADC à $1$ état reconnaissant $Σ^*$.
  ]

  #question(label: <q-univ-afn>)[
    Soit $A$ un automate (non déterministe) à $n$ états sur $Σ$. Montrer que $A$ est universel si et seulement si $LA$ contient tous les mots de taille strictement inférieure à $2^n$.
  ][
    L'automate des parties $PP(A)$ est un ADC équivalent à $A$ possédant $2^n$ états. En appliquant la @q-univ-adc à $PP(A)$, on obtient que $LA = cal(L)(PP(A)) = Σ^*$ si et seulement si $LA$ contient tous les mots de taille strictement inférieure à $2^n$.
  ]

  #question(label: <q-univ-superpoly>)[
    On souhaite montrer qu'il n'existe aucune borne polynomiale en $n$ pour l'universalité d'un automate non déterministe.
    + Soient $p_1, …, p_r ≥ 2$ des entiers deux à deux premiers entre eux. Construire sur $Σ = {a}$ un automate $A$ à $n = p_1 + … + p_r$ états dont le plus court mot hors de $LA$ est de taille $p_1 … p_r - 1$.

      _Indication._ Réunir $r$ cycles disjoints de longueurs $p_1, …, p_r$.
    + En déduire que, pour tout polynôme $P$, il existe un automate non universel $A$ à $n$ états tel que tout mot hors de $LA$ soit de taille strictement supérieure à $P(n)$.

      _Indication._ Pour un entier $r ≥ 2$ fixé, considérer les entiers $p_k = 1 + k · t · r!$ pour $k ∈ ⟦1, r⟧$ et $t ≥ 1$.
  ][
    + Pour chaque $k ∈ ⟦1, r⟧$, on définit l'automate $C_k$ sur $Σ = {a}$ formé d'un cycle de longueur $p_k$ :
      - états $Q_k = {(k, j) mid(|) j ∈ ⟦0, p_k - 1⟧}$
      - état initial $(k, 0)$
      - transitions $((k, j), a, (k, (j + 1) mod p_k))$ pour tout $j ∈ ⟦0, p_k - 1⟧$
      - états finaux $F_k = Q_k ∖ {(k, p_k - 1)}$

      Un mot $a^ℓ$ mène de $(k, 0)$ à $(k, ℓ mod p_k)$ dans $C_k$, donc $a^ℓ ∉ cal(L)(C_k)$ si et seulement si $ℓ ≡ p_k - 1 thick [p_k]$, c'est-à-dire $p_k ∣ (ℓ + 1)$.

      On prend pour $A$ l'union disjointe des $C_k$ ($k ∈ ⟦1, r⟧$). Cet automate possède $n = sum_(k = 1)^r p_k$ états et reconnaît $LA = union.big_(k = 1)^r cal(L)(C_k)$. Ainsi, pour tout $ℓ ∈ ℕ$ :
      $ a^ℓ ∉ LA <==> ∀ k ∈ ⟦1, r⟧, thick p_k ∣ (ℓ + 1). $
      Comme $p_1, …, p_r$ sont deux à deux premiers entre eux, $ℓ + 1$ est multiple de chacun des $p_k$ si et seulement s'il est multiple de leur produit $M = product_(k = 1)^r p_k$. Puisque $ℓ + 1 ≥ 1$, le plus petit entier $ℓ ∈ ℕ$ vérifiant $M ∣ (ℓ + 1)$ est $ℓ = M - 1 = p_1 … p_r - 1$. Le plus court mot hors de $LA$ est donc $a^(p_1 … p_r - 1)$.

    + Soit $P$ un polynôme de degré $d$ (on convient $d = 0$ si $P$ est nul) et posons $r = d + 2 ≥ 2$. Pour tout entier $t ≥ 1$, on pose $N = t · r!$ et $p_k = 1 + k N$ pour $k ∈ ⟦1, r⟧$.

      Vérifions que $p_1, …, p_r$ sont deux à deux premiers entre eux. Soit $q$ un nombre premier divisant $p_i$ et $p_j$ avec $1 ≤ i < j ≤ r$. Alors $q$ divise $p_j - p_i = (j - i) N$. Or $1 ≤ j - i ≤ r - 1$, donc $(j - i) ∣ r! ∣ N$. Ainsi $q ∣ N^2$, d'où $q ∣ N$ puisque $q$ est premier. Mais alors $q$ divise $p_i - i N = 1$, ce qui est absurde.

      L'automate $A$ construit à la question précédente possède
      $ n = sum_(k = 1)^r (1 + k N) = r + (r (r + 1)) / 2 N ≤ r^2 N $
      car $r ≤ r (r - 1) N / 2$ (puisque $r ≥ 2$ et $N ≥ r! ≥ 2$). Le plus court mot hors de $LA$ a pour taille
      $ ℓ = product_(k = 1)^r (1 + k N) - 1 > r! N^r ≥ N^r ≥ (n / r^2)^r = n^(d + 2) / r^(2 r). $
      Comme $n ≥ N = t · r!$ tend vers $+∞$ lorsque $t → +∞$ et que $r = d + 2 > deg(P)$, on a $ℓ > P(n)$ pour $t$ assez grand.

      _Remarque._ En choisissant les $r$ premiers nombres premiers, la taille du plus court mot manquant croît en $e^(Ω(sqrt(n ln n)))$. Sur un alphabet à au moins deux lettres, on peut même atteindre une croissance exponentielle $2^(Ω(n))$ (en encodant un compteur binaire).
  ]
]
