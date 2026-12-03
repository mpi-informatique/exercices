#import "/load.typ": competence, competences-cours, extrait-programme, formules-reparties, substituer
#import "@preview/tdtr:0.6.1": tidy-tree-graph

#let arbre-comp(..args) = tidy-tree-graph.with(
  text-size: 0.9em,
  spacing: (1.2em, 1em),
  node-inset: 0.25em,
  draw-node: (stroke: 0.45pt + black, fill: white),
  draw-edge: (marks: "-", stroke: 0.05em),
)(..args)

#let competences = competences-cours(
  titre: "Logique propositionnelle – MP2I",
  cours: "cours-logique-propositionnelle",
  programme: extrait-programme(
    reference: "§ 6.1–6.2 — Logique (S2), p. 15",
    intro: [
      Le but de cette partie est de familiariser progressivement les étudiants avec la différence entre syntaxe et sémantique d'une part et de donner le vocabulaire permettant de modéliser une grande variété de situations. Par souci d'éviter trop de technicité, on ne présente la notion de valeur de vérité que pour des formules sans quantificateurs.
    ],
    lignes: (
      (
        [Variables propositionnelles, connecteurs logiques, arité. Formules propositionnelles, définition par induction, représentation comme un arbre. Sous-formule. Taille et hauteur d'une formule.],
        [Notations : $¬, ∨, ∧, →, ↔$. Les formules sont des données informatiques. On fait le lien entre les écritures d'une formule comme mot et les parcours d'arbres.],
      ),
      (
        [Valuations, valeurs de vérité d'une formule propositionnelle. Satisfiabilité, modèle, ensemble de modèles, tautologie, antilogie. Équivalence sur les formules. Conséquence logique entre deux formules.],
        [Notations $V$ (ou $1$) pour la valeur vraie, $F$ (ou $0$) pour la valeur fausse. Une formule est satisfiable si elle admet un modèle, tautologique si toute valuation en est un modèle. Lois de De Morgan, tiers exclu, décomposition de l'implication. Conséquence $Γ ⊨ φ$. La compacité est hors programme.],
      ),
      (
        [Forme normale conjonctive, forme normale disjonctive. Mise sous forme normale.],
        [Lien entre FND complète et table de vérité. Représentation comme listes de listes de littéraux. Exemple de formule dont la taille des formes normales est exponentiellement plus grande.],
      ),
      (
        [Problème SAT, $n$-SAT, algorithme de Quine.],
        [On incarne SAT par la modélisation d'un problème (par exemple la coloration des sommets d'un graphe).],
      ),
    ),
    mise-en-oeuvre: [On implémente uniquement les formules propositionnelles sous forme d'arbres.],
  ),
  competence(
    "syntaxe-formule",
    [Manipuler la syntaxe, l'arbre et l'induction sur les formules],
    [
      Une _formule propositionnelle_ sur un ensemble de variables $V$ est engendrée par la grammaire non ambiguë
      $ S ⟶ ⊤ ∣ ⊥ ∣ x ∣ ¬ S ∣ (S ∧ S) ∣ (S ∨ S) ∣ (S → S) ∣ (S ↔ S) quad (x ∈ V) $
      et se représente par un _arbre syntaxique_ (feuilles = variables/constantes, nœuds internes = connecteurs). Une _sous-formule_ correspond à un sous-arbre. Pour démontrer une propriété $P(φ)$ sur toutes les formules, on raisonne par _induction structurelle_ (cas de base $⊤, ⊥, x ∈ V$, puis hérédité pour $¬ φ$ et $φ ⋆ ψ$).

      #underline[Exemple] : par induction sur $φ$, le nombre de nœuds $|φ|$ vérifie $|φ| = 2 b(φ) + n(φ) + 1$, où $b(φ)$ est le nombre de connecteurs binaires et $n(φ)$ le nombre de négations.
    ],
  ),
  competence(
    "valuations-modeles",
    [Évaluer une formule, étudier satisfiabilité, équivalence et conséquence logique],
    [
      Une _valuation_ $v : V ⟶ {0, 1}$ s'étend inductivement aux formules. On note $cal(M)(φ) = {v ∈ {0, 1}^V mid(|) v(φ) = 1}$ l'ensemble des _modèles_ de $φ$, et $cal(M)(Γ) = ⋂_(ψ ∈ Γ) cal(M)(ψ)$.
      - $φ$ est _satisfiable_ si $cal(M)(φ) ≠ ∅$, _antilogie_ si $cal(M)(φ) = ∅$, _tautologie_ si $cal(M)(φ) = {0, 1}^V$.
      - $φ$ est _conséquence logique_ de $Γ$ ($Γ ⊨ φ$) si $cal(M)(Γ) ⊂ cal(M)(φ)$, ce qui équivaut pour $Γ = {φ_1, …, φ_k}$ fini à $⊨ (φ_1 ∧ … ∧ φ_k) → φ$.
      - $φ$ et $ψ$ sont _équivalentes_ ($φ ≡ ψ$) si $cal(M)(φ) = cal(M)(ψ)$ (même table de vérité). On peut remplacer une sous-formule par une formule équivalente.

      #underline[Exemple] : pour $Γ = {x ∨ y, x → z, y → z}$, on a $cal(M)(Γ) = {(0, 1, 1), (1, 0, 1), (1, 1, 1)}$ en notant $(v(x), v(y), v(z))$. Donc $Γ ⊨ z$, mais $Γ ⊭ x$ (contre-modèle $(0, 1, 1)$).
    ],
  ),
  competence(
    "formes-normales",
    [Mettre une formule sous forme normale (FNN, FNC, FND)],
    [
      Un _littéral_ est $x$ ou $¬ x$, une _clause_ est une disjonction de littéraux, un _terme_ est une conjonction de littéraux. Une formule est en _FNN_ si elle n'utilise que $∧, ∨, ¬$ avec les négations uniquement sur les variables, en _FNC_ si c'est une conjonction de clauses, en _FND_ si c'est une disjonction de termes. On convertit toute formule soit depuis sa table de vérité (termes des lignes vraies pour la FND, clauses duales des lignes fausses pour la FNC), soit algébriquement : élimination de $→$ et $↔$, lois de De Morgan ($¬(φ ∧ ψ) ≡ ¬ φ ∨ ¬ ψ$ et duale), puis distributivité.

      #underline[Exemple] : $(x → y) ∧ (y → z) ≡ (¬ x ∨ y) ∧ (¬ y ∨ z)$ (FNC), qui se distribue en $(¬ x ∧ ¬ y) ∨ (¬ x ∧ z) ∨ (y ∧ z)$ (FND). Attention : la mise en FNC ou FND équivalente peut faire exploser exponentiellement la taille (ex. $and.big_(i=1)^k (x_i ∨ y_i)$).
    ],
  ),
  competence(
    "algorithme-quine",
    [Appliquer l'algorithme de Quine et utiliser un arbre de décision],
    [
      Un _arbre de décision_ teste chaque variable au plus une fois le long d'un chemin et renvoie $v(φ)$ aux feuilles. L'_algorithme de Quine_ décide SAT par retour sur trace en utilisant la décomposition de Shannon : $φ$ est satisfiable si et seulement si $substituer(φ, x, ⊥)$ ou $substituer(φ, x, ⊤)$ l'est, en simplifiant les constantes $⊤$ et $⊥$ en $cal(O)(|φ|)$ à chaque nœud. Sa complexité dans le pire cas est $cal(O)(2^n |φ|)$ pour $n$ variables.

      #underline[Exemple] : sur $φ = (x ∨ y) ∧ (¬ x ∨ z)$, poser $x := 0$ simplifie $φ$ en $y ∧ ⊤ ≡ y$ (satisfiable pour $y := 1$), ce qui prouve immédiatement que $φ$ est satisfiable sans explorer la branche $x := 1$.
    ],
  ),
)
