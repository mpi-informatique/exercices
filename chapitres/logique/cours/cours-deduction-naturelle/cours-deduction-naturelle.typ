#import "/load.typ": (
  article-only, colonnes-cours, competence, competences-cours, completer, cours-et-presentation, est-corrige,
  est-presentation, extrait-programme, formules-reparties, hp, lien, liste-cours, marge, pause, slide, slides-only,
  solution, tableau, taille-presentation, theoremes, uncover,
)
#import "@preview/curryst:0.6.0": prooftree, rule
#import "/load.typ": logique
#import logique: arbre, axiome, regles, sequent, tableau-regles
#import theoremes: corollaire, definition, exercice, methode, theoreme

#let competences = competences-cours(
  titre: "Déduction naturelle",
  cours: "cours-deduction-naturelle",
  programme: extrait-programme(
    reference: "§ 6.3",
    lignes: (
      (
        [Règle d'inférence, dérivation.],
        [Notation $⊢$. Séquent $H_1, …, H_n ⊢ C$. On présente des exemples tels que le _modus ponens_ ($p, p → q ⊢ q$) ou le syllogisme _barbara_ ($p → q, q → r ⊢ p → r$).],
      ),
      ([Définition inductive d'un arbre de preuve.], [On présente des exemples utilisant les règles précédentes.]),
      (
        [Règles d'introduction et d'élimination de la déduction naturelle pour les formules propositionnelles.],
        [On présente les règles pour $∧, ∨, ¬$ et $→$. On écrit de petits exemples d'arbre de preuves (par exemple $⊢ (p → q) → ¬(p ∧ ¬q)$, etc.).],
      ),
      ([Correction de la déduction naturelle pour les formules propositionnelles.], []),
    ),
    mise-en-oeuvre: [Il ne s'agit pas d'implémenter ces règles mais plutôt d'être capable d'écrire de petites preuves dans ce système. On peut également présenter d'autres utilisations de règles d'inférences pour raisonner.],
  ),
  competence("systeme-formel", [Manipuler un système formel et raisonner par induction sur un arbre de preuve])[
    Comprendre les règles d'inférence, savoir raisonner par induction sur un arbre de preuve.
  ],
  competence("derivation-sequent", [Démontrer un séquent en déduction naturelle])[
    Construire un arbre de preuve en utilisant seulement les règles de la logique considérée.
  ],
  competence("correction-deduction", [Connaître et savoir utiliser le théorème de correction en logique classique])[
    Savoir prouver la correction par récurrence sur la hauteur d'arbre, et l'utiliser par contraposée : un contre-modèle $v ⊨ Γ$ avec $v ⊭ A$ prouve $Γ scripts(⊬)_c A$.
  ],
)
#show: cours-et-presentation.with(titre: competences.titre, niveau: "MPI", competences: competences, chapitres: ("logique", "deduction-naturelle"))

= Systèmes formels

#definition[Système formel][
  Un _système formel_ est donné par :
  - Des _jugements_, énoncés que l'on cherche à établir
  - Des _règles d'inférence_ permettant de déduire des jugements à partir d'autres jugements
]

#slides-only[== Règles d'inférence]

#colonnes-cours(
  columns: (1.75fr, 1fr),
  [
    #definition[Règle d'inférence][
      Une _règle d'inférence_ contient des _prémisses_ $J_1, …, J_n$ et une _conclusion_ $J$.\
      Une règle sans prémisse est appelée _axiome_.
    ]
  ],
  [
    #figure(
      arbre[#prooftree(rule([$J_1$], [$…$], [$J_n$], [$J$]))],
      caption: [Représentation d'une règle d'inférence],
    )
  ],
)

#underline[Intuitivement] : si les prémisses sont toutes prouvables, alors la conclusion est prouvable.

#slides-only[== Preuves]

#definition[Preuve][
  Dans un système formel, une _preuve_ (ou _arbre de preuve_, _dérivation_) est un arbre dont chaque nœud est une application d'une règle d'inférence.

  Les feuilles sont donc des applications d'axiomes.  Un jugement est _prouvable_ (ou _dérivable_) s'il est racine d'une preuve.
]

#underline[Remarque] : on dessine habituellement un arbre de preuve avec la racine en bas.

