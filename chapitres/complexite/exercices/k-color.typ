#import "/load.typ": cetz, double-implication, exercice, question
#import "/chapitres/complexite/problemes.typ": COLOR, COLOR1, COLOR2, COLOR3, SAT3, k-COLOR, k-color

#let gadget-ou(v1, v2, a, b, s, longueur: 7.5mm) = cetz.canvas(length: longueur, {
  import cetz.draw: circle, content, line
  let sommets = (
    ((0, 0.9), v1),
    ((0, -0.9), v2),
    ((1.9, 0.9), a),
    ((1.9, -0.9), b),
    ((3.6, 0), s),
  )
  let pos(i) = sommets.at(i).first()
  for (i, j) in ((0, 2), (1, 3), (2, 3), (2, 4), (3, 4)) {
    line(pos(i), pos(j), stroke: 0.7pt)
  }
  for (p, etiquette) in sommets {
    circle(p, radius: 0.38, stroke: 0.7pt, fill: white)
    content(p, etiquette)
  }
})

#let gadget-clause(longueur: 7.5mm) = cetz.canvas(length: longueur, {
  import cetz.draw: circle, content, line
  let sommets = (
    ((0, 1.4), $ℓ_1$, white),
    ((0, -0.2), $ℓ_2$, white),
    ((1.8, 1.4), [], white),
    ((1.8, -0.2), [], white),
    ((3.4, 0.6), $s_1$, white),
    ((3.4, -1.2), $ℓ_3$, white),
    ((5.2, 0.6), [], white),
    ((5.2, -1.2), [], white),
    ((6.8, -0.3), $s_2$, white),
    ((8.4, 0.5), $B$, luma(92%)),
    ((8.4, -1.1), $F$, luma(92%)),
  )
  let pos(i) = sommets.at(i).first()
  for (i, j) in (
    (0, 2),
    (1, 3),
    (2, 3),
    (2, 4),
    (3, 4),
    (4, 6),
    (5, 7),
    (6, 7),
    (6, 8),
    (7, 8),
    (8, 9),
    (8, 10),
  ) {
    line(pos(i), pos(j), stroke: 0.7pt)
  }
  for (p, etiquette, fond) in sommets {
    circle(p, radius: 0.38, stroke: 0.7pt, fill: fond)
    content(p, etiquette)
  }
})

