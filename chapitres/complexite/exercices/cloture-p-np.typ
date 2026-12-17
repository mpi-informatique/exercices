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
  On identifie un langage $A ⊆ Σ^*$ sur un alphabet fini $Σ$ au problème de décision dont les instances sont les mots $m ∈ Σ^*$ (de taille $|m|$) et la question est « $m ∈ A$ ? ».
  Pour chacune des affirmations ci-dessous, la démontrer, la réfuter ou indiquer qu'il s'agit d'un problème ouvert.

  #question(label: <q-cloture-p>)[
    Stabilité de la classe P :
    #liste-cours(
      [Si $A, B ∈ "P"$ alors $A ∪ B ∈ "P"$.],
      [Si $A, B ∈ "P"$ alors $A ∩ B ∈ "P"$.],
      [Si $A, B ∈ "P"$ alors $A · B ∈ "P"$.],
      [Si $A ∈ "P"$ alors $overline(A) ∈ "P"$.],
      [Si $A ∈ "P"$ alors $A^* ∈ "P"$.],
    )
  ][
    Soient $cal(A)_A$ et $cal(A)_B$ des algorithmes décidant respectivement $A$ et $B$ en temps polynomial, borné par des polynômes croissants $p_A$ et $p_B$. On note $n = |m|$ la taille du mot $m$ en entrée.

    + *Vrai.* On exécute $cal(A)_(A) (m)$ puis $cal(A)_(B) (m)$, et on renvoie `true` si et seulement si au moins l'un des deux renvoie `true`. La complexité est $cal(O)(p_(A) (n) + p_(B) (n))$, polynomiale en $n$.

    + *Vrai.* De même, on exécute $cal(A)_(A) (m)$ puis $cal(A)_(B) (m)$, et on renvoie `true` si et seulement si les deux renvoient `true`. La complexité est $cal(O)(p_(A) (n) + p_(B) (n))$, polynomiale en $n$.

    + *Vrai.* Un mot $m$ appartient à $A · B$ si et seulement s'il existe $i ∈ ⟦0, n⟧$ tel que $m = u v$ avec $|u| = i$, $u ∈ A$ et $v ∈ B$. Pour chaque $i ∈ ⟦0, n⟧$, on extrait le préfixe $u$ de taille $i$ et le suffixe $v$ de taille $n - i$, puis on teste $cal(A)_(A) (u)$ et $cal(A)_(B) (v)$. On renvoie `true` dès qu'un indice $i$ convient, et `false` sinon. Chacune des $n + 1$ itérations coûte $cal(O)(n + p_(A) (n) + p_(B) (n))$, d'où un temps total polynomial en $n$.

    + *Vrai.* On exécute $cal(A)_(A) (m)$ et on renvoie la négation de son résultat. La complexité reste $cal(O)(p_(A) (n))$.

    + *Vrai.* On procède par programmation dynamique. Pour tout $i ∈ ⟦0, n⟧$, on note $T[i]$ le booléen indiquant si le préfixe $m[0..i - 1]$ de taille $i$ appartient à $A^*$. On a $T[0] = sans("true")$ (car $ε ∈ A^*$) et, pour tout $i ∈ ⟦1, n⟧$ :
      $ T[i] <==> ∃ j ∈ ⟦0, i - 1⟧, thick T[j] ∧ (m[j..i - 1] ∈ A). $
      En effet, un préfixe non vide de $m$ appartient à $A^*$ si et seulement s'il s'écrit comme la concaténation d'un préfixe strict appartenant à $A^*$ et d'un facteur non vide appartenant à $A$.

      On calcule $T[0], T[1], …, T[n]$ dans l'ordre croissant, en testant $m[j..i - 1] ∈ A$ à l'aide de $cal(A)_A$, puis on renvoie $T[n]$. L'algorithme effectue au plus $n (n + 1) / 2 = cal(O)(n^2)$ appels à $cal(A)_A$ sur des facteurs de taille au plus $n$ (extraits chacun en temps $cal(O)(n)$), soit un temps total en $cal(O)(n^2 (n + p_(A) (n)))$, polynomial en $n$.
  ]

  #question(label: <q-cloture-np>)[
    Mêmes questions pour la classe NP.
  ][
    Soient $V_A$ et $V_B$ des vérificateurs en temps polynomial pour $A$ et $B$, dont les certificats sont de taille bornée par des polynômes croissants $q_A$ et $q_B$, et dont les temps d'exécution sont bornés par des polynômes croissants $p_A$ et $p_B$. On note $n = |m|$.

    + *Vrai.* Pour certifier $m ∈ A ∪ B$, on utilise un certificat $(b, c)$ avec $b ∈ {0, 1}$ et $|c| ≤ max(q_(A) (n), q_(B) (n))$. Le vérificateur exécute $V_(A) (m, c)$ si $b = 0$ et $V_(B) (m, c)$ si $b = 1$. La taille du certificat et le temps de vérification sont polynomiaux en $n$, et il existe un certificat accepté si et seulement si $m ∈ A$ ou $m ∈ B$.

    + *Vrai.* On utilise un certificat $(c_A, c_B)$ de taille au plus $q_(A) (n) + q_(B) (n)$ (majoré par un polynôme en $n$). Le vérificateur exécute $V_(A) (m, c_A)$ et $V_(B) (m, c_B)$ et accepte si et seulement si les deux acceptent, ce qui s'effectue en temps polynomial en $n$.

    + *Vrai.* On utilise un certificat $(i, c_A, c_B)$ avec $i ∈ ⟦0, n⟧$ (codé en binaire sur $cal(O)(log(n + 1))$ bits), $|c_A| ≤ q_(A) (n)$ et $|c_B| ≤ q_(B) (n)$. Le vérificateur vérifie que $0 ≤ i ≤ n$, découpe $m = u v$ avec $|u| = i$, puis accepte si et seulement si $V_(A) (u, c_A)$ et $V_(B) (v, c_B)$ acceptent tous les deux. La taille du certificat et le temps de vérification sont polynomiaux en $n$.

    + *Problème ouvert.* Dire que pour tout $A ∈ "NP"$ on a $overline(A) ∈ "NP"$ équivaut exactement à l'égalité $"NP" = "co-NP"$ (où $"co-NP"$ est la classe des langages dont le complémentaire appartient à NP). Cette question est ouverte en théorie de la complexité (on conjecture $"NP" ≠ "co-NP"$).

    + *Vrai.* Si $m = ε$, un certificat vide suffit et le vérificateur accepte directement (car $ε ∈ A^*$). Si $m ≠ ε$, on a $m ∈ A^*$ si et seulement s'il existe une décomposition $m = u_1 ⋯ u_k$ avec $k ≥ 1$ et $u_j ∈ A ∖ {ε}$ pour tout $j ∈ ⟦1, k⟧$ (en retirant d'éventuels facteurs vides d'une décomposition quelconque). Comme chaque $u_j$ est non vide, on a nécessairement $k ≤ n$.

      Un certificat pour $m ∈ A^*$ (avec $m ≠ ε$) est donc constitué :
      - d'une suite d'indices de découpage $0 = i_0 < i_1 < ⋯ < i_k = n$ (avec $1 ≤ k ≤ n$), définissant les facteurs non vides $u_j = m[i_(j - 1)..i_j - 1]$
      - d'une suite de certificats $(c_1, …, c_k)$ tels que $|c_j| ≤ q_(A) (|u_j|) ≤ q_(A) (n)$ pour tout $j ∈ ⟦1, k⟧$

      La taille totale du certificat est $cal(O)(n log(n + 1) + n · q_(A) (n))$, donc polynomiale en $n$. Le vérificateur contrôle que $0 = i_0 < i_1 < ⋯ < i_k = n$, extrait chaque facteur $u_j$ et vérifie que $V_(A) (u_j, c_j)$ accepte pour tout $j ∈ ⟦1, k⟧$. Le temps d'exécution est majoré par $cal(O)(n (n + p_(A) (n + q_(A) (n))))$, polynomial en $n$. Ainsi $A^* ∈ "NP"$.
  ]
]