#{
  let exemples = (
    (
      exemple: [Grammaire : $S ⟶ a S b S | ε$],
      jugement: [$S ⇒^* u$ : « $S$ engendre le mot $u$ »],
      regles: [
        #formules-reparties(
          prooftree(rule([$S ⇒^* ε$])),
          prooftree(rule([$S ⇒^* u$], [$S ⇒^* v$], [$S ⇒^* a u b v$])),
        )
      ],
      preuve: [
        #arbre[#prooftree(rule(
          rule(rule([$S ⇒^* ε$]), rule([$S ⇒^* ε$]), [$S ⇒^* a b$]),
          rule([$S ⇒^* ε$]),
          [$S ⇒^* a a b b$],
        ))]
      ],
    ),
    (
      exemple: [Évaluation d'expressions arithmétiques],
      jugement: [$e ⇓ n$ : « l'expression $e$ s'évalue en $n ∈ ℕ$ »],
      regles: [
        #formules-reparties(
          prooftree(rule([$n ⇓ n$])),
          prooftree(rule([$e_1 ⇓ n_1$], [$e_2 ⇓ n_2$], [$e_1 + e_2 ⇓ n_1 + n_2$])),
          prooftree(rule([$e_1 ⇓ n_1$], [$e_2 ⇓ n_2$], [$e_1 × e_2 ⇓ n_1 n_2$])),
        )
      ],
      preuve: [
        #arbre[#prooftree(rule(
          rule(rule([$2 ⇓ 2$]), rule([$3 ⇓ 3$]), [$2 + 3 ⇓ 5$]),
          rule([$4 ⇓ 4$]),
          [$(2 + 3) × 4 ⇓ 20$],
        ))]
      ],
    ),
  )
  let tableau(exemples) = table(
    columns: (auto,) + (1fr,) * exemples.len(),
    align: center + horizon,
    inset: (x: 0.5em, y: 0.4em),
    stroke: none,
    ..range(1, exemples.len() + 1).map(x => table.vline(x: x, stroke: 0.5pt + gray)),
    table.hline(y: 1, stroke: 0.4pt + luma(190)),
    table.hline(y: 2, stroke: 0.4pt + luma(190)),
    table.hline(y: 3, stroke: 0.4pt + luma(190)),
    [*Exemple*], ..exemples.map(exemple => exemple.exemple),
    [*Jugement*], ..exemples.map(exemple => exemple.jugement),
    [*Règles*], ..exemples.map(exemple => exemple.regles),
    [*Preuve*], ..exemples.map(exemple => exemple.preuve),
  )
  if est-presentation() {
    let titres = ([Exemple : grammaire], [Exemple : évaluation arithmétique])
    for (i, exemple) in exemples.enumerate() {
      heading(depth: 2, titres.at(i))
      let etapes = (
        ..exemple,
        regles: uncover("2-", exemple.regles),
        preuve: uncover("3-", exemple.preuve),
      )
      tableau((etapes,))
      pause
      pause
    }
  } else {
    tableau(exemples)
  }
}

= Déduction naturelle

Soit $V$ un ensemble de variables propositionnelles et $cal(F)(V)$ l'ensemble des formules logiques sur $V$. \
Il y a deux notions à distinguer :
- Sémantique propositionnelle (MP2I) : formalise la notion de vérité à l'aide de valuations.#pause
- Déduction naturelle : formalise la notion de preuve à l'aide de séquents et de règles d'inférence.

Les formules logiques sont souvent notées $A, B$ ou $X, Y$ en déduction naturelle au lieu de $φ, ψ$ en logique propositionnelle.

#slides-only[== Séquent]


#definition[Séquent][
  Un _séquent_, noté $Γ ⊢ A$ (« $Γ$ thèse $A$ »), est constitué d'un ensemble $Γ$ de formules logiques et d'une formule logique $A$.
]

#underline[Intuitivement] : $Γ ⊢ A$ signifie que sous les hypothèses actuelles $Γ$ (le _contexte_), on peut déduire $A$.

#pause
On utilise les notations suivantes :
- $Γ ⊬ A$ s'il n'existe pas de preuve du séquent $Γ ⊢ A$ dans le système considéré.
- $Γ, Γ' = Γ ∪ Γ'$ et $⊢ X "au lieu de" ∅ ⊢ X$.

#slides-only[== Trois systèmes formels]

Les trois systèmes suivants ont pour jugements les mêmes séquents. Ils diffèrent par les règles d'inférence autorisées :

#taille-presentation(0.85em)[
  #tableau(
    columns: (auto, auto, 1fr),
    table.header([*Système*], [*Dérivabilité*], [*Règles autorisées*]),
    [Logique _minimale_],
    [$Γ scripts(⊢)_m A$],
    [Axiome et règles usuelles pour $⊤$, $→$, $∧$, $∨$, $¬$],
    [Logique _intuitionniste_],
    [$Γ scripts(⊢)_i A$],
    [Logique minimale + élimination de $⊥$],
    [Logique _classique_],
    [$Γ scripts(⊢)_c A$],
    [Logique intuitionniste + raisonnement par l'absurde (ou tiers exclu)],
  )
]

#pause
Suivant le système utilisé, les séquents prouvables ne sont pas les mêmes. On précise la logique utilisée par un indice seulement lorsqu'il est nécessaire de distinguer les systèmes.

#slides-only[== Introduction et élimination]

Chaque connecteur logique possède une règle d'introduction, permettant de le faire apparaître, et une règle d'élimination, permettant de l'utiliser. #pause Pour comprendre plus facilement une preuve, on annote chaque règle avec un symbole.

= Déduction naturelle intuitionniste

#underline[Convention] : Dans les règles, $Γ$ désigne un ensemble quelconque de formules et $X, Y, Z$ des formules quelconques. Dans les preuves, on note $A, B, C$ des formules quelconques.

// Les mêmes exercices sont intercalés dans les slides et regroupés dans le cours.
#let exercices-implication = [
  #if est-presentation() [== Implication – exercices]
  #colonnes-cours(
    columns: if est-corrige() { (1fr,) } else { (1fr, 1.5fr) },
    align: left + top,
    saut-slide: true,
    [
      #exercice[Prouver #sequent(([], $A → A$)).]
      #solution[
        #arbre[#prooftree(rule(name: [$scripts(→)_i$], rule(name: [ax], [$A ⊢ A$]), [$⊢ A → A$]))]
      ]
    ],
    [
      #exercice[Prouver #sequent(($A → B, B → C$, $A → C$)).]
      #solution[
        Posons $Γ = {A → B, B → C, A}$.
        #arbre[#prooftree(rule(
          name: [$scripts(→)_i$],
          rule(
            name: [$scripts(→)_e$],
            rule(name: [ax], [$Γ ⊢ B → C$]),
            rule(
              name: [$scripts(→)_e$],
              rule(name: [ax], [$Γ ⊢ A → B$]),
              rule(name: [ax], [$Γ ⊢ A$]),
              [$Γ ⊢ B$],
            ),
            [$Γ ⊢ C$],
          ),
          [$A → B, B → C ⊢ A → C$],
        ))]
      ]
    ],
  )
]

