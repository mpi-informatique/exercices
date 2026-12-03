#import "/load.typ": exercice, formules-reparties, logique, question
#import logique: arbre
#import "@preview/curryst:0.6.0": prooftree, rule

#let ex = exercice(meta: (
  titre: "Typage OCaml et correspondance de Curry–Howard",
  chapitres: ("logique",),
  competences: ("systeme-formel", "derivation-sequent"),
  difficulte: 2,
  niveaux: ("MPI",),
  source: "exos-src/exos/logic/proof/ocaml_type/ocaml_type.tex ; David A. Madore, Partie II : Typage simple et calcul propositionnel, sections 2, 3 et 6, https://perso.telecom-paristech.fr/madore/inf110/notes-inf110-02-typage.pdf",
))[
  On étudie un fragment d'OCaml constitué des variables, des constantes entières naturelles et booléennes, des expressions `fun x -> e` et des applications. Les types simples sont construits à partir de `int`, de `bool` et de variables de type $α, β, γ, …$, avec le constructeur $→$.

  Un _contexte de typage_ $Γ$ associe un type à chacune d'un ensemble fini de variables distinctes. Le jugement $Γ ⊢ e : τ$ signifie que l'expression $e$ admet le type $τ$ sous ces hypothèses. On utilise les règles suivantes :
  #formules-reparties(
    prooftree(rule(name: [(1)], [$Γ ⊢ upright("false") : upright("bool")$])),
    prooftree(rule(name: [(2)], [$Γ ⊢ upright("true") : upright("bool")$])),
    prooftree(rule(name: [(3)], [$n ∈ ℕ$], [$Γ ⊢ n : upright("int")$])),
  )
  #formules-reparties(
    prooftree(rule(name: [(4)], [$Γ, x : τ ⊢ x : τ$])),
    prooftree(rule(name: [(5)], [$Γ, x : σ ⊢ e : τ$], [$Γ ⊢ upright("fun") x → e : σ → τ$])),
    prooftree(rule(name: [(6)], [$Γ ⊢ f : σ → τ$], [$Γ ⊢ e : σ$], [$Γ ⊢ f e : τ$])),
  )

  On écrit $ρ → σ → τ$ pour $ρ → (σ → τ)$ et `f x y` pour `(f x) y`. Dans (5), on renomme au besoin la variable liée $x$ pour qu'elle n'apparaisse pas déjà dans $Γ$.

  #question[
    Soit $Γ = {f : α → (β → α), g : β → α}$. Montrer $Γ ⊢$ #box[`fun x -> f (g x) x`] $: τ$ pour un certain type $τ$ à déterminer.
  ][
    On obtient $τ = β → α$. Posons $Δ = Γ ∪ {x : β}$.
    #arbre[#prooftree(rule(
      name: [(5)],
      rule(
        name: [(6)],
        rule(
          name: [(6)],
          rule(name: [(4)], [$Δ ⊢ f : α → (β → α)$]),
          rule(
            name: [(6)],
            rule(name: [(4)], [$Δ ⊢ g : β → α$]),
            rule(name: [(4)], [$Δ ⊢ x : β$]),
            [$Δ ⊢ g x : α$],
          ),
          [$Δ ⊢ f (g x) : β → α$],
        ),
        rule(name: [(4)], [$Δ ⊢ x : β$]),
        [$Δ ⊢ f (g x) x : α$],
      ),
      [$Γ ⊢ upright("fun") x → f (g x) x : β → α$],
    ))]
  ]

  #question[
    À quelles règles de déduction naturelle correspondent les règles (4), (5) et (6) ? En remplaçant les variables de type $α, β$ par des variables propositionnelles $A, B$, quel séquent intuitionniste l'arbre de la question 1 permet-il de prouver ?
  ][
    Les règles (4), (5) et (6) correspondent respectivement à l'axiome d'hypothèse, à l'introduction de l'implication et à son élimination. Une variable du programme désigne une hypothèse, et une abstraction `fun` décharge une hypothèse.

    En effaçant les expressions de l'arbre de typage, on obtient une preuve de $A → (B → A), B → A scripts(⊢)_i B → A$. C'est un exemple de la _correspondance de Curry–Howard_ : les types jouent le rôle des propositions et les termes typés celui des preuves (ici dans le fragment implicatif de la logique intuitionniste). On remarque d'ailleurs que $g$ lui-même a déjà le type $β → α$ : un même séquent peut avoir plusieurs preuves distinctes.
  ]

  #question[
    Montrer que #box[`(fun g -> g 1 2) (fun x -> 3)`] n'est pas typable, c'est-à-dire qu'il n'existe pas de type $τ$ tel que $⊢$ #box[`(fun g -> g 1 2) (fun x -> 3)`] $: τ$ soit prouvable.
  ][
    Supposons qu'un tel type $τ$ existe. L'expression est une application, donc la dernière règle de l'arbre est nécessairement (6) : il existe un type $σ$ tel que $⊢$ `fun g -> g 1 2` $: σ → τ$ et $⊢$ `fun x -> 3` $: σ$.

    Par inversion des règles (5) et (3), le typage de `fun x -> 3` impose $σ = σ' → upright("int")$ pour un certain type $σ'$. D'autre part, pour typer `g 1 2` dans le contexte ${g : σ}$, les deux applications (6) et la règle (3) sur `1` et `2` imposent successivement $σ = upright("int") → ρ$ puis $ρ = upright("int") → τ$.

    Il faudrait donc $σ' → upright("int") = upright("int") → (upright("int") → τ)$, d'où $upright("int") = upright("int") → τ$, ce qui est impossible.
  ]

  #block(breakable: false)[
    On ajoute maintenant les couples :
    #arbre[#prooftree(rule(name: [couple], [$Γ ⊢ e_1 : τ_1$], [$Γ ⊢ e_2 : τ_2$], [$Γ ⊢ (e_1, e_2) : τ_1 * τ_2$]))]
  ]

  On ajoute les constantes polymorphes `fst` et `snd`. Un _schéma de type_ $∀ α_1 … ∀ α_k τ$ permet de remplacer les variables de type quantifiées par des types simples, indépendamment à chaque utilisation. Ces quantificateurs portent sur des types. Les paramètres d'une expression `fun` gardent, eux, un même type simple dans tout son corps.

  #question[
    Proposer des schémas de type pour `fst` et `snd`, puis une règle d'instanciation.
  ][
    $ upright("fst") : ∀ α ∀ β (α * β → α), quad upright("snd") : ∀ α ∀ β (α * β → β). $
    La règle d'élimination du polymorphisme, ou instanciation, est :
    #arbre[#prooftree(rule(name: [inst], [$Γ ⊢ e : ∀ α ρ$], [$Γ ⊢ e : ρ[α := σ]$]))]
    où $σ$ est un type simple et la substitution évite les captures. Le schéma $ρ$ peut encore commencer par des quantificateurs. Les schémas de `fst` et `snd` donnent deux axiomes (`ax-fst` et `ax-snd`) utilisables dans tout contexte.
  ]

  #question[Montrer alors que `fst (42, true)` est bien typé.][
    On instancie successivement $α$ par `int` et $β$ par `bool` :
    #arbre[#prooftree(rule(
      name: [(6)],
      rule(
        name: [inst],
        rule(
          name: [inst],
          rule(name: [ax-fst], [$⊢ upright("fst") : ∀ α ∀ β (α * β → α)$]),
          [$⊢ upright("fst") : ∀ β (upright("int") * β → upright("int"))$],
        ),
        [$⊢ upright("fst") : upright("int") * upright("bool") → upright("int")$],
      ),
      rule(
        name: [couple],
        rule(name: [(3)], [$42 ∈ ℕ$], [$⊢ 42 : upright("int")$]),
        rule(name: [(2)], [$⊢ upright("true") : upright("bool")$]),
        [$⊢ (42, upright("true")) : upright("int") * upright("bool")$],
      ),
      [$⊢ upright("fst") (42, upright("true")) : upright("int")$],
    ))]
  ]

  #question[
    Construire une fonction de type $(α * β) → (β * α)$ et une fonction de type $((α * β) → γ) → (α → (β → γ))$, puis justifier leur typage. À quelles propriétés logiques correspondent-elles par Curry–Howard ?
  ][
    Pour le premier type, on choisit `fun p -> (snd p, fst p)`. Dans le contexte $Γ = {p : α * β}$, les instanciations de `snd` et `fst`, suivies de (6), donnent $Γ ⊢ upright("snd") p : β$ et $Γ ⊢ upright("fst") p : α$. La règle `couple` donne alors $Γ ⊢ (upright("snd") p, upright("fst") p) : β * α$, puis (5) donne le type demandé. Le produit correspondant à la conjonction, cette fonction prouve $scripts(⊢)_i (A ∧ B) → (B ∧ A)$.

    Pour le second type, on choisit la fonction de curryfication `fun f -> fun x -> fun y -> f (x, y)`. Dans le contexte $Δ = {f : (α * β) → γ, x : α, y : β}$, la règle `couple` donne $Δ ⊢ (x, y) : α * β$, puis (6) donne $Δ ⊢ f (x, y) : γ$, et trois applications de (5) concluent. Par Curry–Howard, cette fonction correspond à une preuve de $scripts(⊢)_i ((A ∧ B) → C) → (A → (B → C))$, vue en cours.
  ]
]
