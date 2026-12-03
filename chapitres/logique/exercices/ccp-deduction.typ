#import "/load.typ": exercice, formules-reparties, logique, question
#import logique: arbre, rappel-regles, regles, sequent
#import "@preview/curryst:0.6.0": prooftree, rule

#let ex = exercice(meta: (
  titre: "Exercice CCP (sujet zéro MPI)",
  chapitres: ("logique",),
  competences: ("derivation-sequent", "classique-intuitionniste"),
  difficulte: 2,
  niveaux: ("MPI",),
  source: "exos-src/exos/proof/proof_ccp_mpi_0/proof_ccp_mpi_0.tex",
))[
  Dans tout l'exercice, $A$ et $B$ désignent deux formules propositionnelles quelconques. On rappelle les règles suivantes de la déduction naturelle intuitionniste :
  #rappel-regles(selection: (..regles.constantes.elimination, regles.implication, regles.negation))

  #question[
    Montrer que le séquent #sequent(([], $¬ A → (A → ⊥)$)) est dérivable, en explicitant un arbre de preuve.
  ][
    #arbre[#prooftree(rule(
      name: [$scripts(→)_i$],
      rule(
        name: [$scripts(→)_i$],
        rule(
          name: [$¬_e$],
          rule(name: [ax], [$¬ A, A ⊢ A$]),
          rule(name: [ax], [$¬ A, A ⊢ ¬ A$]),
          [$¬ A, A ⊢ ⊥$],
        ),
        [$¬ A ⊢ A → ⊥$],
      ),
      [$⊢ ¬ A → (A → ⊥)$],
    ))]
  ]

  #question[
    Montrer que le séquent #sequent(([], $(A → ⊥) → ¬ A$)) est dérivable, en explicitant un arbre de preuve.
  ][
    #arbre[#prooftree(rule(
      name: [$scripts(→)_i$],
      rule(
        name: [$¬_i$],
        rule(
          name: [$scripts(→)_e$],
          rule(name: [ax], [$A → ⊥, A ⊢ A → ⊥$]),
          rule(name: [ax], [$A → ⊥, A ⊢ A$]),
          [$A → ⊥, A ⊢ ⊥$],
        ),
        [$A → ⊥ ⊢ ¬ A$],
      ),
      [$⊢ (A → ⊥) → ¬ A$],
    ))]
  ]

  #question[
    Donner une règle d'introduction du connecteur $∧$ ainsi que deux règles d'élimination de $∧$. Montrer que le séquent #sequent(([], $(¬ A → (A → ⊥)) ∧ ((A → ⊥) → ¬ A)$)) est dérivable.
  ][
    Les règles de la conjonction sont :
    #rappel-regles(axiome: none, selection: (regles.conjonction,))
    En abrégeant les arbres de preuve des deux questions précédentes par Q1 et Q2 :
    #arbre[#prooftree(rule(
      name: [$∧_i$],
      rule(name: [Q1], [$⊢ ¬ A → (A → ⊥)$]),
      rule(name: [Q2], [$⊢ (A → ⊥) → ¬ A$]),
      [$⊢ (¬ A → (A → ⊥)) ∧ ((A → ⊥) → ¬ A)$],
    ))]

    #underline[Remarque] :  ces trois questions montrent que $¬ A$ et $A → ⊥$ sont équivalentes dès la logique intuitionniste. C'est pourquoi certains systèmes définissent directement $¬ A$ comme abréviation de $A → ⊥$.
  ]

  #question[
    On considère la loi de Peirce $P = ((A → B) → A) → A$. Montrer que $⊨ P$, c'est-à-dire que $P$ est une tautologie.
  ][
    Pour toute valuation $v$, la valeur de $P$ ne dépend que des valeurs de vérité de $A$ et de $B$. On dresse la table de vérité en utilisant $X → Y ≡ ¬ X ∨ Y$ :
    #align(center, table(
      columns: 5,
      align: center,
      inset: 0.5em,
      table.header([$v(A)$], [$v(B)$], [$φ = A → B$], [$ψ = φ → A$], [$P = ψ → A$]),
      [0], [0], [1], [0], [1],
      [0], [1], [1], [0], [1],
      [1], [0], [0], [1], [1],
      [1], [1], [1], [1], [1],
    ))
    Ainsi $v(P) = 1$ pour toute valuation $v$, donc $⊨ P$. Par correction de la déduction naturelle, on peut aussi déduire ce résultat de la question suivante.
  ]

  #question[
    Pour prouver le séquent #sequent(([], $((A → B) → A) → A$), logique: $c$), il est nécessaire d'utiliser la règle classique du raisonnement par l'absurde raa (notée $⊥_c$ dans le sujet original) ou une règle équivalente, ce que l'on fait ci-dessous. Il n'y aura pas besoin de la réutiliser. Terminer la dérivation, où $Γ = {(A → B) → A, ¬ A}$ :
    #arbre[#prooftree(rule(
      name: [$scripts(→)_i$],
      rule(
        name: [raa],
        rule(
          name: [$¬_e$],
          rule(name: [?], [$?$], [$Γ ⊢ A$]),
          rule(name: [ax], [$Γ ⊢ ¬ A$]),
          [$Γ ⊢ ⊥$],
        ),
        [$(A → B) → A ⊢ A$],
      ),
      [$⊢ ((A → B) → A) → A$],
    ))]
  ][
    Il suffit de compléter la branche $Γ ⊢ A$ par :
    #arbre[#prooftree(rule(
      name: [$scripts(→)_e$],
      rule(name: [ax], [$Γ ⊢ (A → B) → A$]),
      rule(
        name: [$scripts(→)_i$],
        rule(
          name: [$⊥_e$],
          rule(
            name: [$¬_e$],
            rule(name: [ax], [$Γ, A ⊢ A$]),
            rule(name: [ax], [$Γ, A ⊢ ¬ A$]),
            [$Γ, A ⊢ ⊥$],
          ),
          [$Γ, A ⊢ B$],
        ),
        [$Γ ⊢ A → B$],
      ),
      [$Γ ⊢ A$],
    ))]
  ]
]