#let exercice-conjonction = [
  #exercice[Prouver #sequent(($A ∧ B$, $B ∧ A$)).]
  #solution[
    #arbre[#prooftree(rule(
      name: [$∧_i$],
      rule(name: [$∧_e^d$], rule(name: [ax], [$A ∧ B ⊢ A ∧ B$]), [$A ∧ B ⊢ B$]),
      rule(name: [$∧_e^g$], rule(name: [ax], [$A ∧ B ⊢ A ∧ B$]), [$A ∧ B ⊢ A$]),
      [$A ∧ B ⊢ B ∧ A$],
    ))]
  ]
]

#let exercice-conjonction-implication = [
  #exercice[
    + Prouver #sequent(($(A ∧ B) → C$, $A → (B → C)$)).
    + Prouver #sequent(($A → (B → C)$, $(A ∧ B) → C$)).
  ]
  #solution[
    + #arbre[#prooftree(rule(
        name: [$scripts(→)_i$],
        rule(
          name: [$scripts(→)_i$],
          rule(
            name: [$scripts(→)_e$],
            rule(name: [ax], [$(A ∧ B) → C ⊢ (A ∧ B) → C$]),
            rule(
              name: [$∧_i$],
              rule(name: [ax], [$A ⊢ A$]),
              rule(name: [ax], [$B ⊢ B$]),
              [$A, B ⊢ A ∧ B$],
            ),
            [$(A ∧ B) → C, A, B ⊢ C$],
          ),
          [$(A ∧ B) → C, A ⊢ B → C$],
        ),
        [$(A ∧ B) → C ⊢ A → (B → C)$],
      ))]
    + Posons $Γ = {A → (B → C), A ∧ B}$.
      #arbre[#prooftree(rule(
        name: [$scripts(→)_i$],
        rule(
          name: [$scripts(→)_e$],
          rule(
            name: [$scripts(→)_e$],
            rule(name: [ax], [$Γ ⊢ A → (B → C)$]),
            rule(name: [$∧_e^g$], rule(name: [ax], [$Γ ⊢ A ∧ B$]), [$Γ ⊢ A$]),
            [$Γ ⊢ B → C$],
          ),
          rule(name: [$∧_e^d$], rule(name: [ax], [$Γ ⊢ A ∧ B$]), [$Γ ⊢ B$]),
          [$Γ ⊢ C$],
        ),
        [$A → (B → C) ⊢ (A ∧ B) → C$],
      ))]
  ]
]

#let exercices-conjonction = [
  #if est-presentation() [== Conjonction – exercices]
  #colonnes-cours(
    saut-slide: true,
    exercice-conjonction,
    exercice-conjonction-implication,
  )
]

#let exercice-disjonction = [
  #exercice[Prouver #sequent(($A ∨ B$, $B ∨ A$)).]
  #solution[
    #arbre[#prooftree(rule(
      name: [$∨_e$],
      rule(name: [$∨_i^d$], rule(name: [ax], [$A ∨ B, A ⊢ A$]), [$A ∨ B, A ⊢ B ∨ A$]),
      rule(name: [$∨_i^g$], rule(name: [ax], [$A ∨ B, B ⊢ B$]), [$A ∨ B, B ⊢ B ∨ A$]),
      rule(name: [ax], [$A ∨ B ⊢ A ∨ B$]),
      [$A ∨ B ⊢ B ∨ A$],
    ))]
  ]
]

#let exercice-distributivite = [
  #exercice[
    + Prouver #sequent(($A ∨ (B ∧ C)$, $A ∨ B$)). On admet #sequent(($A ∨ (B ∧ C)$, $A ∨ C$)).
    + En déduire #sequent(([], $A ∨ (B ∧ C) → (A ∨ B) ∧ (A ∨ C)$)).
  ]
  #solution[
    + Posons $Γ = {A ∨ (B ∧ C)}$.
      #arbre[#prooftree(rule(
        name: [$∨_e$],
        rule(name: [$∨_i^g$], rule(name: [ax], [$Γ, A ⊢ A$]), [$Γ, A ⊢ A ∨ B$]),
        rule(
          name: [$∨_i^d$],
          rule(name: [$∧_e^g$], rule(name: [ax], [$Γ, B ∧ C ⊢ B ∧ C$]), [$Γ, B ∧ C ⊢ B$]),
          [$Γ, B ∧ C ⊢ A ∨ B$],
        ),
        rule(name: [ax], [$Γ ⊢ A ∨ (B ∧ C)$]),
        [$Γ ⊢ A ∨ B$],
      ))]
    + Les deux séquents ont le même contexte $Γ = {A ∨ (B ∧ C)}$.
      La règle $∧_i$ donne $Γ ⊢ (A ∨ B) ∧ (A ∨ C)$.
      En déchargeant l'hypothèse $A ∨ (B ∧ C)$ avec $scripts(→)_i$, on obtient
      $ ⊢ A ∨ (B ∧ C) → (A ∨ B) ∧ (A ∨ C). $
  ]
]

#let exercices-disjonction = [
  #if est-presentation() [== Disjonction – exercices]
  #colonnes-cours(
    saut-slide: true,
    exercice-disjonction,
    exercice-distributivite,
  )
]

