#import "/load.typ": code, est-corrige, exercice, feuille, question, sep, telecharger
#import code: code-extrait

#let c-src = read("sac-a-dos-glouton-cor.c")

#let ex = exercice(
  meta: (
    titre: "Problème du sac à dos et algorithme glouton",
    chapitres: ("algorithmique", "decidabilite-et-classes-de-complexite"),
    algorithmes: ("algorithme-glouton", "separation-et-evaluation"),
    structures: ("tableau",),
    langages: ("C",),
    difficulte: 2,
    niveaux: ("MPI",),
    concours: (nom: "CCINP", annee: 2022, filiere: "MPI", oral: true),
    mots-cles: ("sac à dos", "algorithme glouton", "contre-exemple", "NP", "séparation et évaluation", "élagage"),
  ),
)[
  _Consignes : l'exercice est à traiter en C (un squelette minimal #telecharger("https://mpi-informatique.github.io/exercices/banque/devoirs/concours/oral/ccinp/ccinp-oral-sac-a-dos-glouton/sac_a_dos.c")[`sac_a_dos.c`] est disponible). Compilation avec `gcc -Wall -o main.exe sac_a_dos.c` (ou `make`)._

  On dispose de $n ≥ 1$ objets ${o_0, …, o_(n - 1)}$ de valeurs respectives $(v_0, …, v_(n - 1)) ∈ NN^n$ et de poids respectifs $(p_0, …, p_(n - 1)) ∈ NN^n$. On souhaite transporter dans un sac de poids maximum $p_max$ un sous-ensemble d'objets ayant la plus grande valeur possible. Formellement, on souhaite donc maximiser
  $ sum_(i = 0)^(n - 1) x_i v_i $
  sous les contraintes
  $ (x_0, …, x_(n - 1)) ∈ {0, 1}^n #sep "et" #sep sum_(i = 0)^(n - 1) x_i p_i ≤ p_max. $
  Intuitivement, la variable $x_i$ vaut $1$ si l'objet $o_i$ est mis dans le sac et $0$ sinon.

  On propose d'utiliser un algorithme glouton dont le principe est de considérer les objets $o_0, o_1, …, o_(n - 1)$ dans l'ordre et de choisir à l'étape $i$ l'objet $i$ (donc poser $x_i = 1$) si celui-ci rentre dans le sac avec la contrainte de poids maximal respectée et ne pas le choisir (donc poser $x_i = 0$) sinon. On remarque que les valeurs $v_0, v_1, …, v_(n - 1)$ ne sont pas directement utilisées par cet algorithme, elles le seront lors du tri éventuel des objets.

  #question[
    Proposer un type de données pour implémenter, pour $n$ objets, leurs valeurs, leurs poids et les indicateurs $x_0, x_1, …, x_(n - 1)$.
  ][
    On peut regrouper le nombre d'objets, la capacité maximale et les trois tableaux dynamiques de taille `n` dans une structure :
    #code-extrait(c-src, "sac_a_dos", language: "c")
  ]

  #question[
    Écrire une fonction qui implémente la méthode gloutonne décrite ci-dessus à partir de $n$, $p_max$ et $p_0, p_1, …, p_(n - 1)$ et qui permet de renvoyer les indicateurs $x_0, x_1, …, x_(n - 1)$ pour le choix glouton.
  ][
    On alloue un tableau `x` de taille `n` et on maintient la capacité restante `reste` :
    #code-extrait(c-src, "choix_glouton", language: "c")
  ]

  #question[
    Écrire un programme complet qui permet de lire sur l'entrée standard (au clavier par défaut) un entier $n ≥ 1$, puis un entier naturel $p_max$, puis $n$ entiers naturels correspondant aux valeurs $v_0, v_1, …, v_(n - 1)$, puis $n$ entiers naturels correspondant aux poids $p_0, p_1, …, p_(n - 1)$ et qui affiche sur la sortie standard (l'écran par défaut) sous une forme de votre choix les indicateurs $x_0, x_1, …, x_(n - 1)$, la valeur de la solution $sum_(i = 0)^(n - 1) x_i v_i$ et le poids utilisé $sum_(i = 0)^(n - 1) x_i p_i$. On rappelle que le spécificateur de format pour lire ou écrire un entier est `%d`.
  ][
    ```c
    int main(void) {
      sac_a_dos s;
      if (scanf("%d %d", &s.n, &s.p_max) != 2 || s.n < 1 || s.p_max < 0) return 1;
      s.valeurs = malloc((size_t)s.n * sizeof(int));
      s.poids = malloc((size_t)s.n * sizeof(int));
      for (int i = 0; i < s.n; i++)
        if (scanf("%d", &s.valeurs[i]) != 1) return 1;
      for (int i = 0; i < s.n; i++)
        if (scanf("%d", &s.poids[i]) != 1) return 1;

      s.choix = choix_glouton(s.n, s.p_max, s.poids);

      int val_totale = 0;
      int poids_total = 0;
      printf("Indicateurs :");
      for (int i = 0; i < s.n; i++) {
        printf(" %d", s.choix[i]);
        if (s.choix[i]) {
          val_totale += s.valeurs[i];
          poids_total += s.poids[i];
        }
      }
      printf("\nValeur : %d\nPoids : %d\n", val_totale, poids_total);

      free(s.valeurs);
      free(s.poids);
      free(s.choix);
      return 0;
    }
    ```
  ]

  #question[
    L'algorithme glouton ci-dessus donne-t-il toujours une solution optimale ?
    + si on ne suppose rien sur l'ordre des objets a priori
    + si les objets sont triés par ordre de valeur décroissante
    + si les objets sont triés par ordre de poids croissant
    + si les objets sont triés par ordre décroissant des quotients $v_i / p_i$

    Justifier à chaque fois votre réponse à l'aide d'un contre-exemple ou d'une démonstration.
  ][
    La réponse est *non* dans les quatre cas :
    + *Ordre quelconque* : pour $p_max = 10$, $o_0 = (v = 1, p = 10)$ et $o_1 = (v = 100, p = 10)$, l'algorithme glouton choisit $o_0$ (valeur $1$) alors que ${o_1}$ donne une valeur de $100$.
    + *Valeurs décroissantes* : pour $p_max = 10$, $o_0 = (v = 11, p = 10)$, $o_1 = (v = 10, p = 5)$ et $o_2 = (v = 10, p = 5)$, l'algorithme glouton choisit $o_0$ (valeur $11$) alors que ${o_1, o_2}$ atteint $20$.
    + *Poids croissants* : pour $p_max = 10$, $o_0 = (v = 1, p = 5)$ et $o_1 = (v = 100, p = 6)$, l'algorithme glouton choisit $o_0$ (valeur $1$, reste $5 < 6$) alors que ${o_1}$ atteint $100$.
    + *Quotients $v_i / p_i$ décroissants* : pour $p_max = 10$, $o_0 = (v = 60, p = 6)$ (ratio $10$), $o_1 = (v = 45, p = 5)$ (ratio $9$) et $o_2 = (v = 45, p = 5)$ (ratio $9$), l'algorithme glouton choisit $o_0$ (valeur $60$, reste $4 < 5$) alors que ${o_1, o_2}$ atteint $90$.
  ]

  #question[
    Le problème du sac à dos étudié dans cet exercice est un problème d'optimisation. Donner le problème de décision associé en utilisant une valeur seuil $v_"seuil"$. Montrer que ce problème de décision est dans la classe NP.
  ][
    Le problème de décision associé prend en entrée $(n, p_max, (v_0, …, v_(n - 1)), (p_0, …, p_(n - 1)), v_"seuil")$ et demande s'il existe un vecteur $(x_0, …, x_(n - 1)) ∈ {0, 1}^n$ tel que :
    $ sum_(i = 0)^(n - 1) x_i p_i ≤ p_max #sep "et" #sep sum_(i = 0)^(n - 1) x_i v_i ≥ v_"seuil". $
    Un certificat pour une instance positive est un tel vecteur $x = (x_0, …, x_(n - 1)) ∈ {0, 1}^n$. Sa taille est de $n$ bits, donc polynomiale en la taille de l'entrée. Pour vérifier un certificat $x$, on parcourt les $n$ indices pour vérifier que chaque $x_i ∈ {0, 1}$, calculer $sum_(i = 0)^(n - 1) x_i p_i$ et $sum_(i = 0)^(n - 1) x_i v_i$, puis tester les deux inégalités. Ce vérificateur s'exécute en temps polynomial en la taille de l'entrée (les additions d'entiers codés en binaire étant linéaires en leur nombre de bits). Le problème de décision appartient donc à NP.
  ]

  #question[
    Quelle serait la complexité d'une méthode qui examinerait tous les choix possibles pour retenir le meilleur ? Quelles stratégies d'élagage pourrait-on mettre en œuvre pour réduire l'espace de recherche ?

    _On peut montrer que ce problème de décision est NP-complet._
  ][
    Il y a $2^n$ vecteurs $(x_0, …, x_(n - 1)) ∈ {0, 1}^n$. En parcourant l'arbre binaire des choix par retour sur trace tout en maintenant le poids courant et la valeur courante en $cal(O)(1)$ par nœud, la complexité en temps est $Θ(2^n)$ (ou $Θ(n 2^n)$ si l'on recalcule les sommes depuis zéro pour chaque sous-ensemble).

    On peut accélérer cette recherche par _séparation et évaluation_ (_branch and bound_) à l'aide de deux élagages principaux :
    - *Élagage par faisabilité* : couper immédiatement toute branche dès que le poids cumulé des objets déjà retenus dépasse $p_max$ (ou dès qu'un objet ne tient plus dans la capacité restante).
    - *Élagage par borne supérieure* : conserver la meilleure valeur `v_best` déjà trouvée (que l'on peut initialiser par l'algorithme glouton après tri par $v_i / p_i$ décroissant) et majorer la valeur maximale atteignable dans la branche courante — simplement par la somme des valeurs des objets restants, ou plus finement en résolvant le sac à dos fractionnaire sur les objets restants triés par $v_i / p_i$ décroissant. Dès que cette borne supérieure est inférieure ou égale à `v_best`, on coupe la branche.
  ]
]

#show: feuille.with(
  type: "tp",
  titre: ex.meta.titre,
  niveau: "MPI",
  concours: ex.meta.concours,
  exercices: (ex,),
  tp: (
    ouvrir: "sac_a_dos.c",
    squelette: ((source: "sac_a_dos.c"),),
    corrige: ((source: "sac-a-dos-glouton-cor.c"),),
    tests: ((source: "sac-a-dos-glouton-tests.c"),),
  ),
  corrige: est-corrige(),
)