#let ex = exercice(
  meta: (
    titre: "Coloration de graphes (k-COLOR)",
    chapitres: ("decidabilite-et-classes-de-complexite", "graphes"),
    competences: ("taille-instance-classe-p", "certificat-classe-np", "reduction-polynomiale", "np-completude"),
    algorithmes: ("parcours-en-largeur",),
    structures: ("graphe",),
    niveaux: ("MPI",),
    difficulte: 3,
    duree: (0, 35),
    mots-cles: ("coloration", "k-COLOR", "3-COLOR", "biparti", "3-SAT", "NP-complet", "gadget"),
  ),
)[
  Soient $G = (S, A)$ un graphe non orienté et $k ∈ NN^*$. On appelle _$k$-coloration_ de $G$ une fonction $c : S ⟶ ⟦1, k⟧$ telle que $c(u) ≠ c(v)$ pour toute arête ${u, v} ∈ A$. On dit que $G$ est _$k$-coloriable_ s'il admet une $k$-coloration.

  Pour $k ∈ NN^*$ fixé, on étudie le problème de décision suivant :
  #k-color() <pb-k-color>

  #question(label: <q-color-p>)[
    Montrer que #COLOR1 et #COLOR2 appartiennent à P.
  ][
    Un graphe est $1$-coloriable si et seulement s'il ne possède aucune arête ($A = ∅$). On décide donc #COLOR1 en temps $cal(O)(|S| + |A|)$ en vérifiant si la liste d'arêtes est vide.

    Un graphe est $2$-coloriable si et seulement s'il est biparti. Pour décider #COLOR2, on parcourt chaque composante connexe de $G$ par un parcours en largeur depuis un sommet de départ colorié en $1$, en attribuant à chaque sommet découvert la couleur opposée ($3 - c(u)$) à celle de son parent $u$, et en vérifiant pour chaque arête rencontrée que ses deux extrémités portent des couleurs distinctes.

    Si ce parcours réussit sans conflit sur toutes les composantes connexes, la fonction obtenue est bien une $2$-coloration de $G$. Réciproquement, dans toute $2$-coloration d'une composante connexe, la couleur du sommet de départ impose par récurrence sur la distance la couleur de tous les sommets de cette composante, donc aucun conflit ne peut apparaître si $G$ est $2$-coloriable. La complexité est $cal(O)(|S| + |A|)$, donc $COLOR2 ∈ "P"$.
  ]

  #question(label: <q-color-np>)[
    Montrer que @pb-k-color appartient à NP pour tout $k ∈ NN^*$.
  ][
    Pour tout $k ∈ NN^*$ fixé, on choisit comme certificat d'un graphe $G = (S, A)$ une coloration $c : S ⟶ ⟦1, k⟧$, codée sous forme d'un tableau de $|S|$ entiers dans $⟦1, k⟧$. Sa taille est $cal(O)(|S|)$, donc polynomiale en la taille de $G$. Le vérificateur contrôle que chaque sommet reçoit une couleur dans $⟦1, k⟧$ et que $c(u) ≠ c(v)$ pour toute arête ${u, v} ∈ A$, en temps $cal(O)(|S| + |A|)$. Ainsi $#[@pb-k-color] ∈ "NP"$.
  ]

  #question(label: <q-color-3sat>)[
    Montrer que $COLOR3 ≤_p SAT3$.
  ][
    Soit $G = (S, A)$ une instance de #COLOR3. On introduit $3 |S|$ variables booléennes $x_(u, i)$ pour $u ∈ S$ et $i ∈ {1, 2, 3}$, où $x_(u, i)$ signifie que le sommet $u$ reçoit la couleur $i$. On construit la formule $φ_G$ de #SAT3 formée de la conjonction des clauses suivantes :
    - pour chaque $u ∈ S$, la clause $(x_(u, 1) ∨ x_(u, 2) ∨ x_(u, 3))$ imposant qu'au moins une couleur soit attribuée à $u$
    - pour chaque $u ∈ S$ et chaque paire $1 ≤ i < j ≤ 3$, la clause $(¬ x_(u, i) ∨ ¬ x_(u, j))$ interdisant d'attribuer deux couleurs distinctes à $u$
    - pour chaque arête ${u, v} ∈ A$ et chaque $i ∈ {1, 2, 3}$, la clause $(¬ x_(u, i) ∨ ¬ x_(v, i))$ interdisant à deux sommets adjacents de partager la couleur $i$

    La formule $φ_G$ comporte $3 |S|$ variables et $4 |S| + 3 |A|$ clauses d'au plus $3$ littéraux, et se construit en temps polynomial en $|S| + |A|$.
    #double-implication[
      Si $c : S ⟶ {1, 2, 3}$ est une $3$-coloration de $G$, la valuation $v$ définie par $v(x_(u, i)) = ⊤ <==> c(u) = i$ rend exactement une variable vraie par sommet et jamais deux variables $x_(u, i), x_(v, i)$ vraies pour une arête ${u, v} ∈ A$. Elle satisfait donc $φ_G$.
    ][
      Réciproquement, si une valuation $v$ satisfait $φ_G$, les clauses de sommet assurent que pour chaque $u ∈ S$ il existe un unique $i ∈ {1, 2, 3}$ tel que $v(x_(u, i)) = ⊤$. En posant $c(u) = i$, les clauses d'arête garantissent $c(u) ≠ c(v)$ pour toute arête ${u, v} ∈ A$. Donc $G$ est $3$-coloriable.
    ]
    Ainsi $COLOR3 ≤_p SAT3$.
  ]

  On cherche maintenant à réduire polynomialement #SAT3 à #COLOR3. Soit $φ$ une formule de #SAT3 sur les variables $x_1, …, x_n$. On amorce la construction d'un graphe $G$ en créant :
  - trois sommets $V, F, B$ reliés deux à deux
  - pour chaque variable $x_i$ ($i ∈ ⟦1, n⟧$), deux sommets notés $x_i$ et $¬ x_i$

  Dans toute $3$-coloration de $G$, les sommets $V, F, B$ ont trois couleurs distinctes. Par convention, on dit qu'un sommet a « couleur $V$ » (resp. $F$, $B$) s'il a la même couleur que le sommet $V$ (resp. $F$, $B$).

  #question(label: <q-color-litteraux>)[
    Expliquer quelles arêtes ajouter à $G$ pour que, dans toute $3$-coloration de $G$, chaque sommet $x_i$ porte la couleur $V$ ou $F$ et que $¬ x_i$ porte l'autre couleur parmi $V$ et $F$.
  ][
    Pour chaque $i ∈ ⟦1, n⟧$, on relie les sommets $x_i$, $¬ x_i$ et $B$ deux à deux (arêtes ${x_i, ¬ x_i}$, ${x_i, B}$ et ${¬ x_i, B}$). Comme $x_i$ et $¬ x_i$ sont voisins de $B$, ils ne peuvent recevoir que la couleur $V$ ou $F$. Comme ils sont de plus reliés entre eux, l'un porte la couleur $V$ et l'autre la couleur $F$.
  ]

  On considère le sous-graphe (_gadget_) ci-dessous, que l'on insérera dans $G$ en raccordant ses deux entrées $v_1$ et $v_2$ à des sommets de $G$ :
  #align(center, gadget-ou($v_1$, $v_2$, $a$, $b$, $s$))

  On suppose que $v_1$ et $v_2$ reçoivent chacun la couleur $V$ ou $F$.

  #question(label: <q-color-gadget-f>)[
    Montrer que si $v_1$ et $v_2$ ont tous deux la couleur $F$ alors la couleur de $s$ est imposée, et la préciser en vérifiant qu'une $3$-coloration du gadget existe.
  ][
    Si $v_1$ et $v_2$ ont tous deux la couleur $F$ alors leurs voisins respectifs $a$ et $b$ doivent recevoir chacun une couleur dans ${V, B}$. Comme $a$ et $b$ sont adjacents, leurs couleurs sont distinctes, donc ${c(a), c(b)} = {V, B}$. Le sommet $s$, voisin de $a$ et de $b$, doit donc recevoir la couleur $F$. Réciproquement, le choix $(a, b, s) = (V, B, F)$ fournit bien une $3$-coloration valide du gadget.
  ]

  #question(label: <q-color-gadget-v>)[
    Montrer que si $v_1$ ou $v_2$ a la couleur $V$ alors il existe une $3$-coloration du gadget dans laquelle $s$ a la couleur $V$.
  ][
    Si $v_1$ et $v_2$ ont tous deux la couleur $V$, ou si l'un a la couleur $V$ et l'autre la couleur $F$ (le cas symétrique s'obtenant en échangeant les couleurs de $a$ et $b$), les $3$-colorations suivantes donnent la couleur $V$ au sommet $s$ :
    #align(center, grid(
      columns: (auto, auto),
      column-gutter: 2.5em,
      gadget-ou($V$, $V$, $B$, $F$, $V$, longueur: 7mm), gadget-ou($V$, $F$, $F$, $B$, $V$, longueur: 7mm),
    ))
  ]

  #question(label: <q-color-gadget-op>)[
    Quelle opération logique ce gadget simule-t-il ?
  ][
    Ce gadget simule la disjonction logique $v_1 ∨ v_2$ : la sortie $s$ peut prendre la couleur $V$ si et seulement si au moins l'une des entrées $v_1, v_2$ a la couleur $V$ (sinon $s$ est forcé à $F$).
  ]

  #question(label: <q-color-clause>)[
    Expliquer comment combiner des copies de ce gadget pour coder une clause $ℓ_1 ∨ ℓ_2 ∨ ℓ_3$ de $φ$ et imposer qu'elle soit satisfaite dans toute $3$-coloration de $G$.
  ][
    Comme $ℓ_1 ∨ ℓ_2 ∨ ℓ_3 ≡ (ℓ_1 ∨ ℓ_2) ∨ ℓ_3$, on relie un premier gadget aux sommets littéraux $ℓ_1$ et $ℓ_2$ (de sortie intermédiaire $s_1$), puis un second gadget aux entrées $s_1$ et $ℓ_3$ (de sortie finale $s_2$). On ajoute enfin les arêtes ${s_2, B}$ et ${s_2, F}$, ce qui impose à $s_2$ de recevoir la couleur $V$ dans toute $3$-coloration de $G$ :
    #align(center, gadget-clause())
  ]

  #question(label: <q-3color-npc>)[
    En déduire que #COLOR3 est NP-complet.
  ][
    D'après la @q-color-np, $COLOR3 ∈ "NP"$. Comme #SAT3 est NP-complet, il suffit de vérifier que la construction précédente réalise une réduction polynomiale $SAT3 ≤_p COLOR3$.

    Soit $φ = C_1 ∧ … ∧ C_p$ une formule de #SAT3 sur les variables $x_1, …, x_n$. Si $φ$ contient une clause vide (de taille $0$), $φ$ est insatisfiable et l'on renvoie une instance négative fixe de #COLOR3, par exemple le graphe complet $K_4$. Sinon, chaque clause $C_j$ contient $1$, $2$ ou $3$ littéraux :
    - pour une clause unitaire $(ℓ_1)$, on relie directement $ℓ_1$ à $B$ et $F$ (ce qui impose $c(ℓ_1) = V$)
    - pour une clause binaire $(ℓ_1 ∨ ℓ_2)$, on utilise un seul gadget d'entrées $ℓ_1, ℓ_2$ et on relie sa sortie $s$ à $B$ et $F$
    - pour une clause ternaire $(ℓ_1 ∨ ℓ_2 ∨ ℓ_3)$, on utilise la construction de la @q-color-clause

    Le graphe $G$ ainsi construit possède au plus $3 + 2 n + 6 p$ sommets et au plus $3 + 3 n + 12 p$ arêtes, et se construit en temps polynomial en la taille de $φ$.
    #double-implication[
      Si une valuation $v$ satisfait $φ$, on colorie $V, F, B$ par trois couleurs distinctes et chaque sommet littéral $ℓ$ avec $V$ si $v(ℓ) = ⊤$ et $F$ sinon, ce qui respecte les triangles des variables (@q-color-litteraux). Chaque clause $C_j$ possède au moins un littéral évalué à $⊤$.
      - Si $C_j$ est de taille $1$ ou $2$, son unique littéral ou sa sortie reçoit la couleur $V$ d'après la @q-color-gadget-v.
      - Si $C_j = (ℓ_1 ∨ ℓ_2 ∨ ℓ_3)$ est de taille $3$ : si $ℓ_1$ ou $ℓ_2$ a la couleur $V$, on colorie le premier gadget avec $s_1$ de couleur $V$ puis le second avec $s_2$ de couleur $V$ (@q-color-gadget-v). Si $ℓ_1$ et $ℓ_2$ ont la couleur $F$ alors $ℓ_3$ a la couleur $V$, donc on colorie le premier gadget avec $s_1$ de couleur $F$ et le second avec $s_2$ de couleur $V$.
      Dans tous les cas, les arêtes vers $B$ et $F$ sont respectées et $G$ est $3$-coloriable.
    ][
      Réciproquement, si $G$ admet une $3$-coloration $c$, on définit une valuation $v$ en posant $v(x_i) = ⊤$ si $c(x_i) = c(V)$ et $v(x_i) = ⊥$ si $c(x_i) = c(F)$ (@q-color-litteraux). Pour tout littéral $ℓ$, $v(ℓ) = ⊤ <==> c(ℓ) = c(V)$. Dans chaque clause, la sortie finale est reliée à $B$ et $F$, donc porte la couleur $V$ : par contraposée de la @q-color-gadget-f, si une clause était entièrement coloriée en $F$, ses sorties successives seraient forcées à $F$, contradiction. Chaque clause contient donc au moins un littéral de couleur $V$, et $v$ satisfait $φ$.
    ]
    On a bien $SAT3 ≤_p COLOR3$, donc #COLOR3 est NP-complet.
  ]

  #question(label: <q-kcolor-npc>)[
    Montrer que @pb-k-color est NP-complet pour tout entier fixé $k ≥ 4$.
  ][
    Soit $k ≥ 4$ fixé. On a déjà $#[@pb-k-color] ∈ "NP"$ (@q-color-np). Comme #COLOR3 est NP-complet (@q-3color-npc), il suffit de montrer que $COLOR3 ≤_p #k-COLOR($k$)$.

    À tout graphe $G = (S, A)$, on associe le graphe $G' = (S', A')$ obtenu en ajoutant $k - 3$ nouveaux sommets $u_1, …, u_(k - 3) ∉ S$ reliés deux à deux (une clique de taille $k - 3$) et tous reliés à chaque sommet de $S$. Comme $k$ est fixé, cette construction ajoute $k - 3$ sommets et $binom(k - 3, 2) + (k - 3) |S|$ arêtes, et s'effectue donc en temps polynomial en la taille de $G$.
    #double-implication[
      Si $c : S ⟶ {1, 2, 3}$ est une $3$-coloration de $G$, on la prolonge en une $k$-coloration $c' : S' ⟶ ⟦1, k⟧$ de $G'$ en posant $c'(u_j) = 3 + j$ pour tout $j ∈ ⟦1, k - 3⟧$.
    ][
      Réciproquement, si $c' : S' ⟶ ⟦1, k⟧$ est une $k$-coloration de $G'$, les $k - 3$ sommets $u_1, …, u_(k - 3)$ étant reliés deux à deux reçoivent $k - 3$ couleurs distinctes. Comme chaque sommet de $S$ est adjacent à tous les $u_j$, la restriction de $c'$ à $S$ n'utilise que les $3$ couleurs restantes de $⟦1, k⟧ ∖ {c'(u_1), …, c'(u_(k - 3))}$. En renommant ces $3$ couleurs en $1, 2, 3$, on obtient une $3$-coloration de $G$.
    ]
    Ainsi $COLOR3 ≤_p #k-COLOR($k$)$, donc @pb-k-color est NP-complet.
  ]

  #question(label: <q-color-npc>)[
    On note #COLOR le problème de décision où l'entier $k ∈ NN^*$ (codé en binaire) fait partie de l'instance avec $G = (S, A)$. Montrer que #COLOR est NP-complet.
  ][
    Montrons l'appartenance de #COLOR à NP. Étant donnée une instance $(G, k)$ avec $G = (S, A)$ et $k ∈ NN^*$ :
    - si $k ≥ |S|$, le graphe $G$ est toujours $k$-coloriable (en attribuant une couleur distincte à chaque sommet), donc le vérificateur accepte directement avec un certificat vide
    - si $k < |S|$, une $k$-coloration $c : S ⟶ ⟦1, k⟧$ se code sur $cal(O)(|S| log |S|)$ bits (car $k < |S|$), soit une taille polynomiale en la taille de $(G, k)$, et sa validité se vérifie en temps $cal(O)(|S| + |A|)$ en contrôlant que $1 ≤ c(u) ≤ k$ et que $c(u) ≠ c(v)$ pour chaque arête ${u, v} ∈ A$

    Enfin, la fonction $G ⟼ (G, 3)$ calcule en temps linéaire une réduction $COLOR3 ≤_p COLOR$. Comme #COLOR3 est NP-complet, #COLOR est NP-difficile, donc NP-complet.
  ]
]
