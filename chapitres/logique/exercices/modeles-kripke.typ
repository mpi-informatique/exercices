#import "/load.typ": automate, est-corrige, exercice, question, tableau
#import automate: dessiner-automate

#let ex = exercice(meta: (
  titre: "Modèles de Kripke",
  chapitres: ("logique", "recursivite-et-induction", "graphes"),
  competences: ("classique-intuitionniste", "correction-deduction"),
  structures: ("graphe",),
  difficulte: 3,
  niveaux: ("MPI",),
  duree: (1, 15),
))[
  En logique classique, une table de vérité suffit pour montrer qu'une formule n'est pas prouvable. En logique intuitionniste, certaines tautologies classiques comme $x ∨ ¬ x$ ou $¬ ¬ x → x$ ne sont pas prouvables : les _modèles de Kripke_ fournissent une sémantique adaptée pour construire des contre-modèles.

  Soit $V$ un ensemble fini de variables propositionnelles contenant deux variables distinctes $x$ et $y$. Les formules sont construites avec les constantes $⊥$, $⊤$ et les connecteurs $∧$, $∨$, $→$. On note $¬ A$ la formule $A → ⊥$.

  Un _modèle de Kripke_ est un triplet $cal(K) = (S, E, ℓ)$, où $(S, E)$ est un graphe orienté fini non vide sans cycle et $ℓ : S → cal(P)(V)$. On note $a ≤ b$ lorsqu'il existe un chemin de $a$ à $b$, éventuellement de longueur nulle. L'étiquetage $ℓ$ doit vérifier :
  $ ∀ a, b ∈ S, quad a ≤ b ==> ℓ(a) ⊆ ℓ(b). $
  Intuitivement, les sommets représentent des _états de connaissance_ successifs : $ℓ(a)$ est l'ensemble des variables déjà établies en $a$, qui restent acquises dans tout état futur $b ≥ a$.

  On définit par induction la relation « $a$ _réalise_ $A$ », notée $a ⊩ A$ (et $a ⊮ A$ sa négation) :
  - $a ⊩ x$ si et seulement si $x ∈ ℓ(a)$, pour toute variable $x ∈ V$ ;
  - $a ⊩ ⊤$ et $a ⊮ ⊥$ ;
  - $a ⊩ A ∧ B$ si et seulement si $a ⊩ A$ et $a ⊩ B$ ;
  - $a ⊩ A ∨ B$ si et seulement si $a ⊩ A$ ou $a ⊩ B$ ;
  - $a ⊩ A → B$ si et seulement si, pour tout $b ≥ a$, si $b ⊩ A$ alors $b ⊩ B$.

  Dans la clause de l'implication, le sommet $b = a$ est inclus : intuitivement, $a ⊩ A → B$ signifie que, dans l'état actuel ou dans tout état futur où l'on viendrait à établir $A$, on pourra aussi établir $B$.

  #question[
    Exprimer la condition $a ⊩ ¬ A$ à l'aide des sommets accessibles depuis $a$ et de la seule relation $b ⊩ A$. Quelle interprétation intuitive peut-on en donner ?
  ][
    Comme aucun sommet ne réalise $⊥$, la clause de l'implication appliquée à $A → ⊥$ donne :
    $ a ⊩ ¬ A quad ⟺ quad ∀ b ≥ a, quad b ⊮ A. $
    Intuitivement, réaliser $¬ A$ signifie que $A$ ne pourra _jamais_ être établie, ni dans l'état courant ni dans aucun état futur.
  ]

  #question[
    + Que devient la relation $⊩$ dans un modèle à un seul sommet $a$ ?
    + On considère maintenant le modèle à deux sommets suivant, avec $ℓ(a) = ∅$ et $ℓ(b) = {x}$.
      #dessiner-automate(
        (("a", (0, 0), false, false), ("b", (3, 0), false, false)),
        (("a", "b", "", (:)),),
      )
      Pour chacune des formules suivantes, donner l'ensemble des sommets qui la réalisent :
      $ x, quad ¬ x, quad ¬ ¬ x, quad x ∨ ¬ x, quad ¬ ¬ x → x. $
      Peut-on avoir à la fois $a ⊮ A$ et $a ⊮ ¬ A$ ?
  ][
    + Dans un modèle à un seul sommet $a$, le seul sommet $b ≥ a$ est $a$ lui-même. La clause de l'implication devient « si $a ⊩ A$ alors $a ⊩ B$ ». Par induction immédiate sur les formules, la réalisation en $a$ coïncide exactement avec la valuation booléenne classique $v$ définie par $v(x) = 1 ⟺ x ∈ ℓ(a)$.

    + #align(center, tableau(
        columns: (auto,) * 6,
        table.header([*Formule*], [$x$], [$¬ x$], [$¬ ¬ x$], [$x ∨ ¬ x$], [$¬ ¬ x → x$]),
        [*Sommets qui la réalisent*],
        [${b}$],
        [$∅$],
        [${a, b}$],
        [${b}$],
        [${b}$],
      ))
      En $a$, la variable $x$ n'est pas encore établie ($a ⊮ x$), mais elle l'est dans l'état futur $b ≥ a$, donc $a ⊮ ¬ x$ (et $b ⊮ ¬ x$ également). Ainsi, aucun sommet ne réalise $¬ x$, donc $a$ et $b$ réalisent tous deux $¬ ¬ x$ d'après la question 1.

    En revanche, $a ⊮ x ∨ ¬ x$ (car $a ⊮ x$ et $a ⊮ ¬ x$), et $a ⊮ ¬ ¬ x → x$ (en prenant $a$ lui-même dans la clause de l'implication, puisque $a ⊩ ¬ ¬ x$ mais $a ⊮ x$). En particulier, on a bien $a ⊮ x$ et $a ⊮ ¬ x$ : une formule peut ne pas être encore établie sans que sa négation le soit.
  ]

  #question[
    Montrer par induction sur la structure de $A$ la propriété de _persistance_ : pour tout modèle de Kripke et tous sommets $a ≤ b$, si $a ⊩ A$ alors $b ⊩ A$.
  ][
    On démontre par induction sur $A$ la propriété énoncée, simultanément pour tous les modèles et tous les couples $a ≤ b$.

    - *Variable $x$* : c'est la condition de croissance $ℓ(a) ⊆ ℓ(b)$.
    - *Constantes* : le cas $⊤$ est immédiat, et l'hypothèse $a ⊩ ⊥$ est impossible.
    - *Conjonction et disjonction* : supposons la propriété établie pour $B$ et $C$. Si $a ⊩ B ∧ C$, alors $a$ réalise $B$ et $C$, donc $b$ aussi par hypothèse d'induction. Si $a ⊩ B ∨ C$, alors $a$ réalise l'une des deux sous-formules, que $b$ réalise aussi par hypothèse d'induction.
    - *Implication* : si $a ⊩ B → C$, considérons un sommet $c ≥ b$ tel que $c ⊩ B$. Par transitivité de $≤$, on a $a ≤ c$, donc la définition de $a ⊩ B → C$ donne $c ⊩ C$. Ainsi $b ⊩ B → C$.
  ]

    On écrit $a ⊩ Γ$ lorsque $a$ réalise toutes les formules de $Γ$. On note $Γ scripts(⊨)_K A$ si, pour tout modèle de Kripke et tout sommet $a$, $a ⊩ Γ$ entraîne $a ⊩ A$ ; on dit alors que le séquent $Γ ⊢ A$ est _valide_. Une règle d'inférence est _correcte_ si la validité de ses prémisses entraîne celle de sa conclusion.

    On note $Γ scripts(⊢)_i A$ lorsque le séquent est prouvable en déduction naturelle intuitionniste (règles usuelles et élimination de $⊥$, sans tiers exclu ni raisonnement par l'absurde).

  #question[
    + Montrer que les règles d'introduction de l'implication ($scripts(→)_i$), d'élimination de l'implication ($scripts(→)_e$) et d'élimination du faux ($⊥_e$) sont correctes pour la sémantique de Kripke.
    + En admettant la correction des autres règles intuitionnistes, en déduire par induction sur l'arbre de preuve que :
      $ Γ scripts(⊢)_i A ==> Γ scripts(⊨)_K A. $
  ][
    + - *Pour $scripts(→)_i$* : supposons $Γ, A scripts(⊨)_K B$, et soient un modèle et un sommet $a$ tels que $a ⊩ Γ$. Pour tout $b ≥ a$, la persistance (question 3) donne $b ⊩ Γ$. Si de plus $b ⊩ A$, alors $b ⊩ Γ, A$, donc la prémisse donne $b ⊩ B$. Ainsi $a ⊩ A → B$, d'où $Γ scripts(⊨)_K A → B$.
      - *Pour $scripts(→)_e$* : supposons $Γ scripts(⊨)_K A$ et $Γ scripts(⊨)_K A → B$. Tout sommet $a$ réalisant $Γ$ réalise $A$ et $A → B$. En prenant $b = a$ dans la clause de l'implication, on obtient $a ⊩ B$.
      - *Pour $⊥_e$* : supposons $Γ scripts(⊨)_K ⊥$. Aucun sommet ne peut réaliser $Γ$, sinon il réaliserait $⊥$. L'implication « $a ⊩ Γ ==> a ⊩ A$ » est donc vacuement vraie pour toute formule $A$, d'où $Γ scripts(⊨)_K A$.

    + On raisonne par induction sur l'arbre d'une preuve intuitionniste de $Γ scripts(⊢)_i A$. Les axiomes (règles sans prémisse) produisent des séquents valides. Si la dernière règle appliquée a des prémisses valides par hypothèse d'induction, sa correction assure la validité de sa conclusion. On obtient donc $Γ scripts(⊨)_K A$.
  ]

  #question[
    À l'aide des questions 2 et 4, montrer que $x ∨ ¬ x$ et $¬ ¬ x → x$ ne sont pas prouvables en logique intuitionniste. Peut-on obtenir un contre-modèle à un seul sommet ? Que peut-on en conclure concernant la complétude de la logique intuitionniste pour la sémantique booléenne usuelle ?
  ][
    Si l'une de ces deux formules était prouvable en logique intuitionniste, la correction (question 4) imposerait qu'elle soit réalisée en tout sommet de tout modèle de Kripke. Or le sommet $a$ du modèle à deux sommets de la question 2 ne réalise ni $x ∨ ¬ x$, ni $¬ ¬ x → x$. Aucune des deux n'est donc prouvable.

    Un modèle à un seul sommet ne suffit pas : d'après la question 2.1, la réalisation y coïncide avec une valuation booléenne classique, qui valide toujours les tautologies $x ∨ ¬ x$ et $¬ ¬ x → x$.

    Ces deux formules étant des tautologies booléennes mais non prouvables en logique intuitionniste, la déduction naturelle intuitionniste n'est pas complète pour la sémantique booléenne usuelle.
  ]

  #question[
    #if est-corrige() { colbreak() }
    + Montrer que $(¬ A ∨ ¬ B) → ¬ (A ∧ B)$ est prouvable en logique intuitionniste.
    + Pour étudier la réciproque $¬ (A ∧ B) → (¬ A ∨ ¬ B)$, on considère le modèle suivant, avec $ℓ(r) = ∅$, $ℓ(s) = {x}$ et $ℓ(t) = {y}$ :
      #dessiner-automate(
        (("r", (0, 0), false, false), ("s", (3, 1), false, false), ("t", (3, -1), false, false)),
        (("r", "s", "", (:)), ("r", "t", "", (:))),
      )
      Déterminer les sommets qui réalisent $¬ (x ∧ y)$, $¬ x$, $¬ y$ et $¬ x ∨ ¬ y$, puis en déduire que la réciproque n'est pas prouvable en logique intuitionniste.
  ][
    + Supposons $¬ A ∨ ¬ B$ et $A ∧ B$. L'élimination de $∧$ donne $A$ et $B$. On raisonne par cas sur $¬ A ∨ ¬ B$ : dans le cas $¬ A$, l'élimination de $→$ avec $A$ donne $⊥$ ; dans le cas $¬ B$, on obtient de même $⊥$ avec $B$. Deux introductions de $→$ donnent successivement $¬ (A ∧ B)$ puis $(¬ A ∨ ¬ B) → ¬ (A ∧ B)$.

    + #align(center, tableau(
        columns: (auto,) * 5,
        table.header([*Formule*], [$¬ (x ∧ y)$], [$¬ x$], [$¬ y$], [$¬ x ∨ ¬ y$]),
        [*Sommets qui la réalisent*],
        [${r, s, t}$],
        [${t}$],
        [${s}$],
        [${s, t}$],
      ))
      Aucun sommet ne réalise $x ∧ y$ (les deux futurs $s$ et $t$ sont incompatibles), donc tous les sommets réalisent $¬ (x ∧ y)$. En revanche, $r$ peut atteindre $s$ (qui réalise $x$) et $t$ (qui réalise $y$), donc $r ⊮ ¬ x$ et $r ⊮ ¬ y$, d'où $r ⊮ ¬ x ∨ ¬ y$.

      Ainsi $r ⊮ ¬ (x ∧ y) → (¬ x ∨ ¬ y)$. Par correction, la réciproque $¬ (A ∧ B) → (¬ A ∨ ¬ B)$ n'est pas prouvable en général en logique intuitionniste.
  ]

  #question[
    Un modèle est une _chaîne_ si, pour tous sommets $a$ et $b$, on a $a ≤ b$ ou $b ≤ a$.
    + Montrer que, dans toute chaîne, chaque sommet réalise $¬ (A ∧ B) → (¬ A ∨ ¬ B)$, quelles que soient les formules $A$ et $B$ _(indication : pour un sommet $b$ réalisant $¬ (A ∧ B)$, raisonner par l'absurde en supposant $b ⊮ ¬ A$ et $b ⊮ ¬ B$)_.
    + Peut-on se limiter aux chaînes pour trouver un contre-modèle à toute formule non prouvable en logique intuitionniste ?
  ][
    + Soit $a$ un sommet d'une chaîne. Pour établir l'implication en $a$, considérons $b ≥ a$ tel que $b ⊩ ¬ (A ∧ B)$.

    Supposons par l'absurde que $b ⊮ ¬ A$ et $b ⊮ ¬ B$. Par la question 1, il existe $c ≥ b$ réalisant $A$ et $d ≥ b$ réalisant $B$. Comme le modèle est une chaîne, $c$ et $d$ sont comparables :
    - si $c ≤ d$, la persistance donne $d ⊩ A$, donc $d ⊩ A ∧ B$ ;
    - si $d ≤ c$, la persistance donne $c ⊩ B$, donc $c ⊩ A ∧ B$.
    Dans les deux cas, un sommet accessible depuis $b$ réalise $A ∧ B$, ce qui contredit $b ⊩ ¬ (A ∧ B)$.

    Ainsi $b ⊩ ¬ A$ ou $b ⊩ ¬ B$, donc $b ⊩ ¬ A ∨ ¬ B$. Cela montre $a ⊩ ¬ (A ∧ B) → (¬ A ∨ ¬ B)$.

    + Non : la formule $¬ (x ∧ y) → (¬ x ∨ ¬ y)$ est réalisée en tout sommet de toute chaîne, alors qu'elle n'est pas prouvable en logique intuitionniste d'après la question 6. Les chaînes ne suffisent donc pas ; il faut des modèles avec branchements (comme celui de la question 6, où deux futurs incomparables permettent d'établir $x$ ou $y$ séparément sans jamais établir $x ∧ y$).
  ]
]
