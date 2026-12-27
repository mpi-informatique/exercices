#import "/load.typ": code, est-corrige, exercice, feuille, question, sep, telecharger
#import code: code-extrait

#let c-code = read("recolte-dynamique-fleurs-cor.c")

#let ex = exercice(
  meta: (
    titre: "Récolte dynamique de fleurs",
    chapitres: ("algorithmique",),
    algorithmes: ("programmation-dynamique",),
    structures: ("tableau",),
    langages: ("C",),
    difficulte: 2,
    niveaux: ("MP2I", "MPI"),
    concours: (nom: "CCINP", annee: 2023, filiere: "MPI", oral: true),
  ),
  corrections: [
    - Question 2 : dans le corrigé d'origine, il manquait `);` à la fin de l'appel `recolte(champ, i - 1, 0)`.
    - Question 5 : dans le corrigé d'origine, les commentaires `/* Bord haut */` et `/* Bord gauche */` étaient inversés par rapport aux indices `x` (ligne) et `y` (colonne).
    - Dans le code testé, les dimensions sont fixées par les constantes `M` et `N` (en C, les prototypes de l'énoncé supposent `m` et `n` définis globalement).
  ],
)[
  _Consignes : cet énoncé est accompagné d'un code compagnon en C #telecharger("https://mpi-informatique.github.io/exercices/banque/devoirs/concours/oral/ccinp/ccinp-oral-recolte-dynamique-fleurs/bouquet_enonce.c")[`bouquet_enonce.c`] fournissant certaines des fonctions mentionnées dans l'énoncé. Il est à compléter en y implémentant les fonctions demandées. La ligne de compilation `gcc -o main.exe *.c -lm` (ou `make`) permet de créer l'exécutable `main.exe`._

  Une petite fille se trouve en haut à gauche (case A) d'un champ modélisé par un tableau rectangulaire de taille $m × n$ et doit se rendre dans la case B en bas à droite du champ où réside sa grand-mère.
  Chaque case du tableau, y compris les cases A et B, contient un certain nombre de fleurs.
  La petite fille, qui connaît depuis sa position initiale le nombre de fleurs de chaque case, doit se déplacer vers B de case en case, les seuls mouvements autorisés étant vers le bas ou vers la droite.
  À chaque déplacement, elle récolte les fleurs de la case atteinte.
  L'objectif pour elle est alors de faire le bouquet avec le plus de fleurs possible lors de son déplacement pour l'offrir à sa grand-mère.

  #question(
    jury: [On attend une réponse orale. Si elle est correcte, le jury ne demande même pas de justification.],
  )[
    On considère le champ suivant :
    #align(center, table(
      columns: 4,
      align: center + horizon,
      inset: 6pt,
      [$0$ (A)], [$1$], [$2$], [$3$],
      [$1$], [$2$], [$3$], [$4$],
      [$2$], [$3$], [$4$], [$0$],
      [$3$], [$4$], [$0$], [$1$ (B)],
    ))
    Donner le nombre maximal de fleurs cueillies par la petite fille.
  ][
    On trouve $11$ fleurs (par exemple en suivant le chemin $(0, 0) ⟶ (1, 0) ⟶ (2, 0) ⟶ (2, 1) ⟶ (2, 2) ⟶ (2, 3) ⟶ (3, 3)$, ou $(0, 0) ⟶ (0, 1) ⟶ (0, 2) ⟶ (0, 3) ⟶ (1, 3) ⟶ (2, 3) ⟶ (3, 3)$).
  ]

  #question(
    jury: [Il est attendu des candidats qu'ils soient attentifs aux cas de base. Ils peuvent factoriser la présentation de leur code et l'établissement de la relation de récurrence.],
    label: <q-fleurs-rec>,
  )[
    On note $n(i, j)$ le nombre maximal de fleurs que la petite fille peut récolter en se déplaçant de A à la case $(i, j)$.
    Exprimer $n(i, j)$ en fonction de $n(i - 1, j)$ et $n(i, j - 1)$.
    En déduire une fonction récursive de prototype `int recolte(int champ[m][n], int i, int j)` qui, étant données les coordonnées `i`, `j` d'une case, calcule le nombre maximal de fleurs cueillies par la petite fille de A à la case $(i, j)$.
  ][
    La récolte en une case $(i, j)$ dépend de la case du haut $(i - 1, j)$ et de celle de gauche $(i, j - 1)$, en distinguant les bords haut et gauche du champ :
    - $n(0, 0) = "champ"[0][0]$
    - pour $j ≥ 1$, $n(0, j) = "champ"[0][j] + n(0, j - 1)$
    - pour $i ≥ 1$, $n(i, 0) = "champ"[i][0] + n(i - 1, 0)$
    - pour $i ≥ 1$ et $j ≥ 1$, $n(i, j) = "champ"[i][j] + max(n(i - 1, j), n(i, j - 1))$

    #code-extrait(c-code, "recolte", language: "c")
  ]

  #question(
    jury: [Plusieurs méthodes sont acceptées pour répondre à cette question : le candidat peut par exemple compter le nombre d'appels en modifiant la fonction précédente ou à la main en déployant l'arbre d'appels.],
  )[
    On suppose $m = n = 4$ et on effectue donc un appel à `recolte(champ, 3, 3)` pour résoudre le problème posé.
    Donner le nombre de fois où votre fonction calcule le nombre maximal de fleurs cueillies dans la case $(1, 1)$ (deuxième case de la diagonale).
  ][
    Chaque chemin de $(3, 3)$ à $(1, 1)$ dans l'arbre d'appels effectue $2$ décrémentations de $i$ et $2$ décrémentations de $j$, dans un ordre quelconque.
    Il y a donc $binom(4, 2) = 6$ appels à `recolte(champ, 1, 1)`.
  ]

  D'une manière générale, le nombre d'appels à la fonction récursive est important.
  On a donc intérêt à transformer l'algorithme récursif en algorithme de programmation dynamique.
  On propose de déclarer dans le programme principal un tableau `fleurs` dont la case $(i, j)$ est destinée à contenir la récolte maximale que la petite fille peut obtenir en cheminant de A vers la case $(i, j)$.

  #question(
    jury: [Une réponse orale claire peut suffire. Le candidat peut aussi s'aider d'un schéma indiquant les dépendances entre les différents termes à calculer.],
    label: <q-fleurs-ordre>,
  )[
    Dans quel ordre remplir le tableau `fleurs` de sorte à éviter de recalculer une valeur ?
  ][
    Comme `fleurs[x][y]` dépend de `fleurs[x - 1][y]` et `fleurs[x][y - 1]`, on calcule d'abord les valeurs des cases sur les bords haut (première ligne) et gauche (première colonne), puis on remplit les autres cases soit ligne par ligne de gauche à droite, soit colonne par colonne de haut en bas.
  ]

  #question(
    label: <q-fleurs-iter>,
  )[
    Écrire une fonction de prototype `int recolte_iterative(int champ[m][n], int i, int j, int fleurs[m][n])` qui calcule, stocke dans `fleurs[i][j]` et retourne la cueillette maximale obtenue en parcourant le champ de A à la case $(i, j)$.
  ][
    Il s'agit d'une traduction des @q-fleurs-rec et @q-fleurs-ordre. Le code ci-dessous intègre aussi l'appel demandé à la question 7.
    #code-extrait(c-code, "recolte_iterative", language: "c")
  ]

  La fonction `recolte_iterative` permet de déterminer la cueillette maximale en $(i, j)$ mais ne précise pas le chemin parcouru pour l'obtenir.

  #question(
    jury: [On attend bien l'affichage des déplacements, et pas uniquement leur calcul. La mise en forme de l'affichage (avec sauts de lignes, tabulations, …) est en revanche libre.],
  )[
    Écrire la fonction de prototype `void deplacements(int fleurs[m][n], int i, int j)` qui affiche la suite des déplacements effectués par la petite fille sur un chemin permettant de récolter le nombre maximal de fleurs entre $(0, 0)$ et $(i, j)$.
  ][
    On commence par distinguer les cas limites, puis on appelle récursivement `deplacements` sur la case voisine (haut ou gauche) qui avait permis d'obtenir le plus de fleurs, avant d'afficher le déplacement correspondant.
    #code-extrait(c-code, "deplacements", language: "c")
  ]

  #question(
    jury: [Le jury est attentif à l'endroit où l'appel à cette fonction est effectué.],
  )[
    Insérer un appel de `deplacements` dans la fonction `recolte_iterative` pour afficher le chemin parcouru.
  ][
    L'appel `deplacements(fleurs, i, j);` est placé à la fin de `recolte_iterative` (@q-fleurs-iter), juste après le remplissage complet du tableau `fleurs` et avant le `return fleurs[i][j];`.
  ]
]

#show: feuille.with(
  type: "tp",
  titre: ex.meta.titre,
  niveau: "MPI",
  concours: ex.meta.concours,
  exercices: (ex,),
  tp: (
    ouvrir: "bouquet_enonce.c",
    squelette: ((source: "bouquet_enonce.c"),),
    corrige: ((source: "recolte-dynamique-fleurs-cor.c"),),
    tests: ((source: "recolte-dynamique-fleurs-tests.c"),),
  ),
  corrige: est-corrige(),
)