#let exercice-fausse-preuve = [
  #if est-presentation() [== Preuve ou fausse preuve ?]
  #exercice[
    L'arbre suivant est-il une preuve ? Identifier les applications incorrectes.
    #arbre[#prooftree(rule(
      name: [$scripts(→)_i$],
      rule(
        name: [$∧_i$],
        rule(name: [$∨_e$], rule(name: [ax], [$A ∨ B ⊢ A ∨ B$]), [$A ∨ B ⊢ A$]),
        rule(name: [$∨_e$], rule(name: [ax], [$A ∨ B ⊢ A ∨ B$]), [$A ∨ B ⊢ B$]),
        [$A ∨ B ⊢ A ∧ B$],
      ),
      [#sequent(([], $(A ∨ B) → (A ∧ B)$))],
    ))]
  ]
  #solution[
    Les deux applications étiquetées $∨_e$ sont incorrectes : cette règle demande deux preuves par cas ayant la même conclusion. Elle ne permet pas d'extraire un membre d'une disjonction.

    Pour des variables propositionnelles distinctes $A$ et $B$, la valuation $v(A) = 1$, $v(B) = 0$ rend la formule finale fausse.
  ]
]

#let exercices-negation = [
  #if est-presentation() [== Négation – exercice]
  #colonnes-cours(
    columns: (1fr, 1fr),
    [
      #exercice[Prouver #sequent(($A$, $¬ ¬ A$)).]
      #solution[
        #arbre[#prooftree(rule(
          name: [$¬_i$],
          rule(
            name: [$¬_e$],
            rule(name: [ax], [$A, ¬ A ⊢ A$]),
            rule(name: [ax], [$A, ¬ A ⊢ ¬ A$]),
            [$A, ¬ A ⊢ ⊥$],
          ),
          [$A ⊢ ¬ ¬ A$],
        ))]
      ]
    ],
    [
      #underline[Remarque] : pour $x ∈ V$, on a $¬ ¬ x scripts(⊢)_c x$, mais $¬ ¬ x scripts(⊬)_i x$.
    ],
  )

]

#let contextes-differents = [
  == Contextes différents

  #theoreme[Affaiblissement][
    Si $Γ ⊂ Γ'$ et $Γ ⊢ A$ alors $Γ' ⊢ A$.
  ]
  #solution[
    On raisonne par induction sur l'arbre de preuve de $Γ ⊢ A$, en ajoutant toutes les formules de $Γ'$ à chacun de ses contextes.
    Les axiomes restent des axiomes et chaque application d'une règle reste valide.
    À la racine, le contexte devient $Γ ∪ Γ' = Γ'$.
  ]

  #if est-presentation() [== Variantes des règles]
  En raisonnant de bas en haut, on peut donc « oublier » certaines hypothèses de $Γ$ pour alléger les séquents.
]

#tableau-regles(
  axiome: axiome,
  (
    regles.constantes,
    (..regles.implication, applications: exercices-implication),
    (..regles.conjonction, applications: [#contextes-differents #exercices-conjonction]),
    (
      ..regles.disjonction,
      remarque: [Il y a deux règles d'élimination pour $∧$ et deux règles d'introduction pour $∨$ : on peut utiliser l'une ou l'autre.],
      applications: [#exercices-disjonction #exercice-fausse-preuve],
    ),
    (..regles.negation, applications: exercices-negation),
  ),
)
#underline[Remarques] :
- Ces règles ne sont pas à apprendre par cœur (elles sont rappelées) mais à comprendre et à savoir utiliser efficacement.
- $∨_e$ correspond à la disjonction de cas.
- $¬_e$ est souvent utilisé avec $⊥_e$.
- Les règles $scripts(→)_e$, $∧_e$, $∨_e$, $¬_e$ sont souvent plus difficiles à utiliser car elles demandent d'introduire une nouvelle formule à prouver.

#if not est-presentation() [
  #contextes-differents

  == Exercices

  #exercices-implication
  #colonnes-cours(
    columns: (1fr, 1.5fr),
    align: left + top,
    exercice-conjonction,
    exercice-disjonction,
    exercice-conjonction-implication,
    exercice-distributivite,
  )
  #exercice-fausse-preuve
  #exercices-negation
]

#methode[
  - Si on arrive à un séquent faux, par exemple $A ∨ B ⊢ A ∧ B$, il faut revenir en arrière (on ne pourra pas le prouver d'après @thm-completude).
  - On peut essayer de réfléchir à comment prouver intuitivement un séquent $Γ ⊢ A$ puis construire l'arbre en prenant la preuve « à l'envers ».
  - Si $Γ$ contient une formule avec un connecteur logique, on peut essayer de le faire apparaître avec l'introduction de ce connecteur puis utiliser ax :
    #arbre[#prooftree(rule(
      name: [$∨_e$],
      [$ ⋮ $],
      [$ ⋮ $],
      rule(name: [ax], [$A ∨ B, ... ⊢ A ∨ B$]),
      [$A ∨ B, ... ⊢ C$],
    ))]
]

// = Quantificateurs propositionnels

// Comme dans le cours de logique propositionnelle, $X[x := b]$ désigne le remplacement des occurrences libres de la variable $x$ par $b ∈ {⊥, ⊤}$. Les quantificateurs sont définis par :
// $ ∀ x X = X[x := ⊥] ∧ X[x := ⊤], quad ∃ x X = X[x := ⊥] ∨ X[x := ⊤] $

