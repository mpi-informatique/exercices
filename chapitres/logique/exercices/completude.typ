#import "/load.typ": exercice, logique, question
#import logique: arbre
#import "@preview/curryst:0.6.0": prooftree, rule

#let ex = exercice(meta: (
  titre: "Complétude de la logique classique",
  chapitres: ("logique",),
  competences: ("derivation-sequent", "correction-deduction"),
  difficulte: 4,
  niveaux: ("MPI",),
  source: "cours-src/logique/deduction/td/td_deduction.tex, section Complétude de la logique classique",
))[
  On souhaite démontrer que la déduction naturelle classique est complète. Soit $V = {x_1, …, x_n}$ l'ensemble des variables propositionnelles. Pour une formule $A$ et une valuation $v$, on pose :
  $ A^v = cases(A & "si" v(A) = 1, ¬ A & "sinon"). $

  On pourra utiliser la règle admissible d'affaiblissement (vue en cours) :
  #arbre[#prooftree(rule(name: [aff], [$Γ ⊢ A$], [$Γ, B ⊢ A$]))]

  #question[
    Soit $A$ une formule et $v$ une valuation. On pose $Γ_v = {x_1^v, x_2^v, …, x_n^v}$. Montrer par induction sur la structure de $A$ que $Γ_v scripts(⊢)_i A^v$.
  ][
    Fixons une valuation $v$. Montrons par induction structurelle sur $A$ la propriété $P(A)$ : « $Γ_v scripts(⊢)_i A^v$ ». Dans les arbres, les feuilles notées HI abrègent les preuves fournies par l'hypothèse d'induction.

    - Si $A = ⊤$, alors $A^v = ⊤$ et $⊤_i$ donne $Γ_v ⊢ ⊤$.
    - Si $A = ⊥$, alors $A^v = ¬ ⊥$ et :
      #arbre[#prooftree(rule(name: [$¬_i$], rule(name: [ax], [$Γ_v, ⊥ ⊢ ⊥$]), [$Γ_v ⊢ ¬ ⊥$]))]
    - Si $A = x_i ∈ V$, alors $x_i^v ∈ Γ_v$ et la règle ax donne $Γ_v ⊢ x_i^v$.
    - Si $A = ¬ B$, on suppose $P(B)$ vraie. Si $v(A) = 1$, alors $B^v = ¬ B = A^v$ et $P(B)$ conclut directement. Sinon, $B^v = B$ et $A^v = ¬ ¬ B$, d'où :
      #arbre[#prooftree(rule(
        name: [$¬_i$],
        rule(
          name: [$¬_e$],
          rule(name: [aff], rule(name: [HI], [$Γ_v ⊢ B$]), [$Γ_v, ¬ B ⊢ B$]),
          rule(name: [ax], [$Γ_v, ¬ B ⊢ ¬ B$]),
          [$Γ_v, ¬ B ⊢ ⊥$],
        ),
        [$Γ_v ⊢ ¬ ¬ B$],
      ))]
    - Si $A = B → C$, on suppose $P(B)$ et $P(C)$ vraies.
      Si $v(A) = 0$, alors $v(B) = 1$, $v(C) = 0$ et $A^v = ¬ (B → C)$, d'où :
      #arbre[#prooftree(rule(
        name: [$¬_i$],
        rule(
          name: [$¬_e$],
          rule(
            name: [$scripts(→)_e$],
            rule(name: [ax], [$Γ_v, B → C ⊢ B → C$]),
            rule(name: [aff], rule(name: [HI], [$Γ_v ⊢ B$]), [$Γ_v, B → C ⊢ B$]),
            [$Γ_v, B → C ⊢ C$],
          ),
          rule(name: [aff], rule(name: [HI], [$Γ_v ⊢ ¬ C$]), [$Γ_v, B → C ⊢ ¬ C$]),
          [$Γ_v, B → C ⊢ ⊥$],
        ),
        [$Γ_v ⊢ ¬ (B → C)$],
      ))]
      Sinon, $v(B) = 0$ ou $v(C) = 1$. Dans le premier cas :
      #arbre[#prooftree(rule(
        name: [$scripts(→)_i$],
        rule(
          name: [$⊥_e$],
          rule(
            name: [$¬_e$],
            rule(name: [ax], [$Γ_v, B ⊢ B$]),
            rule(name: [aff], rule(name: [HI], [$Γ_v ⊢ ¬ B$]), [$Γ_v, B ⊢ ¬ B$]),
            [$Γ_v, B ⊢ ⊥$],
          ),
          [$Γ_v, B ⊢ C$],
        ),
        [$Γ_v ⊢ B → C$],
      ))]
      Dans le second cas :
      #arbre[#prooftree(rule(
        name: [$scripts(→)_i$],
        rule(name: [aff], rule(name: [HI], [$Γ_v ⊢ C$]), [$Γ_v, B ⊢ C$]),
        [$Γ_v ⊢ B → C$],
      ))]
    - Si $A = B ∧ C$, on suppose $P(B)$ et $P(C)$ vraies. Si $v(A) = 1$, alors $v(B) = v(C) = 1$ et :
      #arbre[#prooftree(rule(
        name: [$∧_i$],
        rule(name: [HI], [$Γ_v ⊢ B$]),
        rule(name: [HI], [$Γ_v ⊢ C$]),
        [$Γ_v ⊢ B ∧ C$],
      ))]
      Sinon, $v(B) = 0$ ou $v(C) = 0$. On traite le premier cas, l'autre étant symétrique :
      #arbre[#prooftree(rule(
        name: [$¬_i$],
        rule(
          name: [$¬_e$],
          rule(name: [$∧_e^g$], rule(name: [ax], [$Γ_v, B ∧ C ⊢ B ∧ C$]), [$Γ_v, B ∧ C ⊢ B$]),
          rule(name: [aff], rule(name: [HI], [$Γ_v ⊢ ¬ B$]), [$Γ_v, B ∧ C ⊢ ¬ B$]),
          [$Γ_v, B ∧ C ⊢ ⊥$],
        ),
        [$Γ_v ⊢ ¬ (B ∧ C)$],
      ))]
    - Si $A = B ∨ C$, on suppose $P(B)$ et $P(C)$ vraies. Si $v(A) = 0$, alors $v(B) = v(C) = 0$. Posons $Δ = Γ_v ∪ {B ∨ C}$ :
      #arbre[#prooftree(rule(
        name: [$¬_i$],
        rule(
          name: [$∨_e$],
          rule(
            name: [$¬_e$],
            rule(name: [ax], [$Δ, B ⊢ B$]),
            rule(name: [aff], rule(name: [HI], [$Γ_v ⊢ ¬ B$]), [$Δ, B ⊢ ¬ B$]),
            [$Δ, B ⊢ ⊥$],
          ),
          rule(
            name: [$¬_e$],
            rule(name: [ax], [$Δ, C ⊢ C$]),
            rule(name: [aff], rule(name: [HI], [$Γ_v ⊢ ¬ C$]), [$Δ, C ⊢ ¬ C$]),
            [$Δ, C ⊢ ⊥$],
          ),
          rule(name: [ax], [$Δ ⊢ B ∨ C$]),
          [$Δ ⊢ ⊥$],
        ),
        [$Γ_v ⊢ ¬ (B ∨ C)$],
      ))]
      Si $v(A) = 1$, alors $v(B) = 1$ ou $v(C) = 1$. Le premier cas donne $Γ_v ⊢ B ∨ C$ par $∨_i^g$ sur HI ($Γ_v ⊢ B$), et le second est symétrique.

    On conclut par induction structurelle. On remarque que cette première étape n'utilise aucune règle classique : le tiers exclu n'intervient qu'à la question suivante.
  ]

  #question[
    Soit $x$ une variable et $Γ$ un contexte quelconque. Montrer que, si $Γ, x scripts(⊢)_c A$ et $Γ, ¬ x scripts(⊢)_c A$, alors $Γ scripts(⊢)_c A$.
  ][
    On applique l'élimination de la disjonction au tiers exclu :
    #arbre[#prooftree(rule(
      name: [$∨_e$],
      [$Γ, x ⊢ A$],
      [$Γ, ¬ x ⊢ A$],
      rule(name: [te], [$Γ ⊢ x ∨ ¬ x$]),
      [$Γ ⊢ A$],
    ))]
  ]

  #question[
    En déduire que si $A$ est une tautologie alors $scripts(⊢)_c A$, puis $Γ scripts(⊢)_c A$ pour tout contexte $Γ$.
  ][
    Supposons que $A$ soit une tautologie. Pour $0 ≤ i ≤ n$ et une valuation $v$, posons $Γ_(v, i) = {x_1^v, …, x_i^v}$. Montrons par récurrence descendante sur $i$ la propriété : « pour toute valuation $v$, $Γ_(v, i) scripts(⊢)_c A$ ».

    Pour $i = n$, la première question donne le résultat puisque $v(A) = 1$.

    Supposons le résultat établi pour un entier $i$ tel que $1 ≤ i ≤ n$. Fixons $v$ et notons $v_0$ et $v_1$ les valuations qui coïncident avec $v$ sur $V ∖ {x_i}$ et vérifient $v_0(x_i) = 0$ et $v_1(x_i) = 1$.
    Par hypothèse de récurrence, $Γ_(v_0, i) scripts(⊢)_c A$ et $Γ_(v_1, i) scripts(⊢)_c A$. Or $Γ_(v_0, i) = Γ_(v, i - 1) ∪ {¬ x_i}$ et $Γ_(v_1, i) = Γ_(v, i - 1) ∪ {x_i}$. La question précédente donne donc $Γ_(v, i - 1) scripts(⊢)_c A$.

    Par récurrence, on obtient $scripts(⊢)_c A$ pour $i = 0$, puis $Γ scripts(⊢)_c A$ pour tout contexte $Γ$ par affaiblissement.
  ]

  #question[
    En déduire la complétude de la logique classique : si $Γ ⊨ A$ alors $Γ scripts(⊢)_c A$.
  ][
    Supposons d'abord $Γ = {A_1, …, A_k}$ fini. Si $k = 0$, $A$ est une tautologie et la question précédente conclut directement. Sinon, on pose
    $ ψ = A_1 → (A_2 → … → (A_k → A)…). $
    Comme $Γ ⊨ A$, la formule $ψ$ est une tautologie. La question précédente donne $Γ scripts(⊢)_c ψ$. En appliquant $k$ fois la règle $scripts(→)_e$ avec les axiomes $Γ ⊢ A_1$, …, $Γ ⊢ A_k$, on obtient successivement $Γ scripts(⊢)_c A_2 → … → A$, …, jusqu'à $Γ scripts(⊢)_c A$.

    Si $Γ$ est infini, rappelons que toutes les formules portent sur l'ensemble fini $V$. Pour chaque valuation $v$ qui ne satisfait pas $Γ$, on choisit une formule $B_v ∈ Γ$ telle que $v(B_v) = 0$. L'ensemble $Γ_0$ de ces formules est fini, car il n'y a que $2^n$ valuations. Toute valuation satisfaisant $Γ_0$ satisfait $Γ$, donc $Γ_0 ⊨ A$. Le cas fini donne $Γ_0 scripts(⊢)_c A$, puis l'affaiblissement donne $Γ scripts(⊢)_c A$.
  ]
]
