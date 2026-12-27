#import "/load.typ": code, est-corrige, exercice, feuille, question, sep, telecharger
#import code: code-extrait

#let ocaml = read("sat-probabiliste-cor.ml")

#let ex = exercice(
  meta: (
    titre: "Algorithme probabiliste pour SAT et MAX-SAT",
    chapitres: ("algorithme-probabiliste", "logique", "decidabilite-et-classes-de-complexite"),
    structures: ("tableau", "liste"),
    langages: ("OCaml",),
    difficulte: 2,
    niveaux: ("MPI",),
    concours: (nom: "CCINP", annee: 2022, filiere: "MPI", oral: true),
    mots-cles: ("SAT", "MAX-SAT", "algorithme probabiliste", "Monte-Carlo", "approximation", "NP-complet"),
  ),
)[
  _Consignes : l'exercice est à traiter en OCaml. Le fichier #telecharger("https://mpi-informatique.github.io/exercices/banque/devoirs/concours/oral/ccinp/ccinp-oral-sat-probabiliste/exercice_b_3.ml")[`exercice_b_3.ml`] est fourni et à compléter._

  On s'intéresse au problème SAT pour une formule en forme normale conjonctive. On se fixe un ensemble fini $cal(V) = {v_0, v_1, …, v_(n - 1)}$ de variables propositionnelles.

  Un _littéral_ $ℓ_i$ est une variable propositionnelle $v_i$ ou la négation d'une variable propositionnelle $¬ v_i$. On représente un littéral en OCaml par un type énuméré : le littéral $v_i$ est représenté par `V i` et le littéral $¬ v_i$ par `NV i`. Une _clause_ $c = ℓ_0 ∨ ℓ_1 ∨ ⋯ ∨ ℓ_(|c| - 1)$ est une disjonction de littéraux, que l'on représente en OCaml par un tableau de littéraux. On ne considérera dans cet exercice que des formules sous forme normale conjonctive, c'est-à-dire sous forme de conjonctions de clauses $c_0 ∧ c_1 ∧ ⋯ ∧ c_(m - 1)$. On représente une telle formule en OCaml par une liste de clauses, soit une liste de tableaux de littéraux. On n'impose rien sur les clauses : une clause peut être vide et un même littéral peut s'y trouver plusieurs fois. De même une formule peut n'être formée d'aucune clause, elle est alors notée $⊤$ et est considérée comme une tautologie. Une valuation $v : cal(V) ⟶ {V, F}$ est représentée en OCaml par un tableau de booléens.

  La fonction ```ocaml initialise : int -> valuation``` fournie permet d'initialiser une valuation aléatoire.

  #question[
    Implémenter la fonction ```ocaml evalue : clause -> valuation -> bool``` qui vérifie si une clause est satisfaite par une valuation.
  ][
    Une clause est satisfaite si et seulement si au moins un de ses littéraux est évalué à `true` (en particulier, la clause vide est évaluée à `false`) :
    #code-extrait(ocaml, "evalue")
  ]

  Étant donné une formule $f$ constituée de $m$ clauses $c_0 ∧ c_1 ∧ ⋯ ∧ c_(m - 1)$ définies sur un ensemble de $n$ variables, la fonction `random_sat` a pour objectif de trouver une valuation qui satisfait la formule, s'il en existe une et qu'elle y arrive. Cette fonction doit effectuer au plus $k$ tentatives et renvoyer un résultat de type `valuation option`, avec une valuation qui satisfait la formule passée en paramètre si elle en trouve une et la valeur `None` sinon.

  L'idée de ce programme est d'effectuer une assignation aléatoire des variables puis de vérifier que chaque clause est satisfaite. Si une clause n'est pas satisfaite, on modifie aléatoirement la valeur associée à un littéral de cette clause, qui devient ainsi satisfaite, puis on recommence.

  #question[
    Si ce programme renvoie `None`, peut-on conclure que la formule $f$ en entrée n'est pas satisfiable ? De quel type d'algorithme probabiliste s'agit-il ?
  ][
    Non : si le programme renvoie `None`, la formule peut tout de même être satisfiable, l'algorithme n'ayant simplement pas trouvé de modèle en au plus $k$ tentatives. En revanche, s'il renvoie `Some v` (une fois corrigé), la valuation `v` satisfait à coup sûr $f$. Il s'agit donc d'un algorithme de _Monte-Carlo_ (à erreur unilatérale, faux négatifs possibles mais aucun faux positif, et temps d'exécution borné).
  ]

  #question[
    Proposer un jeu de $5$ tests élémentaires permettant de tester la correction de ce programme.
  ][
    On choisit des cas couvrant les comportements normaux et les cas limites de la spécification :
    + la formule vide `[]` (tautologie) : doit renvoyer `Some [||]`
    + une formule contenant une clause vide `[[||]]` (insatisfiable) : doit renvoyer `None` sans lever d'exception
    + une formule satisfiable à modèle unique, par exemple `(v_0 ∨ ¬ v_1) ∧ (¬ v_0 ∨ v_1) ∧ v_0` (`[[|V 0; NV 1|]; [|NV 0; V 1|]; [|V 0|]]`) : si un modèle est renvoyé, ce doit être `[|true; true|]`
    + une formule insatisfiable sans clause vide, par exemple `v_0 ∧ ¬ v_0` (`[[|V 0|]; [|NV 0|]]`) : doit toujours renvoyer `None`
    + un test avec le nombre minimal de tentatives `k = 1` (sur une formule satisfiable et sur une formule insatisfiable) vérifiant qu'au plus une valuation est testée et que toute valuation renvoyée satisfait bien toutes les clauses
  ]

  #question[
    Ce programme est-il correct par rapport à sa spécification ? Si cela s'avère nécessaire, corriger ce programme pour qu'il remplisse ses objectifs.
  ][
    Non, le programme fourni comporte trois erreurs :
    - *Reprise sur `g` au lieu de `f`* : après avoir inversé la valeur d'une variable dans la clause courante `c`, l'appel récursif `test g (k - 1)` ne revérifie pas les clauses qui précédaient `c` dans `f`. Or cette modification peut falsifier une clause déjà validée : par exemple sur `[[|V 0|]; [|NV 0|]]`, si `v.(0)` vaut initialement `true`, la première clause passe, la deuxième inverse `v.(0)` en `false` et l'appel sur `g` accepte la seconde clause puis renvoie `Some [|false|]`, qui ne satisfait pas la formule. Il faut appeler `test f (restant - 1)`.
    - *Clause vide* : si une clause `c` est vide (`Array.length c = 0`), elle n'est jamais satisfaite et `Random.int 0` lève une exception `Invalid_argument`. Il faut renvoyer immédiatement `None` dès que `Array.length c = 0`.
    - *Décompte des $k$ tentatives* : avec `else if k < 1`, l'appel initial avec `k = 1` teste la valuation initiale puis effectue encore une modification, soit $2$ tentatives au lieu d'une. Il faut arrêter dès `restant <= 1`.

    #code-extrait(ocaml, "random_sat")
  ]

  On s'intéresse maintenant au problème MAX-SAT qui consiste, toujours pour une formule en forme normale conjonctive comme ci-dessus, à trouver le plus grand nombre de clauses de cette formule simultanément satisfiables. Un algorithme d'approximation probabiliste naïf pour obtenir une solution approchée consiste à générer aléatoirement $k$ valuations et retenir celle qui maximise le nombre de clauses satisfaites.

  #question[
    Implémenter cette approche en OCaml et vérifier sur quelques exemples. Quelle est sa complexité dans le meilleur et dans le pire cas ?
  ][
    #code-extrait(ocaml, ("nb_clauses_satisfaites", "max_sat"))
    Notons $m$ le nombre de clauses, $n$ le nombre de variables et $L = sum_(i = 0)^(m - 1) |c_i|$ la taille totale de la formule (nombre total d'occurrences de littéraux).
    - Pour chacune des $k$ itérations, `initialise n` coûte $Θ(n)$ et l'évaluation de chaque clause $c_i$ coûte entre $cal(O)(1)$ (meilleur cas : dès le premier littéral, la clause est satisfaite) et $Θ(|c_i|)$ (pire cas : tous les littéraux de la clause sont parcourus).
    - Dans le *meilleur cas*, la complexité est en $cal(O)(k (n + m))$.
    - Dans le *pire cas*, la complexité est en $cal(O)(k (n + m + L))$ (soit $cal(O)(k (n + L))$ si aucune clause n'est vide).
  ]

  #question[
    Sous l'hypothèse $"P" ≠ "NP"$, peut-il exister un algorithme de complexité polynomiale pour résoudre MAX-SAT ? Justifier.
  ][
    Non. Si un algorithme polynomial résolvait le problème d'optimisation MAX-SAT, il permettrait de décider SAT en temps polynomial : une formule $f$ à $m$ clauses est satisfiable si et seulement si le nombre maximal de clauses simultanément satisfiables de $f$ vaut $m$. Or le problème SAT est NP-complet (théorème de Cook-Levin) : un algorithme polynomial pour SAT entraînerait $"P" = "NP"$, ce qui contredit l'hypothèse $"P" ≠ "NP"$.
  ]
]

#show: feuille.with(
  type: "tp",
  titre: ex.meta.titre,
  niveau: "MPI",
  concours: ex.meta.concours,
  exercices: (ex,),
  tp: (
    ouvrir: "exercice_b_3.ml",
    squelette: ((source: "exercice_b_3.ml"),),
    corrige: ((source: "sat-probabiliste-cor.ml"),),
    tests: ((source: "sat-probabiliste-tests.ml"),),
  ),
  corrige: est-corrige(),
)
