#import "/load.typ": exercice, logique, question, theoremes
#import "@preview/curryst:0.6.0": prooftree, rule
#import logique: arbre, rappel-regles, regles
#import theoremes: probleme
#import "/chapitres/decidabilite/cours/cours-decidabilite/cours-decidabilite.typ": probleme-arret
#let ex = exercice(
  meta: (
    titre: "Exercice de logique et décidabilité",
    chapitres: ("logique", "deduction-naturelle", "decidabilite-et-classes-de-complexite"),
    langages: ("OCaml",),
    niveaux: ("MPI",),
    difficulte: 1,
    duree: (0, 30),
    mots-cles: ("FNC", "déduction naturelle", "correction"),
  ),
)[
  #question(bareme: 1)[
    Mettre la formule propositionnelle $φ = (x → y) → (z ∧ ¬ x)$ sous forme normale conjonctive.
  ][
    En éliminant les implications ($A → B ≡ ¬ A ∨ B$), puis en appliquant une loi de De Morgan et la double négation :
    $
      φ & ≡ ¬ (¬ x ∨ y) ∨ (z ∧ ¬ x) \
        & ≡ (x ∧ ¬ y) ∨ (z ∧ ¬ x).
    $
    En distribuant $∨$ sur $∧$, puis en simplifiant la clause tautologique $x ∨ ¬ x ≡ ⊤$ :
    $
      φ & ≡ (x ∨ z) ∧ (x ∨ ¬ x) ∧ (¬ y ∨ z) ∧ (¬ y ∨ ¬ x) \
        & ≡ (x ∨ z) ∧ (¬ y ∨ z) ∧ (¬ x ∨ ¬ y).
    $
    On obtient ainsi une FNC équivalente à $φ$. La clause $¬ y ∨ z$ est même redondante et la FNC $(x ∨ z) ∧ (¬ x ∨ ¬ y)$ convient aussi. On peut aussi utiliser une table de vérité en interdisant les valuations qui rendent $φ$ fausse.
  ]

  On rappelle les règles de la logique intuitionniste :
  #rappel-regles(
    selection: (
      regles.implication,
      regles.conjonction,
      regles.disjonction,
      regles.negation,
      ..regles.constantes.elimination,
    ),
    taille: 0.85em,
  )

  #question(bareme: 1)[
    Soient $A$, $B$ et $C$ trois formules propositionnelles. Prouver en déduction naturelle intuitionniste le séquent $(A ∨ B) → C scripts(⊢)_i (A → C) ∧ (B → C)$.
  ][
    Posons $H = (A ∨ B) → C$.
    #arbre[#prooftree(rule(
      name: [$∧_i$],
      rule(
        name: [$scripts(→)_i$],
        rule(
          name: [$scripts(→)_e$],
          rule(name: [ax], [$H, A ⊢ H$]),
          rule(name: [$∨_i^g$], rule(name: [ax], [$H, A ⊢ A$]), [$H, A ⊢ A ∨ B$]),
          [$H, A ⊢ C$],
        ),
        [$H ⊢ A → C$],
      ),
      rule(
        name: [$scripts(→)_i$],
        rule(
          name: [$scripts(→)_e$],
          rule(name: [ax], [$H, B ⊢ H$]),
          rule(name: [$∨_i^d$], rule(name: [ax], [$H, B ⊢ B$]), [$H, B ⊢ A ∨ B$]),
          [$H, B ⊢ C$],
        ),
        [$H ⊢ B → C$],
      ),
      [$H ⊢ (A → C) ∧ (B → C)$],
    ))]
  ]

  #question(bareme: 1)[
    Soient $x$, $y$ et $z$ trois variables propositionnelles. Montrer que le séquent $(x ∧ y) → z ⊢ (x → z) ∧ (y → z)$ n'est pas prouvable en déduction naturelle classique.
  ][
    Considérons la valuation $v$ définie par $v(x) = 1$, $v(y) = 0$ et $v(z) = 0$.
    - On a $v(x ∧ y) = 0$, donc $v((x ∧ y) → z) = 1$.
    - On a $v(x → z) = 0$, donc $v((x → z) ∧ (y → z)) = 0$.

    La valuation $v$ est un modèle de l'hypothèse $(x ∧ y) → z$ et un contre-modèle de la conclusion $(x → z) ∧ (y → z)$, donc $(x ∧ y) → z ⊭ (x → z) ∧ (y → z)$.

    Si l'on avait $(x ∧ y) → z scripts(⊢)_c (x → z) ∧ (y → z)$ alors le théorème de correction de la déduction naturelle classique entraînerait $(x ∧ y) → z ⊨ (x → z) ∧ (y → z)$, ce qui est absurde. Ainsi $(x ∧ y) → z scripts(⊬)_c (x → z) ∧ (y → z)$ (et a fortiori en logique intuitionniste).

    #underline[Remarque] : la valuation $(v(x), v(y), v(z)) = (0, 1, 0)$ convient aussi.
  ]

  #question(bareme: 1.5)[
    On rappelle que le problème @pb-arret est indécidable et on considère le problème @pb-identite :
    #grid(
      columns: (1fr, 1fr),
      column-gutter: 1em,
      align: top,
      [#probleme-arret <pb-arret>],
      [
        #probleme[IDENTITE][
          - Instance : le code source d'une fonction `g : int -> int`.
          - Question : `g` est-elle l'identité (c'est-à-dire pour tout `n`, `g n` termine sans erreur en renvoyant `n`) ?
        ] <pb-identite>
      ],
    )
    Montrer que @pb-identite est indécidable.
  ][
    Montrons $#[@pb-arret] scripts(≤)_m #[@pb-identite]$. À partir d'une instance $(f, x)$ de @pb-arret, on construit le code source de la fonction `g : int -> int` suivante (sans exécuter `f x`) :
    ```ocaml
    let g n = f x; n
    ```
    La transformation $(f, x) ⟼ g$ est calculable (elle consiste à construire le texte de `g` à partir des codes de `f` et `x`). Vérifions qu'elle préserve la réponse :
    - Si `f x` s'arrête en temps fini (en renvoyant une valeur ou sur une erreur) alors `f x` termine sans erreur et, pour tout `n : int`, `g n` termine sans erreur en renvoyant `n` et `g` est une instance positive de @pb-identite.
    - Si `f x` ne s'arrête pas alors `g n` ne termine pour aucun `n : int` et `g` est une instance négative de @pb-identite.

    Ainsi $#[@pb-arret] scripts(≤)_m #[@pb-identite]$. Comme @pb-arret est indécidable, @pb-identite est indécidable.
  ]
]
