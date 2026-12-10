#import "/load.typ": exercice, pb, question, theoremes
#import theoremes: probleme

#let ex = exercice(
  meta: (
    titre: "Le castor affairé",
    chapitres: ("decidabilite-et-classes-de-complexite",),
    competences: ("arret", "reduction-indecidabilite"),
    difficulte: 4,
    niveaux: ("MPI",),
    duree: (0, 40),
  ),
)[
  On considère une version idéalisée d'OCaml où la mémoire est illimitée et le type `int` représente des entiers arbitrairement grands. On appelle _programme_ une expression OCaml de type `int`, écrite avec les $128$ caractères ASCII. Sa _taille_ est son nombre de caractères. Si l'évaluation termine sans erreur, on dit que le programme _calcule_ la valeur obtenue.

  Par exemple, les deux programmes suivants calculent respectivement $13$ et $120$, alors que le troisième ne termine pas :
  #grid(
    columns: (0.45fr, 1.65fr, 1.25fr),
    column-gutter: 1.2em,
    align: left + top,
    [
      ```ocaml
      7 + 6
      ```
    ],
    [
      ```ocaml
      let rec fact n =
        if n = 0 then 1 else n * fact (n - 1)
      in fact 5
      ```
    ],
    [
      ```ocaml
      let rec fact n = n * fact (n - 1)
      in fact 5
      ```
    ],
  )

  Un _castor affairé_ (_busy beaver_) est un programme qui termine et calcule la plus grande valeur possible parmi tous les programmes de même taille. On définit le problème :
  #probleme[CASTOR][
    - Instance : le code source d'un programme OCaml $P$.
    - Question : $P$ est-il un castor affairé ?
  ]

  Pour $n ≥ 1$, on note $C(n)$ la valeur maximale renvoyée par un programme OCaml de taille $n$ qui termine sans erreur, et on pose $C(0) = 0$.

  #question[
    Combien existe-t-il de chaînes de $n$ caractères ASCII ? Expliquer pourquoi le fait qu'il n'y ait qu'un nombre fini de programmes de taille $n$ ne suffit pas pour conclure que la fonction $C$ est calculable.
  ][
    Il y a $128^n$ chaînes de longueur $n$, donc au plus $128^n$ programmes de taille $n$. Ce nombre est fini, mais pour calculer $C(n)$ en les exécutant tous, il faudrait pouvoir écarter ceux dont l'exécution ne termine jamais. Or on ne dispose pas a priori d'un moyen effectif de savoir si un programme donné termine.
  ]

  #question[
    Justifier que la fonction $C$ est bien définie pour tout $n ∈ NN$.
  ][
    Pour $n ≥ 1$, chaque programme de taille $n$ soit termine sans erreur en renvoyant un entier, soit échoue ou ne termine pas. De plus, le programme constitué de $n$ chiffres `1` est valide, termine et renvoie un entier. L'ensemble des entiers calculés par les programmes de taille $n$ qui terminent est donc une partie finie et non vide de $ZZ$, qui admet bien un maximum $C(n)$.
  ]

  #question(label: <q-castor-croissance>)[
    Montrer que $C$ est croissante sur $NN^*$, puis que pour tout $n ∈ NN^*$, $C(n + 4) > C(n)$.
  ][
    - En ajoutant une espace à la fin d'un castor affairé $P$ de taille $n ≥ 1$, on obtient un programme de taille $n + 1$ qui calcule le même entier $C(n)$, donc $C(n + 1) ≥ C(n)$.
    - En remplaçant $P$ par `(P)+1` (quatre caractères supplémentaires, ce qui préserve la priorité des opérateurs quelle que soit l'expression $P$), on obtient un programme de taille $n + 4$ qui termine et calcule $C(n) + 1$. Ainsi $C(n + 4) ≥ C(n) + 1 > C(n)$.
  ]

  #question[
    Que vaut $C(1)$ ? Cela contredit-il la non-calculabilité de $C$ ?
  ][
    Les seuls programmes valides de taille $1$ sont les chiffres de `0` à `9`, donc $C(1) = 9$. Connaître la valeur de $C$ en un point (ou même sur un ensemble fini) ne contredit pas sa non-calculabilité, qui porte sur l'existence d'un algorithme uniforme valable pour tout $n ∈ NN$.
  ]

  #question[
    Soit $f : NN ⟶ NN$ une fonction calculable. Montrer qu'il existe $k ∈ NN$ tel que, pour tout $n ≥ 1$, $f(n) ≤ C(floor(log_(10) n) + k)$.
  ][
    Comme $f$ est calculable, il existe un fragment OCaml `let f x = ... in f ` de longueur $k_0$ calculant $f(x)$ et terminant pour tout $x ∈ NN$.
    Pour $n ≥ 1$, l'écriture décimale de $n$ comporte $floor(log_(10) n) + 1$ chiffres. En concaténant cette écriture au fragment précédent, on obtient un programme valide de taille $floor(log_(10) n) + k_0 + 1$ qui termine et calcule $f(n)$. En posant $k = k_0 + 1$, on a bien $f(n) ≤ C(floor(log_(10) n) + k)$ pour tout $n ≥ 1$.
  ]

  #question[
    En déduire que la fonction $C$ n'est pas calculable.
  ][
    Soit $f : NN ⟶ NN$ une fonction calculable et $k ∈ NN$ la constante fournie par la question précédente. Comme $floor(log_(10) n) + k + 4 = o(n)$ lorsque $n ⟶ +∞$, il existe un entier $n_0 ≥ 1$ tel que $n_0 ≥ floor(log_(10) n_0) + k + 4$.
    D'après @q-castor-croissance, on obtient alors :
    $ f(n_0) ≤ C(floor(log_(10) n_0) + k) < C(floor(log_(10) n_0) + k + 4) ≤ C(n_0) $
    Ainsi $f ≠ C$. Aucune fonction calculable ne coïncide avec $C$, donc $C$ n'est pas calculable.
  ]

  #question[
    En déduire que le problème #pb("CASTOR") est indécidable.
  ][
    Supposons par l'absurde qu'un algorithme `est_castor` décide #pb("CASTOR"). On pourrait alors calculer $C(n)$ pour tout $n ≥ 1$ de la façon suivante :
    - énumérer tous les programmes OCaml syntaxiquement valides et bien typés de taille $n$
    - pour chacun, tester `est_castor P` (ce qui termine par hypothèse)
    - dès qu'un castor affairé $P$ est trouvé (il en existe au moins un), l'exécuter à l'aide d'une machine universelle (il termine par définition) et renvoyer sa valeur

    Cet algorithme terminerait toujours et calculerait $C(n)$, ce qui est absurde. Donc #pb("CASTOR") est indécidable.
  ]

  #question[
    Déduire de la non-calculabilité de $C$ que le problème #pb("ARRET") est indécidable (sans utiliser la preuve par diagonalisation du cours).
  ][
    Supposons par l'absurde que #pb("ARRET") soit décidable. On pourrait alors calculer $C(n)$ pour tout $n ≥ 1$ ainsi :
    - énumérer toutes les chaînes de longueur $n$ et ne retenir que les programmes OCaml valides de type `int`
    - utiliser le décideur de #pb("ARRET") pour ne garder que ceux qui terminent
    - exécuter ces programmes (en nombre fini, et qui terminent tous) via une machine universelle, puis renvoyer le maximum des entiers obtenus

    On obtiendrait un algorithme calculant $C$, contradiction. Ainsi #pb("ARRET") est indécidable.
  ]
]
