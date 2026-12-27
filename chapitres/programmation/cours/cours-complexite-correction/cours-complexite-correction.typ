#import "/load.typ": (
  article-only, cetz, colonnes-cours, cours-et-presentation, est-presentation, formules-reparties, liste-cours, slide,
  slides-only, solution, tableau, taille-presentation, theoremes,
)
#import theoremes: definition, exemple, exercice, methode, proposition

#show: cours-et-presentation.with(titre: "Complexité et correction – MP2I", niveau: "MPI", chapitres: ("algorithmique", "methodes-de-programmation"))

= Correction d'un algorithme

== Spécification, terminaison et correction

#definition(coeur: true)[Spécification, terminaison et correction][
  La _spécification_ d'un algorithme précise une _précondition_ (hypothèses sur l'entrée) et une _postcondition_ (propriété attendue en sortie). Pour toute entrée vérifiant la précondition :
  - l'algorithme _termine_ s'il s'arrête au bout d'un nombre fini d'étapes
  - il est _partiellement correct_ si, lorsqu'il termine, le résultat vérifie la postcondition
  - il est _totalement correct_ s'il termine et est partiellement correct
]

#underline[Remarque] : les deux notions sont indépendantes. Une boucle infinie est partiellement correcte vis-à-vis de toute postcondition, tandis qu'un algorithme qui renvoie toujours $0$ termine sans être correct en général.

== Preuve d'une boucle : variant et invariant

#definition(coeur: true)[Variant et invariant de boucle][
  - Un _variant de boucle_ est une quantité à valeurs dans $NN$ qui décroît strictement à chaque itération.
  - Un _invariant de boucle_ est une propriété vérifiée avant l'entrée dans la boucle et conservée par chaque itération.
]

#slide()

#methode(title: "Prouver la correction totale d'une boucle", coeur: true)[
  + *Terminaison* : exhiber un variant $v ∈ NN$ qui décroît strictement à chaque tour. Toute suite strictement décroissante d'entiers naturels étant finie, la boucle termine.
  + *Initialisation* : vérifier que l'invariant $cal(I)$ est vrai avant la première itération.
  + *Hérédité* : montrer que si $cal(I)$ et la condition de boucle sont vraies au début d'un tour alors $cal(I)$ reste vraie à la fin du tour.
  + *Conclusion* : à la sortie, $cal(I)$ et la négation de la condition de boucle impliquent la postcondition.
]

#slide()

