#import "/load.typ": exercice, logique, question
#import logique: arbre, sequent
#import "@preview/curryst:0.6.0": prooftree, rule

#let ex = exercice(
  colonnes: 2,
  meta: (
    titre: "Lois de De Morgan",
    chapitres: ("logique",),
    competences: ("derivation-sequent", "classique-intuitionniste"),
    difficulte: 2,
    niveaux: ("MPI",),
    source: "exos-src/exos/proof/morgan/morgan.tex",
  ),
)[
  Soient $A$ et $B$ deux formules propositionnelles. Prouver les séquents suivants en déduction naturelle intuitionniste pour les trois premières questions, puis en logique classique pour la quatrième.

  #question[Prouver #sequent(($¬ A ∨ ¬ B$, $¬ (A ∧ B)$), logique: $i$).][
    On pose $Γ = {¬ A ∨ ¬ B, A ∧ B}$.
    #arbre[#prooftree(rule(
      name: [$¬_i$],
      rule(
        name: [$∨_e$],
        rule(
          name: [$¬_e$],
          rule(name: [$∧_e^g$], rule(name: [ax], [$Γ, ¬ A ⊢ A ∧ B$]), [$Γ, ¬ A ⊢ A$]),
          rule(name: [ax], [$Γ, ¬ A ⊢ ¬ A$]),
          [$Γ, ¬ A ⊢ ⊥$],
        ),
        rule(
          name: [$¬_e$],
          rule(name: [$∧_e^d$], rule(name: [ax], [$Γ, ¬ B ⊢ A ∧ B$]), [$Γ, ¬ B ⊢ B$]),
          rule(name: [ax], [$Γ, ¬ B ⊢ ¬ B$]),
          [$Γ, ¬ B ⊢ ⊥$],
        ),
        rule(name: [ax], [$Γ ⊢ ¬ A ∨ ¬ B$]),
        [$Γ ⊢ ⊥$],
      ),
      [$¬ A ∨ ¬ B ⊢ ¬ (A ∧ B)$],
    ))]
  ]

  #question[Prouver #sequent(($¬ (A ∨ B)$, $¬ A ∧ ¬ B$), logique: $i$).][
    #arbre[#prooftree(rule(
      name: [$∧_i$],
      rule(
        name: [$¬_i$],
        rule(
          name: [$¬_e$],
          rule(name: [$∨_i^g$], rule(name: [ax], [$¬ (A ∨ B), A ⊢ A$]), [$¬ (A ∨ B), A ⊢ A ∨ B$]),
          rule(name: [ax], [$¬ (A ∨ B), A ⊢ ¬ (A ∨ B)$]),
          [$¬ (A ∨ B), A ⊢ ⊥$],
        ),
        [$¬ (A ∨ B) ⊢ ¬ A$],
      ),
      rule(
        name: [$¬_i$],
        rule(
          name: [$¬_e$],
          rule(name: [$∨_i^d$], rule(name: [ax], [$¬ (A ∨ B), B ⊢ B$]), [$¬ (A ∨ B), B ⊢ A ∨ B$]),
          rule(name: [ax], [$¬ (A ∨ B), B ⊢ ¬ (A ∨ B)$]),
          [$¬ (A ∨ B), B ⊢ ⊥$],
        ),
        [$¬ (A ∨ B) ⊢ ¬ B$],
      ),
      [$¬ (A ∨ B) ⊢ ¬ A ∧ ¬ B$],
    ))]
  ]

  #question[Prouver #sequent(($¬ A ∧ ¬ B$, $¬ (A ∨ B)$), logique: $i$).][
    On pose $Γ = {¬ A ∧ ¬ B, A ∨ B}$.
    #arbre[#prooftree(rule(
      name: [$¬_i$],
      rule(
        name: [$∨_e$],
        rule(
          name: [$¬_e$],
          rule(name: [ax], [$Γ, A ⊢ A$]),
          rule(name: [$∧_e^g$], rule(name: [ax], [$Γ, A ⊢ ¬ A ∧ ¬ B$]), [$Γ, A ⊢ ¬ A$]),
          [$Γ, A ⊢ ⊥$],
        ),
        rule(
          name: [$¬_e$],
          rule(name: [ax], [$Γ, B ⊢ B$]),
          rule(name: [$∧_e^d$], rule(name: [ax], [$Γ, B ⊢ ¬ A ∧ ¬ B$]), [$Γ, B ⊢ ¬ B$]),
          [$Γ, B ⊢ ⊥$],
        ),
        rule(name: [ax], [$Γ ⊢ A ∨ B$]),
        [$Γ ⊢ ⊥$],
      ),
      [$¬ A ∧ ¬ B ⊢ ¬ (A ∨ B)$],
    ))]
  ]

  #question[
    Prouver #sequent(($¬ (A ∧ B)$, $¬ A ∨ ¬ B$), logique: $c$) avec le tiers exclu.
  ][
    On pose $φ = ¬ (A ∧ B)$ et on raisonne par cas sur $A ∨ ¬ A$ :
    #arbre[#prooftree(rule(
      name: [$∨_e$],
      rule(
        name: [$∨_i^d$],
        rule(
          name: [$¬_i$],
          rule(
            name: [$¬_e$],
            rule(
              name: [$∧_i$],
              rule(name: [ax], [$φ, A, B ⊢ A$]),
              rule(name: [ax], [$φ, A, B ⊢ B$]),
              [$φ, A, B ⊢ A ∧ B$],
            ),
            rule(name: [ax], [$φ, A, B ⊢ φ$]),
            [$φ, A, B ⊢ ⊥$],
          ),
          [$φ, A ⊢ ¬ B$],
        ),
        [$φ, A ⊢ ¬ A ∨ ¬ B$],
      ),
      rule(name: [$∨_i^g$], rule(name: [ax], [$φ, ¬ A ⊢ ¬ A$]), [$φ, ¬ A ⊢ ¬ A ∨ ¬ B$]),
      rule(name: [te], [$φ ⊢ A ∨ ¬ A$]),
      [$¬ (A ∧ B) ⊢ ¬ A ∨ ¬ B$],
    ))]
  ]
]
