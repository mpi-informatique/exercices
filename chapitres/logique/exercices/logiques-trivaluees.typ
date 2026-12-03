#import "/load.typ": exercice, formules-reparties, logique, question, tableau
#import logique: arbre, axiome, regles
#import "@preview/curryst:0.6.0": prooftree, rule

#let ex = exercice(meta: (
  titre: "Déduction naturelle en logique trivaluée",
  chapitres: ("logique",),
  competences: ("systeme-formel", "correction-deduction"),
  difficulte: 3,
  niveaux: ("MPI",),
))[
  Soit $V$ un ensemble de variables propositionnelles. Une _valuation (trivaluée)_ est une fonction $v : V ⟶ {0, 1/2, 1}$ qu'on prolonge aux formules :
  #formules-reparties(
    $v(¬ φ) = 1 - v(φ)$,
    $v(φ ∧ ψ) = min(v(φ), v(ψ))$,
    $v(φ ∨ ψ) = max(v(φ), v(ψ))$,
  )

  #align(center, tableau(
    columns: (auto,) * 3,
    table.header([*Logique*], [*Valeurs désignées*], [*Définition de l'implication*]),
    [Kleene fort ($K_3$)],
    [${1}$],
    [$A → B = ¬ A ∨ B$],
    [Priest ($"LP"$)],
    [${1/2, 1}$],
    [$A → B = ¬ A ∨ B$],
    [Łukasiewicz ($"Ł"_3$)],
    [${1}$],
    [$v(A → B) = min(1, 1 - v(A) + v(B))$],
  ))

  On écrit $Γ scripts(⊨)_L A$ si toute valuation qui donne une valeur désignée à chaque formule de $Γ$ donne aussi une valeur désignée à $A$ dans la logique $L$.

  Une formule $A$ est _satisfiable_ dans $L$ si elle reçoit une valeur désignée pour au moins une valuation. Elle est une _tautologie_ dans $L$ si elle en reçoit une pour toute valuation, ce que l'on note $scripts(⊨)_L A$.

  #question[
    Soit $x$ une variable propositionnelle. Pour chacune des trois valeurs possibles de $v(x)$, calculer $v(x ∨ ¬ x)$ et $v(x ∧ ¬ x)$. Dans chacune des trois logiques, déterminer lesquelles de ces formules sont satisfiables et lesquelles sont des tautologies.
  ][
    #align(center, tableau(
      columns: (auto,) * 3,
      table.header([$v(x)$], [$v(x ∨ ¬ x)$], [$v(x ∧ ¬ x)$]),
      [$0$],
      [$1$],
      [$0$],
      [$1/2$],
      [$1/2$],
      [$1/2$],
      [$1$],
      [$1$],
      [$0$],
    ))
    Dans $K_3$ et $"Ł"_3$, $x ∨ ¬ x$ est satisfiable sans être une tautologie, tandis que $x ∧ ¬ x$ n'est pas satisfiable.
    Dans $"LP"$, $x ∨ ¬ x$ est une tautologie, donc est satisfiable, tandis que $x ∧ ¬ x$ est satisfiable pour $v(x) = 1/2$ sans être une tautologie.
  ]

  #question[
    Une table SQL `resultats` contient une colonne `note` qui peut être `NULL` si non renseignée. Une comparaison `note = 10` peut prendre trois valeurs : $0$ (faux), $1$ (vrai) ou $1/2$ (_inconnu_), si `note` est `NULL`. Les opérateurs `AND`, `OR` et `NOT` s'évaluent alors comme pour une valuation trivaluée et `WHERE` conserve uniquement les lignes pour lesquelles la condition vaut 1.

    Parmi les lignes où `note` vaut `10`, `12` ou `NULL`, lesquelles sont conservées par la requête suivante ? Donner une condition équivalente avec `IS NOT NULL`.

    ```sql
    SELECT * FROM resultats WHERE note = 10 OR NOT (note = 10)
    ```
  ][
    La condition est de la forme $x ∨ ¬ x$. Elle vaut $1$ lorsque `note` vaut `10` ou `12`, et $1/2$ lorsque `note` vaut `NULL`. Seules les lignes dont la note est renseignée sont conservées. On peut donc écrire `WHERE note IS NOT NULL`.
  ]

  #question[
    + Montrer que $K_3$ n'a aucune tautologie.
    + Donner une tautologie de $"Ł"_3$.
    + Montrer que toute formule est satisfiable dans $"LP"$.
  ][
    + On note $v_m$ la valuation qui donne la valeur $1/2$ à toutes les variables. On montre par induction sur la structure de $A$ que $v_m (A) = 1/2$ pour toute formule $A$ de $K_3$.

      Si $A$ est une variable alors $v_m (A) = 1/2$ par définition. Si $A = ¬ B$ alors $v_m (B) = 1/2$ par hypothèse d'induction et la négation laisse $1/2$ fixe. Si $A$ est de la forme $B ∧ C$ ou $B ∨ C$ alors $v_m (B) = v_m (C) = 1/2$ par hypothèse d'induction. Leur minimum et leur maximum valent donc $1/2$. Enfin, si $A = B → C$ alors $v_m (A) = max(1 - v_m (B), v_m (C)) = 1/2$.

      Comme seule la valeur $1$ est désignée dans $K_3$, aucune formule n'est une tautologie.
    + La formule $p → p$ est une tautologie de $"Ł"_3$, car, pour toute valuation $v$ :
      $ v(p → p) = min(1, 1 - v(p) + v(p)) = 1. $
    + Les connecteurs de $"LP"$ ont les mêmes tables que ceux de $K_3$. L'induction de la première sous-question donne donc aussi $v_m (A) = 1/2$ pour toute formule $A$ de $"LP"$. Comme $1/2$ y est une valeur désignée, cette valuation satisfait toutes les formules. En particulier, toute formule est satisfiable dans $"LP"$.
  ]

  On passe à la déduction naturelle pour $K_3$ et $"LP"$. Dans les schémas suivants, $Γ$ est un ensemble d'hypothèses et $X$, $Y$, $Z$ sont des formules quelconques.

  #block(breakable: false)[
    *Règles communes aux deux systèmes*
    #formules-reparties(
      prooftree(axiome),
      ..regles.conjonction.introduction.map(prooftree),
      ..regles.conjonction.elimination.map(prooftree),
      ..regles.disjonction.introduction.map(prooftree),
    )
    #formules-reparties(
      prooftree(regles.disjonction.elimination.first()),
      prooftree(rule(name: [$¬¬_i$], [$Γ ⊢ X$], [$Γ ⊢ ¬ ¬ X$])),
      prooftree(rule(name: [$¬¬_e$], [$Γ ⊢ ¬ ¬ X$], [$Γ ⊢ X$])),
    )
    #formules-reparties(
      prooftree(rule(name: [$"dm"_∧$], [$Γ ⊢ ¬ (X ∧ Y)$], [$Γ ⊢ ¬ X ∨ ¬ Y$])),
      prooftree(rule(name: [$"dm"_∧^(-1)$], [$Γ ⊢ ¬ X ∨ ¬ Y$], [$Γ ⊢ ¬ (X ∧ Y)$])),
      prooftree(rule(name: [$"dm"_∨$], [$Γ ⊢ ¬ (X ∨ Y)$], [$Γ ⊢ ¬ X ∧ ¬ Y$])),
      prooftree(rule(name: [$"dm"_∨^(-1)$], [$Γ ⊢ ¬ X ∧ ¬ Y$], [$Γ ⊢ ¬ (X ∨ Y)$])),
    )

    *Règle propre à chaque système*
    #formules-reparties(
      [*$K_3$* : explosion],
      prooftree(rule(name: [expl], [$Γ ⊢ X$], [$Γ ⊢ ¬ X$], [$Γ ⊢ Y$])),
      [*$"LP"$* : tiers exclu],
      prooftree(rule(name: [te], [$Γ ⊢ X ∨ ¬ X$])),
    )
  ]
  On note $Γ scripts(⊢)_L A$ si le séquent est dérivable dans le système $L$. On admet la correction des deux systèmes : tout séquent dérivable est valide dans la sémantique correspondante.

  #question[
    Justifier que la règle $∨_e$ (raisonnement par cas) est correcte dans les deux logiques. Construire une dérivation commune du séquent
    $ (A ∧ C) ∨ (B ∧ D) ⊢ C ∨ D. $
  ][
    On suppose valides les trois prémisses de $∨_e$ : $Γ, A ⊨ X$, $Γ, B ⊨ X$ et $Γ ⊨ A ∨ B$. Soit $v$ une valuation qui donne une valeur désignée à chaque formule de $Γ$. La troisième prémisse donne que $v(A ∨ B)$ est désignée. Au moins l'une des valeurs $v(A)$ et $v(B)$ est donc désignée, puisque le maximum vaut l'une d'entre elles. La prémisse correspondante donne alors que $v(X)$ est désignée.

    On note $Γ = {(A ∧ C) ∨ (B ∧ D)}$.
    #arbre[#prooftree(rule(
      name: [$∨_e$],
      rule(
        name: [$∨_i^g$],
        rule(name: [$∧_e^d$], rule(name: [ax], [$Γ, A ∧ C ⊢ A ∧ C$]), [$Γ, A ∧ C ⊢ C$]),
        [$Γ, A ∧ C ⊢ C ∨ D$],
      ),
      rule(
        name: [$∨_i^d$],
        rule(name: [$∧_e^d$], rule(name: [ax], [$Γ, B ∧ D ⊢ B ∧ D$]), [$Γ, B ∧ D ⊢ D$]),
        [$Γ, B ∧ D ⊢ C ∨ D$],
      ),
      rule(name: [ax], [$Γ ⊢ (A ∧ C) ∨ (B ∧ D)$]),
      [$Γ ⊢ C ∨ D$],
    ))]
  ]

  #question[
    On note $x$ et $y$ deux variables distinctes. Pour chacun des séquents $⊢ x ∨ ¬ x$ et $x, ¬ x ⊢ y$, donner une dérivation dans l'un des systèmes et un contre-modèle dans l'autre. Expliquer pourquoi un contre-modèle suffit à exclure l'existence d'une dérivation.
  ][
    Dans $"LP"$, le tiers exclu donne directement le premier séquent. Dans $K_3$, la valuation $v(x) = 1/2$ donne $v(x ∨ ¬ x) = 1/2$, une valeur qui n'est pas désignée.

    Dans $K_3$, on applique l'explosion à deux axiomes d'hypothèse :
    #arbre[#prooftree(rule(
      name: [expl],
      rule(name: [ax], [$x, ¬ x ⊢ x$]),
      rule(name: [ax], [$x, ¬ x ⊢ ¬ x$]),
      [$x, ¬ x ⊢ y$],
    ))]
    Dans $"LP"$, si $v(x) = 1/2$ et $v(y) = 0$ alors les deux hypothèses valent $1/2$ et sont désignées, tandis que $y$ ne l'est pas.

    Par correction, si un séquent était dérivable dans un système alors il serait valide dans la sémantique correspondante. Un contre-modèle exclut donc toute dérivation dans ce système.
  ]

  #question[
    Dans $K_3$, dériver $x ∨ y, ¬ x ⊢ y$ par un raisonnement par cas. Le séquent est-il dérivable dans $"LP"$ ?
  ][
    On note $Γ = {x ∨ y, ¬ x}$. Dans le cas $x$, l'explosion donne $y$. Dans le cas $y$, on a déjà la conclusion.
    #arbre[#prooftree(rule(
      name: [$∨_e$],
      rule(name: [expl], rule(name: [ax], [$Γ, x ⊢ x$]), rule(name: [ax], [$Γ, x ⊢ ¬ x$]), [$Γ, x ⊢ y$]),
      rule(name: [ax], [$Γ, y ⊢ y$]),
      rule(name: [ax], [$Γ ⊢ x ∨ y$]),
      [$Γ ⊢ y$],
    ))]
    Dans $"LP"$, si $v(x) = 1/2$ et $v(y) = 0$ alors $x ∨ y$ et $¬ x$ valent $1/2$, tandis que $y$ vaut $0$. Le séquent n'est donc pas dérivable dans $"LP"$.
  ]

  #question[
    On considère les deux règles suivantes pour l'implication.
    #formules-reparties(
      prooftree(rule(name: [$scripts(→)_i$], [$Γ, A ⊢ B$], [$Γ ⊢ A → B$])),
      prooftree(rule(name: [$scripts(→)_e$], [$Γ ⊢ A$], [$Γ ⊢ A → B$], [$Γ ⊢ B$])),
    )
    Montrer comment obtenir $scripts(→)_i$ avec les règles de $"LP"$ et $scripts(→)_e$ avec celles de $K_3$. Dans chaque logique, donner un exemple montrant que l'autre règle ne peut pas être ajoutée.
  ][
    Dans $"LP"$, on suppose que l'on dispose d'une dérivation de $Γ, A ⊢ B$. On applique $∨_e$ au tiers exclu :
    #arbre[#prooftree(rule(
      name: [$∨_e$],
      rule(name: [$∨_i^d$], [$Γ, A ⊢ B$], [$Γ, A ⊢ ¬ A ∨ B$]),
      rule(name: [$∨_i^g$], rule(name: [ax], [$Γ, ¬ A ⊢ ¬ A$]), [$Γ, ¬ A ⊢ ¬ A ∨ B$]),
      rule(name: [te], [$Γ ⊢ A ∨ ¬ A$]),
      [$Γ ⊢ ¬ A ∨ B$],
    ))]
    La ligne $Γ, A ⊢ B$ représente la dérivation supposée donnée. Pour $scripts(→)_e$, on prend $Γ = {x, x → y}$. Les deux prémisses sont dérivables par l'axiome. La conclusion ne l'est pas : si $v(x) = 1/2$ et $v(y) = 0$ alors $v(x → y) = 1/2$.

    #block(breakable: false)[
      Dans $K_3$, on suppose que l'on dispose de dérivations de $Γ ⊢ A$ et de $Γ ⊢ ¬ A ∨ B$. On utilise la première sous l'hypothèse supplémentaire $¬ A$ et on applique $∨_e$ à la seconde :
      #arbre[#prooftree(rule(
        name: [$∨_e$],
        rule(name: [expl], [$Γ, ¬ A ⊢ A$], rule(name: [ax], [$Γ, ¬ A ⊢ ¬ A$]), [$Γ, ¬ A ⊢ B$]),
        rule(name: [ax], [$Γ, B ⊢ B$]),
        [$Γ ⊢ ¬ A ∨ B$],
        [$Γ ⊢ B$],
      ))]
    ]
    On peut ajouter $¬ A$ au contexte à chaque nœud de la dérivation de $Γ ⊢ A$ : les règles restent applicables. Pour $scripts(→)_i$, l'axiome $x ⊢ x$ donnerait $⊢ x → x$, alors que $x → x$ vaut $1/2$ lorsque $x$ vaut $1/2$.
  ]

  // #question[
  //   Dans $"Ł"_3$, la formule $A → B$ est-elle équivalente à $¬ A ∨ B$ ? Pour quelles valeurs de $v(A)$ et $v(B)$ ces deux formules donnent-elles des valeurs différentes ? Montrer que $x → x$ est une tautologie de $"Ł"_3$, puis en déduire, à l'aide de $v_m$, que $→$ ne peut pas s'exprimer avec les seuls connecteurs $¬$, $∧$ et $∨$.
  // ][
  //   Lorsque $v(A)$ vaut $0$ ou $1$, les deux formules valent respectivement $1$ ou $v(B)$. Lorsque $v(B)$ vaut $0$ ou $1$, elles valent respectivement $1 - v(A)$ ou $1$. Dans le cas restant, $v(A) = v(B) = 1/2$, la formule $¬ A ∨ B$ vaut $1/2$ et $A → B$ vaut $1$.

  //   On a toujours $v(x → x) = min(1, 1 - v(x) + v(x)) = 1$. S'il existait une formule $F(x, y)$ en $¬$, $∧$ et $∨$ qui exprime $x → y$ alors $F(x, x)$ exprimerait $x → x$. Or $v_m (F(x, x)) = 1/2$ et $v_m (x → x) = 1$.
  // ]

  #question[
    Le modus ponens $A, A → B scripts(⊨)_("Ł"_3) B$ est-il valide ? Si $A scripts(⊨)_("Ł"_3) B$, la formule $A → B$ est-elle nécessairement une tautologie ? On pourra prendre pour $A$ une formule insatisfiable.
  ][
    Si $v(A) = 1$ alors $v(A → B) = v(B)$. Le modus ponens est donc valide.

    On prend $A = x ∧ ¬ x$ et $B = y$, où $x$ et $y$ sont distinctes. On a $A scripts(⊨)_("Ł"_3) B$ car $A$ est insatisfiable. Pourtant, si $v(x) = 1/2$ et $v(y) = 0$ alors $v(A → B) = min(1, 1 - 1/2 + 0) = 1/2$. La règle d'introduction correspondante échoue donc dans $"Ł"_3$.
  ]

  #question[Montrer que, parmi les formules construites à partir des variables avec les seuls connecteurs $¬$, $∧$ et $∨$, les tautologies de $"LP"$ sont exactement les tautologies classiques. On pourra remplacer chaque valeur $1/2$ d'une valuation par $0$ ou $1$ et étudier par induction ce qu'il advient d'une formule dont la valeur était déjà $0$ ou $1$.][
    Soient $v$ une valuation trivaluée et $w$ une valuation classique qui coïncide avec $v$ sur toutes les variables auxquelles $v$ donne $0$ ou $1$. On montre par induction sur $X$ que si $v(X) ∈ {0, 1}$ alors $w(X) = v(X)$. C'est vrai pour les variables par définition de $w$. Pour la négation, si son résultat vaut $0$ ou $1$ alors son opérande vaut aussi $0$ ou $1$, et l'hypothèse d'induction s'applique.

    Si $v(A ∧ B) = 1$ alors les deux opérandes valent $1$. Si $v(A ∧ B) = 0$ alors au moins l'un vaut $0$. Dans les deux cas, les valeurs requises sont conservées par hypothèse d'induction. Pour $∨$, on raisonne de même : une valeur $1$ suffit pour obtenir $1$, tandis que deux valeurs $0$ sont nécessaires pour obtenir $0$.

    Si une formule n'est pas une tautologie dans $"LP"$ alors elle vaut $0$ pour une valuation $v$. Un tel choix de $w$ donne donc aussi $0$ : ce n'est pas une tautologie classique. Réciproquement, un contre-modèle classique est aussi un contre-modèle dans $"LP"$.
  ]
]