// Les règles suivantes découlent donc de celles de $∧$ et de $∨$. Elles s'appliquent aux trois systèmes de déduction naturelle.

// #tableau-regles((
//   (
//     titre: [$∀$],
//     condition-elimination: [Avec $b ∈ {⊥, ⊤}$.],
//     introduction: (rule(name: [$∀_i$], [$Γ ⊢ X[x := ⊥]$], [$Γ ⊢ X[x := ⊤]$], [$Γ ⊢ ∀ x X$]),),
//     elimination: (rule(name: [$∀_e$], [$Γ ⊢ ∀ x X$], [$Γ ⊢ X[x := b]$]),),
//   ),
//   (
//     titre: [$∃$],
//     condition-introduction: [Avec $b ∈ {⊥, ⊤}$.],
//     condition-elimination: [On note $X_b = X[x := b]$.],
//     introduction: (rule(name: [$∃_i$], [$Γ ⊢ X[x := b]$], [$Γ ⊢ ∃ x X$]),),
//     elimination: (
//       rule(
//         name: [$∃_e$],
//         [$Γ, X_⊥ ⊢ Y$],
//         [$Γ, X_⊤ ⊢ Y$],
//         [$Γ ⊢ ∃ x X$],
//         [$Γ ⊢ Y$],
//       ),
//     ),
//   ),
// ))

// #slides-only[== Quantificateur universel – exercice]
// #exercice[
//   Soient $X, Y$ deux formules et $x$ une variable propositionnelle. Prouver #sequent(($∀ x (X → Y), ∀ x X$, $∀ x Y$)).
// ]
// #solution[
//   Posons $Γ = {∀ x (X → Y), ∀ x X}$ et, pour $b ∈ {⊥, ⊤}$, $X_b = X[x := b]$, $Y_b = Y[x := b]$.
//   #arbre[#prooftree(rule(
//     name: [$scripts(→)_e$],
//     rule(name: [$∀_e$], rule(name: [ax], [$Γ ⊢ ∀ x (X → Y)$]), [$Γ ⊢ X_b → Y_b$]),
//     rule(name: [$∀_e$], rule(name: [ax], [$Γ ⊢ ∀ x X$]), [$Γ ⊢ X_b$]),
//     [$Γ ⊢ Y_b$],
//   ))]
//   En appliquant cet arbre pour $b = ⊥$ puis pour $b = ⊤$, on obtient les deux prémisses de $∀_i$, d'où $Γ ⊢ ∀ x Y$.
// ]

// #slides-only[== Quantificateur existentiel – exercice]
// #exercice[
//   Soient $X, Y$ deux formules et $x$ une variable propositionnelle. Prouver #sequent(($∀ x (X → Y), ∃ x X$, $∃ x Y$)).
// ]
// #solution[
//   Posons $Γ = {∀ x (X → Y), ∃ x X}$ et, pour $b ∈ {⊥, ⊤}$, $X_b = X[x := b]$, $Y_b = Y[x := b]$.
//   #arbre[#prooftree(rule(
//     name: [$∃_i$],
//     rule(
//       name: [$scripts(→)_e$],
//       rule(name: [$∀_e$], rule(name: [ax], [$Γ, X_b ⊢ ∀ x (X → Y)$]), [$Γ, X_b ⊢ X_b → Y_b$]),
//       rule(name: [ax], [$Γ, X_b ⊢ X_b$]),
//       [$Γ, X_b ⊢ Y_b$],
//     ),
//     [$Γ, X_b ⊢ ∃ x Y$],
//   ))]
//   Les cas $b = ⊥$ et $b = ⊤$ donnent la même conclusion $∃ x Y$. Avec l'axiome $Γ ⊢ ∃ x X$, la règle $∃_e$ donne donc $Γ ⊢ ∃ x Y$.
// ]

= Déduction naturelle classique

On obtient le système _classique_ en ajoutant aux règles intuitionnistes le _raisonnement par l'absurde_ (raa) ou, de manière équivalente, le _tiers exclu_ (te).

#pause
#slides-only[Toute preuve intuitionniste est aussi une preuve classique : $Γ scripts(⊢)_i A ==> Γ scripts(⊢)_c A$. La réciproque est fausse.]

#slides-only[== Raisonnement par l'absurde et tiers-exclu]

#colonnes-cours(
  empiler-presentation: false,
  encadrer: block.with(breakable: false, above: 0.6em, below: 0pt),
  align: center + horizon,
  [
    #arbre[#prooftree(rule(name: [raa], [$Γ, ¬ X ⊢ ⊥$], [$Γ ⊢ X$]))]
  ],
  [
    #pause
    #arbre[#prooftree(rule(name: [te], [$Γ ⊢ X ∨ ¬ X$]))]
  ],
)

#slides-only[== De raa au tiers exclu]
#exercice[
  On ajoute raa à la logique intuitionniste et on veut prouver te.
  #liste-cours(
    [Prouver #sequent(($¬ (A ∨ ¬ A)$, $¬ A$), logique: $i$).],
    [Prouver #sequent(([], $A ∨ ¬ A$), logique: $c$).],
  )
]

