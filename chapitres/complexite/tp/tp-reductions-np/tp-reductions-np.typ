#import "/load.typ": code, double-implication, est-corrige, exercice, feuille, partie, pb, question, telecharger, theoremes
#import code: code-extrait
#import theoremes: probleme
#import "@preview/cetz:0.4.2" as cetz

#let squelette = read("tp-reductions-np.c")
#let corrige = read("tp-reductions-np-cor.c")

#let dessin-graphe-reductions = align(
  center,
  cetz.canvas(length: 0.92cm, {
    import cetz.draw: content, line, rect
    let boite(pos, w, h, lbl, fill: luma(97%), stroke: 0.75pt + luma(35%)) = {
      let (x, y) = pos
      rect((x - w / 2, y - h / 2), (x + w / 2, y + h / 2), radius: 0.14, fill: fill, stroke: stroke)
      content(pos, text(size: 0.78em, lbl))
    }
    let fleche(a, b, stroke: 0.8pt + luma(25%)) = {
      line(a, b, stroke: stroke, mark: (end: "stealth", fill: luma(25%), scale: 0.55))
    }

    boite((0.0, 0.5), 2.1, 0.72, pb("FNC-SAT"), fill: rgb("#eff6ff"), stroke: 0.8pt + rgb("#1d4ed8"))
    boite((3.0, 0.5), 1.8, 0.72, [$3$-#pb("SAT")], fill: rgb("#eff6ff"), stroke: 0.8pt + rgb("#1d4ed8"))

    boite((6.1, 0.5), 2.0, 0.72, pb("STABLE"))
    boite((9.4, 1.05), 2.0, 0.72, pb("CLIQUE"))
    boite((9.4, 0.0), 2.9, 0.72, pb("VERTEX-COVER"))
    boite((13.4, 0.0), 3.1, 0.72, pb("DOMINATING-SET"))

    fleche((1.08, 0.5), (2.06, 0.5))
    fleche((3.93, 0.5), (5.06, 0.5))

    fleche((7.13, 0.68), (8.36, 1.0))
    fleche((7.13, 0.35), (7.92, 0.1))
    fleche((10.88, 0.0), (11.81, 0.0))
  }),
)

#let dessin-gadget-dom = align(
  center,
  cetz.canvas(length: 0.88cm, {
    import cetz.draw: circle, content, line
    let pt(pos, lbl, fill: white, stroke: 0.75pt + black) = {
      circle(pos, radius: 0.30, fill: fill, stroke: stroke)
      content(pos, text(size: 0.82em, lbl))
    }

    line((0.3, 0.6), (1.7, 0.6), stroke: 0.85pt)
    pt((0, 0.6), $u$)
    pt((2, 0.6), $v$)
    content((1, 0.12), text(size: 0.76em, fill: luma(40%), [arête $e$ de $G_0$]))

    line((2.7, 0.6), (4.1, 0.6), stroke: 0.85pt, mark: (end: "stealth", fill: black, scale: 0.55))

    line((5.0, 0.2), (7.0, 0.2), stroke: 0.85pt)
    line((5.0, 0.2), (6.0, 1.55), stroke: 0.85pt + rgb("#1d4ed8"))
    line((7.0, 0.2), (6.0, 1.55), stroke: 0.85pt + rgb("#1d4ed8"))
    pt((5.0, 0.2), $u$)
    pt((7.0, 0.2), $v$)
    pt((6.0, 1.55), $w_e$, fill: rgb("#dbeafe"), stroke: 0.85pt + rgb("#1d4ed8"))
    content((6.0, -0.3), text(size: 0.76em, fill: luma(40%), [triangle dans $G'$]))
  }),
)

#let sujet = exercice(
  meta: (
    titre: "Appartenance à NP et réductions polynomiales",
    chapitres: ("decidabilite-et-classes-de-complexite", "graphes"),
    competences: ("certificat-classe-np", "reduction-polynomiale", "np-completude"),
    structures: ("tableau", "graphe"),
    langages: ("C",),
    niveaux: ("MPI",),
    difficulte: 3,
    duree: (2, 0),
    mots-cles: (
      "classe NP",
      "vérificateur",
      "réduction polynomiale",
      "NP-complet",
      "3-SAT",
      "STABLE",
      "VERTEX-COVER",
      "CLIQUE",
      "DOMINATING-SET",
    ),
  ),
)[
  Dans ce TP, on implémente en C des vérificateurs polynomiaux prouvant l'appartenance à la classe NP, puis une famille de réductions polynomiales entre problèmes de logique et de graphes.

  En cours, un problème de décision demande seulement si une instance est positive. En pratique, on souhaite souvent obtenir en plus un _certificat_ lorsque l'instance est positive. Pour résoudre une instance $x$ d'un problème $Π_1$ à l'aide d'un solveur d'un problème $Π_2$ qui renvoie un certificat, on procède en trois temps : la réduction $ρ$ transforme $x$ en une instance $ρ(x)$ de $Π_2$, le solveur trouve un certificat $c_2$ de $ρ(x)$ pour $Π_2$, puis une _fonction de traduction_ reconstruit à partir de $c_2$ un certificat $c_1$ de $x$ pour $Π_1$ (par exemple, déduire une valuation satisfaisant une formule $3$-SAT à partir d'un stable du graphe réduit). Cette étape explicite le sens $⇐$ de la réduction et permet de vérifier automatiquement les certificats produits.

  Les fonctions à implémenter dans `tp-reductions-np.c` suivent toutes la même convention :
  - `verif_<pb>` : vérificateur polynomial du problème `<pb>`, qui teste si un certificat (représenté partout par un tableau de `bool`) est valide pour une instance donnée
  - `reduire_<pb1>_vers_<pb2>` : réduction polynomiale transformant une instance de `<pb1>` en une instance de `<pb2>`
  - `traduire_<pb2>_vers_<pb1>` : reconstruit un certificat de `<pb1>` à partir d'un certificat de `<pb2>`

  #dessin-graphe-reductions

  Les fichiers fournis sont #telecharger("https://mpi-informatique.github.io/exercices/banque/chapitres/complexite/tp/tp-reductions-np/tp-reductions-np.c")[`tp-reductions-np.c`] (structures de données, constructeurs/destructeurs et deux solveurs exacts `resoudre_vc` et `resoudre_dom` pour les tests) et #telecharger("https://mpi-informatique.github.io/exercices/banque/chapitres/complexite/tp/tp-reductions-np/Makefile")[`Makefile`]. Compiler et lancer un jeu de tests ciblé (ou tous les tests avec `make`) :
  ```sh
  make verif_sat    # puis verif_graphes, verif_dom, fnc_3sat, 3sat_stable, stable_vc, chaine_vc, vc_dom
  ```

  #partie("Appartenance à NP et vérificateurs polynomiaux")[
    #block(
      breakable: false,
      grid(
        columns: (1fr, 1fr),
        column-gutter: 1.2em,
        align: left + top,
        [
          #probleme[FNC-SAT][
            - Instance : formule propositionnelle $φ$ en FNC.
            - Question : $φ$ est-elle satisfiable ?
          ] <pb-fnc-sat>
        ],
        [
          #probleme([$3$-#pb("SAT")])[
            - Instance : FNC $φ$ d'au plus $3$ littéraux par clause.
            - Question : $φ$ est-elle satisfiable ?
          ] <pb-3-sat>
        ],
      ),
    )

    On représente une formule en FNC (et donc aussi une instance de @pb-3-sat) par le type `fnc` ci-dessous. Les variables sont numérotées de $1$ à `nb_var`, le littéral $+i$ représente $x_i$ et $-i$ représente $¬ x_i$. Une valuation est un tableau `bool val[nb_var + 1]` où `val[i]` donne la valeur de $x_i$ (`val[0]` est ignoré). Une clause vide est fausse et une formule sans clause est vraie.

    #block(
      breakable: false,
      grid(
        columns: (1.15fr, 1fr),
        column-gutter: 1.2em,
        align: left + top,
        code-extrait(squelette, "clause", language: "c"), code-extrait(squelette, "fnc", language: "c"),
      ),
    )

    #question(label: <q-verif-sat>)[
      Justifier brièvement que @pb-fnc-sat et @pb-3-sat appartiennent à NP.
      Implémenter ```c bool verif_fnc(const fnc *f, const bool *val)``` et donner sa complexité en temps en fonction de la taille de l'instance.
    ][
      Pour une formule $φ$ à $v$ variables et $L$ occurrences de littéraux, une valuation est encodée par $v$ bits, de taille polynomiale en $|φ|$. On parcourt chaque clause en évaluant ses littéraux sous `val` jusqu'à trouver un littéral vrai. Le vérificateur renvoie `true` si et seulement si toutes les clauses sont satisfaites, en temps $cal(O)(L + p)$ où $p$ est le nombre de clauses, donc linéaire en la taille de $φ$. Ainsi @pb-fnc-sat et @pb-3-sat appartiennent à NP.

      #code-extrait(corrige, ("lit_vrai", "verif_fnc"), language: "c")
    ]

    On représente désormais un graphe non orienté simple $G = (S, A)$ avec $S = ⟦0, n - 1⟧$ par sa matrice d'adjacence (`graphe`). Un certificat d'ensemble de sommets est un tableau `bool c[n]` où `c[u]` vaut `true` si et seulement si $u$ est sélectionné.

    #block(
      breakable: false,
      grid(
        columns: (1fr, 1.35fr),
        column-gutter: 1.2em,
        align: left + top,
        code-extrait(squelette, "graphe", language: "c"),
        ```c
        graphe graphe_creer(int n);
        void graphe_detruire(graphe *g);
        void graphe_ajouter_arete(graphe *g, int u, int v);
        bool graphe_arete(const graphe *g, int u, int v);
        ```,
      ),
    )

    Dans un graphe non orienté $G = (S, A)$, on rappelle qu'un ensemble $X ⊆ S$ est :
    - un _stable_ si ses sommets sont deux à deux non adjacents
    - une _clique_ si ses sommets sont deux à deux adjacents
    - une _couverture par sommets_ si toute arête ${u, v} ∈ A$ a au moins une extrémité dans $X$

    #block(
      breakable: false,
      grid(
        columns: (1fr, 1fr, 1fr),
        column-gutter: 0.9em,
        align: left + top,
        [
          #probleme[STABLE][
            - Instance : $G = (S, A)$, $k ∈ ZZ$.
            - Question : existe-t-il un stable de taille au moins $k$ ?
          ] <pb-stable>
        ],
        [
          #probleme[CLIQUE][
            - Instance : $G = (S, A)$, $k ∈ ZZ$.
            - Question : existe-t-il une clique de taille au moins $k$ ?
          ] <pb-clique>
        ],
        [
          #probleme[VERTEX-COVER][
            - Instance : $G = (S, A)$, $k ∈ ZZ$.
            - Question : existe-t-il une couverture par sommets de taille au plus $k$ ?
          ] <pb-vc>
        ],
      ),
    )

    #question(label: <q-verif-graphes>)[
      Implémenter ```c bool verif_stable(const graphe *g, int k, const bool *c)```, ```c bool verif_clique(const graphe *g, int k, const bool *c)``` et ```c bool verif_vc(const graphe *g, int k, const bool *c)```. Donner leur complexité en fonction de $n = |S|$ et conclure quant à l'appartenance à NP.
    ][
      Un certificat est un tableau de $n$ booléens ($n$ bits), de taille polynomiale en $|G|$. On compte les sommets sélectionnés en $cal(O)(n)$ pour vérifier la contrainte sur $k$, puis on parcourt les $n(n - 1) / 2$ paires de sommets en $cal(O)(n^2)$, ce qui est linéaire en la taille de la matrice d'adjacence. Ces trois problèmes appartiennent donc à NP.

      #code-extrait(corrige, ("compter", "verif_stable", "verif_clique", "verif_vc"), language: "c")
    ]

    Un _ensemble dominant_ de $G = (S, A)$ est un ensemble $D ⊆ S$ tel que tout sommet de $S ∖ D$ possède au moins un voisin dans $D$.

    #probleme[DOMINATING-SET][
      - Instance : graphe non orienté $G = (S, A)$, $k ∈ ZZ$.
      - Question : existe-t-il un ensemble dominant de taille au plus $k$ ?
    ] <pb-dom>

    #question(label: <q-verif-dom>)[
      Montrer que @pb-dom appartient à NP et implémenter ```c bool verif_dom(const graphe *g, int k, const bool *c)```.
    ][
      Un certificat est un tableau de $n$ booléens. On vérifie que le nombre de sommets sélectionnés est au plus $k$ (et $k ≥ 0$) en $cal(O)(n)$, puis pour chaque sommet $u$ tel que `c[u]` est faux on cherche un voisin $v$ tel que `c[v]` est vrai en $cal(O)(n)$, soit $cal(O)(n^2)$ au total. Le vérificateur est polynomial, donc @pb-dom appartient à NP.

      #code-extrait(corrige, "verif_dom", language: "c")
    ]
  ]

  #partie("Chaîne classique : FNC-SAT, 3-SAT, STABLE, VERTEX-COVER et CLIQUE")[
    Pour construire et libérer une formule `fnc`, le squelette fournit les trois fonctions suivantes :
    ```c
    fnc fnc_creer(int nb_var, int nb_clauses);
    void fnc_ajouter_clause(fnc *f, int i, const int *lits, int t); /* copie lits[0..t-1] dans clauses[i] */
    void fnc_detruire(fnc *f);
    ```

    On commence par la réduction vue en cours de @pb-fnc-sat à @pb-3-sat, où toute clause de taille $t ≤ 3$ est conservée telle quelle, et toute clause $C = ℓ_1 ∨ ℓ_2 ∨ … ∨ ℓ_t$ de taille $t ≥ 4$ est remplacée par les $t - 2$ clauses de taille $3$ :
    $
      (ℓ_1 ∨ ℓ_2 ∨ z_1) ∧ (¬ z_1 ∨ ℓ_3 ∨ z_2) ∧ … ∧ (¬ z_(t - 4) ∨ ℓ_(t - 2) ∨ z_(t - 3)) ∧ (¬ z_(t - 3) ∨ ℓ_(t - 1) ∨ ℓ_t)
    $
    où $z_1, …, z_(t - 3)$ sont de nouvelles variables propres à $C$, numérotées consécutivement à partir de `f->nb_var + 1`.

    #question(label: <q-fnc-3sat>)[
      Implémenter ```c fnc reduire_fnc_vers_3sat(const fnc *f)``` et ```c void traduire_3sat_vers_fnc(const fnc *f, const bool *val3, bool *val)```.
      Justifier le temps d'exécution et le nombre de clauses produites en fonction de la taille de `f`.
    ][
      On effectue une première passe pour compter exactement le nombre final de clauses et de variables, puis on crée la formule avec `fnc_creer` et on ajoute chaque clause avec `fnc_ajouter_clause`. Une clause de taille $t ≥ 4$ produit $t - 2$ clauses et $t - 3$ variables nouvelles. Si $L$ est le nombre total d'occurrences de littéraux et $p$ le nombre de clauses de `f`, la formule produite comporte au plus $L + p$ clauses et au plus $v + L$ variables, en temps linéaire $cal(O)(L + p)$. Pour traduire `val3`, on la restreint aux `f->nb_var` variables d'origine.

      #code-extrait(corrige, ("reduire_fnc_vers_3sat", "traduire_3sat_vers_fnc"), language: "c")
    ]

    Pour réduire @pb-3-sat à @pb-stable, on associe un sommet à chaque occurrence de littéral de $φ$ (numérotés de $0$ à $N - 1$ dans l'ordre des clauses puis des littéraux dans chaque clause). On relie deux sommets si leurs occurrences proviennent de la même clause ou si leurs littéraux sont opposés, et on fixe le seuil à $k = p$ (le nombre de clauses).

    #question(label: <q-3sat-stable>)[
      Implémenter ```c graphe reduire_3sat_vers_stable(const fnc *f, int *k_out)``` et ```c void traduire_stable_vers_3sat(const fnc *f, const bool *stab, bool *val)```.
    ][
      Si $φ$ contient une clause vide, elle est insatisfiable et cette clause n'engendre aucun sommet. On détecte donc ce cas dès le comptage initial et on renvoie une instance négative fixe de @pb-stable, par exemple le graphe vide ($n = 0$) avec $k = 1$.

      Dans le cas général, on mémorise pour chaque sommet $s ∈ ⟦0, N - 1⟧$ sa clause `cl[s]` et son littéral `lit[s]`, puis on ajoute une arête entre $a$ et $b$ lorsque `cl[a] == cl[b]` ou `lit[a] == -lit[b]`, en temps $cal(O)(N^2) = cal(O)(p^2)$. Pour traduire un stable `stab`, on initialise `val` à `false`, puis chaque sommet sélectionné force la variable de son littéral à la valeur qui le rend vrai.

      #code-extrait(corrige, ("reduire_3sat_vers_stable", "traduire_stable_vers_3sat"), language: "c")
    ]

    #question(label: <q-stable-vc>)[
      Rappeler pourquoi un ensemble $X ⊆ S$ est un stable de $G = (S, A)$ de taille au moins $k$ si et seulement si $S ∖ X$ est une couverture par sommets de taille au plus $n - k$, et si et seulement si $X$ est une clique de taille au moins $k$ dans le graphe complémentaire $overline(G)$.
      Implémenter :
      - ```c graphe reduire_stable_vers_vc(const graphe *g, int k, int *k_out)``` (en traitant les cas $k > n$ et $k < 0$),
      - ```c void traduire_vc_vers_stable(int n, const bool *vc, bool *stab)```,
      - ```c graphe reduire_stable_vers_clique(const graphe *g, int k, int *k_out)```.
    ][
      Une arête ${u, v} ∈ A$ n'est pas couverte par $S ∖ X$ si et seulement si $u ∈ X$ et $v ∈ X$. Ainsi $S ∖ X$ couvre toutes les arêtes si et seulement si $X$ est un stable, et $|X| ≥ k <==> |S ∖ X| ≤ n - k$. Par ailleurs, deux sommets distincts sont adjacents dans $overline(G)$ exactement lorsqu'ils ne le sont pas dans $G$, donc les stables de $G$ sont les cliques de $overline(G)$.

      Dans `reduire_stable_vers_vc`, si $k > n$, on renvoie une instance négative fixe (une arête et seuil $0$). Si $k < 0$, l'instance est toujours positive et on renvoie `(G, n)`. Chaque construction coûte $cal(O)(n^2)$ et `traduire_vc_vers_stable` prend simplement le complémentaire booléen.

      #code-extrait(
        corrige,
        ("reduire_stable_vers_vc", "traduire_vc_vers_stable", "reduire_stable_vers_clique"),
        language: "c",
      )
    ]

    #question(label: <q-chaine-vc>)[
      En composant les trois réductions précédentes et en appelant le solveur `resoudre_vc` fourni, implémenter ```c bool resoudre_fnc_par_vc(const fnc *f, bool *val)``` qui décide si `f` est satisfiable et, le cas échéant, remplit `val` avec un modèle de `f`. Veiller à libérer toute mémoire allouée dynamiquement.
    ][
      On applique successivement `reduire_fnc_vers_3sat`, `reduire_3sat_vers_stable` et `reduire_stable_vers_vc`, puis on lance `resoudre_vc`. En cas de succès, on remonte le certificat en sens inverse avant de libérer tous les objets intermédiaires.

      #code-extrait(corrige, "resoudre_fnc_par_vc", language: "c")
    ]
  ]

  #partie("Réduction par gadget : VERTEX-COVER à DOMINATING-SET")[
    On établit la réduction #[@pb-vc] $≤_p$ #[@pb-dom] par construction d'un _gadget_ sur chaque arête.

    Soit $(G = (S, A), k)$ une instance de @pb-vc avec $k ≥ 0$ et $A ≠ ∅$. On note $G_0 = (S_0, A)$ le sous-graphe obtenu en retirant de $G$ tous les sommets isolés (de degré $0$). On construit un graphe $G'$ à partir de $G_0$ en ajoutant, pour chaque arête $e = {u, v} ∈ A$, un nouveau sommet $w_e$ relié uniquement à $u$ et à $v$.

    #dessin-gadget-dom

    #question(label: <q-vc-dom>)[
      + Expliquer pourquoi il faut retirer les sommets isolés avant d'appliquer cette construction.
      + Démontrer que $G$ possède une couverture par sommets de taille au plus $k$ si et seulement si $G'$ possède un ensemble dominant de taille au plus $k$. En déduire que @pb-dom est NP-complet.
      + Implémenter ```c graphe reduire_vc_vers_dom(const graphe *g, int k, int *k_out)``` (en gérant les cas $k < 0$ et $A = ∅$) et ```c void traduire_dom_vers_vc(const graphe *g, const bool *dom, bool *vc)```.

        _Indication._ Numéroter les sommets de $S_0$ de $0$ à $n_0 - 1$ dans l'ordre croissant de leurs indices dans $G$, puis les sommets $w_e$ de $n_0$ à $n_0 + |A| - 1$ dans l'ordre lexicographique des paires $(u, v)$ ($u < v$).
    ][
      + Un sommet isolé $x$ n'est incident à aucune arête : il n'a donc aucune incidence sur l'existence d'une couverture par sommets, alors qu'un ensemble dominant devrait obligatoirement contenir $x$ pour le dominer, ce qui augmenterait artificiellement la taille minimale d'un ensemble dominant. En revanche, $G$ et $G_0$ ont exactement les mêmes couvertures par sommets de taille au plus $k$.
      + #double-implication[
          Soit $C ⊆ S_0$ une couverture par sommets de $G_0$ de taille au plus $k$. Chaque sommet auxiliaire $w_e$ (avec $e = {u, v}$) a pour voisins $u$ et $v$ dont l'un au moins appartient à $C$, donc $w_e$ est dominé par $C$. De plus, tout sommet $u ∈ S_0$ est de degré au moins $1$ dans $G_0$, donc incident à au moins une arête ${u, v} ∈ A$ : comme $C$ couvre cette arête, on a $u ∈ C$ ou $v ∈ C$, donc $u$ est dominé par $C$. Ainsi $C$ est un ensemble dominant de $G'$ de taille au plus $k$.
        ][
          Soit $D$ un ensemble dominant de $G'$ de taille au plus $k$. Si $D$ contient un sommet auxiliaire $w_e$ (pour $e = {u, v}$), on remplace $w_e$ par $u$ : le voisinage fermé de $w_e$ vaut ${u, v, w_e}$ qui est inclus dans le voisinage fermé de $u$ (puisque $u$ est voisin de $v$ et de $w_e$). En répétant cette opération pour chaque $w_e ∈ D$, on obtient un ensemble dominant $D' ⊆ S_0$ de taille $|D'| ≤ |D| ≤ k$. Pour toute arête $e = {u, v} ∈ A$, le sommet $w_e ∉ D'$ doit posséder un voisin dans $D'$, donc $u ∈ D'$ ou $v ∈ D'$. Ainsi $D'$ est une couverture par sommets de $G_0$ (et de $G$) de taille au plus $k$.
        ]
        Le graphe $G'$ a $n_0 + |A| ≤ n + n(n - 1) / 2$ sommets et se construit en temps $cal(O)(|S'|^2) = cal(O)(n^4)$, polynomial en $|G|$. Comme @pb-vc est NP-complet et @pb-dom $∈$ NP (@q-verif-dom), @pb-dom est NP-complet.
      + Si $k < 0$, on renvoie une instance négative fixe ($1$ sommet, $k' = 0$). Si $A = ∅$ et $k ≥ 0$, la couverture vide convient et on renvoie une instance positive fixe ($1$ sommet, $k' = 1$). Sinon, on construit $G'$ selon l'indexation indiquée et `traduire_dom_vers_vc` sélectionne dans `vc` chaque sommet original présent dans `dom` ainsi qu'une extrémité $u$ pour chaque sommet auxiliaire $w_e$ présent dans `dom`.

      #code-extrait(corrige, ("reduire_vc_vers_dom", "traduire_dom_vers_vc"), language: "c")
    ]
  ]
]

#show: feuille.with(
  type: "tp",
  titre: sujet.meta.titre,
  niveau: "MPI",
  auteur: "Q. Fortier",
  exercices: (sujet,),
  tp: (
    ouvrir: "tp-reductions-np.c",
    squelette: ((source: "tp-reductions-np.c"), (source: "Makefile")),
    corrige: ((source: "tp-reductions-np-cor.c"), (source: "Makefile")),
  ),
  corrige: est-corrige(),
)
