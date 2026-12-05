#import "/load.typ": exercice, question, sep

#let ex = exercice(
  meta: (
    titre: "Activation de processus",
    chapitres: ("decidabilite-et-classes-de-complexite", "graphes"),
    difficulte: 2,
    niveaux: ("MPI",),
    concours: (nom: "CCINP", annee: 2023, filiere: "MPI", oral: true),
  ),
)[
  Soit un système temps réel à $n$ processus asynchrones $i ∈ ⟦1, n⟧$ et $m$ ressources $r_j$ ($j ∈ ⟦1, m⟧$).
  Quand un processus $i$ est actif, il bloque un certain nombre de ressources listées dans un ensemble $P_i$, et une ressource ne peut être utilisée que par un seul processus à la fois.
  On cherche à activer simultanément le plus de processus possible.

  Le problème de décision `ACTIVATION` correspondant ajoute un entier $k$ aux entrées et cherche à répondre à la question : « Est-il possible d'activer au moins $k$ processus en même temps ? »

  #question(
    jury: [On attend du candidat une réponse en oui / non avec une précision de quels processus activer dans le cas où la réponse est oui et une très rapide justification dans le cas où la réponse est non. Une réponse orale suffit.],
  )[
    Soient $n = 4$ et $m = 5$.
    On suppose que $P_1 = {r_1, r_2}$, $P_2 = {r_1, r_3}$, $P_3 = {r_2, r_4, r_5}$ et $P_4 = {r_1, r_2, r_4}$.
    Est-il possible d'activer $2$ processus en même temps ?
    Même question avec $3$ processus.
  ][
    - Pour $2$ processus : *oui*, on peut activer simultanément les processus $2$ et $3$, car $P_2 ∩ P_3 = {r_1, r_3} ∩ {r_2, r_4, r_5} = ∅$.
    - Pour $3$ processus : *non*. Les processus $1$, $2$ et $4$ utilisent tous la ressource $r_1$, donc au plus un processus parmi ${1, 2, 4}$ peut être actif. En ajoutant éventuellement le processus $3$, on peut activer au plus $2$ processus en même temps.
  ]

  #question(
    jury: [De multiples réponses sont possibles sur cette question et sont acceptées du moment qu'elles sont clairement décrites et correctement analysées. On n'attend pas une complexité optimale.],
  )[
    Dans le cas où chaque processus n'utilise qu'une seule ressource, proposer un algorithme résolvant le problème `ACTIVATION`.
    Évaluer la complexité de votre algorithme.
  ][
    Lorsque chaque ensemble $P_i$ est un singleton ${r_(j_i)}$, deux processus entrent en conflit si et seulement s'ils utilisent la même ressource.
    On peut donc activer au plus un processus par ressource distincte utilisée, et le nombre maximal de processus activables simultanément est égal au nombre de ressources distinctes apparaissant dans $P_1, …, P_n$.

    On parcourt les $n$ processus en maintenant un tableau booléen `utilisee` de taille $m$ initialisé à `Faux` ainsi qu'un compteur `nb` initialisé à $0$ :
    - pour chaque $i ∈ ⟦1, n⟧$, on note $r_j$ l'unique ressource de $P_i$
    - si `utilisee[j]` vaut `Faux`, on le passe à `Vrai` et on incrémente `nb`
    - à la fin, on renvoie `Vrai` si `nb >= k` et `Faux` sinon

    L'initialisation du tableau coûte $cal(O)(m)$ et la boucle sur les processus coûte $cal(O)(n)$, soit une complexité temporelle totale en $cal(O)(n + m)$ (et une complexité spatiale auxiliaire en $cal(O)(m)$).
  ]

  On souhaite montrer que `ACTIVATION` est NP-complet.

  #question(
    jury: [Une courte phrase décrivant la nature d'un tel certificat et indiquant sa polynomialité en la taille de l'entrée suffit à obtenir tous les points.],
    label: <q-activation-certificat>,
  )[
    Donner un certificat pour ce problème.
  ][
    Un certificat pour une instance positive est un sous-ensemble $c ⊆ ⟦1, n⟧$ d'indices de processus à activer simultanément (par exemple représenté par un tableau ou une liste d'entiers de taille au plus $n$).
    Sa taille est polynomiale en la taille de l'entrée ($cal(O)(n log n)$ bits).
  ]

  #question(
    jury: [On attend un algorithme utilisant à bon escient les primitives proposées par le sujet.],
    label: <q-activation-verif>,
  )[
    Écrire en pseudocode un algorithme de vérification polynomial.
    On supposera disposer de trois primitives, toutes trois de complexité polynomiale :
    + `appartient(c, i)` qui renvoie `Vrai` si le processus $i$ est dans l'ensemble d'entiers $c$
    + `intersecte(P_i, R)` qui renvoie `Vrai` si le processus $i$ utilise une ressource incluse dans un ensemble de ressources $R$
    + `ajoute(P_i, R)` qui ajoute les ressources $P_i$ dans l'ensemble $R$ et renvoie ce nouvel ensemble
  ][
    ```
    Entrée : n, m, P_1, ..., P_n, k et un certificat c
    Sortie : Vrai si c est un ensemble d'au moins k processus compatibles, Faux sinon

    R <- ensemble vide
    nb <- 0
    pour i de 1 à n faire
      si appartient(c, i) alors
        si intersecte(P_i, R) alors
          renvoyer Faux
        R <- ajoute(P_i, R)
        nb <- nb + 1
    renvoyer (nb >= k)
    ```

    Cet algorithme vérifie que les ensembles de ressources des processus présents dans $c ∩ ⟦1, n⟧$ sont deux à deux disjoints et compte exactement leur nombre `nb` (sans doublon puisque chaque $i ∈ ⟦1, n⟧$ est testé une seule fois).
    La boucle effectue $n$ itérations et appelle à chaque itération au plus une fois chacune des trois primitives polynomiales.
    Le vérificateur s'exécute donc en temps polynomial en la taille de l'entrée.
  ]

  En théorie des graphes, le problème `STABLE` pose la question de l'existence, dans un graphe non orienté $G = (S, A)$, d'un ensemble d'au moins $k$ sommets ne contenant aucune paire de sommets voisins.
  En d'autres termes, existe-t-il $S' ⊆ S$ tel que $|S'| ≥ k$ et $∀ s, p ∈ S', #sep {s, p} ∉ A$ ?

  #question(
    jury: [Le jury est attentif au fait que tous les arguments soient bien présents : description de la réduction, preuve que c'en est une et justification de son caractère polynomial pour le caractère NP-difficile, puis caractère NP pour pouvoir conclure quant à la NP-complétude.],
  )[
    En utilisant le fait que `STABLE` est NP-complet, montrer par réduction que le problème `ACTIVATION` est également NP-complet.
  ][
    *Appartenance à NP.*
    D'après les @q-activation-certificat et @q-activation-verif, `ACTIVATION` admet un certificat de taille polynomiale vérifiable en temps polynomial, donc `ACTIVATION` appartient à la classe NP.

    *NP-difficulté par réduction depuis `STABLE`.*
    Soit $(G = (S, A), k)$ une instance de `STABLE`, avec $S = {s_1, …, s_n}$ et $A = {a_1, …, a_m}$.
    On construit une instance de `ACTIVATION` comme suit :
    - on associe un processus $i ∈ ⟦1, n⟧$ à chaque sommet $s_i ∈ S$
    - on associe une ressource $r_j$ ($j ∈ ⟦1, m⟧$) à chaque arête $a_j ∈ A$
    - pour chaque $i ∈ ⟦1, n⟧$, on définit l'ensemble de ressources du processus $i$ par $P_i = {r_j mid(|) s_i "est une extrémité de l'arête" a_j}$
    - on conserve le même entier $k$

    *Correction de la réduction.*
    Pour tous indices distincts $i, l ∈ ⟦1, n⟧$, les ensembles $P_i$ et $P_l$ ont une ressource commune $r_j$ si et seulement si l'arête $a_j$ relie $s_i$ et $s_l$, c'est-à-dire si et seulement si ${s_i, s_l} ∈ A$.
    Par conséquent, un sous-ensemble $S' = {s_i mid(|) i ∈ I} ⊆ S$ de cardinal au moins $k$ est un stable de $G$ si et seulement si les ensembles $(P_i)_(i ∈ I)$ sont deux à deux disjoints et $|I| ≥ k$, c'est-à-dire si et seulement si les processus d'indices dans $I$ peuvent être activés simultanément.
    Ainsi $(G, k)$ est une instance positive de `STABLE` si et seulement si l'instance construite est positive pour `ACTIVATION`.

    *Complexité de la réduction.*
    La construction parcourt les sommets et les arêtes de $G$ pour former les ensembles $P_i$ : chaque arête est ajoutée dans exactement deux ensembles $P_i$, ce qui s'effectue en temps $cal(O)(|S| + |A|)$, donc en temps polynomial en la taille de l'instance de départ.

    Comme `STABLE` est NP-complet, `ACTIVATION` est NP-difficile.
    Étant aussi dans NP, le problème `ACTIVATION` est NP-complet.
  ]
]
