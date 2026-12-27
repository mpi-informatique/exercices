#import "/load.typ": code, est-corrige, exercice, feuille, question, sep, telecharger
#import code: code-extrait

#let ocaml = read("tableaux-autoreferents-cor.ml")

#let ex = exercice(
  meta: (
    titre: "Tableaux autoréférents",
    chapitres: ("algorithmique", "structures"),
    algorithmes: ("retour-sur-trace",),
    structures: ("tableau",),
    langages: ("OCaml",),
    difficulte: 2,
    niveaux: ("MP2I", "MPI"),
    concours: (nom: "CCINP", annee: 2022, filiere: "MPI", oral: true),
    mots-cles: ("tableau autoréférent", "retour sur trace", "élagage", "backtracking"),
  ),
)[
  _Consignes : l'exercice est à traiter en OCaml. Le fichier #telecharger("https://mpi-informatique.github.io/exercices/banque/devoirs/concours/oral/ccinp/ccinp-oral-tableaux-autoreferents/exercice_b_1.ml")[`exercice_b_1.ml`] est fourni et à compléter._

  #question(label: <q-auto-somme>)[
    Écrire une fonction ```ocaml somme : int array -> int -> int``` telle que l'appel `somme t i` calcule la somme partielle $sum_(k = 0)^i t.(k)$ des valeurs du tableau `t` entre les indices $0$ et $i$ inclus.
  ][
    #code-extrait(ocaml, "somme")
  ]

  Un tableau $t$ de $n > 0$ éléments de $⟦0, n - 1⟧$ est dit _autoréférent_ si pour tout indice $0 ≤ i < n$, $t.(i)$ est exactement le nombre d'occurrences de $i$ dans $t$, c'est-à-dire :
  $ ∀ i ∈ ⟦0, n - 1⟧, #sep t.(i) = "card"({k ∈ ⟦0, n - 1⟧ mid(|) t.(k) = i}). $
  Ainsi, par exemple, pour $n = 4$, le tableau suivant est autoréférent :
  #align(center, table(
    columns: 5,
    align: center,
    inset: (x: 0.7em, y: 0.35em),
    [$i$], [$0$], [$1$], [$2$], [$3$],
    [$t.(i)$], [$1$], [$2$], [$1$], [$0$],
  ))
  En effet, la valeur $0$ existe en une occurrence, la valeur $1$ en deux occurrences, la valeur $2$ en une occurrence et la valeur $3$ n'apparaît pas dans $t$.

  #question[
    Justifier rapidement qu'il n'existe aucun tableau autoréférent pour $n ∈ ⟦1, 3⟧$ et trouver un autre tableau autoréférent pour $n = 4$.
  ][
    - Pour $n = 1$ : la seule valeur autorisée dans $⟦0, 0⟧$ est $0$, mais le tableau `[|0|]` contient un $0$, donc $t.(0) ≠ 1$.
    - Pour $n = 2$ : la somme des éléments vaut $2$ (car chaque indice appartient à $⟦0, 1⟧$), donc les seuls candidats à valeurs dans ${0, 1}$ sont de somme au plus $2$ : `[|1; 1|]` ne contient aucun $0$, ce qui contredit $t.(0) = 1$.
    - Pour $n = 3$ : on ne peut pas avoir $t.(0) = 0$ (sinon $0$ n'apparaît pas et donc $t.(1) + t.(2) = 3$ avec au moins un $2$, impossible puisque $t.(2) ≥ 1$ impose un $2$ qui force $t.(0) = 0$ et deux $1$, soit `[|0; 2; 1|]` où $0$ apparaît une fois). Si $t.(0) = 1$, les deux autres cases sont non nulles et de somme $2$, donc valent $1$ et $1$, ce qui donne `[|1; 1; 1|]` qui ne contient aucun $0$. Si $t.(0) = 2$, il y a deux zéros, donc le tableau vaut `[|2; 0; 0|]` mais la valeur $2$ apparaît une fois, alors que $t.(2) = 0$. Aucun tableau ne convient.
    - Pour $n = 4$, un autre tableau autoréférent est `[|2; 0; 2; 0|]` (deux $0$, zéro $1$, deux $2$, zéro $3$).
  ]

  #question[
    Écrire une fonction ```ocaml est_auto : int array -> bool``` qui vérifie si un tableau de taille $n > 0$ est autoréférent. On attend une complexité en $cal(O)(n)$.
  ][
    On compte les occurrences de chaque valeur dans un tableau `occ` de taille $n$ (en vérifiant d'abord que chaque élément est dans $⟦0, n - 1⟧$), puis on compare `occ` à `t` :
    #code-extrait(ocaml, "est_auto")
    La boucle et la comparaison finale coûtent chacune $cal(O)(n)$, soit une complexité totale en $cal(O)(n)$ en temps et en espace.
  ]

  On propose d'utiliser une méthode de retour sur trace (_backtracking_) pour trouver tous les tableaux autoréférents pour un $n > 0$ donné. Une fonction `gen_auto` qui affiche tous les tableaux autoréférents pour une taille donnée vous est proposée. Cette version ne fonctionne cependant que pour de toutes petites valeurs de $n$ (instantané pour $n = 5$, un peu long pour $n = 8$, sans espoir pour $n = 15$). On pourra vérifier qu'il existe exactement deux tableaux autoréférents pour $n = 4$, un seul pour $n ∈ {5, 7, 8}$ et aucun pour $n = 6$.

  Pour accélérer la recherche, il faut élaguer l'arbre (repérer le plus rapidement possible qu'on se trouve dans une branche ne pouvant pas donner de solution).

  #question[
    Que peut-on dire de la somme des éléments d'un tableau autoréférent ? En déduire une stratégie d'élagage pour accélérer la recherche.

    #underline[Indication] : utiliser la fonction `somme` de la @q-auto-somme pour interrompre par un échec l'exploration lorsque `somme t i` dépasse déjà la valeur maximale possible.
  ][
    Dans un tableau autoréférent $t$ de taille $n$, chaque case contient un entier de $⟦0, n - 1⟧$, donc la somme des nombres d'occurrences de toutes les valeurs vaut le nombre total de cases du tableau :
    $ sum_(k = 0)^(n - 1) t.(k) = n. $
    Comme toutes les cases sont positives ou nulles, la somme partielle `somme t i` ne peut jamais dépasser $n$. On interrompt donc la branche courante par `raise Echec` dès que `somme t i > n`.
  ]

  #question[
    Que peut-on dire si juste après avoir affecté la case `t.(i)`, il y a déjà strictement plus d'occurrences d'une valeur $0 ≤ k ≤ i$ que la valeur de `t.(k)` ? En déduire une stratégie d'élagage supplémentaire et la mettre en œuvre. Combien de temps faut-il pour résoudre le problème pour $n = 15$ ?
  ][
    Le nombre d'occurrences d'une valeur $k$ dans le préfixe `t.(0..i)` ne peut qu'augmenter lorsqu'on remplit les cases suivantes. Si pour un $0 ≤ k ≤ i$ ce nombre dépasse déjà strictement `t.(k)`, la branche courante ne peut mener à aucun tableau autoréférent.

    En maintenant un tableau `occ` des occurrences courantes (incrémenté à l'affectation de `t.(i) <- k` et décrémenté au retour sur trace), il suffit de tester `occ.(i) > t.(i)` (car `t.(i)` vient d'être fixé) et, si `k <= i`, `occ.(k) > t.(k)` (car `occ.(k)` vient d'augmenter) pour déclencher `raise Echec`. Avec ces deux élagages, la recherche pour $n = 15$ devient quasi instantanée (quelques millisecondes).
  ]

  #question[
    Après avoir affecté la case `t.(i)`, combien de cases reste-t-il à remplir ? Combien de ces cases seront complétées par une valeur non nulle ? À quelle condition est-on alors certain que la somme dépassera la valeur maximale possible à la fin ? En déduire une stratégie d'élagage supplémentaire et la mettre en œuvre. Combien de temps faut-il pour résoudre le problème pour $n = 30$ ?
  ][
    Après l'affectation de `t.(i)` :
    - il reste $n - 1 - i$ cases à remplir (d'indices $i + 1$ à $n - 1$)
    - le tableau complet doit contenir exactement `t.(0)` zéros, et le préfixe `t.(0..i)` en contient déjà `occ.(0)`, donc il doit y avoir exactement $z_("rest") = t.(0) - "occ".(0)$ zéros parmi les cases restantes, et par conséquent $r = (n - 1 - i) - z_("rest")$ cases restantes complétées par une valeur non nulle (donc au moins égale à $1$)
    - chaque case restante non nulle contribue au moins pour $1$ à la somme finale, qui sera donc au moins égale à `somme t i + r` : si `z_rest < 0`, si `r < 0` (plus assez de cases restantes pour placer les zéros promis) ou si `somme t i + r > n`, aucune solution n'est possible dans cette branche

    #code-extrait(ocaml, ("gen_auto_liste", "gen_auto"))
    Avec ces trois règles d'élagage, la recherche pour $n = 30$ s'exécute en quelques millisecondes.
  ]

  #question[
    Montrer qu'il existe un tableau autoréférent pour tout $n ≥ 7$. On pourra conjecturer la forme de ce tableau en testant empiriquement pour différentes valeurs de $n ≥ 7$. On ne demande pas de montrer que cette solution est unique.
  ][
    Pour tout $n ≥ 7$, considérons le tableau $t$ de taille $n$ défini par :
    $ t.(0) = n - 4, #sep t.(1) = 2, #sep t.(2) = 1, #sep t.(n - 4) = 1, #sep t.(i) = 0 "pour tout autre indice" i. $
    Comme $n ≥ 7$, on a $n - 4 ≥ 3$, donc les quatre indices $0$, $1$, $2$ et $n - 4$ sont bien deux à deux distincts et inférieurs à $n$. Vérifions le nombre d'occurrences de chaque valeur dans $t$ :
    - la valeur $0$ apparaît dans toutes les cases sauf les quatre indices $0, 1, 2, n - 4$, soit $n - 4 = t.(0)$ fois
    - la valeur $1$ apparaît aux indices $2$ et $n - 4$, soit $2 = t.(1)$ fois
    - la valeur $2$ apparaît uniquement à l'indice $1$ (car $n - 4 ≥ 3 > 2$), soit $1 = t.(2)$ fois
    - la valeur $n - 4$ apparaît uniquement à l'indice $0$, soit $1 = t.(n - 4)$ fois
    - toute autre valeur $k ∈ ⟦0, n - 1⟧ ∖ {0, 1, 2, n - 4}$ n'apparaît pas dans $t$, soit $0 = t.(k)$ fois

    Le tableau $t$ est donc autoréférent pour tout $n ≥ 7$.
  ]
]

#show: feuille.with(
  type: "tp",
  titre: ex.meta.titre,
  niveau: "MPI",
  concours: ex.meta.concours,
  exercices: (ex,),
  tp: (
    ouvrir: "exercice_b_1.ml",
    squelette: ((source: "exercice_b_1.ml"),),
    corrige: ((source: "tableaux-autoreferents-cor.ml"),),
    tests: ((source: "tableaux-autoreferents-tests.ml"),),
  ),
  corrige: est-corrige(),
)
