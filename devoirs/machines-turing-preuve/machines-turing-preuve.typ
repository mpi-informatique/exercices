#import "/load.typ": code, exercice, logique, partie, question, tableau, theoremes
#import "@preview/curryst:0.6.0": prooftree, rule
#import code: code-extrait
#import logique: arbre, rappel-regles, regles-deduction
#import theoremes: definition, probleme
#import "/chapitres/decidabilite/cours/cours-decidabilite/cours-decidabilite.typ": definition-semi-decidable
#import "/chapitres/logique/cours/cours-logique-premier-ordre/cours-logique-premier-ordre.typ": (
  definition-affectation, definition-satisfaction, definition-structure, definition-valeur-verite,
)
#let regles-fo = regles-deduction(contexte: $Δ$)

#let source = read("machines-turing-preuve-cor.ml")
#let extrait = code-extrait.with(source)

#let ex = exercice(
  meta: (
    titre: "Théorème de Church–Turing",
    chapitres: (
      "decidabilite-et-classes-de-complexite",
      "logique",
      "deduction-naturelle",
      "recursivite-et-induction",
      "structures",
    ),
    structures: ("liste", "arbre"),
    langages: ("OCaml",),
    niveaux: ("MPI",),
    difficulte: 4,
    duree: (3, 0),
    mots-cles: ("machine de Turing", "zipper", "logique du premier ordre", "déduction naturelle", "réduction"),
  ),
)[
  En 1928, David Hilbert pose l'_Entscheidungsproblem_ : existe-t-il un algorithme qui décide si une formule donnée de la logique du premier ordre est prouvable ? En 1936, Alonzo Church et Alan Turing montrent indépendamment que la réponse est négative. L'objectif est de prouver ce résultat en réduisant le problème de l'arrêt des machines de Turing à celui de la prouvabilité en déduction naturelle du premier ordre.

  Pour relier le calcul d'une machine de Turing aux formules logiques, on représente son ruban par une structure fonctionnelle appelée _zipper_. On implémente d'abord cette structure en OCaml pour simuler une machine, puis on traduit directement ses transitions en axiomes du premier ordre.

  Une machine de Turing dispose d'un _ruban_ infini dans les deux sens, formé de cases indexées par $ℤ$ contenant chacune un symbole d'un alphabet fini $Γ$, ainsi que d'une _tête de lecture/écriture_ guidée par un état interne.

  #definition[Machine de Turing déterministe][
    Une _machine de Turing déterministe_ est un $6$-uplet $M = (Q, Σ, Γ, □, q_0, δ)$ où :
    - $Q$ est un ensemble fini d'états, contenant un état initial $q_0$.
    - $Σ$ (alphabet d'entrée) et $Γ$ (alphabet du ruban) sont finis avec $Σ ⊂ Γ$ et $□ ∈ Γ ∖ Σ$ (symbole _blanc_).
    - $δ$ est une fonction partielle de $Q × Γ$ dans $Q × Γ × {-1, +1}$.

    Supposons que $M$ soit dans l'état $q$ avec une tête de lecture lisant $a ∈ Γ$ en case $i$ du ruban :
    - Si $δ(q, a) = (q', b, μ)$ est définie, $M$ écrit $b$ en case $i$, déplace la tête en case $i + μ$ et passe dans l'état $q'$.
    - Si $δ(q, a)$ n'est pas définie, $M$ se bloque et le calcul _s'arrête_.
  ]

  Initialement, sur un mot d'entrée $m = a_1 … a_n ∈ Σ^*$ de taille $n$, le ruban contient $a_1, …, a_n$ en cases $0, …, n - 1$ (et $□$ partout ailleurs), la tête est en case $0$ et la machine est dans l'état $q_0$. Lorsque $M$ s'arrête, le _résultat_ du calcul est le mot formé par les symboles non blancs laissés sur le ruban.

  #partie("Machines de Turing et zipper en OCaml", numero: "A")[
    On considère la machine $M_1$ sur l'alphabet d'entrée $Σ = {0, 1}$, avec $Γ = {0, 1, □}$, $Q = {q_0, q_1, q_2}$ et la fonction de transition $δ$ suivante (un tiret — indique une transition non définie). Un mot binaire est lu comme l'écriture en base $2$ d'un entier naturel, de la même façon qu'en base $10$ : le chiffre le plus à droite est celui des unités (par exemple, $110$ représente l'entier $6$).
    #align(center, tableau(
      columns: 4,
      align: center + horizon,
      table.header([], [$0$], [$1$], [$□$]),
      [$q_0$],
      [$(q_0, 0, +1)$],
      [$(q_0, 1, +1)$],
      [$(q_1, □, -1)$],
      [$q_1$],
      [$(q_2, 1, +1)$],
      [$(q_1, 0, -1)$],
      [$(q_2, 1, +1)$],
      [$q_2$],
      [—],
      [—],
      [—],
    ))

    #question(bareme: 1)[
      Dérouler l'exécution de $M_1$ sur l'entrée $m = 11$ en précisant à chaque étape l'état, le contenu utile du ruban et la position de la tête. Que calcule $M_1$ sur un mot binaire non vide quelconque ?
    ][
      On souligne la case pointée par la tête (la position $0$ correspond au premier $1$ de l'entrée) :
      #align(center, tableau(
        columns: 8,
        align: center + horizon,
        table.header([Étape], [$0$], [$1$], [$2$], [$3$], [$4$], [$5$], [$6$]),
        [État],
        [$q_0$],
        [$q_0$],
        [$q_0$],
        [$q_1$],
        [$q_1$],
        [$q_1$],
        [$q_2$],
        [Ruban],
        [$underline(1) 1$],
        [$1 underline(1)$],
        [$1 1 underline(□)$],
        [$1 underline(1) □$],
        [$underline(1) 0 □$],
        [$underline(□) 0 0 □$],
        [$1 underline(0) 0 □$],
        [Tête],
        [$0$],
        [$1$],
        [$2$],
        [$1$],
        [$0$],
        [$-1$],
        [$0$],
      ))

      La machine s'arrête par blocage dans $q_2$ (car $δ(q_2, 0)$ n'est pas définie) avec $100$ sur le ruban. Sur un mot binaire non vide représentant un entier naturel $n$, $M_1$ parcourt le mot jusqu'au premier blanc à droite, puis revient vers la gauche en propageant une retenue (les $1$ deviennent des $0$, le premier $0$ ou $□$ rencontré devient un $1$) : elle calcule donc l'écriture binaire de $n + 1$.
    ]

    #question(bareme: 1)[
      En représentation en _complément à deux_ sur $n$ bits, un entier relatif $x ∈ [-2^(n - 1), 2^(n - 1) - 1]$ est codé par l'écriture binaire sur $n$ bits de $x mod 2^n$, ce qui assure l'unicité de la représentation de $0$ et permet d'effectuer additions et soustractions avec le même algorithme d'addition binaire modulo $2^n$. Pour calculer l'opposé d'un entier (son complément à deux sur $n$ bits), il suffit d'inverser tous ses bits puis d'ajouter $1$ modulo $2^n$ (sans ajouter de bit supplémentaire en cas de retenue sortante).

      En s'inspirant de $M_1$, construire une machine de Turing $M_2$ sur $Σ = {0, 1}$ (avec $Γ = {0, 1, □}$) qui, sur tout mot binaire non vide de longueur $n$, s'arrête avec sur le ruban son complément à deux sur $n$ bits (et des $□$ partout ailleurs).
    ][
      On utilise $Q = {q_0, q_1, q_2}$ avec les rôles suivants :
      - $q_0$ : parcourt le mot vers la droite en inversant chaque bit ($0 ↔ 1$) jusqu'au premier $□$, puis passe en $q_1$ vers la gauche
      - $q_1$ : propage la retenue de $+1$ vers la gauche comme $M_1$ ($1 ⟼ 0$, premier $0 ⟼ 1$ puis passage en $q_2$ qui bloque). Si la retenue atteint le $□$ de gauche (cas du mot $0^n$, transformé en $1^n$ à l'aller puis en $0^n$ au retour), on laisse $δ(q_1, □)$ non définie afin d'arrêter le calcul modulo $2^n$ sans ajouter de bit
      - $q_2$ : état d'arrêt (aucune transition définie)

      #align(center, tableau(
        columns: 4,
        align: center + horizon,
        table.header([$δ(q, a)$], [$0$], [$1$], [$□$]),
        [$q_0$],
        [$(q_0, 1, +1)$],
        [$(q_0, 0, +1)$],
        [$(q_1, □, -1)$],
        [$q_1$],
        [$(q_2, 1, +1)$],
        [$(q_1, 0, -1)$],
        [—],
        [$q_2$],
        [—],
        [—],
        [—],
      ))
      (On peut aussi définir $δ(q_1, □) = (q_2, □, +1)$ pour s'arrêter dans $q_2$. Une construction en $4$ états — consistant à aller au bout du mot, puis à revenir vers la gauche en conservant les $0$ de droite et le premier $1$ rencontré avant d'inverser tous les bits suivants — convient également.)
    ]

    Pour représenter un ruban et la position de la tête sans tableau de taille fixée, on utilise un _zipper_, défini comme un triplet $(g, c, d) ∈ Γ^* × Γ × Γ^*$ où :
    - $c ∈ Γ$ est le symbole situé sous la tête
    - $g = g_1 … g_k ∈ Γ^*$ rassemble les cases immédiatement à gauche de la tête dans l'ordre inverse ($g_1$ est la case juste à gauche de la tête, $g_2$ la précédente, etc.)
    - $d = d_1 … d_ℓ ∈ Γ^*$ rassemble les cases immédiatement à droite de la tête ($d_1$ est juste à droite)

    Les cases situées au-delà des extrémités de $g$ et $d$ contiennent implicitement le symbole blanc $□$.

    En OCaml, on numérote les états de $0$ à `nb_q - 1` (l'état initial $q_0$ portant le numéro $0$) et les symboles de $Γ$ de $0$ à `nb_s - 1`. On représente une machine et une configuration par les types suivants :
    #block(breakable: false, grid(
      columns: (1fr, 1.3fr),
      column-gutter: 1.5em,
      align: left + top,
      extrait(("dir", "zipper", "config")), extrait("machine"),
    ))

    #question(bareme: 1.5)[
      Écrire en OCaml les trois fonctions suivantes :
      + `init : int -> int list -> zipper` qui prend le symbole blanc et la liste des symboles du mot d'entrée, et renvoie le zipper initial (avec le symbole blanc sous la tête si le mot est vide).
      + `deplacer : int -> dir -> zipper -> zipper` qui prend le symbole blanc, une direction et un zipper, et déplace la tête d'une case dans cette direction sans modifier la case quittée.
      + `etape : machine -> config -> config option` qui renvoie `None` si la machine est bloquée (aucune transition définie), et `Some c'` où `c'` est la configuration suivante sinon.

      Justifier que `deplacer` et `etape` s'exécutent en temps $cal(O)(1)$ (en supposant l'appel à `m.delta` en temps constant).
    ][
      #extrait(("init", "deplacer", "etape"))

      Dans `deplacer`, un filtrage sur la direction puis sur la tête d'une liste (`g` ou `d`) effectue un nombre constant d'opérations élémentaires (construction d'une paire `::` et d'un enregistrement), donc un temps $cal(O)(1)$. Dans `etape`, un appel à `m.delta`, un filtrage, la création d'un enregistrement et un appel à `deplacer` s'exécutent aussi en temps $cal(O)(1)$.
    ]

    #question(bareme: 1.5)[
      Écrire en OCaml une fonction `exec : machine -> int -> int list -> bool` telle que `exec m k entree` renvoie `true` si `m` s'arrête sur `entree` en au plus `k` pas de calcul, et `false` sinon. Justifier que `exec m k entree` s'exécute en temps $cal(O)(k)$, indépendamment de la taille de `entree`.\
      En déduire que le problème @pb-arret-borne est décidable. Expliquer pourquoi cela ne suffit pas à décider le problème @pb-arret-mt (où aucune borne $k$ n'est donnée).

      #grid(
        columns: (1fr, 1fr),
        column-gutter: 1em,
        align: top,
        [
          #probleme[ARRET-BORNE][
            - Instance : une machine $M$, un mot $m ∈ Σ^*$ et $k ∈ NN$.
            - Question : $M$ s'arrête-t-elle sur $m$ en au plus $k$ pas ?
          ] <pb-arret-borne>
        ],
        [
          #probleme[ARRET-MT][
            - Instance : une machine $M$ et un mot $m ∈ Σ^*$.
            - Question : $M$ s'arrête-t-elle sur $m$ en un nombre fini de pas ?
          ] <pb-arret-mt>
        ],
      )
    ][
      #extrait("exec")

      L'appel à `init` s'exécute en temps $cal(O)(1)$ (simple filtrage sur la tête de `entree`, sans parcourir la liste). La boucle récursive effectue au plus $k + 1$ appels, car le paramètre `n` est un entier naturel qui diminue strictement de $1$ à chaque appel jusqu'à $0$, et chaque appel exécute `etape` en temps $cal(O)(1)$. La complexité totale de `exec m k entree` est donc en $cal(O)(k)$, indépendamment de la taille de `entree`.

      En particulier, `exec` termine toujours sur toute instance $(M, m, k)$ et renvoie `true` si et seulement si $M$ se bloque en au plus $k$ pas : elle décide directement @pb-arret-borne, qui est donc décidable.

      En revanche, pour décider @pb-arret-mt par simulation, il faudrait connaître à l'avance une borne calculable sur le nombre d'étapes avant arrêt (lorsque la machine s'arrête). Une simulation sans borne termine sur les instances positives mais boucle indéfiniment sur les instances négatives : elle semi-décide seulement @pb-arret-mt.
    ]
  ]

  #partie("Logique du premier ordre et déduction naturelle", numero: "B")[
    On rappelle les règles de la déduction naturelle du premier ordre utilisées dans la suite, où $Δ$ désigne un ensemble fini de formules :

    #rappel-regles(
      axiome: regles-fo.axiome,
      taille: 0.92em,
      selection: (regles-fo.implication, regles-fo.universel),
    )
    #text(
      size: 0.9em,
    )[Dans $∀_i$, la variable $x$ ne doit pas apparaître libre dans $Δ$.]

    Pour une machine de Turing $M = (Q, Σ, Γ, □, q_0, δ)$, on introduit la signature du premier ordre $cal(S)_M$ composée :
    - d'une constante $ε$ (_représentant le mot vide_)
    - d'un symbole de fonction unaire $a(·)$ pour chaque symbole $a ∈ Γ$ (_ajout de la lettre $a$ en tête d'un mot_)
    - d'un symbole de relation binaire $C_(q, a)$ pour chaque $q ∈ Q$ et chaque $a ∈ Γ$ (_$C_(q, a)(g, d)$ signifiant intuitivement que la machine atteint l'état $q$ avec le zipper $(g, a, d)$_)
    - d'un symbole de relation $H$ d'arité $0$ (_formule atomique signifiant intuitivement que $M$ s'arrête_)

    En OCaml, on représente les termes et les formules (construits avec $→$ et $∀$) sur $cal(S)_M$ par les types inductifs suivants :
    #block(breakable: false, grid(
      columns: (1fr, 1.4fr),
      column-gutter: 1.5em,
      align: left + top,
      extrait("terme"), extrait("formule"),
    ))
    - `V "x"` représente une variable $x$, `E` la constante $ε$ et `A (a, t)` le terme $a(t)$ (où $a ∈ Γ$ est codé par son entier). Un terme sans variable (`V`) est dit _clos_.
    - `C (q, a, t1, t2)` représente la formule atomique $C_(q, a)(t_1, t_2)$, `H` la formule $H$, `I (f1, f2)` l'implication $f_1 → f_2$ et `P ("x", f)` la formule $∀ x f$.

    À tout mot $u ∈ Γ^*$, on associe le terme clos $overline(u)$ défini inductivement par $overline(ε) = ε$ et $overline(a v) = a(overline(v))$ pour $a ∈ Γ$ et $v ∈ Γ^*$.

    #question(bareme: 1)[
      On considère la formule $φ = ∀ g (C_(q, a)(g, e(d)) → C_(q', e)(b(g), d))$, où $g$ et $d$ sont des variables et $a, b, e ∈ Γ$.
      + Indiquer les occurrences libres et liées de variables dans $φ$.
      + Donner le résultat d'une substitution $φ[d := g]$, en renommant si nécessaire les variables liées pour éviter toute capture.
    ][
      + Les deux occurrences de $g$ dans $C_(q, a)(g, e(d))$ et $C_(q', e)(b(g), d)$ sont liées par le quantificateur $∀ g$. Les deux occurrences de $d$ sont libres.
      + La variable $g$ serait capturée par $∀ g$ lors de la substitution. On renomme donc la variable liée $g$ en une variable fraîche $g'$ avant de substituer :
        $ φ[d := g] = ∀ g' (C_(q, a)(g', e(g)) → C_(q', e)(b(g'), g)). $
    ]

    #question(bareme: 1.5)[
      Écrire en OCaml les trois fonctions suivantes :
      + `terme_de_liste : int list -> terme` qui calcule le terme clos $overline(u)$ associé à une liste de symboles `u`.
      + `subst_terme : string -> terme -> terme -> terme` telle que `subst_terme x s t` renvoie le terme $t[x := s]$ obtenu en remplaçant toute occurrence de `V x` par `s` dans `t`.
      + `est_libre : string -> formule -> bool` qui renvoie `true` si et seulement si la variable donnée apparaît libre dans la formule (on pourra écrire une fonction auxiliaire sur `terme`).
    ][
      #extrait(("terme_de_liste", "subst_terme", "contient", "est_libre"))
    ]

    #question(bareme: 1)[
      Prouver en déduction naturelle le séquent suivant (où $P, Q, R$ sont des symboles de relation unaires) :
      $ ∀ x (P(x) → Q(x)), thick ∀ x (Q(x) → R(x)) ⊢ ∀ x (P(x) → R(x)). $
    ][
      Posons $A = ∀ x (P(x) → Q(x))$, $B = ∀ x (Q(x) → R(x))$ et $Δ = {A, B}$.
      #arbre[#prooftree(rule(
        name: [$∀_i$],
        rule(
          name: [$scripts(→)_i$],
          rule(
            name: [$scripts(→)_e$],
            rule(name: [$∀_e$], rule(name: [ax], [$Δ, P(x) ⊢ B$]), [$Δ, P(x) ⊢ Q(x) → R(x)$]),
            rule(
              name: [$scripts(→)_e$],
              rule(name: [$∀_e$], rule(name: [ax], [$Δ, P(x) ⊢ A$]), [$Δ, P(x) ⊢ P(x) → Q(x)$]),
              rule(name: [ax], [$Δ, P(x) ⊢ P(x)$]),
              [$Δ, P(x) ⊢ Q(x)$],
            ),
            [$Δ, P(x) ⊢ R(x)$],
          ),
          [$Δ ⊢ P(x) → R(x)$],
        ),
        [$Δ ⊢ ∀ x (P(x) → R(x))$],
      ))]
      La règle $∀_i$ est valide car $A$ et $B$ sont des formules closes : $x$ n'apparaît libre dans aucune formule de $Δ$.
    ]

    #question(bareme: 1, label: <q-un-pas-preuve>)[
      Soient $q, q' ∈ Q$, $a, b, e ∈ Γ$ et $u, v ∈ Γ^*$. On note
      $φ = ∀ g ∀ d (C_(q, a)(g, e(d)) → C_(q', e)(b(g), d)).$\
      Construire un arbre de preuve en déduction naturelle du séquent :
      $ φ, thick C_(q, a)(overline(u), e(overline(v))) ⊢ C_(q', e)(b(overline(u)), overline(v)). $
    ][
      Posons $Δ = {φ, C_(q, a)(overline(u), e(overline(v)))}$.
      #arbre[#prooftree(rule(
        name: [$scripts(→)_e$],
        rule(
          name: [$∀_e$],
          rule(
            name: [$∀_e$],
            rule(name: [ax], [$Δ ⊢ φ$]),
            [$Δ ⊢ ∀ d (C_(q, a)(overline(u), e(d)) → C_(q', e)(b(overline(u)), d))$],
          ),
          [$Δ ⊢ C_(q, a)(overline(u), e(overline(v))) → C_(q', e)(b(overline(u)), overline(v))$],
        ),
        rule(name: [ax], [$Δ ⊢ C_(q, a)(overline(u), e(overline(v)))$]),
        [$Δ ⊢ C_(q', e)(b(overline(u)), overline(v))$],
      ))]
      Les termes $overline(u)$ et $overline(v)$ sont clos : ils ne contiennent aucune variable, donc aucune variable ne peut être capturée lors des substitutions $[g := overline(u)]$ et $[d := overline(v)]$.
    ]
  ]

  #partie("Réduction et théorème de Church–Turing", numero: "C")[
    Dans cette partie, on représente une configuration de $M$ par un quadruplet $(q, g, c, d) ∈ Q × Γ^* × Γ × Γ^*$ où $(g, c, d)$ est le zipper du ruban ; les transitions de $M$ opèrent sur ces configurations comme dans `etape`, depuis la configuration initiale $κ_0 = (q_0, ε, a_1, a_2 … a_n)$ si $m = a_1 … a_n$ ($n ≥ 1$), ou $κ_0 = (q_0, ε, □, ε)$ si $m = ε$.

    Pour une machine de Turing $M = (Q, Σ, Γ, □, q_0, δ)$ et un mot $m ∈ Σ^*$, on définit l'ensemble fini $Δ_(M, m)$ de formules closes sur $cal(S)_M$ contenant :
    - *un axiome initial* : $C_(q_0, a_1)(ε, overline(a_2 … a_n))$ si $m = a_1 … a_n$ ($n ≥ 1$), ou $C_(q_0, □)(ε, ε)$ si $m = ε$
    - *des axiomes de transition* : pour chaque $(q, a) ∈ Q × Γ$ tel que $δ(q, a) = (q', b, μ)$ soit définie :
      - si $μ = +1$ : la formule $∀ g (C_(q, a)(g, ε) → C_(q', □)(b(g), ε))$ et, pour tout $e ∈ Γ$, la formule $∀ g ∀ d (C_(q, a)(g, e(d)) → C_(q', e)(b(g), d))$
      - si $μ = -1$ : la formule $∀ d (C_(q, a)(ε, d) → C_(q', □)(ε, b(d)))$ et, pour tout $e ∈ Γ$, la formule $∀ g ∀ d (C_(q, a)(e(g), d) → C_(q', e)(g, b(d)))$
    - *des axiomes d'arrêt* : pour chaque $(q, a) ∈ Q × Γ$ tel que $δ(q, a)$ ne soit pas définie, la formule $∀ g ∀ d (C_(q, a)(g, d) → H)$

    #question(bareme: 0.5)[
      Expliquer brièvement pourquoi une transition $δ(q, a) = (q', b, +1)$ est traduite par les deux formes d'axiomes ci-dessus (en particulier, pourquoi distingue-t-on les cas $ε$ et $e(d)$ ?).
    ][
      Dans l'état $q$ avec $a$ sous la tête, la machine écrit $b$ puis se déplace d'une case vers la droite : le symbole $b$ est donc empilé en tête du demi-ruban gauche (qui passe de $g$ à $b(g)$) et l'état devient $q'$. Comme dans la fonction `deplacer`, le nouveau symbole sous la tête dépend du demi-ruban droit :
      - s'il est non vide de la forme $e(d)$ (avec $e ∈ Γ$), le premier symbole $e$ passe sous la tête et il reste $d$ à droite, d'où $C_(q, a)(g, e(d)) → C_(q', e)(b(g), d)$
      - s'il est vide ($ε$), la case à droite contient implicitement le blanc $□$, d'où $C_(q, a)(g, ε) → C_(q', □)(b(g), ε)$
    ]

    #question(bareme: 2, label: <q-axiomes-ocaml>)[
      + En notant $t$ le nombre de couples $(q, a) ∈ Q × Γ$ pour lesquels $δ(q, a)$ est définie, exprimer le nombre de formules de $Δ_(M, m)$ en fonction de $|Q|$, $|Γ|$ et $t$.
      + Écrire en OCaml `axiomes_droite : machine -> int -> int -> int -> int -> formule list` telle que `axiomes_droite m q a q' b` renvoie la liste des axiomes de transition associés à $δ(q, a) = (q', b, +1)$.
      + Expliquer brièvement pourquoi l'application $(M, m) ⟼ (cal(S)_M, Δ_(M, m), H)$ est calculable.
    ][
      + On compte :
        - $1$ axiome initial
        - pour chacun des $t$ couples $(q, a)$ où $δ(q, a)$ est définie, $1$ axiome de bord et $|Γ|$ axiomes généraux, soit $t (|Γ| + 1)$ axiomes de transition
        - pour chacun des $|Q| |Γ| - t$ couples $(q, a)$ où $δ(q, a)$ n'est pas définie, $1$ axiome d'arrêt, soit $|Q| |Γ| - t$ axiomes d'arrêt

        Au total, $Δ_(M, m)$ contient $1 + t (|Γ| + 1) + (|Q| |Γ| - t) = 1 + |Q| |Γ| + t |Γ|$ formules.

      + #extrait("axiomes_droite")

        Rappel : `List.init n f` construit la liste `[f 0; f 1; ...; f (n - 1)]`, ici un axiome général par symbole `e` de `0` à `m.nb_s - 1` (on peut aussi utiliser une boucle `for` avec une référence ou une fonction récursive).

      + La signature $cal(S)_M$ se construit directement à partir des ensembles finis $Q$ et $Γ$. Pour $Δ_(M, m)$, l'axiome initial s'obtient en un parcours fini de $m$ (via `init` et `terme_de_liste`), puis on parcourt tous les couples $(q, a) ∈ Q × Γ$ en ajoutant soit les $|Γ| + 1$ axiomes de transition (par `axiomes_droite` ou son symétrique à gauche), soit l'axiome d'arrêt. Cet algorithme ne comporte que des parcours finis, donc termine toujours : l'application $(M, m) ⟼ (cal(S)_M, Δ_(M, m), H)$ est calculable.
    ]

    #question(bareme: 2, label: <q-sens-direct>)[
      On suppose que $M$ s'arrête sur l'entrée $m$ en $T ∈ NN$ pas de calcul, et on note $κ_0, κ_1, …, κ_T$ les configurations successives, avec $κ_k = (q_k, g_k, c_k, d_k)$.
      + Montrer par récurrence sur $k ∈ {0, …, T}$ que $Δ_(M, m) ⊢ C_(q_k, c_k)(overline(g_k), overline(d_k))$ est prouvable.
      + En déduire que $Δ_(M, m) ⊢ H$ est prouvable.
    ][
      + Posons $Δ = Δ_(M, m)$ et montrons par récurrence sur $k ∈ {0, …, T}$ la propriété $cal(P)(k)$ : « le séquent $Δ ⊢ C_(q_k, c_k)(overline(g_k), overline(d_k))$ est prouvable ».
        - *Initialisation ($k = 0$)* : par définition de $κ_0$ et de l'axiome initial, $C_(q_0, c_0)(overline(g_0), overline(d_0)) ∈ Δ$. La règle `ax` donne directement la preuve voulue.
        - *Hérédité* : soit $k ∈ {0, …, T - 1}$ tel que $cal(P)(k)$ soit vraie. Comme $k < T$, le calcul ne s'arrête pas à l'étape $k$, donc $δ(q_k, c_k)$ est définie. Posons $(q', b, μ) = δ(q_k, c_k)$.
          - Si $μ = +1$ et $d_k = e d'$ alors $κ_(k + 1) = (q', b g_k, e, d')$ et l'axiome $φ = ∀ g ∀ d (C_(q_k, c_k)(g, e(d)) → C_(q', e)(b(g), d))$ appartient à $Δ$. En utilisant les termes clos $overline(g_k)$ et $overline(d')$ (comme à la @q-un-pas-preuve) :
            #arbre[#prooftree(rule(
              name: [$scripts(→)_e$],
              rule(
                name: [$∀_e$],
                rule(
                  name: [$∀_e$],
                  rule(name: [ax], [$Δ ⊢ φ$]),
                  [$Δ ⊢ ∀ d (C_(q_k, c_k)(overline(g_k), e(d)) → C_(q', e)(b(overline(g_k)), d))$],
                ),
                [$Δ ⊢ C_(q_k, c_k)(overline(g_k), e(overline(d'))) → C_(q', e)(b(overline(g_k)), overline(d'))$],
              ),
              rule(name: [HR], [$Δ ⊢ C_(q_k, c_k)(overline(g_k), e(overline(d')))$]),
              [$Δ ⊢ C_(q', e)(b(overline(g_k)), overline(d'))$],
            ))]
            ce qui donne bien $Δ ⊢ C_(q_(k + 1), c_(k + 1))(overline(g_(k + 1)), overline(d_(k + 1)))$.
          - Si $μ = +1$ et $d_k = ε$ alors $κ_(k + 1) = (q', b g_k, □, ε)$ et l'axiome de bord droit $ψ = ∀ g (C_(q_k, c_k)(g, ε) → C_(q', □)(b(g), ε))$ appartient à $Δ$ :
            #arbre[#prooftree(rule(
              name: [$scripts(→)_e$],
              rule(
                name: [$∀_e$],
                rule(name: [ax], [$Δ ⊢ ψ$]),
                [$Δ ⊢ C_(q_k, c_k)(overline(g_k), ε) → C_(q', □)(b(overline(g_k)), ε)$],
              ),
              rule(name: [HR], [$Δ ⊢ C_(q_k, c_k)(overline(g_k), ε)$]),
              [$Δ ⊢ C_(q', □)(b(overline(g_k)), ε)$],
            ))]
          - Les deux cas $μ = -1$ ($g_k = e g'$ et $g_k = ε$) sont symétriques en utilisant les axiomes de déplacement à gauche.

        La propriété est donc établie pour tout $k ∈ {0, …, T}$.

      + À l'étape $T$, la machine se bloque, donc $δ(q_T, c_T)$ n'est pas définie. L'axiome d'arrêt $∀ g ∀ d (C_(q_T, c_T)(g, d) → H)$ appartient à $Δ_(M, m)$. Par deux applications de $∀_e$ avec les termes clos $overline(g_T)$ et $overline(d_T)$, on obtient $Δ_(M, m) ⊢ C_(q_T, c_T)(overline(g_T), overline(d_T)) → H$. La règle $scripts(→)_e$ combinée à $cal(P)(T)$ donne alors $Δ_(M, m) ⊢ H$.
    ]

    Pour établir la réciproque — si $Δ_(M, m) ⊢ H$ est prouvable alors $M$ s'arrête sur $m$ —, on utilise la sémantique de la logique du premier ordre dont on rappelle les définitions :

    #definition-structure(signature: $cal(S)_M$)
    #definition-affectation
    #definition-valeur-verite
    #definition-satisfaction

    On admet le _théorème de correction_ de la déduction naturelle du premier ordre : pour toute théorie $Δ$ et toute formule $φ$, si $Δ ⊢ φ$ est prouvable alors toute structure $cal(M)$ modèle de $Δ$ ($cal(M) ⊨ Δ$) vérifie $cal(M) ⊨ φ$.

    Pour $M$ et $m$ fixés, on construit la structure $cal(M)$ de domaine $D = Γ^*$ telle que :
    - $ε^cal(M) = ε$ et $a^cal(M)(u) = a u$ pour tout $a ∈ Γ$ et tout $u ∈ Γ^*$.
    - pour tous $q ∈ Q$ et $a ∈ Γ$, $(g, d) ∈ C_(q, a)^cal(M)$ si et seulement si la configuration $(q, g, a, d)$ est atteinte par $M$ à partir de la configuration initiale $κ_0$ en un nombre fini de pas.
    - la relation $H$ d'arité $0$ est interprétée par un booléen $H^cal(M) ∈ {0, 1}$ (avec $⟦H⟧_(cal(M), ρ) = H^cal(M)$) valant $1$ si $M$ s'arrête sur $m$, et $0$ sinon.

    #question(bareme: 2.5, label: <q-sens-reciproque>)[
      + Montrer que pour tout mot $u ∈ Γ^*$ et toute affectation $ρ$, on a $⟦overline(u)⟧_(cal(M), ρ) = u$.
      + Montrer que $cal(M) ⊨ Δ_(M, m)$ (c'est-à-dire $cal(M) ⊨ ψ$ pour toute formule $ψ ∈ Δ_(M, m)$).
      + En déduire que si $Δ_(M, m) ⊢ H$ est prouvable alors $M$ s'arrête sur $m$.
    ][
      + Procédons par récurrence sur la taille du mot $u ∈ Γ^*$.
        - Pour $u = ε$, $⟦overline(ε)⟧_(cal(M), ρ) = ⟦ε⟧_(cal(M), ρ) = ε^cal(M) = ε$.
        - Si $u = a v$ avec $a ∈ Γ$ et $v ∈ Γ^*$ alors par définition de $overline(a v) = a(overline(v))$ et par hypothèse de récurrence sur $v$ :
          $ ⟦overline(a v)⟧_(cal(M), ρ) = a^cal(M)(⟦overline(v)⟧_(cal(M), ρ)) = a^cal(M)(v) = a v. $

      + Vérifions chaque famille de formules de $Δ_(M, m)$ pour une affectation $ρ$ quelconque :
        - *Axiome initial* : $κ_0 = (q_0, ε, c_0, d_0)$ est atteinte en $0$ pas depuis $κ_0$, donc $(ε, d_0) ∈ C_(q_0, c_0)^cal(M)$. D'après la question précédente, $⟦ε⟧_(cal(M), ρ) = ε$ et $⟦overline(d_0)⟧_(cal(M), ρ) = d_0$, donc $(cal(M), ρ) ⊨ C_(q_0, c_0)(ε, overline(d_0))$.
        - *Axiomes de transition* : soit $(q, a) ∈ Q × Γ$ tel que $δ(q, a) = (q', b, μ)$ soit définie.
          - Si $μ = +1$ et $e ∈ Γ$, considérons $∀ g ∀ d (C_(q, a)(g, e(d)) → C_(q', e)(b(g), d))$. Soient $u, v ∈ Γ^*$ et $ρ' = ρ[g := u, d := v]$. Supposons $(cal(M), ρ') ⊨ C_(q, a)(g, e(d))$, c'est-à-dire $(u, e v) ∈ C_(q, a)^cal(M)$. La configuration $(q, u, a, e v)$ est donc atteinte en un certain nombre $k$ de pas depuis $κ_0$. Comme $δ(q, a) = (q', b, +1)$, le pas suivant mène à $(q', b u, e, v)$, qui est donc atteinte en $k + 1$ pas. Ainsi $(b u, v) ∈ C_(q', e)^cal(M)$, soit $(cal(M), ρ') ⊨ C_(q', e)(b(g), d)$.
          - Pour l'axiome de bord droit $∀ g (C_(q, a)(g, ε) → C_(q', □)(b(g), ε))$, si $(u, ε) ∈ C_(q, a)^cal(M)$ alors $(q, u, a, ε)$ est atteinte en $k$ pas, donc $(q', b u, □, ε)$ est atteinte en $k + 1$ pas, d'où $(b u, ε) ∈ C_(q', □)^cal(M)$.
          - Les deux cas $μ = -1$ se vérifient exactement de la même manière.
        - *Axiomes d'arrêt* : soit $(q, a) ∈ Q × Γ$ tel que $δ(q, a)$ ne soit pas définie, et $ρ' = ρ[g := u, d := v]$. Si $(cal(M), ρ') ⊨ C_(q, a)(g, d)$ alors la configuration $(q, u, a, v)$ est atteinte depuis $κ_0$ en un nombre fini de pas. Comme $δ(q, a)$ n'est pas définie, $M$ se bloque et s'arrête sur $m$. Par définition de $cal(M)$, on a donc $H^cal(M) = 1$, d'où $(cal(M), ρ') ⊨ H$.

      + Supposons que $Δ_(M, m) ⊢ H$ soit prouvable. Comme $cal(M) ⊨ Δ_(M, m)$ d'après la question précédente, le théorème de correction donne $cal(M) ⊨ H$, donc $H^cal(M) = 1$. Par définition de $cal(M)$, la machine $M$ s'arrête sur $m$.
    ]

    On admet que @pb-arret-mt est indécidable et on considère, en logique du premier ordre, le problème de décision suivant :
    #probleme[PREUVE][
      - Instance : une signature finie $cal(S)$, un ensemble fini $Δ$ de formules sur $cal(S)$ et une formule $φ$ sur $cal(S)$.
      - Question : $Δ ⊢ φ$ est-il prouvable ?
    ] <pb-preuve>

    #question(bareme: 1)[
      Montrer le théorème de Church–Turing : @pb-preuve est indécidable.
    ][
      Considérons la fonction $f : (M, m) ⟼ (cal(S)_M, Δ_(M, m), H)$.
      - La signature $cal(S)_M$ est finie (car $Q$ et $Γ$ sont finis) et se calcule directement à partir de $M$. D'après la @q-axiomes-ocaml, $f$ est donc calculable.
      - D'après la @q-sens-direct et la @q-sens-reciproque, $M$ s'arrête sur $m$ si et seulement si $Δ_(M, m) ⊢ H$ est prouvable.

      Ainsi $f$ réalise une réduction many-one $#[@pb-arret-mt] scripts(≤)_m #[@pb-preuve]$. Comme @pb-arret-mt est indécidable, le transfert de l'indécidabilité par réduction implique que @pb-preuve est indécidable.
    ]

    #definition-semi-decidable()

    #question(bareme: 1)[
      Expliquer brièvement pourquoi le problème @pb-preuve est semi-décidable, puis en déduire que son complémentaire $overline(#[@pb-preuve])$ n'est pas semi-décidable.
    ][
      Un arbre de preuve en déduction naturelle est un objet fini dont on peut vérifier algorithmiquement la validité en contrôlant récursivement à chaque nœud que la règle d'inférence appliquée, les substitutions et les conditions de liberté sont respectées, et que les feuilles sont des axiomes du contexte. Comme l'ensemble des arbres de preuve candidats est énumérable, un algorithme peut les tester un par un et renvoyer `true` dès qu'il trouve une preuve de $Δ ⊢ φ$ : @pb-preuve est donc semi-décidable.

      Si $overline(#[@pb-preuve])$ était aussi semi-décidable alors @pb-preuve et son complémentaire seraient tous deux semi-décidables, ce qui entraînerait que @pb-preuve est décidable (en exécutant les deux semi-décideurs en parallèle). Cela contredit la question précédente. Ainsi $overline(#[@pb-preuve])$ n'est pas semi-décidable.
    ]
  ]
]