#solution[
  + Posons $Γ = {¬ (A ∨ ¬ A)}$.
    #arbre[#prooftree(rule(
      name: [$¬_i$],
      rule(
        name: [$¬_e$],
        rule(name: [ax], [$Γ, A ⊢ ¬ (A ∨ ¬ A)$]),
        rule(name: [$∨_i^g$], rule(name: [ax], [$Γ, A ⊢ A$]), [$Γ, A ⊢ A ∨ ¬ A$]),
        [$Γ, A ⊢ ⊥$],
      ),
      [$¬ (A ∨ ¬ A) scripts(⊢)_i ¬ A$],
    ))]
  + On conserve $Γ = {¬ (A ∨ ¬ A)}$.
    #arbre[#prooftree(rule(
      name: [raa],
      rule(
        name: [$¬_e$],
        rule(name: [ax], [$Γ ⊢ ¬ (A ∨ ¬ A)$]),
        rule(
          name: [$∨_i^d$],
          rule(
            name: [$¬_i$],
            rule(
              name: [$¬_e$],
              rule(name: [ax], [$Γ, A ⊢ ¬ (A ∨ ¬ A)$]),
              rule(name: [$∨_i^g$], rule(name: [ax], [$Γ, A ⊢ A$]), [$Γ, A ⊢ A ∨ ¬ A$]),
              [$Γ, A ⊢ ⊥$],
            ),
            [$Γ ⊢ ¬ A$],
          ),
          [$Γ ⊢ A ∨ ¬ A$],
        ),
        [$Γ ⊢ ⊥$],
      ),
      [$scripts(⊢)_c A ∨ ¬ A$],
    ))]
]

#slides-only[== Du tiers exclu à raa]

#exercice[
  Prouver #sequent(($¬ ¬ A$, $A$), logique: $c$) en utilisant te. En déduire qu'on peut retrouver raa à partir des règles intuitionnistes et de te.
]
#solution[
  Posons $Γ = {¬ ¬ A}$. On raisonne par cas sur $A ∨ ¬ A$ :
  #arbre[#prooftree(rule(
    name: [$∨_e$],
    rule(name: [ax], [$Γ, A ⊢ A$]),
    rule(
      name: [$⊥_e$],
      rule(
        name: [$¬_e$],
        rule(name: [ax], [$Γ, ¬ A ⊢ ¬ A$]),
        rule(name: [ax], [$Γ, ¬ A ⊢ ¬ ¬ A$]),
        [$Γ, ¬ A ⊢ ⊥$],
      ),
      [$Γ, ¬ A ⊢ A$],
    ),
    rule(name: [te], [$Γ ⊢ A ∨ ¬ A$]),
    [$¬ ¬ A ⊢ A$],
  ))]

  #pause
  Si $Γ, ¬ A ⊢ ⊥$, l'introduction de $¬$ donne $Γ ⊢ ¬ ¬ A$. La construction précédente permet alors de déduire $Γ ⊢ A$ : on retrouve raa.
]

#slides-only[== Contraposée]
#exercice[Contraposée][
  #colonnes-cours(
    columns: (1fr, 2fr),
    align: left + top,
    [#enum([Prouver #sequent(($A → B$, $¬ B → ¬ A$), logique: $i$).])],
    [#enum(
      start: 2,
      [Prouver #sequent(($¬ B → ¬ A$, $A → ¬ ¬ B$), logique: $i$) puis #sequent(($¬ B → ¬ A$, $A → B$), logique: $c$).],
    )],
  )
]
#solution[
  + Posons $C = A → B$ et $Γ = {C, ¬ B, A}$ :
    #arbre[#prooftree(rule(
      name: [$scripts(→)_i$],
      rule(
        name: [$¬_i$],
        rule(
          name: [$¬_e$],
          rule(
            name: [$scripts(→)_e$],
            rule(name: [ax], [$Γ ⊢ C$]),
            rule(name: [ax], [$Γ ⊢ A$]),
            [$Γ ⊢ B$],
          ),
          rule(name: [ax], [$Γ ⊢ ¬ B$]),
          [$Γ ⊢ ⊥$],
        ),
        [$C, ¬ B ⊢ ¬ A$],
      ),
      [$A → B ⊢ ¬ B → ¬ A$],
    ))]
  + Posons $C = ¬ B → ¬ A$ et $Γ = {C, A, ¬ B}$ :
    #arbre[#prooftree(rule(
      name: [$scripts(→)_i$],
      rule(
        name: [$¬_i$],
        rule(
          name: [$¬_e$],
          rule(name: [ax], [$Γ ⊢ A$]),
          rule(
            name: [$scripts(→)_e$],
            rule(name: [ax], [$Γ ⊢ C$]),
            rule(name: [ax], [$Γ ⊢ ¬ B$]),
            [$Γ ⊢ ¬ A$],
          ),
          [$Γ ⊢ ⊥$],
        ),
        [$C, A ⊢ ¬ ¬ B$],
      ),
      [$¬ B → ¬ A ⊢ A → ¬ ¬ B$],
    ))]

    #pause
    Cette preuve est aussi classique. Dans le contexte ${C, A}$, l'élimination de la double négation donne alors $B$. En introduisant $→$, on obtient $¬ B → ¬ A scripts(⊢)_c A → B$.
]

= Correction et complétude de la déduction naturelle en logique classique

#slides-only[== Théorème de correction]

