#import "/load.typ": exercice, logique, question
#import logique: arbre
#import "@preview/curryst:0.6.0": prooftree, rule

#let ex = exercice(
  meta: (
    titre: "Élimination des coupures en déduction naturelle",
    chapitres: ("logique",),
    competences: ("systeme-formel", "derivation-sequent"),
    difficulte: 4,
    niveaux: ("MPI",),
    duree: (1, 15),
    source: "Inspiré de cmt-jury-info/src/type2/t2_incompletude_logique_min.tex et de cmt-jury-info/sujet0/preparation_sujet_0/xbadin_deduction/ExerciceSujet0.tex",
  ),
)[
  Dans cet exercice, les formules sont construites à partir de variables propositionnelles avec les seuls connecteurs $∧$ et $→$. Les preuves sont des arbres finis utilisant ax et les règles d'introduction et d'élimination de ces deux connecteurs. Les contextes sont des ensembles de formules et $Γ, Δ$ désigne leur réunion.

  On appelle ici _coupure_ ou _détour_ une introduction de $∧$ ou de $→$ dont la conclusion est immédiatement utilisée comme prémisse principale de l'élimination du même connecteur. Par exemple, la preuve suivante contient une coupure sur $A ∧ B$ :
  #arbre[#prooftree(rule(
    name: [$∧_e^g$],
    rule(
      name: [$∧_i$],
      rule([$Π_A$], [$Γ ⊢ A$]),
      rule([$Π_B$], [$Γ ⊢ B$]),
      [$Γ ⊢ A ∧ B$],
    ),
    [$Γ ⊢ A$],
  ))]
  Les symboles $Π_A$ et $Π_B$ désignent des sous-arbres de preuve.

  #question[
    Remplacer cette preuve par une preuve de même conclusion sans la coupure indiquée. Traiter aussi le cas où l'élimination de $∧$ donne $B$.
  ][
    Dans le premier cas, on garde directement $Π_A$, qui prouve $Γ ⊢ A$. Dans le second, on garde $Π_B$. Le reste de la preuve, s'il y en a un, ne change pas.
  ]

  #question[
    Montrer que si $Γ ⊢ A$ possède une preuve alors $Γ, Δ ⊢ A$ possède une preuve de même structure, pour tout contexte $Δ$.
  ][
    On ajoute $Δ$ au contexte de chaque séquent de la preuve initiale. Un axiome reste un axiome et chaque application d'une règle reste valide, puisque la réunion des contextes est associative et idempotente. On obtient ainsi une preuve de $Γ, Δ ⊢ A$ de même structure (c'est le théorème d'affaiblissement du cours).
  ]

  #question[
    #block(breakable: false)[
      Soient $Π$ une preuve de $Γ ⊢ A$ et $Θ$ une preuve de $Γ, A ⊢ B$. Construire une preuve de $Γ ⊢ B$ par induction sur $Θ$. Préciser à quelles feuilles on greffe une copie de $Π$, notamment lorsque $A ∈ Γ$ ou $A ∈ Δ$.

      _Indication._ Pour traiter les hypothèses ajoutées à l'intérieur de $Θ$, généraliser le résultat à une preuve quelconque de $Γ, A, Δ ⊢ C$.
    ]
  ][
    Fixons $Π$. Montrons par induction sur la hauteur de $Θ$ la propriété suivante : pour tous $Δ$ et $C$, toute preuve de $Γ, A, Δ ⊢ C$ se transforme en une preuve de $Γ, Δ ⊢ C$.

    Si $Θ$ est un axiome, alors $C ∈ Γ ∪ {A} ∪ Δ$. Si $C ∈ Γ ∪ Δ$, on garde l'axiome $Γ, Δ ⊢ C$. Sinon, $C = A$ et on utilise une copie de $Π$ affaiblie avec $Δ$ par la question précédente.

    Sinon, on applique l'hypothèse d'induction aux sous-arbres prémisses, puis on réapplique la même dernière règle. En particulier, si la dernière règle est $scripts(→)_i$ sur $Γ, A, Δ ⊢ D → E$, on applique l'hypothèse d'induction à la prémisse de contexte $Γ, A, Δ, D$ avec le contexte $Δ' = Δ ∪ {D}$, ce qui donne une preuve de $Γ, Δ, D ⊢ E$. L'hypothèse $D$ reste disponible même si $D = A$ (dans ce cas, les feuilles utilisant $A$ restent des axiomes).

    Pour $Δ = ∅$ et $C = B$, on obtient la preuve cherchée. Si $A ∈ Γ$ ou $A ∈ Δ$, les feuilles qui utilisent $A$ restent des axiomes : on ne greffe une copie de $Π$ qu'aux feuilles qui dépendaient véritablement de l'occurrence supprimée de $A$.

    Cette construction établit l'admissibilité de la règle dite de coupure :
    #arbre[#prooftree(rule(name: [coupure], [$Γ ⊢ A$], [$Γ, A ⊢ B$], [$Γ ⊢ B$]))]
  ]

  #question[
    On considère la coupure suivante sur $A → B$ :
    #arbre[#prooftree(rule(
      name: [$scripts(→)_e$],
      rule(name: [$scripts(→)_i$], rule([$Θ$], [$Γ, A ⊢ B$]), [$Γ ⊢ A → B$]),
      rule([$Π$], [$Γ ⊢ A$]),
      [$Γ ⊢ B$],
    ))]
    Expliquer comment supprimer cette coupure. Pourquoi la nouvelle preuve peut-elle contenir d'autres coupures ?
  ][
    La construction précédente transforme $Θ$ en une preuve de $Γ ⊢ B$, qui remplace tout le détour. Des copies de $Π$ peuvent être greffées à plusieurs feuilles de $Θ$. Si une telle copie se termine par une introduction de $A$ et devient la prémisse principale d'une élimination de $A$, une nouvelle coupure sur $A$ apparaît. Une coupure sur $B$ peut aussi apparaître à l'endroit où la nouvelle preuve de $B$ rejoint le reste de l'arbre.
  ]

  #question[
    Donner un exemple où la suppression d'une seule coupure crée au moins deux nouvelles coupures.

    _Indication._ Poser $Γ = {p}$ et $F = p → p$, puis considérer une preuve de $Γ, F ⊢ p ∧ p$.
  ][
    Soit $Π$ la preuve de $Γ ⊢ F$ obtenue par $scripts(→)_i$ à partir de l'axiome $Γ, p ⊢ p$, et soit $Θ$ la preuve suivante :
    #arbre[#prooftree(rule(
      name: [$∧_i$],
      rule(name: [$scripts(→)_e$], rule(name: [ax], [$Γ, F ⊢ F$]), rule(name: [ax], [$Γ, F ⊢ p$]), [$Γ, F ⊢ p$]),
      rule(name: [$scripts(→)_e$], rule(name: [ax], [$Γ, F ⊢ F$]), rule(name: [ax], [$Γ, F ⊢ p$]), [$Γ, F ⊢ p$]),
      [$Γ, F ⊢ p ∧ p$],
    ))]

    On introduit $F → (p ∧ p)$ à partir de $Θ$, puis on l'élimine avec $Π$. Cette preuve possède une seule coupure (de rang $3$). La réduction remplace les deux axiomes $Γ, F ⊢ F$ par deux copies de $Π$ : chacune se termine par $scripts(→)_i$ et est suivie de $scripts(→)_e$, créant deux nouvelles coupures sur $F$ (de rang $1$). Le nombre total de coupures ne suffit donc pas à prouver la terminaison.
  ]

  #question[
    Le _rang_ d'une coupure est le nombre de connecteurs de la formule introduite puis éliminée. Dans une preuve contenant des coupures, on choisit une coupure de rang maximal qui ne contient aucun autre détour de ce rang dans ses sous-arbres, puis on la supprime comme ci-dessus.

    Montrer que ce procédé termine et en déduire que toute preuve du fragment considéré peut être transformée en une preuve du même séquent sans coupure.

    _Indication._ Suivre le couple formé par le rang maximal et le nombre de coupures de ce rang.
  ][
    Toute formule introduite puis éliminée possède au moins un connecteur ($∧$ ou $→$), donc le rang d'une coupure est toujours au moins $1$. Tant qu'il reste des coupures, notons $r ≥ 1$ leur rang maximal et $n ≥ 1$ le nombre de coupures de rang $r$. Comme l'arbre est fini, il existe une coupure de rang $r$ qui ne contient aucune autre coupure de rang $r$ dans ses sous-arbres.

    Pour une coupure sur $A ∧ B$, la réduction conserve $Π_A$ ou $Π_B$ et supprime l'autre. Pour une coupure sur $A → B$, la substitution peut dupliquer des copies de $Π$, mais par choix de la coupure, ni $Π$ ni $Θ$ ne contiennent de coupure de rang supérieur ou égal à $r$ : la duplication ne crée donc aucune coupure de rang $≥ r$.

    Les seules nouvelles coupures créées apparaissent aux points de greffe (sur la formule $A$) ou à la racine du détour réduit (sur la formule $B$). Comme $A$ et $B$ sont des sous-formules strictes de $A ∧ B$ ou de $A → B$, leur rang est strictement inférieur à $r$.

    La réduction supprime donc au moins une coupure de rang $r$ sans en créer aucune de rang $≥ r$. Le couple $(r, n)$ décroît strictement pour l'ordre lexicographique sur $ℕ^2$ (en posant $(0, 0)$ lorsqu'il ne reste aucune coupure). Cet ordre étant bien fondé, le procédé termine et produit une preuve sans coupure du même séquent.
  ]
]
