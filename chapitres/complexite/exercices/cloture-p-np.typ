#import "/load.typ": exercice, liste-cours, question

#let ex = exercice(
  meta: (
    titre: "Propriétés de clôture des classes P et NP",
    chapitres: ("decidabilite-et-classes-de-complexite",),
    competences: ("taille-instance-classe-p", "certificat-classe-np"),
    algorithmes: ("programmation-dynamique",),
    difficulte: 2,
    niveaux: ("MPI",),
    duree: (0, 25),
    mots-cles: ("clôture", "P", "NP", "co-NP", "étoile de Kleene"),
  ),
)[
  On identifie un langage $Π ⊆ Σ^*$ sur un alphabet fini $Σ$ au problème de décision dont les instances sont les mots $m ∈ Σ^*$ (de taille $|m|$) et la question est « $m ∈ Π$ ? ».
  Pour chacune des affirmations ci-dessous, la démontrer, la réfuter ou indiquer qu'il s'agit d'un problème ouvert.

  #question(label: <q-cloture-p>)[
    Stabilité de la classe P :
    #liste-cours(
      [Si $Π_1, Π_2 ∈ "P"$ alors $Π_1 ∪ Π_2 ∈ "P"$.],
      [Si $Π_1, Π_2 ∈ "P"$ alors $Π_1 ∩ Π_2 ∈ "P"$.],
      [Si $Π_1, Π_2 ∈ "P"$ alors $Π_1 Π_2 ∈ "P"$.],
      [Si $Π ∈ "P"$ alors $overline(Π) ∈ "P"$.],
      [Si $Π ∈ "P"$ alors $Π^* ∈ "P"$.],
    )
  ][
    Soient $A_1$ et $A_2$ des algorithmes décidant respectivement $Π_1$ et $Π_2$ en temps polynomial, borné par des polynômes croissants $p_1$ et $p_2$ (et $A$, $p$ pour $Π$). On note $n = |m|$ la taille du mot $m$ en entrée.

    + *Vrai.* On exécute $A_1 (m)$ puis $A_2 (m)$, et on renvoie `true` si et seulement si au moins l'un des deux renvoie `true`. La complexité est $cal(O)(p_1 (n) + p_2 (n))$, polynomiale en $n$.

    + *Vrai.* De même, on exécute $A_1 (m)$ puis $A_2 (m)$, et on renvoie `true` si et seulement si les deux renvoient `true`. La complexité est $cal(O)(p_1 (n) + p_2 (n))$, polynomiale en $n$.

    + *Vrai.* Un mot $m$ appartient à $Π_1 Π_2$ si et seulement s'il existe $i ∈ ⟦0, n⟧$ tel que $m = u v$ avec $|u| = i$, $u ∈ Π_1$ et $v ∈ Π_2$. Pour chaque $i ∈ ⟦0, n⟧$, on extrait le préfixe $u$ de taille $i$ et le suffixe $v$ de taille $n - i$, puis on teste $A_1 (u)$ et $A_2 (v)$. On renvoie `true` dès qu'un indice $i$ convient, et `false` sinon. Chacune des $n + 1$ itérations coûte $cal(O)(n + p_1 (n) + p_2 (n))$, d'où un temps total polynomial en $n$.

    + *Vrai.* On exécute $A(m)$ et on renvoie la négation de son résultat. La complexité reste $cal(O)(p(n))$.

    + *Vrai.* On procède par programmation dynamique. Pour tout $i ∈ ⟦0, n⟧$, on note $T[i]$ le booléen indiquant si le préfixe $m[0..i - 1]$ de taille $i$ appartient à $Π^*$. On a $T[0] = sans("true")$ (car $ε ∈ Π^*$) et, pour tout $i ∈ ⟦1, n⟧$ :
      $ T[i] <==> ∃ j ∈ ⟦0, i - 1⟧, thick T[j] ∧ (m[j..i - 1] ∈ Π). $
      En effet, un préfixe non vide de $m$ appartient à $Π^*$ si et seulement s'il s'écrit comme la concaténation d'un préfixe strict appartenant à $Π^*$ et d'un facteur non vide appartenant à $Π$.

      On calcule $T[0], T[1], …, T[n]$ dans l'ordre croissant, en testant $m[j..i - 1] ∈ Π$ à l'aide de $A$, puis on renvoie $T[n]$. L'algorithme effectue au plus $n (n + 1) / 2 = cal(O)(n^2)$ appels à $A$ sur des facteurs de taille au plus $n$ (extraits chacun en temps $cal(O)(n)$), soit un temps total en $cal(O)(n^2 (n + p(n)))$, polynomial en $n$.
  ]

  #question(label: <q-cloture-np>)[
    Mêmes questions pour la classe NP.
  ][
    Soient $V_1$ et $V_2$ des vérificateurs en temps polynomial pour $Π_1$ et $Π_2$, dont les certificats sont de taille bornée par des polynômes croissants $q_1$ et $q_2$, et dont les temps d'exécution sont bornés par des polynômes croissants $p_1$ et $p_2$ (et $V$, $q$, $p$ pour $Π$). On note $n = |m|$.

    + *Vrai.* Pour certifier $m ∈ Π_1 ∪ Π_2$, on utilise un certificat $(b, c)$ avec $b ∈ {0, 1}$ et $|c| ≤ max(q_1 (n), q_2 (n))$. Le vérificateur exécute $V_1 (m, c)$ si $b = 0$ et $V_2 (m, c)$ si $b = 1$. La taille du certificat et le temps de vérification sont polynomiaux en $n$, et il existe un certificat accepté si et seulement si $m ∈ Π_1$ ou $m ∈ Π_2$.

    + *Vrai.* On utilise un certificat $(c_1, c_2)$ de taille au plus $q_1 (n) + q_2 (n)$ (majoré par un polynôme en $n$). Le vérificateur exécute $V_1 (m, c_1)$ et $V_2 (m, c_2)$ et accepte si et seulement si les deux acceptent, ce qui s'effectue en temps polynomial en $n$.

    + *Vrai.* On utilise un certificat $(i, c_1, c_2)$ avec $i ∈ ⟦0, n⟧$ (codé en binaire sur $cal(O)(log(n + 1))$ bits), $|c_1| ≤ q_1 (n)$ et $|c_2| ≤ q_2 (n)$. Le vérificateur vérifie que $0 ≤ i ≤ n$, découpe $m = u v$ avec $|u| = i$, puis accepte si et seulement si $V_1 (u, c_1)$ et $V_2 (v, c_2)$ acceptent tous les deux. La taille du certificat et le temps de vérification sont polynomiaux en $n$.

    + *Problème ouvert.* Dire que pour tout $Π ∈ "NP"$ on a $overline(Π) ∈ "NP"$ équivaut exactement à l'égalité $"NP" = "co-NP"$ (où $"co-NP"$ est la classe des langages dont le complémentaire appartient à NP). Cette question est ouverte en théorie de la complexité (on conjecture $"NP" ≠ "co-NP"$).

    + *Vrai.* Si $m = ε$, un certificat vide suffit et le vérificateur accepte directement (car $ε ∈ Π^*$). Si $m ≠ ε$, on a $m ∈ Π^*$ si et seulement s'il existe une décomposition $m = u_1 ⋯ u_k$ avec $k ≥ 1$ et $u_j ∈ Π ∖ {ε}$ pour tout $j ∈ ⟦1, k⟧$ (en retirant d'éventuels facteurs vides d'une décomposition quelconque). Comme chaque $u_j$ est non vide, on a nécessairement $k ≤ n$.

      Un certificat pour $m ∈ Π^*$ (avec $m ≠ ε$) est donc constitué :
      - d'une suite d'indices de découpage $0 = i_0 < i_1 < ⋯ < i_k = n$ (avec $1 ≤ k ≤ n$), définissant les facteurs non vides $u_j = m[i_(j - 1)..i_j - 1]$
      - d'une suite de certificats $(c_1, …, c_k)$ tels que $|c_j| ≤ q(|u_j|) ≤ q(n)$ pour tout $j ∈ ⟦1, k⟧$

      La taille totale du certificat est $cal(O)(n log(n + 1) + n q(n))$, donc polynomiale en $n$. Le vérificateur contrôle que $0 = i_0 < i_1 < ⋯ < i_k = n$, extrait chaque facteur $u_j$ et vérifie que $V(u_j, c_j)$ accepte pour tout $j ∈ ⟦1, k⟧$. Le temps d'exécution est majoré par $cal(O)(n (n + p(n + q(n))))$, polynomial en $n$. Ainsi $Π^* ∈ "NP"$.
  ]
]