#exercice[Recherche dichotomique][
  On considère la fonction C ci-dessous, avec pour précondition $n ≥ 1$ et `t` tableau de $n$ entiers trié dans l'ordre croissant.
  #colonnes-cours(
    columns: (1.05fr, 1fr),
    align: left + top,
    empiler-presentation: false,
    [
      ```c
      bool dicho(int e, const int *t, int n) {
        int g = 0, d = n - 1;
        while (g < d) {
          int m = (g + d) / 2;
          if (t[m] >= e) d = m;
          else g = m;
        }
        return t[g] == e;
      }
      ```
    ],
    [
      + Montrer que `dicho` ne termine pas toujours et indiquer comment la corriger.
      + Prouver la terminaison et la correction totale de la fonction corrigée.
    ],
  )
][
  + Sur ```c t = {0, 1}``` ($n = 2$) et ```c e = 1```, on a initialement $g = 0$ et $d = 1$, donc $m = floor((0 + 1) / 2) = 0$. Comme ```c t[0] < 1```, l'instruction ```c g = m``` laisse $g = 0$ et $d = 1$ inchangés : la boucle ne termine pas. On corrige en remplaçant ```c g = m``` par ```c g = m + 1```.
  + *Terminaison.* On considère le variant $v = d - g$. Avant la boucle, $v = n - 1 ≥ 0$. Supposons $g < d$ au début d'un tour : on a $m = floor((g + d) / 2)$, donc $g ≤ m < d$.
    - Si ```c t[m] >= e```, on remplace $d$ par $m$. Alors $v' = m - g ≥ 0$ et $m ≤ (g + d) / 2$, d'où $v' ≤ (d - g) / 2 < v$ car $d - g ≥ 1$.
    - Si ```c t[m] < e```, on remplace $g$ par $m + 1$. Comme $m < d$, on a $m + 1 ≤ d$, donc $v' = d - (m + 1) ≥ 0$. De plus $m > (g + d) / 2 - 1$, d'où $m + 1 > (g + d) / 2$ et $v' < (d - g) / 2 < v$.
    Ainsi $v ∈ NN$ décroît strictement à chaque tour et la boucle termine.

    *Correction partielle.* On choisit l'invariant $cal(I)$ : « $0 ≤ g ≤ d < n$ et $e ∈ t[0..n - 1] <==> e ∈ t[g..d]$ ».
    - *Initialisation* : avant la boucle, $g = 0 ≤ d = n - 1$ (car $n ≥ 1$) et $t[g..d] = t[0..n - 1]$, donc $cal(I)$ est vraie.
    - *Hérédité* : supposons $cal(I)$ et $g < d$ vrais au début d'un tour. On a vu que $0 ≤ g ≤ m < m + 1 ≤ d < n$. Si ```c t[m] >= e```, comme `t` est croissant, aucun élément d'indice strictement supérieur à $m$ ne peut être strictement inférieur à ```c t[m]``` : si $e$ figure dans $t[m + 1..d]$ alors $e ≥ t[m + 1] ≥ t[m] ≥ e$ donc $t[m] = e$ et $e ∈ t[g..m]$. Ainsi $e ∈ t[g..d] <==> e ∈ t[g..m]$. Si ```c t[m] < e```, tous les éléments de $t[g..m]$ sont strictement inférieurs à $e$, donc $e ∈ t[g..d] <==> e ∈ t[m + 1..d]$. Dans les deux cas, $cal(I)$ est conservée.
    - *Conclusion* : à la sortie, $g ≥ d$ et l'invariant donne $g ≤ d$, donc $g = d$. L'invariant devient alors $e ∈ t[0..n - 1] <==> t[g] = e$, qui est exactement la valeur renvoyée.
]

== Fonctions récursives : ordre bien fondé et induction

#definition(coeur: true)[Ordre bien fondé][
  Un ordre $(E, ≺)$ est _bien fondé_ s'il n'existe aucune suite infinie strictement décroissante dans $E$ (de manière équivalente, toute partie non vide de $E$ possède un élément minimal).
]

Exemples usuels : $(NN, <)$, l'_ordre lexicographique_ sur $NN^k$ et l'_ordre structurel_ sur les listes ou arbres (être une sous-structure stricte).

#slide()

#methode(title: "Prouver une fonction récursive", coeur: true)[
  - *Terminaison* : associer aux arguments une mesure dans un ensemble bien fondé qui décroît strictement à chaque appel récursif.
  - *Correction* : raisonner par récurrence (simple ou forte) sur la mesure, ou par _induction structurelle_ sur la structure de données (cas de base, hypothèse d'induction sur les sous-structures, hérédité).
]

#underline[Remarque] : pour une fonction à plusieurs paramètres décroissants (comme la fusion de deux listes triées), la somme des tailles $|l_1| + |l_2| ∈ NN$ ou l'ordre lexicographique sur $NN^2$ fournit souvent un variant simple.

#slide()

