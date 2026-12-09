#import "/load.typ": double-implication, exercice, partie, pb, question, tableau, theoremes
#import theoremes: algorithme, probleme

#let ex = exercice(
  meta: (
    titre: "Problème MAX-SAT et approximation",
    chapitres: (
      "algorithme-probabiliste",
      "algorithme-approximation",
      "decidabilite-et-classes-de-complexite",
      "logique",
    ),
    competences: (
      "valuations-modeles",
      "formes-normales",
      "taille-instance-classe-p",
      "certificat-classe-np",
      "reduction-polynomiale",
      "np-completude",
    ),
    algorithmes: ("algorithme-glouton",),
    difficulte: 3,
    niveaux: ("MPI",),
    duree: (0, 50),
  ),
)[
  Soit $φ = C_1 ∧ … ∧ C_m$ une FNC composée de $m ≥ 1$ clauses non vides sur $n ≥ 1$ variables $x_1, …, x_n$. Pour toute valuation $v : {x_1, …, x_n} ⟶ {0, 1}$, on note $S_φ (v)$ le nombre de clauses de $φ$ satisfaites par $v$ (comptées avec multiplicité) et
  $ M(φ) = max_v S_φ (v). $

  On cherche à construire une valuation maximisant $S_φ (v)$ (problème d'optimisation #pb("MAX-SAT")). Pour tout entier $k ≥ 1$ fixé, on associe le problème de décision suivant :
  #probleme([$k$-#pb("MAX-SAT")])[
    - Instance : une FNC $φ$ de clauses non vides d'au plus $k$ littéraux, et un entier $p ∈ NN$.
    - Question : a-t-on $M(φ) ≥ p$ ?
  ] <pb-k-max-sat>

  #partie("Complexité de MAX-SAT", numero: "A")[
    #question(label: <q-1-max-sat>)[
      Montrer que $1$-#pb("MAX-SAT") appartient à P.
    ][
      Chaque clause de $φ$ est réduite à un unique littéral $x_i$ ou $¬ x_i$. Pour chaque variable $x_i$, notons $a_i$ le nombre de clauses égales à $x_i$ et $b_i$ le nombre de clauses égales à $¬ x_i$. Le choix de $v(x_i) ∈ {0, 1}$ n'affecte que ces $a_i + b_i$ clauses et en satisfait $a_i$ si $v(x_i) = 1$, ou $b_i$ si $v(x_i) = 0$. Les choix sur les différentes variables étant indépendants, on obtient
      $ M(φ) = ∑_(i = 1)^n max(a_i, b_i). $
      On peut compter les $a_i$ et $b_i$ par un parcours de $φ$, calculer la somme des $max(a_i, b_i)$ et la comparer à $p$ en temps polynomial en la taille de l'instance. Donc $1$-#pb("MAX-SAT") $∈$ P.
    ]

    #question(label: <q-3-max-sat>)[
      En admettant que $3$-#pb("SAT") est NP-complet, montrer que $3$-#pb("MAX-SAT") est NP-complet.
    ][
      - *Appartenance à NP* : on prend comme certificat une valuation $v$ des variables de $φ$, encodée par un mot binaire de taille $n$ (polynomiale en la taille de l'instance). Le vérificateur évalue chaque clause de $φ$ sous $v$, compte $S_φ (v)$ et teste si $S_φ (v) ≥ p$, en temps polynomial. L'instance $(φ, p)$ est positive si et seulement s'il existe un certificat accepté, donc $3$-#pb("MAX-SAT") $∈$ NP.
      - *Réduction $3$-#pb("SAT") $≤_p$ $3$-#pb("MAX-SAT")* : à une instance $φ$ de $3$-#pb("SAT") comportant $m$ clauses non vides, on associe $ρ(φ) = (φ, m)$ (si $φ$ contient une clause vide, elle est insatisfiable et l'on renvoie une instance négative fixée, par exemple $(x_1 ∧ ¬ x_1, 2)$). La transformation $ρ$ est calculable en temps polynomial en $|φ|$. Pour une FNC de $m$ clauses non vides, $φ$ est satisfiable si et seulement s'il existe une valuation satisfaisant ses $m$ clauses, soit $M(φ) ≥ m$.

      Comme $3$-#pb("SAT") est NP-complet, $3$-#pb("MAX-SAT") l'est aussi.
    ]

    #question(label: <q-gadget>)[
      Soient $C = ℓ_1 ∨ ℓ_2 ∨ ℓ_3$ une clause sur un ensemble de variables $V$ et $y ∉ V$ une nouvelle variable. On considère la FNC $Γ_C$ formée des dix clauses suivantes (chacune d'au plus deux littéraux) :
      $ ℓ_1, quad ℓ_2, quad ℓ_3, quad y, quad ¬ ℓ_1 ∨ ¬ ℓ_2, quad ¬ ℓ_1 ∨ ¬ ℓ_3, quad ¬ ℓ_2 ∨ ¬ ℓ_3, quad ℓ_1 ∨ ¬ y, quad ℓ_2 ∨ ¬ y, quad ℓ_3 ∨ ¬ y. $
      Soit $v$ une valuation sur $V$. Montrer que :
      + aucune valuation $v'$ prolongeant $v$ à $V ∪ {y}$ ne satisfait plus de $7$ clauses de $Γ_C$
      + il existe une prolongation $v'$ de $v$ à $V ∪ {y}$ satisfaisant $7$ clauses de $Γ_C$ si et seulement si $v$ satisfait $C$
    ][
      Notons $t ∈ {0, 1, 2, 3}$ le nombre de littéraux parmi $ℓ_1, ℓ_2, ℓ_3$ évalués à $1$ par $v$ (avec multiplicité si certains littéraux coïncident). Pour toute prolongation $v'$ de $v$ à $V ∪ {y}$, comptons les clauses de $Γ_C$ satisfaites par $v'$ :
      - parmi $ℓ_1, ℓ_2, ℓ_3$, exactement $t$ clauses sont satisfaites ;
      - parmi $¬ ℓ_1 ∨ ¬ ℓ_2$, $¬ ℓ_1 ∨ ¬ ℓ_3$, $¬ ℓ_2 ∨ ¬ ℓ_3$, les clauses fausses correspondent aux paires de littéraux vrais, donc $3 - binom(t, 2)$ clauses sont satisfaites ;
      - si $v'(y) = 0$, la clause $y$ est fausse et les trois clauses $ℓ_j ∨ ¬ y$ sont vraies, soit au total $s_0 (t) = 6 + t - binom(t, 2)$ clauses satisfaites ;
      - si $v'(y) = 1$, la clause $y$ est vraie et exactement $t$ des trois clauses $ℓ_j ∨ ¬ y$ sont vraies, soit au total $s_1 (t) = 4 + 2t - binom(t, 2)$ clauses satisfaites.

      #align(center)[
        #tableau(
          columns: 5,
          [$t$], [$0$], [$1$], [$2$], [$3$],
          [$s_0 (t)$ ($v'(y) = 0$)], [$6$], [$7$], [$7$], [$6$],
          [$s_1 (t)$ ($v'(y) = 1$)], [$4$], [$6$], [$7$], [$7$],
          [$max(s_0 (t), s_1 (t))$], [$6$], [$7$], [$7$], [$7$],
        )
      ]

      + Le tableau montre que $max(s_0 (t), s_1 (t)) ≤ 7$ pour tout $t ∈ {0, 1, 2, 3}$.
      + Le maximum atteint $7$ si et seulement si $t ≥ 1$, c'est-à-dire si et seulement si $v$ satisfait $C$ (en choisissant $v'(y) = 0$ pour $t ∈ {1, 2}$ et $v'(y) = 1$ pour $t = 3$). Si $v$ ne satisfait pas $C$ ($t = 0$), toute prolongation satisfait au plus $6$ clauses.
    ]

    #question(label: <q-2-max-sat>)[
      En déduire que $2$-#pb("MAX-SAT") est NP-complet.
    ][
      L'appartenance à NP se démontre exactement comme à la @q-3-max-sat.

      Réduisons $3$-#pb("SAT") à $2$-#pb("MAX-SAT"). Soit $φ = C_1 ∧ … ∧ C_m$ une instance de $3$-#pb("SAT") sur un ensemble de variables $V$ (si $φ$ contient une clause vide, on renvoie $(x_1 ∧ ¬ x_1, 2)$). En répétant un littéral dans chaque clause de taille $1$ ou $2$ (ce qui préserve la satisfiabilité), chaque clause $C_i$ s'écrit $ℓ_(i, 1) ∨ ℓ_(i, 2) ∨ ℓ_(i, 3)$. On introduit $m$ nouvelles variables distinctes $y_1, …, y_m ∉ V$ et l'on remplace chaque clause $C_i$ par la FNC $Γ_(C_i)$ de la @q-gadget utilisant la variable auxiliaire $y_i$. On pose
      $ ψ = and.big_(i = 1)^m Γ_(C_i) quad "et" quad ρ(φ) = (ψ, 7m). $
      La formule $ψ$ contient $10m$ clauses d'au plus deux littéraux et $ρ(φ)$ se construit en temps polynomial en $|φ|$.

      #double-implication[
        Si $v$ est un modèle de $φ$ sur $V$ alors $v$ satisfait chaque $C_i$. D'après la @q-gadget, pour chaque $i ∈ ⟦1, m⟧$ il existe une valeur $v'(y_i) ∈ {0, 1}$ telle que le prolongement correspondant satisfasse $7$ clauses de $Γ_(C_i)$. Les variables $y_1, …, y_m$ étant distinctes et hors de $V$, ces choix indépendants définissent une valuation $v'$ sur $V ∪ {y_1, …, y_m}$ satisfaisant $7m$ clauses de $ψ$, d'où $M(ψ) ≥ 7m$.
      ][
        Supposons qu'il existe une valuation $v'$ sur $V ∪ {y_1, …, y_m}$ satisfaisant au moins $7m$ clauses de $ψ$, et notons $v$ sa restriction à $V$. Par la @q-gadget, $v'$ satisfait au plus $7$ clauses dans chacun des $m$ blocs $Γ_(C_i)$. Pour que la somme soit au moins $7m$, $v'$ doit satisfaire exactement $7$ clauses dans chaque bloc $Γ_(C_i)$. Toujours par la @q-gadget, $v$ satisfait chaque clause $C_i$, donc $v ⊨ φ$.
      ]

      Ainsi $2$-#pb("MAX-SAT") est NP-complet _(contrairement à $2$-#pb("SAT"), qui appartient à P)_.
    ]
  ]

  #partie("Méthode probabiliste et algorithme de Las Vegas", numero: "B")[
    Dans cette partie, on fixe un entier $k ≥ 1$ et l'on suppose que $n ≥ k$ et que chaque clause de $φ$ contient au moins $k$ littéraux portant sur des variables distinctes.

    #question(label: <q-esperance>)[
      On choisit une valuation $v$ uniformément au hasard parmi les $2^n$ valuations sur ${x_1, …, x_n}$.
      + Pour une clause contenant exactement $r$ littéraux portant sur $r$ variables distinctes, déterminer le nombre de valuations qui la satisfont, puis la probabilité qu'elle soit satisfaite par $v$.
      + En déduire que $EE(S_φ) ≥ (1 - 2^(-k)) m$, puis que $M(φ) ≥ ceil((1 - 2^(-k)) m)$.
    ][
      + Une clause portant sur $r$ variables distinctes est fausse pour une unique affectation de ces $r$ variables, les $n - r$ autres variables étant libres. Elle est donc satisfaite par $2^n - 2^(n - r) = (1 - 2^(-r)) 2^n$ valuations, soit avec probabilité $1 - 2^(-r)$.

      + On écrit $S_φ = ∑_(i = 1)^m X_i$, où $X_i$ vaut $1$ si la clause $C_i$ est satisfaite par $v$ et $0$ sinon. Si $C_i$ contient une variable et sa négation, elle est toujours satisfaite et $EE(X_i) = 1 ≥ 1 - 2^(-k)$. Sinon, en notant $r_i ≥ k$ le nombre de variables distinctes de $C_i$, la question précédente donne $EE(X_i) = 1 - 2^(-r_i) ≥ 1 - 2^(-k)$.

        Par linéarité de l'espérance (sans aucune hypothèse d'indépendance entre les clauses), on obtient :
        $ EE(S_φ) = ∑_(i = 1)^m EE(X_i) ≥ (1 - 2^(-k)) m. $
        Le maximum étant au moins égal à l'espérance, on a $M(φ) ≥ (1 - 2^(-k)) m$, d'où $M(φ) ≥ ceil((1 - 2^(-k)) m)$ puisque $M(φ)$ est entier _(en particulier $M(φ) ≥ ceil((3m) / 4)$ pour $k = 2$ et $M(φ) ≥ ceil((7m) / 8)$ pour $k = 3$)_.
    ]

    #question(label: <q-borne-3-sat>)[
      On suppose dans cette question que $k = 3$ et que chaque clause contient exactement trois littéraux portant sur trois variables distinctes.
      + Construire sur trois variables une formule insatisfiable de huit clauses et calculer $M(φ)$.
      + En déduire le nombre minimal de clauses d'une formule insatisfiable sous cette hypothèse. Pourquoi la condition sur les variables distinctes est-elle nécessaire ?
    ][
      + On prend la conjonction des huit clauses obtenues en choisissant indépendamment le signe de chacune des trois variables $x_1, x_2, x_3$ :
        $ φ = (x_1 ∨ x_2 ∨ x_3) ∧ (x_1 ∨ x_2 ∨ ¬ x_3) ∧ … ∧ (¬ x_1 ∨ ¬ x_2 ∨ ¬ x_3). $
        Chaque valuation rend fausse exactement une clause (celle dont les trois littéraux sont faux) et satisfait les sept autres. La formule est donc insatisfiable et $M(φ) = 7$.

      + D'après la @q-esperance, $M(φ) ≥ ceil((7m) / 8)$. Si $m ≤ 7$ alors $(7m) / 8 > m - 1$, donc $ceil((7m) / 8) = m$ et $φ$ est nécessairement satisfiable. Une formule insatisfiable comporte donc au moins huit clauses, borne atteinte ci-dessus.

        Sans la condition de variables distinctes, la formule $(x_1 ∨ x_1 ∨ x_1) ∧ (¬ x_1 ∨ ¬ x_1 ∨ ¬ x_1)$ est déjà insatisfiable avec deux clauses.
    ]

    #question(label: <q-las-vegas>)[
      Pour obtenir une valuation satisfaisant au moins $t = ceil((1 - 2^(-k)) m)$ clauses, on répète le tirage indépendant et uniforme d'une valuation $v$ jusqu'à vérifier $S_φ (v) ≥ t$.
      + En appliquant l'inégalité de Markov à la variable aléatoire $Y = m - S_φ$, montrer que chaque tirage réussit avec probabilité au moins $1 / (m + 2^k)$.
      + Préciser le type d'algorithme probabiliste obtenu et majorer son espérance de temps de calcul (à $k$ fixé) en fonction de $m$ et de la taille $|φ|$ de la formule.
    ][
      + La variable aléatoire $Y = m - S_φ$ (nombre de clauses non satisfaites) est positive et vérifie $EE(Y) = m - EE(S_φ) ≤ 2^(-k) m$ d'après la @q-esperance.

        Posons $a = m - t + 1 = floor(2^(-k) m) + 1 ∈ NN^*$. Comme $Y$ et $m - t$ sont entiers, on a $S_φ < t <==> Y ≥ a$. Par définition de la partie entière, $2^k a - m$ est un entier strictement positif, donc $2^k a - m ≥ 1$, soit $a - 2^(-k) m ≥ 2^(-k)$. De plus, $a ≤ 2^(-k) m + 1$.

        L'inégalité de Markov appliquée à $Y$ donne
        $ bb(P)(S_φ < t) = bb(P)(Y ≥ a) ≤ (EE(Y)) / a ≤ (2^(-k) m) / a, $
        d'où une probabilité de succès par tirage
        $ q = bb(P)(S_φ ≥ t) ≥ 1 - (2^(-k) m) / a = (a - 2^(-k) m) / a ≥ (2^(-k)) / (2^(-k) m + 1) = 1 / (m + 2^k). $

      + L'algorithme renvoie toujours une valuation satisfaisant au moins $t ≥ (1 - 2^(-k)) M(φ)$ clauses (une $(1 - 2^(-k))$-approximation), mais son temps d'exécution est aléatoire : c'est un algorithme de _Las Vegas_.

        Les tirages étant indépendants, le nombre d'essais $T$ suit une loi géométrique de paramètre $q$, donc $EE(T) = 1 / q ≤ m + 2^k = cal(O)(m)$ à $k$ fixé. Chaque essai tire les valeurs des variables apparaissant dans $φ$ et évalue $S_φ (v)$ en temps $cal(O)(|φ|)$, d'où une espérance de temps de calcul en $cal(O)(m |φ|)$, polynomiale en $|φ|$.
    ]
  ]

  #partie("Algorithmes d'approximation déterministes", numero: "C")[
    On revient au cas général d'une FNC $φ$ de $m ≥ 1$ clauses non vides sur $n$ variables. On rappelle qu'un algorithme polynomial est une _$α$-approximation_ (avec $0 < α ≤ 1$) pour #pb("MAX-SAT") s'il renvoie toujours une valuation $v$ telle que $S_φ (v) ≥ α M(φ)$.

    #question(label: <q-glouton>)[
      On considère l'algorithme glouton suivant :
      #algorithme[
        + $ψ ← φ$
        + *Tant que* $ψ$ contient au moins une clause :
          + $ℓ ←$ un littéral apparaissant dans le plus de clauses de $ψ$
          + Affecter la variable de $ℓ$ dans $v$ de sorte que $v(ℓ) = 1$
          + Supprimer de $ψ$ toutes les clauses contenant $ℓ$
          + Retirer le littéral $¬ ℓ$ des clauses restantes de $ψ$, puis supprimer les clauses devenues vides
        + Affecter arbitrairement les variables non encore fixées dans $v$
        + *Renvoyer* $v$
      ]
      Montrer que cet algorithme termine en temps polynomial et constitue une $1 / 2$-approximation de #pb("MAX-SAT").
    ][
      - *Terminaison et complexité* : tant que $ψ$ contient au moins une clause (non vide), le littéral $ℓ$ choisi apparaît dans au moins une clause, qui est supprimée à l'itération courante. Le nombre de clauses de $ψ$ décroît donc strictement (et au moins une variable est éliminée à chaque tour), ce qui assure la terminaison en au plus $min(n, m)$ itérations. Chaque itération compte les occurrences de chaque littéral et met à jour $ψ$ en temps $cal(O)(|φ|)$, soit une complexité totale en $cal(O)(min(n, m) |φ|)$, polynomiale en $|φ|$.
      - *Rapport d'approximation* : à chaque itération $j$, les clauses retirées de $ψ$ forment deux ensembles disjoints :
        - les $s_j$ clauses contenant $ℓ$, qui sont désormais satisfaites par $v$ ;
        - les $e_j$ clauses ne contenant pas $ℓ$ qui deviennent vides après suppression de $¬ ℓ$, donc non satisfaites par $v$.

        Chacune de ces $e_j$ clauses contient $¬ ℓ$, donc $e_j$ est au plus égal au nombre de clauses de $ψ$ contenant $¬ ℓ$. Par choix maximal de $ℓ$, ce nombre est lui-même majoré par $s_j$, d'où $s_j ≥ e_j$.

        Chaque clause de $φ$ étant initialement non vide, elle est retirée à une unique itération, soit comme satisfaite, soit comme devenue vide. En sommant sur toutes les itérations, $S = ∑_j s_j$ et $E = ∑_j e_j$ vérifient $S ≥ E$ et $S + E = m$, donc
        $ S_φ (v) = S ≥ m / 2 ≥ (M(φ)) / 2, $
        puisque $M(φ) ≤ m$. L'algorithme glouton est donc bien une $1 / 2$-approximation de #pb("MAX-SAT").
    ]

    #question(label: <q-derandomisation>)[
      On suppose à nouveau que chaque clause de $φ$ contient au moins $k$ littéraux, tous portant sur des variables deux à deux distinctes. Proposer un algorithme déterministe en temps polynomial qui construit une valuation satisfaisant au moins $ceil((1 - 2^(-k)) m)$ clauses. Comparer sa garantie d'approximation à celle de l'algorithme de la @q-glouton pour $k = 2$ et $k = 3$.

      _Indication._ Fixer les variables une par une en comparant les deux espérances obtenues selon que l'on affecte $0$ ou $1$ à la variable courante, les variables restantes étant tirées uniformément au hasard.
    ][
      Pour des valeurs déjà fixées $a_1, …, a_(j - 1) ∈ {0, 1}$ des $j - 1$ premières variables, notons $E(a_1, …, a_(j - 1))$ l'espérance du nombre de clauses satisfaites lorsque les variables restantes $x_j, …, x_n$ sont tirées uniformément et indépendamment. En conditionnant selon la valeur de $x_j$, on a :
      $ E(a_1, …, a_(j - 1)) = 1 / 2 (E(a_1, …, a_(j - 1), 0) + E(a_1, …, a_(j - 1), 1)). $
      L'une des deux valeurs $b ∈ {0, 1}$ vérifie donc $E(a_1, …, a_(j - 1), b) ≥ E(a_1, …, a_(j - 1))$. On choisit cette valeur pour $a_j$.

      Montrons par récurrence sur $j ∈ ⟦0, n⟧$ que $E(a_1, …, a_j) ≥ (1 - 2^(-k)) m$.
      - *Cas de base ($j = 0$)* : $E() = EE(S_φ) ≥ (1 - 2^(-k)) m$ d'après la @q-esperance.
      - *Hérédité* : si la propriété vaut au rang $j - 1$ alors par construction $E(a_1, …, a_j) ≥ E(a_1, …, a_(j - 1)) ≥ (1 - 2^(-k)) m$.

      À l'issue des $n$ choix, toutes les variables sont fixées, donc $S_φ (a_1, …, a_n) = E(a_1, …, a_n) ≥ (1 - 2^(-k)) m$, d'où $S_φ (a_1, …, a_n) ≥ ceil((1 - 2^(-k)) m)$ puisque ce nombre est entier.

      Pour calculer $E(a_1, …, a_j)$, on somme par linéarité les contributions de chacune des $m$ clauses : $1$ si la clause est déjà satisfaite, $0$ si tous ses littéraux sont déjà faux, et $1 - 2^(-r)$ s'il reste $r ≥ 1$ littéraux non fixés et que les autres sont faux. Si chaque clause contient au plus $r_max$ littéraux, multiplier toutes les contributions par $2^(r_max)$ permet d'effectuer les calculs en arithmétique entière exacte (sur $r_max + cal(O)(log m)$ bits, polynomial en $|φ|$). Pour $n$ variables, on obtient un algorithme déterministe en temps polynomial en $|φ|$, et en $cal(O)(n m)$ dès que la taille des clauses est bornée (en particulier pour $k = 3$, où multiplier par $8$ suffit).

      Cette méthode (dite _des espérances conditionnelles_) fournit une $(1 - 2^(-k))$-approximation déterministe, soit une $3 / 4$-approximation pour $k = 2$ et une $7 / 8$-approximation pour $k = 3$, strictement meilleure que la garantie $1 / 2$ de l'algorithme glouton de la @q-glouton (qui reste toutefois valable sans hypothèse sur la taille minimale des clauses).
    ]
  ]
]