#theoreme(
  coeur: true,
)[Correction][Si $Γ scripts(⊢)_c A$ alors $Γ ⊨ A$. En particulier, si $Γ scripts(⊢)_i A$ alors $Γ ⊨ A$.]
#solution[
  Soit $P(h)$ : « pour tout arbre de dérivation $T$ de hauteur au plus $h$ et de conclusion $Γ ⊢ A$, on a $Γ ⊨ A$ ».

  $P(0)$ est vraie : un arbre de hauteur $0$ est une application de ax, de $⊤_i$ ou de te. Dans le premier cas, $A ∈ Γ$, donc $Γ ⊨ A$. Dans les deux autres cas, la conclusion est une tautologie.

  Supposons $P(h)$ vraie. Un arbre de hauteur au plus $h + 1$ est soit de hauteur au plus $h$, auquel cas on conclut par $P(h)$, soit de hauteur $h + 1$. Dans ce dernier cas, ses sous-arbres sont de hauteur au plus $h$.

  #underline[Cas $∧_i$] : supposons $T$ de la forme :
  #arbre[#prooftree(rule(name: [$∧_i$], rule([$T_1$], [$Γ ⊢ A$]), rule([$T_2$], [$Γ ⊢ B$]), [$Γ ⊢ A ∧ B$]))]

  Par $P(h)$, on a $Γ ⊨ A$ et $Γ ⊨ B$. Toute valuation satisfaisant $Γ$ satisfait donc $A ∧ B$.

  #underline[Cas $scripts(→)_i$] : supposons $T$ de la forme :
  #arbre[#prooftree(rule(name: [$scripts(→)_i$], rule([$T_1$], [$Γ, A ⊢ B$]), [$Γ ⊢ A → B$]))]

  Par $P(h)$, on a $Γ, A ⊨ B$. Soit $v$ une valuation satisfaisant $Γ$.
  Si $v(A) = 0$, alors $v(A → B) = 1$.
  Si $v(A) = 1$, alors $v$ satisfait $Γ$ et $A$, donc $v(B) = 1$ et $v(A → B) = 1$.
  Ainsi $Γ ⊨ A → B$.

  Les autres cas sont similaires. On obtient $P(h + 1)$, puis la correction par récurrence.
]

#slides-only[== Preuve et contre-modèle]
#exercice[
  #let contexte = $A ∨ B, A → C, B → C$
  Soit $Γ = {#contexte}$.
  Prouver #sequent((contexte, $C$), contexte-affiche: $Γ$). Donner un contre-modèle à $Γ ⊨ A$ et en déduire $Γ scripts(⊬)_c A$.
]
#solution[
  + On raisonne par cas sur $A ∨ B$ :
    #arbre[#prooftree(rule(
      name: [$∨_e$],
      rule(
        name: [$scripts(→)_e$],
        rule(name: [ax], [$Γ, A ⊢ A → C$]),
        rule(name: [ax], [$Γ, A ⊢ A$]),
        [$Γ, A ⊢ C$],
      ),
      rule(
        name: [$scripts(→)_e$],
        rule(name: [ax], [$Γ, B ⊢ B → C$]),
        rule(name: [ax], [$Γ, B ⊢ B$]),
        [$Γ, B ⊢ C$],
      ),
      rule(name: [ax], [$Γ ⊢ A ∨ B$]),
      [$Γ ⊢ C$],
    ))]
  + La valuation $v(A) = 0$, $v(B) = 1$, $v(C) = 1$ satisfait les trois formules de $Γ$ et ne satisfait pas $A$. Donc $Γ ⊭ A$.
  + #pause
    Si $Γ scripts(⊢)_c A$, la correction donnerait $Γ ⊨ A$, ce qui contredit ce contre-modèle. Ainsi $Γ scripts(⊬)_c A$.
]

#slides-only[== Cohérence]
#corollaire[Cohérence][
  La déduction naturelle en logique classique est _cohérente_ : $scripts(⊬)_c ⊥$.
][
  La valuation qui associe $0$ à toute variable satisfait le contexte vide et ne satisfait pas $⊥$. Donc $⊭ ⊥$.
  #pause
  Par correction, si $scripts(⊢)_c ⊥$ alors $⊨ ⊥$, ce qui est impossible. Ainsi $scripts(⊬)_c ⊥$.
]

#exercice[][
  Montrer que pour toute formule $A$ : $scripts(⊢)_c A$ ou $scripts(⊢)_c ¬ A$.
][
  Solution
]


#slides-only[== Complétude]

#theoreme(hp: true)[Complétude][Si $Γ ⊨ A$ alors $Γ scripts(⊢)_c A$.]<thm-completude>

On a donc $Γ scripts(⊢)_c A ⟺ Γ ⊨ A$.

#pause
#underline[Remarque] : La complétude pour la sémantique booléenne est fausse en logique intuitionniste : si $x ∈ V$, $⊨ x ∨ ¬ x$ mais $scripts(⊬)_i x ∨ ¬ x$. En revanche, la déduction naturelle en logique intuitionniste est correcte et complète (pour tout contexte fini) pour d'autres sémantiques, notamment la #lien("semantique-ouverts")[sémantique des ouverts] de $ℝ$ (Heyting / Tarski) et les #lien("modeles-kripke")[modèles de Kripke].

// #slides-only[== Remplacement de formules équivalentes]

// #corollaire(hp: true)[Remplacement de formules équivalentes][
//   Si $A ≡ B$ alors, pour tout ensemble de formules $Γ$ :
//   $ Γ scripts(⊢)_c A quad ⟺ quad Γ scripts(⊢)_c B. $
//   Plus généralement, remplacer une sous-formule par une formule sémantiquement équivalente dans les hypothèses ou la conclusion d'un séquent ne change pas sa dérivabilité en logique classique.
// ]<cor-remplacement-equivalents>

