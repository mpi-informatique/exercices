#import "/load.typ": code, est-corrige, exercice, feuille, question, sep, telecharger
#import code: code-extrait

#let ocaml = read("langages-locaux-cor.ml")

#let ex = exercice(
  meta: (
    titre: "Langages locaux",
    chapitres: ("langages-reguliers", "automates-finis"),
    algorithmes: ("berry-sethi", "determinisation"),
    langages: ("OCaml",),
    difficulte: 2,
    niveaux: ("MPI",),
    concours: (nom: "CCINP", annee: 2023, filiere: "MPI", oral: true),
  ),
)[
  _Consignes : cet énoncé est accompagné d'un code compagnon en OCaml #telecharger("https://mpi-informatique.github.io/exercices/banque/devoirs/concours/oral/ccinp/ccinp-oral-langages-locaux/localite.ml")[`localite.ml`] fournissant le type décrit par l'énoncé et quelques fonctions auxiliaires. Il est à compléter en y implémentant les fonctions demandées. On privilégiera un style de programmation fonctionnel._

  On considère un alphabet $Σ$. Si $L$ est un langage sur $Σ$, on note :
  - $P(L) = {a ∈ Σ mid(|) a Σ^* ∩ L ≠ ∅}$ l'ensemble des premières lettres des mots de $L$
  - $D(L) = {a ∈ Σ mid(|) Σ^* a ∩ L ≠ ∅}$ l'ensemble des dernières lettres des mots de $L$
  - $F(L) = {m ∈ Σ^2 mid(|) Σ^* m Σ^* ∩ L ≠ ∅}$ l'ensemble des facteurs de taille $2$ des mots de $L$
  - $N(L) = Σ^2 ∖ F(L)$ l'ensemble des mots de taille $2$ qui ne sont pas facteurs de mots de $L$

  On rappelle qu'un langage $L$ est dit _local_ si et seulement si l'égalité de langages suivante est vérifiée :
  $ L ∖ {ε} = (P(L) Σ^* ∩ Σ^* D(L)) ∖ (Σ^* N(L) Σ^*). $

  #question(
    jury: [On attend du candidat qu'il donne les ensembles demandés sans justification, possiblement à l'oral uniquement, puis qu'il exhibe un mot montrant la non-localité avec une brève justification.],
  )[
    Calculer les ensembles $P(L)$, $D(L)$, $F(L)$ et $N(L)$ dans le cas où $L$ est le langage dénoté par l'expression régulière $a^* (a b)^* ∣ a a$ sur l'alphabet ${a, b}$.
    Ce langage est-il local ?
    On vérifiera la cohérence entre les réponses à cette question et celles obtenues via les fonctions demandées dans la suite de l'énoncé.
  ][
    On obtient $P(L) = {a}$, $D(L) = {a, b}$, $F(L) = {a a, a b, b a}$ et donc $N(L) = {b b}$.
    Le langage $L$ n'est pas local : le mot $a b a$ commence par $a ∈ P(L)$, finit par $a ∈ D(L)$ et ne contient pas le facteur $b b$, mais $a b a ∉ L$.
  ]

  On cherche dans la suite de l'exercice à concevoir un algorithme répondant à la spécification suivante :
  - *Entrée* : une expression régulière $e$ sur un alphabet $Σ$ ne faisant pas intervenir le symbole $∅$.
  - *Sortie* : vrai si le langage dénoté par $e$ est local, faux sinon.

  Par défaut, dans la suite de l'énoncé, « expression régulière » signifie « expression régulière ne faisant pas intervenir le symbole $∅$ ».
  Les expressions régulières sont manipulées en OCaml via le type somme suivant (où la chaîne portée par `Letter` est toujours de taille $1$) :
  #code-extrait(ocaml, "regexp")

  On propose tout d'abord de calculer les ensembles $P(L)$, $D(L)$ et $F(L)$ à partir d'une expression régulière dénotant $L$.
  Ces ensembles sont représentés en OCaml par des listes de chaînes de caractères triées dans l'ordre lexicographique croissant et sans doublons.
  L'énoncé fournit une fonction `union` permettant de calculer l'union sans doublons de deux listes triées.
  La définition inductive d'une expression régulière invite à calculer inductivement les ensembles $P(L)$, $D(L)$ et $F(L)$.
  C'est ce que propose la fonction `compute_P` fournie par l'énoncé :
  #code-extrait(ocaml, "compute_P")

  #question(
    jury: [Le jury attend principalement deux arguments : le fait que l'on raisonne par induction et la justification de la disjonction de cas dans le cas d'une concaténation.],
  )[
    En supposant que la fonction `contains_epsilon : regexp -> bool` renvoie `true` si et seulement si le langage dénoté par l'expression régulière en entrée contient le mot $ε$, justifier brièvement la correction de `compute_P`.
  ][
    On raisonne par induction structurelle sur l'expression régulière $e$ (en notant $L = cal(L)(e)$).
    - Si $e = ε$, aucun mot non vide n'appartient à $L$, donc $P(L) = ∅$.
    - Si $e = a$, l'unique mot de $L$ est $a$, donc $P(L) = {a}$.
    - Si $e = e_1 ∣ e_2$, les premières lettres de $cal(L)(e_1) ∪ cal(L)(e_2)$ sont celles de $cal(L)(e_1)$ ou de $cal(L)(e_2)$, d'où $P(L) = P(cal(L)(e_1)) ∪ P(cal(L)(e_2))$.
    - Si $e = e_1 e_2$ et $ε ∉ cal(L)(e_1)$, tout mot de $cal(L)(e_1)$ est non vide, donc les premières lettres de $cal(L)(e_1) cal(L)(e_2)$ sont exactement celles de $cal(L)(e_1)$ (puisque $cal(L)(e_2)$ est non vide en l'absence de $∅$). Si en revanche $ε ∈ cal(L)(e_1)$, un mot de $L$ peut aussi être un mot de $cal(L)(e_2)$, d'où $P(L) = P(cal(L)(e_1)) ∪ P(cal(L)(e_2))$.
    - Si $e = e_1^*$, les mots non vides de $L$ commencent par un mot non vide de $cal(L)(e_1)$, donc $P(L) = P(cal(L)(e_1))$.

    Comme `union` préserve le tri et l'absence de doublons, `compute_P e` calcule bien la liste triée sans doublons représentant $P(cal(L)(e))$.
  ]

  #question[
    Implémenter la fonction `contains_epsilon`.
  ][
    #code-extrait(ocaml, "contains_epsilon")
  ]

  #question[
    Sur le modèle de `compute_P`, implémenter une fonction `compute_D : regexp -> string list` permettant le calcul de l'ensemble $D(L)$ étant donnée une expression régulière dénotant le langage $L$.
  ][
    Comme pour `compute_P`, le seul cas délicat est celui d'une concaténation, selon que $ε$ appartient ou non au langage de la sous-expression droite.
    #code-extrait(ocaml, "compute_D")
  ]

  #question(
    jury: [Le jury attend un argument inductif et que le candidat précise les cas délicats (étoile et concaténation). Cette question peut être abordée en même temps que la question 7.],
    label: <q-locaux-F>,
  )[
    Expliquer en langage naturel comment calculer récursivement l'ensemble $F(L)$ étant donnée une expression régulière $e$ dénotant le langage $L$.
    Si $e = e_1 e_2$, on pourra exprimer $F(L)$ en fonction notamment de $P(L_2)$ et $D(L_1)$ où $L_1$ (resp. $L_2$) est le langage dénoté par $e_1$ (resp. $e_2$).
  ][
    Soit $e$ une expression régulière et $L = cal(L)(e)$. On calcule $F(L)$ par induction sur $e$ :
    - si $e = ε$ ou $e = a$ avec $a ∈ Σ$, alors $F(L) = ∅$
    - si $e = e_1 ∣ e_2$, alors $F(L) = F(L_1) ∪ F(L_2)$ où $L_i = cal(L)(e_i)$
    - si $e = e_1 e_2$, un facteur de taille $2$ d'un mot de $L$ est soit un facteur de taille $2$ d'un mot de $L_1$, soit un facteur de taille $2$ d'un mot de $L_2$, soit un facteur « à cheval » entre $L_1$ et $L_2$, formé d'une dernière lettre de $L_1$ suivie d'une première lettre de $L_2$, autrement dit :
      $ F(L) = F(L_1) ∪ F(L_2) ∪ D(L_1) P(L_2) $
    - si $e = e_1^*$, on obtient de manière similaire $F(L) = F(L_1) ∪ D(L_1) P(L_1)$
  ]

  #question(
    jury: [Le jury souhaite une fonction récursive et la demande si cette approche n'est pas proposée. Le candidat est libre de proposer une solution faisant intervenir les fonctions du module `List` ou de s'aider d'une fonction auxiliaire.],
  )[
    Écrire une fonction `prod : string list -> string list -> string list` calculant le produit cartésien des deux listes en entrée, qu'on pourra supposer triées dans l'ordre lexicographique croissant et sans doublons, puis concaténant chaque couple de chaînes obtenu.
    Par exemple :
    ```ocaml
    prod ["a"; "c"; "e"] ["b"; "c"] = ["ab"; "ac"; "cb"; "cc"; "eb"; "ec"]
    ```
  ][
    #code-extrait(ocaml, "prod")
  ]

  #question[
    En déduire une fonction `compute_F : regexp -> string list` déterminant l'ensemble $F(L)$ étant donnée une expression régulière dénotant le langage $L$.
  ][
    Il s'agit d'une traduction directe de la @q-locaux-F.
    #code-extrait(ocaml, "compute_F")
  ]

  Dans les questions qui suivent, on ne demande pas d'implémenter les algorithmes décrits.

  #question(
    jury: [Une description haut niveau de la construction de cet automate (exploitant par exemple les stabilités des langages réguliers) suffit.],
    label: <q-locaux-automate>,
  )[
    Décrire en pseudocode ou en langage naturel un algorithme permettant de calculer un automate reconnaissant $(P(L) Σ^* ∩ Σ^* D(L)) ∖ (Σ^* N(L) Σ^*)$ étant donnée une expression régulière dénotant $L$.
  ][
    On calcule d'abord $P(L)$, $D(L)$ et $F(L)$ à l'aide des fonctions précédentes, puis $N(L) = Σ^2 ∖ F(L)$ en énumérant tous les couples de lettres de $Σ$ et en retirant ceux de $F(L)$.

    Les ensembles $P(L)$, $D(L)$ et $N(L)$ étant finis, on construit directement un automate fini pour chacun des langages $P(L) Σ^*$, $Σ^* D(L)$ et $Σ^* N(L) Σ^*$.
    On sait algorithmiquement construire le complémentaire d'un automate (déterminisation, complétion puis inversion des états finaux et non finaux) et l'intersection de deux automates (automate produit).
    On en déduit un automate fini reconnaissant :
    $ P(L) Σ^* ∩ Σ^* D(L) ∩ overline(Σ^* N(L) Σ^*) = (P(L) Σ^* ∩ Σ^* D(L)) ∖ (Σ^* N(L) Σ^*). $
  ]

  #question(
    jury: [Le jury s'attend à ce que l'égalité de ces deux langages soit vérifiée par le biais d'automates les reconnaissant, à nouveau par une description de haut niveau.],
    label: <q-locaux-decision>,
  )[
    Décrire un algorithme permettant de détecter si le langage dénoté par une expression régulière est local ou non.
  ][
    On procède en quatre étapes :
    1. Calculer un automate $A$ reconnaissant $(P(L) Σ^* ∩ Σ^* D(L)) ∖ (Σ^* N(L) Σ^*)$ via la @q-locaux-automate.
    2. Calculer un automate $B$ reconnaissant $L ∖ {ε}$ à partir de l'expression régulière $e$, par exemple à l'aide de l'algorithme de Berry-Sethi (en rendant non final l'état initial).
    3. Construire un automate $C$ reconnaissant la différence symétrique $cal(L)(A) △ cal(L)(B) = (cal(L)(A) ∩ overline(cal(L)(B))) ∪ (overline(cal(L)(A)) ∩ cal(L)(B))$ à l'aide des constructions d'union, d'intersection et de complémentaire sur les automates finis.
    4. Par un parcours en profondeur ou en largeur depuis les états initiaux de $C$, tester si au moins un état final est accessible. S'il n'y en a aucun, $cal(L)(C) = ∅$, donc $cal(L)(A) = cal(L)(B)$ et $L$ est local. Sinon, $L$ n'est pas local.
  ]

  #question(
    jury: [Une justification haut niveau du fait qu'on peut se ramener à une expression régulière ne contenant pas le symbole vide suffit (on ne demande pas une preuve par induction détaillée, simplement le fait qu'on pourrait le faire).],
  )[
    Pourquoi est-il légitime de ne considérer que les expressions régulières ne faisant pas intervenir $∅$ ?
    Comment modifier l'algorithme obtenu dans le cas où cette contrainte n'est plus vérifiée ?
  ][
    Si $e$ est une expression régulière telle que $cal(L)(e) ≠ ∅$, il existe une expression régulière $e'$ ne contenant pas le symbole $∅$ telle que $cal(L)(e') = cal(L)(e)$ (en simplifiant inductivement $∅ ∣ f$, $f ∣ ∅$, $∅ f$, $f ∅$ et $∅^* = ε$).

    Si l'on autorise le symbole $∅$ dans $e$, on modifie l'algorithme comme suit :
    - tester si $cal(L)(e) = ∅$ (par exemple via un automate ou inductivement sur $e$)
    - si $cal(L)(e) = ∅$, renvoyer vrai car le langage vide est local
    - sinon, transformer inductivement $e$ en une expression équivalente $e'$ sans le symbole $∅$ et appliquer l'algorithme de la @q-locaux-decision à $e'$
  ]
]

#show: feuille.with(
  type: "tp",
  titre: ex.meta.titre,
  niveau: "MPI",
  concours: ex.meta.concours,
  exercices: (ex,),
  tp: (
    ouvrir: "localite.ml",
    squelette: ((source: "localite.ml"),),
    corrige: ((source: "langages-locaux-cor.ml"),),
    tests: ((source: "langages-locaux-tests.ml"),),
  ),
  corrige: est-corrige(),
)