#taille-presentation(18pt)[
  #exercice[Parcours infixe et induction structurelle][
    On représente les arbres binaires en OCaml par ```ocaml type 'a arb = V | N of 'a * 'a arb * 'a arb```.
    #colonnes-cours(
      columns: (1.15fr, 1fr),
      align: left + top,
      empiler-presentation: false,
      [
        ```ocaml
        let rec infixe = function
          | V -> []
          | N (x, g, d) -> infixe g @ (x :: infixe d)

        let infixe_lin a =
          let rec aux a acc = match a with
            | V -> acc
            | N (x, g, d) -> aux g (x :: aux d acc)
          in
          aux a []
        ```
      ],
      [
        + Montrer par induction structurelle que pour tout arbre `a` et toute liste `acc`, ```ocaml aux a acc = infixe a @ acc```. En déduire la correction de `infixe_lin`.
        + Comparer les complexités dans le pire cas de `infixe` et `infixe_lin` sur un arbre de taille $n$.
      ],
    )
  ][
    + *Terminaison* : à chaque appel récursif de `aux`, l'arbre passé en premier argument est un sous-arbre strict de l'arbre courant, donc sa taille décroît strictement dans $(NN, <)$.

      *Correction* : montrons par induction structurelle sur `a` la propriété $cal(P)(a)$ : « pour toute liste `acc`, ```ocaml aux a acc = infixe a @ acc``` ».
      - *Cas de base* (`a = V`) : pour toute liste `acc`, ```ocaml aux V acc = acc = [] @ acc = infixe V @ acc```.
      - *Hérédité* : soit ```ocaml a = N (x, g, d)``` tel que $cal(P)(g)$ et $cal(P)(d)$ soient vraies. Pour toute liste `acc` :
        $ "aux"(N(x, g, d), "acc") &= "aux"(g, x :: "aux"(d, "acc")) \
        &= "infixe"(g) med @ med (x :: "aux"(d, "acc")) && ("par " cal(P)(g)) \
        &= "infixe"(g) med @ med (x :: ("infixe"(d) med @ med "acc")) && ("par " cal(P)(d)) \
        &= ("infixe"(g) med @ med (x :: "infixe"(d))) med @ med "acc" = "infixe"(a) med @ med "acc". $
      En appliquant $cal(P)(a)$ à `acc = []`, on obtient ```ocaml infixe_lin a = aux a [] = infixe a @ [] = infixe a```.
    + La concaténation ```ocaml l1 @ l2``` coûte $Θ(|l_1|)$. Sur un peigne gauche à $n$ nœuds, `infixe` effectue des concaténations de tailles $0, 1, …, n - 1$, soit une complexité dans le pire cas en $Θ(n^2)$. À l'inverse, `aux` effectue exactement un ajout en tête (`::`, en $cal(O)(1)$) par nœud et un appel par feuille vide : `infixe_lin` s'exécute en $Θ(n)$.
  ]
]

= Complexité d'un algorithme

== Modèle de calcul et notations asymptotiques

La _complexité en temps_ compte le nombre d'_opérations élémentaires_ (lectures et écritures en mémoire, comparaisons, opérations arithmétiques sur entiers machine) en fonction de la taille $n$ de l'entrée. La _complexité en espace_ mesure la mémoire utilisée, y compris la pile d'appels récursifs (dont la taille est proportionnelle à la profondeur maximale de récursion).

#slide()

#definition(coeur: true)[Notations asymptotiques][
  Soient $f, g : NN ⟶ RR_+^*$. On note :
  - $f(n) = cal(O)(g(n))$ s'il existe $C > 0$ et $n_0 ∈ NN$ tels que $∀ n ≥ n_0, thick f(n) ≤ C g(n)$
  - $f(n) = Ω(g(n))$ s'il existe $c > 0$ et $n_0 ∈ NN$ tels que $∀ n ≥ n_0, thick f(n) ≥ c g(n)$
  - $f(n) = Θ(g(n))$ si $f(n) = cal(O)(g(n))$ et $f(n) = Ω(g(n))$
]

#underline[Remarque] :
- Pour tous $a, b > 1$, $log_a n = (log_b n) / (log_b a) = Θ(log_b n)$ : on omet la base dans $cal(O)(log n)$.
- Hiérarchie usuelle : $cal(O)(1) ⊂ cal(O)(log n) ⊂ cal(O)(sqrt(n)) ⊂ cal(O)(n) ⊂ cal(O)(n log n) ⊂ cal(O)(n^2) ⊂ cal(O)(2^n) ⊂ cal(O)(n!)$.

