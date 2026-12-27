#import "/load.typ": code, est-corrige, exercice, feuille, question, sep, telecharger
#import code: code-extrait

#let c-src = read("occurrences-dichotomie-cor.c")

#let ex = exercice(
  meta: (
    titre: "Occurrences dans un tableau trié par dichotomie",
    chapitres: ("algorithmique", "methodes-de-programmation"),
    algorithmes: ("dichotomie",),
    structures: ("tableau",),
    langages: ("C",),
    difficulte: 1,
    niveaux: ("MP2I", "MPI"),
    concours: (nom: "CCINP", annee: 2022, filiere: "MPI", oral: true),
    mots-cles: ("dichotomie", "occurrences", "tableau trié", "invariant", "variant", "terminaison"),
  ),
  corrections: [
    - Question 1 : dans l'énoncé d'origine, le prototype indiquait `bool nb_occurrences` alors que le squelette `exercice_b_4.c` et la spécification attendent `int nb_occurrences`.
  ],
)[
  _Consignes : l'exercice est à traiter en C. Le squelette #telecharger("https://mpi-informatique.github.io/exercices/banque/devoirs/concours/oral/ccinp/ccinp-oral-occurrences-dichotomie/exercice_b_4.c")[`exercice_b_4.c`] est fourni avec un jeu de tests qu'il ne faut pas modifier (compilation avec `gcc -Wall -o main.exe exercice_b_4.c` ou `make`)._

  Dans tout l'exercice, on ne considère que des tableaux d'entiers de taille $n ≥ 0$.

  #question[
    Écrire une fonction de prototype ```c int nb_occurrences(int n, int* tab, int x)``` qui renvoie le nombre d'occurrences de l'élément `x` dans le tableau `tab` de taille `n`. Quelle est la complexité de cette fonction ?
  ][
    #code-extrait(c-src, "nb_occurrences", language: "c")
    La boucle examine exactement les $n$ éléments du tableau en temps constant par itération, donc la complexité en temps est $Θ(n)$ (et $cal(O)(1)$ en espace).
  ]

  Dans toute la suite, on suppose que les tableaux sont _triés_ dans l'ordre croissant. On va chercher à écrire une version plus efficace de la fonction ci-dessus qui exploite cette propriété. On cherche tout d'abord à écrire une fonction ```c int une_occurrence(int n, int* tab, int x)``` qui permet de renvoyer un indice d'une occurrence quelconque de l'élément `x` s'il est présent dans le tableau et `-1` sinon. On procède par dichotomie.

  #question(label: <q-dicho-une>)[
    Compléter le code de la fonction ```c int une_occurrence(int n, int* tab, int x)``` qui vous est donnée dans le squelette. Cette fonction doit avoir une complexité en $cal(O)(log n)$.
  ][
    #code-extrait(c-src, "une_occurrence", language: "c")
  ]

  #question[
    Écrire une fonction ```c int premiere_occurrence(int n, int* tab, int x)``` qui renvoie l'indice de la première occurrence d'un élément `x` dans un tableau `tab` de taille `n` si cet élément est présent et `-1` sinon. Cette fonction doit avoir une complexité en $cal(O)(log n)$.
  ][
    Lorsque `tab[m] == x`, on mémorise `m` dans `res` puis on poursuit la recherche dans la moitié gauche (`f = m - 1`) afin de trouver un éventuel indice plus petit :
    #code-extrait(c-src, "premiere_occurrence", language: "c")
    Comme dans la recherche dichotomique classique, la taille de l'intervalle est divisée au moins par $2$ à chaque itération, d'où une complexité en $cal(O)(log n)$.
  ]

  #question[
    Écrire une fonction ```c int nombre_occurrences(int n, int* tab, int x)``` qui renvoie le nombre d'occurrences de l'élément `x` dans le tableau `tab` de taille `n`. Cette fonction devra avoir une complexité en $cal(O)(log n)$.
  ][
    Les occurrences de `x` étant contiguës dans le tableau trié, on calcule la première occurrence `p` puis, si `p != -1`, la dernière occurrence `q` par une dichotomie symétrique (en poursuivant à droite avec `d = m + 1` lorsque `tab[m] == x`). Le nombre d'occurrences vaut alors `q - p + 1` :
    #code-extrait(c-src, ("derniere_occurrence", "nombre_occurrences"), language: "c")
    Chaque recherche dichotomique s'exécute en $cal(O)(log n)$, donc la complexité totale est $cal(O)(log n)$.
  ]

  #question[
    Justifier que la fonction `une_occurrence` termine et est correcte. On donnera un variant et un invariant de boucle que l'on justifiera.
  ][
    - *Terminaison* : considérons le variant $v = f - d + 1$. Tant que l'on entre dans la boucle (`d <= f`), on a $v ∈ NN^*$ et $d ≤ m ≤ f$. Si `tab[m] == x`, la boucle s'arrête immédiatement par `break`. Sinon, soit `d` devient `m + 1` (et le nouveau variant vaut $f - m < f - d + 1 = v$), soit `f` devient `m - 1` (et le nouveau variant vaut $m - d < f - d + 1 = v$). Ainsi $v$ est un entier naturel qui décroît strictement à chaque itération sans arrêt : la boucle termine.
    - *Invariant* : considérons la propriété $cal(I)$ suivante, vérifiée avant chaque test de la condition de boucle (en l'absence de sortie par `break`) :
      $ 0 ≤ d, #sep f < n, #sep "res" = -1 #sep "et" #sep (∃ k ∈ ⟦0, n - 1⟧, thick "tab"[k] = x) ⟹ (∃ k ∈ ⟦d, f⟧, thick "tab"[k] = x). $
      - *Initialisation* : avant la boucle, $d = 0$, $f = n - 1$, `res = -1` et $⟦d, f⟧ = ⟦0, n - 1⟧$, donc $cal(I)$ est vérifiée.
      - *Conservation* : supposons $cal(I)$ vraie et $d ≤ f$. Alors $0 ≤ d ≤ m ≤ f < n$ (l'accès `tab[m]` est licite). Si `tab[m] < x`, comme `tab` est trié par ordre croissant, aucun indice $k ≤ m$ ne vérifie `tab[k] == x`, donc toute éventuelle occurrence dans $⟦d, f⟧$ se trouve dans $⟦m + 1, f⟧$. De même, si `tab[m] > x`, aucune occurrence ne se trouve dans $⟦m, f⟧$, donc toute éventuelle occurrence se trouve dans $⟦d, m - 1⟧$. Les bornes restent dans $⟦0, n⟧$ et $⟦-1, n - 1⟧$ et `res` reste égal à `-1` : $cal(I)$ est conservée.
    - *Correction* :
      - si la boucle s'arrête par `break`, alors $0 ≤ m < n$ et `tab[m] == x`, donc la valeur renvoyée `res = m` est bien l'indice d'une occurrence de `x`
      - si la boucle termine naturellement, on a $d > f$ donc $⟦d, f⟧ = ∅$. D'après $cal(I)$, `x` n'apparaît pas dans `tab` et la fonction renvoie bien `res = -1`
  ]

  #question[
    Montrer que la complexité de la fonction `une_occurrence` est bien en $cal(O)(log n)$.
  ][
    Notons $L_k = f_k - d_k + 1$ la taille de l'intervalle de recherche au début de la $k$-ième itération, avec $L_0 = n$. Si l'itération $k$ ne s'arrête pas par `break`, le milieu $m = d_k + floor((f_k - d_k) / 2)$ partage l'intervalle en deux parties de tailles au plus $floor(L_k / 2)$ :
    - à gauche : $m - d_k = floor((L_k - 1) / 2) ≤ floor(L_k / 2)$
    - à droite : $f_k - m = ceil((L_k - 1) / 2) = floor(L_k / 2)$

    On a donc $L_(k + 1) ≤ L_k / 2$, d'où par récurrence $L_k ≤ n / 2^k$. Tant que l'algorithme n'a pas terminé, $L_k ≥ 1$, donc $2^k ≤ n$, soit $k ≤ log_2 n$. La boucle effectue donc au plus $floor(log_2 n) + 1$ itérations, chacune en temps constant, d'où une complexité temporelle en $cal(O)(log n)$.
  ]
]

#show: feuille.with(
  type: "tp",
  titre: ex.meta.titre,
  niveau: "MPI",
  concours: ex.meta.concours,
  exercices: (ex,),
  tp: (
    ouvrir: "exercice_b_4.c",
    squelette: ((source: "exercice_b_4.c"),),
    corrige: ((source: "occurrences-dichotomie-cor.c"),),
    tests: ((source: "occurrences-dichotomie-tests.c"),),
  ),
  corrige: est-corrige(),
)