// #solution[
//   Par correction et complétude, et puisque $A ≡ B$ :
//   $ Γ scripts(⊢)_c A quad ⟺ quad Γ ⊨ A quad ⟺ quad Γ ⊨ B quad ⟺ quad Γ scripts(⊢)_c B. $
//   Pour les sous-formules, on utilise la compatibilité de l'équivalence sémantique avec les connecteurs. Remplacer une hypothèse par une formule équivalente conserve l'ensemble des modèles du contexte, donc ses conséquences logiques et, par correction et complétude, les séquents dérivables.
// ]

#pagebreak()

= Analogie entre typage et déduction naturelle

Le typage OCaml peut être décrit par un système formel dont les jugements sont de la forme $Γ ⊢ e : τ$ (« dans l'_environnement de typage_ $Γ$, l'expression $e$ est de type $τ$ »). Pour les variables, les fonctions et les applications, les règles de typage sont :

#formules-reparties(
  prooftree(rule(name: [var], [$Γ, x : σ ⊢ x : σ$])),
  prooftree(rule(name: [fun], [$Γ, x : σ ⊢ e : τ$], [$Γ ⊢ upright("fun") thick x → e : σ → τ$])),
  prooftree(rule(name: [app], [$Γ ⊢ f : σ → τ$], [$Γ ⊢ e : σ$], [$Γ ⊢ f med e : τ$])),
)

#pause
En ne gardant que les types, on retrouve exactement `ax`, $scripts(→)_i$ et $scripts(→)_e$ de la déduction naturelle. #slides-only[== Correspondance de Curry–Howard]

On définit `type ('a, 'b) ou = G of 'a | D of 'b` et `type vide = |` (type sans constructeur, donc inhabité : aucune valeur ne peut avoir ce type).

#theoreme(hp: true)[Correspondance de Curry–Howard][
  On associe chaque formule $A$ à un type OCaml $τ_A$ selon le tableau ci-dessous. \
  Alors $scripts(⊢)_i A$ si et seulement s'il existe une expression OCaml pure et qui termine de type $τ_A$.
]

#taille-presentation(0.75em)[
  #tableau(
    columns: (auto,) + (1fr,) * 8,
    inset: (x: 0.35em, y: 0.45em),
    table.header(
      [*Connecteur*],
      table.cell(colspan: 2)[*$→$*],
      table.cell(colspan: 2)[*$∧$*],
      table.cell(colspan: 2)[*$∨$*],
      [*$⊤$*],
      [*$⊥$*],
    ),
    [*Type*],
    table.cell(colspan: 2)[`'a -> 'b`],
    table.cell(colspan: 2)[`'a * 'b`],
    table.cell(colspan: 2)[`('a, 'b) ou`],
    [`unit`],
    [`vide`],
    [*Règle*],
    [$scripts(→)_i$],
    [$scripts(→)_e$],
    [$∧_i$],
    [$∧_e$],
    [$∨_i$],
    [$∨_e$],
    [$⊤_i$],
    [$⊥_e$],
    [*OCaml*],
    ..(
      [`fun x -> e`],
      [`f e`],
      [`(e1, e2)`],
      [`fst`, `snd`],
      [`G e`, `D e`],
      [`match`],
      [`()`],
      [#box[`match x`] \ #box[`with _ -> .`]],
    ).map(expr => if est-corrige() or est-presentation() { expr } else { completer() }),
  )
]

#slides-only[== Constantes et négation]

- `()` est le 0-uplet de type `unit` : il se construit sans prémisse ($⊤_i$) et n'apporte aucune information.
- Dans `match x with _ -> .`, le point `.` indique un cas impossible : comme `vide` n'a aucun constructeur, aucun cas n'est à traiter et le `match` peut prendre n'importe quel type ($⊥_e$).
- La négation $¬ A$ s'identifie à $A → ⊥$, soit le type `'a -> vide`.

#slides-only[== Conséquences et exemples]

#underline[Remarques] :
- Puisque $scripts(⊬)_i A → B$, il n'existe pas d'expression OCaml pure et qui termine de type `'a -> 'b` dans le contexte vide. L'hypothèse de pureté et de terminaison est essentielle : une exception (`fun _ -> failwith ""`) ou une récursion infinie (`let rec f x = f x`) habiterait `'a -> 'b`.
- Une preuve intuitionniste est _constructive_ et correspond à un programme calculant une valeur du type visé. En logique classique, `te` et `raa` n'ont pas d'équivalent direct en OCaml pur : il n'existe pas de fonction polymorphe pure qui termine de type `(('a -> vide) -> vide) -> 'a`.

#slides-only[== Exemples]
#underline[Exemples] :
- La preuve de $⊢ A → A$ correspond à la fonction identité `fun x -> x : 'a -> 'a`.
- La preuve de $⊢ ((A ∧ B) → C) → (A → (B → C))$ correspond à la curryfication `fun f x y -> f (x, y)`.

#slides-only[== Typage et déduction naturelle – exercice]

#exercice[
  Avec `type ('a, 'b) ou = G of 'a | D of 'b`, écrire des fonctions OCaml dont les types correspondent aux formules suivantes :
  #liste-cours(
    [$(A → B) → (B → C) → (A → C)$],
    [$(A ∧ B) → (B ∧ A)$],
    [$(A ∨ B) → (B ∨ A)$],
  )
]
#solution[
  + `fun f g x -> g (f x)` de type `('a -> 'b) -> ('b -> 'c) -> 'a -> 'c` (composition).
  + `fun p -> (snd p, fst p)` de type `'a * 'b -> 'b * 'a`.
  + `fun s -> match s with G x -> D x | D y -> G y` de type `('a, 'b) ou -> ('b, 'a) ou`.
]