== Pire cas, meilleur cas et cas moyen

#definition(coeur: true)[Meilleur cas, pire cas, cas moyen][
  Soient $E_n$ l'ensemble fini non vide des entrées de taille $n$ et $T(x)$ le coût de l'algorithme sur $x ∈ E_n$.
  #formules-reparties(
    empiler-presentation: true,
    [$T_("min") (n) = min_(x ∈ E_n) T(x)$],
    [$T_("max") (n) = max_(x ∈ E_n) T(x)$],
    [$T_("moy") (n) = EE[T(X)] = ∑_(x ∈ E_n) PP(X = x) T(x)$],
  )
]

Par défaut, on étudie le _pire cas_ $T_("max") (n)$, qui fournit une garantie sur toute entrée. Le cas moyen dépend de la loi de probabilité choisie sur $E_n$ (souvent uniforme). Par exemple, le tri rapide est en $Θ(n^2)$ dans le pire cas mais en $Θ(n log n)$ en moyenne.

== Récurrences de complexité usuelles

#taille-presentation(16.5pt)[
  #tableau(
    columns: (1.35fr, 0.75fr, 1.5fr),
    table.header([*Relation de récurrence*], [*Ordre de grandeur*], [*Exemples d'algorithmes*]),
    [$T(n) = T(n - 1) + Θ(1)$], [$Θ(n)$], [Parcours de liste ou de tableau],
    [$T(n) = T(n - 1) + Θ(n)$], [$Θ(n^2)$], [Tri par insertion ou par sélection],
    [$T(n) = T(floor(n / 2)) + Θ(1)$], [$Θ(log n)$], [Dichotomie, exponentiation rapide],
    [$T(n) = 2 T(floor(n / 2)) + Θ(1)$], [$Θ(n)$], [Parcours d'arbre équilibré, tableau trié en ABR],
    [$T(n) = 2 T(floor(n / 2)) + Θ(n)$], [$Θ(n log n)$], [Tri fusion],
    [$T(n) = 2 T(n - 1) + Θ(1)$], [$Θ(2^n)$], [Tours de Hanoï],
  )
]

#slide()

#methode(title: "Justifier une récurrence de complexité", coeur: true)[
  Le théorème-maître général est hors programme : on justifie chaque relation par un encadrement élémentaire.
  - *Par récurrence* : déplier quelques étapes (ou sommer par niveau sur l'arbre d'appels) pour conjecturer une majoration, puis la prouver par récurrence forte.
  - *Par puissances de $2$* : si $T$ est croissante, calculer $T(2^k)$ par télescopage ou somme géométrique, puis encadrer $2^k ≤ n < 2^(k + 1)$ pour conclure pour $n$ quelconque.
]

#slide()

#exercice[Récurrence du tri fusion][
  Soit $(T(n))_(n ≥ 1)$ une suite croissante vérifiant $T(1) = 1$ et $T(n) ≤ 2 T(ceil(n / 2)) + c n$ pour tout $n ≥ 2$ (avec $c > 0$). Montrer que $T(n) = cal(O)(n log n)$.
][
  Pour $k ∈ NN$, posons $u_k = T(2^k) / 2^k$. On a $u_0 = T(1) = 1$ et, pour tout $k ≥ 1$ :
  $ T(2^k) ≤ 2 T(2^(k - 1)) + c 2^k ==> u_k ≤ u_(k - 1) + c $
  Par somme télescopique, $u_k ≤ u_0 + c k = 1 + c k$, soit $T(2^k) ≤ 2^k (1 + c k)$.

  Pour un entier $n ≥ 1$ quelconque, soit $k = ceil(log_2 n)$, de sorte que $2^(k - 1) < n ≤ 2^k$ (et $2^k < 2 n$ pour $n ≥ 2$, $k ≤ log_2 n + 1$). Par croissance de $T$ :
  $ T(n) ≤ T(2^k) ≤ 2^k (1 + c k) ≤ 2 n (1 + c (log_2 n + 1)) = cal(O)(n log n). $
]

