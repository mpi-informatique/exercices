#import "/load.typ": exercice, logique, question
#import logique: arbre, tableau-regles
#import "@preview/curryst:0.6.0": prooftree, rule

#let ex = exercice(meta: (
  titre: "Quantificateurs",
  chapitres: ("logique",),
  competences: ("syntaxe-premier-ordre", "formalisation-premier-ordre", "derivation-premier-ordre"),
  difficulte: 2,
  niveaux: ("MPI",),
  source: "cours-src/logique/deduction/td/td_deduction.tex, section Quantificateurs",
))[
  Dans cet exercice, $A$ et $B$ désignent des formules du premier ordre, $P$ un symbole de relation binaire, et $x, y$ deux variables distinctes. On rappelle les règles de la déduction naturelle pour les quantificateurs :
  #tableau-regles(compact: true, rempli: true, conditions-dessus: true, progressif: false, (
    (
      titre: [$∀$],
      condition-introduction: [Si $x$ n'est pas libre dans $Γ$ :],
      introduction: (rule(name: [$∀_i$], [$Γ ⊢ X$], [$Γ ⊢ ∀ x X$]),),
      elimination: (rule(name: [$∀_e$], [$Γ ⊢ ∀ x X$], [$Γ ⊢ X[x := t]$]),),
    ),
    (
      titre: [$∃$],
      condition-elimination: [Si $x$ n'est libre ni dans $Y$ ni dans $Γ$ :],
      introduction: (rule(name: [$∃_i$], [$Γ ⊢ X[x := t]$], [$Γ ⊢ ∃ x X$]),),
      elimination: (rule(name: [$∃_e$], [$Γ ⊢ ∃ x X$], [$Γ, X ⊢ Y$], [$Γ ⊢ Y$]),),
    ),
  ))

  Prouver les séquents suivants en précisant, le cas échéant, la vérification des conditions sur les variables libres.

  #question[$scripts(⊢)_i (∀ x A) → (∃ x A)$.][
    #arbre[#prooftree(rule(
      name: [$scripts(→)_i$],
      rule(
        name: [$∃_i$],
        rule(name: [$∀_e$], rule(name: [ax], [$∀ x A ⊢ ∀ x A$]), [$∀ x A ⊢ A$]),
        [$∀ x A ⊢ ∃ x A$],
      ),
      [$⊢ (∀ x A) → (∃ x A)$],
    ))]
    On utilise la variable libre $x$ comme terme $t$ pour $∀_e$ puis comme témoin pour $∃_i$. Sémantiquement, cette validité repose sur le fait que le domaine d'une structure du premier ordre est supposé non vide.
  ]

  #question[
    On pose $Γ = {∃ x ¬ A, ∀ x A}$. Un élève propose la preuve suivante de $∃ x ¬ A scripts(⊢)_i ¬ (∀ x A)$ :
    #arbre[#prooftree(rule(
      name: [$¬_i$],
      rule(
        name: [$¬_e$],
        rule(name: [$∀_e$], rule(name: [ax], [$Γ ⊢ ∀ x A$]), [$Γ ⊢ A$]),
        rule(
          name: [$∃_e$],
          rule(name: [ax], [$Γ ⊢ ∃ x ¬ A$]),
          rule(name: [ax], [$Γ, ¬ A ⊢ ¬ A$]),
          [$Γ ⊢ ¬ A$],
        ),
        [$Γ ⊢ ⊥$],
      ),
      [$∃ x ¬ A ⊢ ¬ (∀ x A)$],
    ))]
    Quelle règle est mal appliquée ? Corriger la preuve.
  ][
    L'application de $∃_e$ est incorrecte : la formule conclue $Y = ¬ A$ contient en général $x$ libre, ce qui viole la condition de la règle. Ce n'est pas qu'un détail technique : $∃ x ¬ A$ affirme que $A$ est fausse pour _un certain_ $x$, pas pour le $x$ libre considéré. Par exemple, $∃ x ¬ P(x) ⊢ ¬ P(x)$ n'est pas valide : sur le domaine ${0, 1}$ avec $P$ vrai seulement en $0$, l'hypothèse est vraie mais la conclusion est fausse lorsque $x$ est interprété par $0$.

    Pour corriger, on applique $∃_e$ avec une conclusion $Y$ où $x$ n'est pas libre, ici $Y = ⊥$ : l'hypothèse $¬ A$ n'est alors utilisée qu'à l'intérieur de la branche droite de $∃_e$.
    #arbre[#prooftree(rule(
      name: [$¬_i$],
      rule(
        name: [$∃_e$],
        rule(name: [ax], [$Γ ⊢ ∃ x ¬ A$]),
        rule(
          name: [$¬_e$],
          rule(name: [$∀_e$], rule(name: [ax], [$Γ, ¬ A ⊢ ∀ x A$]), [$Γ, ¬ A ⊢ A$]),
          rule(name: [ax], [$Γ, ¬ A ⊢ ¬ A$]),
          [$Γ, ¬ A ⊢ ⊥$],
        ),
        [$Γ ⊢ ⊥$],
      ),
      [$∃ x ¬ A ⊢ ¬ (∀ x A)$],
    ))]
    L'utilisation de $∃_e$ est valide car $x$ n'est libre ni dans $Γ$ ni dans $⊥$.
  ]

  #question[
    $∀ x (A ∧ B) scripts(⊢)_i (∀ x A) ∧ B$ (sans hypothèse sur la présence libre de $x$ dans $B$). À quelle condition la réciproque est-elle prouvable ?
  ][
    On note $Γ = {∀ x (A ∧ B)}$.
    #arbre[#prooftree(rule(
      name: [$∧_i$],
      rule(
        name: [$∀_i$],
        rule(
          name: [$∧_e^g$],
          rule(name: [$∀_e$], rule(name: [ax], [$Γ ⊢ ∀ x (A ∧ B)$]), [$Γ ⊢ A ∧ B$]),
          [$Γ ⊢ A$],
        ),
        [$Γ ⊢ ∀ x A$],
      ),
      rule(
        name: [$∧_e^d$],
        rule(name: [$∀_e$], rule(name: [ax], [$Γ ⊢ ∀ x (A ∧ B)$]), [$Γ ⊢ A ∧ B$]),
        [$Γ ⊢ B$],
      ),
      [$Γ ⊢ (∀ x A) ∧ B$],
    ))]
    L'introduction de $∀$ est valide car $x$ n'est pas libre dans $Γ$. Pour la réciproque $(∀ x A) ∧ B ⊢ ∀ x (A ∧ B)$, l'application de $∀_i$ exige que $x$ ne soit pas libre dans $(∀ x A) ∧ B$, c'est-à-dire que $x$ ne soit pas libre dans $B$.
  ]

  #question[
    Prouver $∃ x ∀ y P(x, y) scripts(⊢)_i ∀ y ∃ x P(x, y)$. Expliquer pourquoi la réciproque ne se prouve pas de la même manière et donner un contre-modèle.
  ][
    On pose $Γ = {∃ x ∀ y P(x, y)}$.
    #arbre[#prooftree(rule(
      name: [$∀_i$],
      rule(
        name: [$∃_e$],
        rule(name: [ax], [$Γ ⊢ ∃ x ∀ y P(x, y)$]),
        rule(
          name: [$∃_i$],
          rule(
            name: [$∀_e$],
            rule(name: [ax], [$Γ, ∀ y P(x, y) ⊢ ∀ y P(x, y)$]),
            [$Γ, ∀ y P(x, y) ⊢ P(x, y)$],
          ),
          [$Γ, ∀ y P(x, y) ⊢ ∃ x P(x, y)$],
        ),
        [$Γ ⊢ ∃ x P(x, y)$],
      ),
      [$Γ ⊢ ∀ y ∃ x P(x, y)$],
    ))]
    L'application de $∀_i$ est valide car $y$ n'est pas libre dans $Γ$, et celle de $∃_e$ car $x$ n'est libre ni dans $Γ$ ni dans $∃ x P(x, y)$.

    Pour la réciproque $∀ y ∃ x P(x, y) ⊢ ∃ x ∀ y P(x, y)$, on ne peut pas permuter les règles : si l'on applique $∃_e$ avant $∀_i$, la variable $y$ devient libre dans le contexte et bloque $∀_i$ ; si l'on applique $∃_i$ d'abord, le témoin choisi ne peut pas dépendre du $y$ introduit ensuite. Contre-modèle : sur le domaine $ℕ$ avec $P(x, y)$ interprété par $x = y$, la formule $∀ y ∃ x (x = y)$ est vraie mais $∃ x ∀ y (x = y)$ est fausse.
  ]

  #question[
    Prouver en logique classique la réciproque de la question 2 : $¬ (∀ x A) scripts(⊢)_c ∃ x ¬ A$.
  ][
    On pose $Γ = {¬ (∀ x A), ¬ (∃ x ¬ A)}$. On utilise deux fois le raisonnement par l'absurde :
    #arbre[#prooftree(rule(
      name: [raa],
      rule(
        name: [$¬_e$],
        rule(
          name: [$∀_i$],
          rule(
            name: [raa],
            rule(
              name: [$¬_e$],
              rule(name: [$∃_i$], rule(name: [ax], [$Γ, ¬ A ⊢ ¬ A$]), [$Γ, ¬ A ⊢ ∃ x ¬ A$]),
              rule(name: [ax], [$Γ, ¬ A ⊢ ¬ (∃ x ¬ A)$]),
              [$Γ, ¬ A ⊢ ⊥$],
            ),
            [$Γ ⊢ A$],
          ),
          [$Γ ⊢ ∀ x A$],
        ),
        rule(name: [ax], [$Γ ⊢ ¬ (∀ x A)$]),
        [$Γ ⊢ ⊥$],
      ),
      [$¬ (∀ x A) ⊢ ∃ x ¬ A$],
    ))]
    L'application de $∀_i$ est valide car $x$ n'est pas libre dans $Γ$.
  ]
]
