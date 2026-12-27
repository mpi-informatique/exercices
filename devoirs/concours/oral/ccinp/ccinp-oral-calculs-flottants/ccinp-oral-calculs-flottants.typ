#import "/load.typ": code, est-corrige, exercice, feuille, question, sep, telecharger
#import code: code-extrait

#let c-code = read("calculs-flottants-cor.c")

#let ex = exercice(
  meta: (
    titre: "Calculs avec les flottants",
    chapitres: ("methodes-de-programmation", "structures"),
    structures: ("liste-chainee",),
    langages: ("C",),
    difficulte: 2,
    niveaux: ("MP2I", "MPI"),
    concours: (nom: "CCINP", annee: 2023, filiere: "MPI", oral: true),
  ),
)[
  _Consignes : cet énoncé est accompagné d'un code compagnon en C #telecharger("https://mpi-informatique.github.io/exercices/banque/devoirs/concours/oral/ccinp/ccinp-oral-calculs-flottants/flottants.c")[`flottants.c`] fournissant les structures de données et certaines fonctions mentionnées dans l'énoncé. Il est à compléter en y implémentant les fonctions demandées. La ligne de compilation `gcc -o main.exe *.c -lm` (ou `make`) permet de créer l'exécutable `main.exe`._

  Un nombre réel $x$ est représenté en machine en base $2$ par un flottant qui a un signe $s$, une mantisse $m$ et un exposant $e$ tels que $x = s × m × 2^e$.
  Dans la norme IEEE 754, en convention normalisée, la partie entière de la mantisse est $1$, qui est un bit caché.
  En simple précision, le signe est codé sur $1$ bit, la partie décimale de la mantisse sur $23$ bits et l'exposant sur $8$ bits.
  En double précision, le signe est codé sur $1$ bit, la partie décimale de la mantisse sur $52$ bits et l'exposant sur $11$ bits.

  Dans cet exercice, on observe le résultat de calculs obtenus par un programme.
  On pourra utiliser la fonction de signature `double pow(double v, double p)` qui calcule $v^p$.

  #question(
    jury: [Le jury attend une brève explication du comportement constaté.],
  )[
    Dans la fonction principale `main`, on a défini $3$ variables `a`, `b`, `c` de type `double`.
    Compléter le code pour calculer et afficher le résultat des opérations `(a + b) + c` et `a + (b + c)`.
    Que constatez-vous ?
  ][
    ```c
    printf("(a + b) + c = %.17g\n", (a + b) + c);
    printf("a + (b + c) = %.17g\n", a + (b + c));
    ```
    Les deux résultats diffèrent : l'addition en virgule flottante n'est pas associative.
    Par exemple, si $a = 10^(16)$, $b = -10^(16)$ et $c = 1$, alors $(a + b) + c$ vaut $0 + 1 = 1$, tandis que dans $b + c$ la valeur $c$ est absorbée par $b$ faute de bits de mantisse suffisants, donnant $a + (b + c) = 0$.
  ]

  #question(
    jury: [Le jury attend une explication faisant le lien entre la valeur trouvée et le format de représentation des flottants rappelé dans l'énoncé.],
  )[
    Compte tenu des approximations faites lors du codage, on peut trouver plusieurs nombres $x$ tels que $1 + x = 1$ après un calcul fait par la machine.
    Le plus petit nombre représentable exactement en machine et supérieur à $1$ s'écrit $1 + ε$, avec $ε$ un réel appelé _$ε$ machine_.
    On admet que $ε$ s'écrit sous la forme $2^(-n)$ avec $n$ un entier naturel strictement positif.
    Écrire une fonction de signature `double epsilon()` qui renvoie la valeur de $n$.
    Justifier cette valeur.
  ][
    #code-extrait(c-code, "epsilon", language: "c")

    La fonction renvoie $52$.
    En effet, en double précision IEEE 754, le nombre $1$ a pour exposant $e = 0$ et sa mantisse comporte $52$ bits après la virgule.
    Le flottant immédiatement supérieur à $1$ s'obtient en mettant le dernier bit de la mantisse à $1$, ce qui correspond à $1 + 2^(-52)$ : l'écart minimal est donc $ε = 2^(-52)$, soit $n = 52$.
    Pour $n = 53$, $1 + 2^(-53)$ est à égale distance de $1$ et de $1 + 2^(-52)$, et l'arrondi au plus proche pair le ramène exactement à $1$.
  ]

  #question(
    jury: [Une fonction récursive naïve suffit à obtenir tous les points à cette question, mais le candidat est bien entendu libre de stocker les valeurs de la suite demandée pour éviter d'avoir à les recalculer.],
  )[
    On considère une suite $(u_n)_(n ∈ NN)$ définie par :
    $
      cases(
        u_0 = 2,
        u_1 = -4,
        u_n = 111 - 1130 / u_(n - 1) + 3000 / (u_(n - 1) × u_(n - 2)) & "si" n ≥ 2.
      )
    $
    Écrire une fonction de signature `double u(int n)` qui renvoie la valeur du terme $u_n$.
  ][
    #code-extrait(c-code, "u", language: "c")
  ]

  #question(
    jury: [La question ne demande pas de justifier la limite théorique. Le jury doit voir apparaître les premiers termes correctement et clairement affichés.],
  )[
    La limite théorique de la suite $(u_n)_(n ∈ NN)$ est $6$.
    Compléter la fonction `main` afin d'afficher les $22$ premiers termes de la suite.
    Vers quelle valeur semble tendre la suite ?
  ][
    ```c
    for (int n = 0; n < 22; n++) {
      printf("u(%2d) = %.15f\n", n, u(n));
    }
    ```
    La suite calculée en `double` s'approche d'abord de $6$ (jusqu'aux alentours de $n = 10$), puis diverge de $6$ et semble tendre vers $100$.
    Cette divergence est due à l'amplification des erreurs d'arrondi vers le point fixe attractif $100$ de la récurrence (suite de Muller).
  ]

  #question[
    On définit une liste chaînée de nombres à l'aide d'une structure `nb` comportant un `double` et un pointeur vers une structure `nb` :
    #code-extrait(c-code, "nb", language: "c")
    Écrire une fonction de signature `double somme(struct nb* tab)` qui calcule la somme des éléments de la liste `tab`.
  ][
    #code-extrait(c-code, "somme", language: "c")
  ]

  #question(
    jury: [À cette question, un candidat qui aurait fait le choix d'implémenter `somme2` directement et sans utiliser le code déjà fourni, en expliquant sa démarche, aurait eu tous les points.],
  )[
    L'algorithme suivant permet d'augmenter la précision lors du calcul d'une somme :
    ```
    Entrée : une liste l de réels triée dans l'ordre croissant de taille au moins 2
    Sortie : la somme des réels contenus dans la liste l

    tant que la liste l contient strictement plus d'un élément faire
      Calculer la somme s = x + y des deux premiers éléments x et y de l
      Supprimer x et y de l
      Insérer s dans l de sorte que l reste triée
    renvoyer l'unique élément de l
    ```
    + Compléter la fonction `somme2` qui implémente cet algorithme.
    + La fonction proposée ne prend pas en compte un cas d'insertion. Illustrer ce propos.
  ][
    + On peut implémenter l'algorithme avec une fonction auxiliaire `inserer_trie` qui gère tous les cas d'insertion (liste vide, en tête, au milieu et en fin de liste) :
      #code-extrait(c-code, ("inserer_trie", "somme2"), language: "c")
    + Un cas souvent omis lors de la réinsertion dans la liste restante est l'insertion *en tête* de liste (lorsque `s <= l->x`, ce qui survient dès que la somme des deux plus petits éléments reste inférieure au troisième, par exemple pour $l = [1, 2, 10]$ où $s = 3 ≤ 10$, ou avec des nombres négatifs) ainsi que le cas où la liste restante est vide (deux éléments au départ).
  ]
]

#show: feuille.with(
  type: "tp",
  titre: ex.meta.titre,
  niveau: "MPI",
  concours: ex.meta.concours,
  exercices: (ex,),
  tp: (
    ouvrir: "flottants.c",
    squelette: ((source: "flottants.c"),),
    corrige: ((source: "calculs-flottants-cor.c"),),
    tests: ((source: "calculs-flottants-tests.c"),),
  ),
  corrige: est-corrige(),
)