= Complexité amortie

== Principe et coût amorti

Certaines structures effectuent ponctuellement une opération coûteuse, mais la majorité des opérations restent rapides. Majorer le coût d'une suite de $n$ opérations par $n × T_"max"$ est alors trop pessimiste.

#definition(coeur: true)[Coût amorti][
  Soit une structure initialisée dans un état $D_0$ subissant une suite de $n$ opérations de coûts réels $c_1, …, c_n$. On dit que ces opérations ont des _coûts amortis_ $hat(c)_1, …, hat(c)_n$ si, pour toute suite d'opérations :
  $ ∑_(i = 1)^n c_i ≤ ∑_(i = 1)^n hat(c)_i. $
]

#underline[Remarque] : contrairement à la complexité en moyenne, l'analyse amortie donne une garantie _dans le pire cas_ sur toute suite d'opérations, sans hypothèse probabiliste.

#slide()

La _méthode par agrégat_ consiste à majorer directement la somme totale $∑_(i = 1)^n c_i$, puis à diviser par $n$.

#exemple[Compteur binaire][
  On incrémente $n$ fois un compteur binaire initialement nul, en comptant le nombre de bits modifiés. Un incrément isolé peut modifier $Θ(log n)$ bits (passage de $011…1$ à $100…0$). Pourtant, le bit de poids $2^j$ ne change que tous les $2^j$ incréments, donc au plus $floor(n / 2^j)$ fois au total. Le nombre total de bits modifiés vaut au plus :
  $ ∑_(j = 0)^(+∞) floor(n / 2^j) < n ∑_(j = 0)^(+∞) 1 / 2^j = 2 n = cal(O)(n), $
  soit un coût amorti en $cal(O)(1)$ par incrément.
]

== Méthode du potentiel

#definition(coeur: true)[Fonction de potentiel][
  On associe à chaque état $D$ de la structure un réel $Φ(D) ≥ 0$ appelé _potentiel_. Pour la $i$-ème opération, qui fait passer l'état de $D_(i - 1)$ à $D_i$ avec un coût réel $c_i$, le _coût amorti_ est :
  $ hat(c)_i = c_i + Φ(D_i) - Φ(D_(i - 1)). $
]

#slide()

#proposition(coeur: true)[Majoration par potentiel][
  Si $Φ(D_i) ≥ 0$ pour tout état accessible $D_i$ alors pour toute suite de $n$ opérations :
  $ ∑_(i = 1)^n c_i ≤ Φ(D_0) + ∑_(i = 1)^n hat(c)_i. $
  En particulier, si $Φ(D_0) = 0$ (ou plus généralement si $Φ(D_n) ≥ Φ(D_0)$) alors $∑_(i = 1)^n c_i ≤ ∑_(i = 1)^n hat(c)_i$.
]
#solution[
  Par somme télescopique :
  $ ∑_(i = 1)^n hat(c)_i = ∑_(i = 1)^n (c_i + Φ(D_i) - Φ(D_(i - 1))) = ∑_(i = 1)^n c_i + Φ(D_n) - Φ(D_0). $
  On en déduit $∑_(i = 1)^n c_i = ∑_(i = 1)^n hat(c)_i + Φ(D_0) - Φ(D_n)$. Comme $Φ(D_n) ≥ 0$, il vient $∑_(i = 1)^n c_i ≤ Φ(D_0) + ∑_(i = 1)^n hat(c)_i$ (et $≤ ∑_(i = 1)^n hat(c)_i$ dès que $Φ(D_n) ≥ Φ(D_0)$).
]

Le potentiel $Φ(D)$ mesure l'« avance accumulée » dans la structure avant une opération coûteuse : les opérations peu chères font croître $Φ$ légèrement, et les opérations coûteuses font chuter $Φ$ pour compenser leur coût réel.

#slide()

#taille-presentation(18.5pt)[
  #exemple[File implémentée par deux piles][
    Une file est représentée par une pile d'entrée $E$ et une pile de sortie $S$, initialement vides :
    - `enfiler` empile dans $E$ (coût $1$)
    - `defiler` dépile de $S$ si $S ≠ ∅$ (coût $1$), sinon transvase les $k = |E|$ éléments de $E$ dans $S$ puis dépile (coût $k + 1$)

    Avec $Φ(E, S) = |E| ≥ 0$ et $Φ(∅, ∅) = 0$ :
    - `enfiler` : $c_i = 1$ et $Δ Φ_i = +1$, d'où $hat(c)_i = 2$
    - `defiler` sans transvasement : $c_i = 1$ et $Δ Φ_i = 0$, d'où $hat(c)_i = 1$
    - `defiler` avec transvasement de $k$ éléments : $c_i = k + 1$ et $Δ Φ_i = -k$, d'où $hat(c)_i = 1$

    Toute suite de $n$ opérations coûte donc au plus $2 n = cal(O)(n)$, soit un coût amorti en $cal(O)(1)$ par opération.
  ]
]

== Application : tableaux dynamiques

#definition[Tableau dynamique][
  Un _tableau dynamique_ stocke $ℓ$ éléments (`len`) dans un tableau de capacité $C ≥ 1$ (`cap`), initialement vide de capacité $C_0 = 1$ ($ℓ_0 = 0$). Il dispose de deux opérations :
  - `ajouter(x)` : si $ℓ = C$, on alloue un tableau de capacité $2 C$, on y recopie les $ℓ$ éléments puis on insère `x` en fin (coût $ℓ + 1$). Sinon on écrit `x` en fin directement (coût $1$). Dans les deux cas, $ℓ$ augmente de $1$.
  - `supprimer()` (pour $ℓ ≥ 1$) : on retire le dernier élément ($ℓ$ devient $ℓ' = ℓ - 1$, coût $1$). Si $C ≥ 2$ et $ℓ' < C / 4$, on alloue un tableau de capacité $C / 2$ et on y recopie les $ℓ'$ éléments restants (coût total $ℓ' + 1$).
]

#slide()

#taille-presentation(16.5pt)[
  #colonnes-cours(
    columns: (1fr, 1.05fr),
    align: left + top,
    empiler-presentation: false,
    [
      ```c
      typedef struct {
        int *t;
        int len;
        int cap;
      } tab_dyn;

      void redim(tab_dyn *a, int ncap) {
        int *nt = malloc(ncap * sizeof(int));
        for (int i = 0; i < a->len; i++)
          nt[i] = a->t[i];
        free(a->t);
        a->t = nt;
        a->cap = ncap;
      }
      ```
    ],
    [
      ```c
      void ajouter(tab_dyn *a, int x) {
        if (a->len == a->cap)
          redim(a, 2 * a->cap);
        a->t[a->len] = x;
        a->len = a->len + 1;
      }

      int supprimer(tab_dyn *a) {
        assert(a->len > 0);
        a->len = a->len - 1;
        int x = a->t[a->len];
        if (a->cap >= 2 && 4 * a->len < a->cap)
          redim(a, a->cap / 2);
        return x;
      }
      ```
    ],
  )
]

#underline[Remarque] : ce principe est celui des listes Python (`list`), des tableaux dynamiques OCaml (`Dynarray`) ou de `std::vector` en C++.

#slide()

#taille-presentation(17.5pt)[
  #exercice[Complexité amortie d'un tableau dynamique][
    + Quelle est la complexité dans le pire cas d'une opération `ajouter` ou `supprimer` isolée ?
    + Pourquoi ne divise-t-on pas la capacité par $2$ dès que $ℓ' ≤ C / 2$ (ou $ℓ' < C / 2$) ? Exhiber une suite de $n$ opérations de coût total $Ω(n^2)$ dans ce cas.
    + On revient à la règle $ℓ' < C / 4$. Proposer une fonction de potentiel $Φ(ℓ, C)$ nulle lorsque le tableau est à moitié plein ($ℓ = C / 2$) et permettant de compenser les redimensionnements, puis majorer le coût amorti $hat(c)_i$ de chaque opération.

      _Indication._ On pourra considérer $Φ(ℓ, C) = |2 ℓ - C|$.
    + En déduire que toute suite de $n$ opérations `ajouter` et `supprimer` a un coût total en $cal(O)(n)$, soit un coût amorti en $cal(O)(1)$ par opération.
    + Montrer que la capacité $C$ vérifie toujours $C ≤ max(2, 4 ℓ)$ (complexité en espace en $cal(O)(ℓ + 1)$).
  ][
  + Une opération isolée qui provoque un redimensionnement recopie $Θ(ℓ)$ éléments : son coût dans le pire cas est $Θ(ℓ)$ (et donc $Θ(n)$ lors d'une suite de $n$ opérations).
  + Si l'on divisait par $2$ dès que $ℓ' ≤ C / 2$, il suffirait d'effectuer $C = 2^k$ ajouts (pour $C ≈ n / 2$) afin de remplir le tableau, puis d'alterner `ajouter` (qui passe à $ℓ = C + 1$ et double la capacité à $2 C$, coût $C + 1$) et `supprimer` (qui ramène à $ℓ' = C = (2 C) / 2$ et divise la capacité par $2$, coût $C + 1$). Chacune des $≈ n / 2$ opérations restantes coûte $C + 1 = Θ(n)$, soit un coût total $Ω(n^2)$.

    Avec le seuil strict $ℓ' < C / 2$, on alterne de même un ajout (doublement à $2 C$), deux suppressions (passage à $C - 1 < C$, division à $C$) et un ajout (retour à $C$) : chaque bloc de $4$ opérations coûte $Θ(C)$, soit encore $Ω(n^2)$.
  + Notons que la capacité $C$ reste toujours une puissance de $2$ ($C ≥ 1$). Posons $Φ(ℓ, C) = |2 ℓ - C| ≥ 0$, qui s'annule pour $ℓ = C / 2$ et atteint $C$ en $ℓ = C$ et $C / 2$ en $ℓ = C / 4$.

    #align(center, cetz.canvas(length: 0.75cm, {
      import cetz.draw: content, line
      line((0, 0), (8.6, 0), mark: (end: "stealth", scale: 0.5))
      line((0, 0), (0, 3.8), mark: (end: "stealth", scale: 0.5))
      content((8.8, 0), anchor: "west", [$ℓ$])
      content((0, 4.0), anchor: "south", [$Φ(ℓ, C)$])
      line((0, 3), (4, 0), (8, 3), stroke: 1.2pt + rgb("#1d4ed8"))
      line((2, 0), (2, 1.5), stroke: (dash: "dashed", paint: luma(50%)))
      line((0, 1.5), (2, 1.5), stroke: (dash: "dashed", paint: luma(50%)))
      line((8, 0), (8, 3), stroke: (dash: "dashed", paint: luma(50%)))
      line((0, 3), (8, 3), stroke: (dash: "dashed", paint: luma(50%)))
      content((2, -0.35), [$C / 4$])
      content((4, -0.35), [$C / 2$])
      content((8, -0.35), [$C$])
      content((-0.55, 1.5), [$C / 2$])
      content((-0.4, 3), [$C$])
    }))

    Distinguons les quatre cas pour une opération faisant passer de $(ℓ, C)$ à $(ℓ', C')$ :
    - *`ajouter` sans redimensionnement* ($ℓ < C$, $ℓ' = ℓ + 1$, $C' = C$, $c_i = 1$) : par inégalité triangulaire, $Δ Φ_i = |2 ℓ + 2 - C| - |2 ℓ - C| ≤ 2$, donc $hat(c)_i = 1 + Δ Φ_i ≤ 3$.
    - *`ajouter` avec doublement* ($ℓ = C$, $ℓ' = C + 1$, $C' = 2 C$, $c_i = C + 1$) : on a $Φ(C, C) = C$ et $Φ(C + 1, 2 C) = |2(C + 1) - 2 C| = 2$, d'où $Δ Φ_i = 2 - C$ et $hat(c)_i = (C + 1) + (2 - C) = 3$.
    - *`supprimer` sans redimensionnement* ($ℓ' = ℓ - 1$, $C' = C$, $c_i = 1$) : par inégalité triangulaire, $Δ Φ_i = |2 ℓ - 2 - C| - |2 ℓ - C| ≤ 2$, donc $hat(c)_i = 1 + Δ Φ_i ≤ 3$.
    - *`supprimer` avec division par $2$* ($C ≥ 2$, $ℓ' = ℓ - 1 < C / 4$, $C' = C / 2$, $c_i = ℓ' + 1$) :
      - Si $C = 2$ alors $ℓ' < 1 / 2$ impose $ℓ' = 0$, $ℓ = 1$, $C' = 1$ et $c_i = 1$. Comme $Φ(1, 2) = 0$ et $Φ(0, 1) = 1$, on a $hat(c)_i = 1 + 1 - 0 = 2 ≤ 3$.
      - Si $C ≥ 4$, comme $C$ est une puissance de $2$, $C / 4$ est entier et $ℓ' ≤ C / 4 - 1$. On a donc $2 ℓ' < C / 2 = C'$, d'où $Φ(ℓ', C') = C / 2 - 2 ℓ'$, et $2 ℓ = 2 ℓ' + 2 ≤ C / 2 < C$, d'où $Φ(ℓ, C) = C - 2 ℓ' - 2$. Ainsi $Δ Φ_i = 2 - C / 2$, et :
        $ hat(c)_i = (ℓ' + 1) + (2 - C / 2) = 3 + ℓ' - C / 2 < 3 + C / 4 - C / 2 = 3 - C / 4 ≤ 2 ≤ 3. $

    Dans tous les cas, $hat(c)_i ≤ 3$.

    #underline[Remarque] : la fonction par morceaux $Φ_2(ℓ, C) = 2 ℓ - C$ si $ℓ ≥ C / 2$ et $C / 2 - ℓ$ si $ℓ < C / 2$ convient aussi (elle donne $hat(c)_i ≤ 2$ pour `supprimer` et $hat(c)_i ≤ 3$ pour `ajouter`).
  + Comme $Φ ≥ 0$ et $Φ(0, 1) = 1$, la proposition de majoration par potentiel donne pour toute suite de $n$ opérations :
    $ ∑_(i = 1)^n c_i ≤ Φ(0, 1) + ∑_(i = 1)^n hat(c)_i ≤ 1 + 3 n = cal(O)(n). $
    Le coût amorti de chaque opération est donc en $cal(O)(1)$.
  + Montrons par récurrence sur le nombre d'opérations que $C ≤ max(2, 4 ℓ)$. Initialement, $C_0 = 1 ≤ 2$. Supposons la propriété vraie avant une opération :
    - `ajouter` sans redimensionnement : $C$ ne change pas et $ℓ$ augmente.
    - `ajouter` avec doublement : $ℓ' = C + 1$ et $C' = 2 C < 2 ℓ' ≤ 4 ℓ'$.
    - `supprimer` sans redimensionnement : soit $C = 1 ≤ 2$, soit $ℓ' ≥ C / 4$ donc $C ≤ 4 ℓ'$.
    - `supprimer` avec division : si $C ≤ 4$ alors $C' = C / 2 ≤ 2$. Sinon $C ≥ 8$, donc par hypothèse de récurrence avant la suppression $ℓ ≥ C / 4$, d'où $ℓ' = ℓ - 1 ≥ C / 4 - 1 ≥ C / 8 = C' / 4$, soit $C' ≤ 4 ℓ'$.
  ]
]
