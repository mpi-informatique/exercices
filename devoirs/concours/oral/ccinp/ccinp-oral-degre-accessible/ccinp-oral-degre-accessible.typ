#import "/load.typ": cetz, code, est-corrige, exercice, feuille, question, telecharger
#import code: code-extrait

#let c-src = read("ccinp-oral-degre-accessible-cor.c")

#let dessin-g-exemple(unite: 0.92cm) = {
  let r = 0.27
  let pos = (
    "0": (0.0, 2.3),
    "1": (1.5, 3.0),
    "2": (2.0, 0.45),
    "3": (1.5, 1.6),
    "4": (3.3, 1.8),
    "5": (0.0, 0.0),
    "6": (4.6, 2.7),
    "7": (4.6, 1.2),
    "8": (5.8, 0.0),
  )
  let arcs = (
    ("1", "0"),
    ("1", "4"),
    ("2", "4"),
    ("3", "0"),
    ("3", "4"),
    ("4", "6"),
    ("4", "7"),
    ("5", "2"),
    ("5", "4"),
    ("5", "8"),
    ("6", "7"),
    ("7", "8"),
  )

  align(center, cetz.canvas(length: unite, {
    import cetz.draw: circle, content, line
    for (u, v) in arcs {
      let (x1, y1) = pos.at(u)
      let (x2, y2) = pos.at(v)
      let dx = x2 - x1
      let dy = y2 - y1
      let d = calc.sqrt(dx * dx + dy * dy)
      let a = (x1 + dx / d * r, y1 + dy / d * r)
      let b = (x2 - dx / d * r, y2 - dy / d * r)
      line(a, b, stroke: 0.75pt + black, mark: (end: "stealth", fill: black, scale: 0.45))
    }
    for (nom, p) in pos {
      circle(p, radius: r, fill: white, stroke: 0.75pt + black)
      content(p, text(size: 0.82em)[$#nom$])
    }
  }))
}

#let ex = exercice(
  meta: (
    titre: "Degré maximum accessible dans un graphe orienté",
    chapitres: ("graphes",),
    algorithmes: ("parcours-en-profondeur", "tri-topologique", "kosaraju", "programmation-dynamique"),
    structures: ("graphe", "tableau"),
    langages: ("C",),
    niveaux: ("MPI",),
    difficulte: 2,
    duree: (0, 45),
    concours: (nom: "CCINP", annee: 2022, filiere: "MPI", oral: true),
    mots-cles: ("accessibilité", "degré sortant", "tri topologique", "Kosaraju", "composantes fortement connexes"),
  ),
)[
  _Consignes : cet énoncé est accompagné d'un code compagnon en C #telecharger("https://mpi-informatique.github.io/exercices/banque/devoirs/concours/oral/ccinp/ccinp-oral-degre-accessible/degre_accessible.c")[`degre_accessible.c`] à compléter. La ligne de compilation `gcc -Wall -o main.exe degre_accessible.c` (ou `make`) permet de créer l'exécutable `main.exe`._

  Dans cet exercice, tous les graphes sont orientés. On représente un graphe orienté $G = (S, A)$, avec $S = {0, …, n - 1}$, en C par la structure suivante :
  #code-extrait(c-src, "graphe", language: "c")

  #block(
    breakable: false,
    grid(
      columns: (1.15fr, 1fr),
      column-gutter: 1.2em,
      align: (center + horizon, left + horizon),
      dessin-g-exemple(unite: 0.85cm),
      ```c
      graphe g_exemple = {
        .n = 9,
        .degre = {0, 2, 1, 2, 2, 3, 1, 1, 0},
        .voisins = {
          {-1},       // 0 (degré 0 : ignoré)
          {0, 4},     // 1
          {4},        // 2
          {0, 4},     // 3
          {6, 7},     // 4
          {2, 4, 8},  // 5
          {7},        // 6
          {8},        // 7
          {-1}        // 8 (degré 0 : ignoré)
        }
      };
      ```,
    ),
  )

  Pour $s ∈ S$, on note $A(s)$ l'ensemble des sommets accessibles depuis $s$ (en comptant $s$ lui-même), $d^+(s)$ le degré sortant de $s$ et $d^*(s) = max {d^+(s') mid(|) s' ∈ A(s)}$ le maximum des degrés sortants des sommets accessibles depuis $s$. Par exemple, pour le graphe ci-dessus, $A(2) = {2, 4, 6, 7, 8}$ et $d^*(2) = 2$ car $d^+(4) = 2$. On cherche à calculer $d^*(s)$ pour chaque sommet $s ∈ S$.

  On représente une partie $S' ⊂ S$ par un tableau de booléens de taille $n$ contenant ```c true``` à l'indice $s'$ si $s' ∈ S'$ et ```c false``` sinon.

  #question(label: <q-ccinp-dmax>)[
    Écrire une fonction ```c int degre_max(graphe *g, bool *partie)``` qui calcule $max {d^+(s') mid(|) s' ∈ S'}$ pour la partie $S' ⊂ S$ représentée par `partie`.
  ][
    On renvoie $0$ par convention si la partie est vide :
    #code-extrait(c-src, "degre_max", language: "c")
  ]

  #question(label: <q-ccinp-acc>)[
    Écrire une fonction ```c bool *accessibles(graphe *g, int s)``` qui prend en paramètre un graphe et un sommet $s$ et renvoie un tableau de booléens de taille $n$ représentant $A(s)$.
  ][
    On effectue un parcours en profondeur depuis `s` en marquant les sommets visités dans le tableau alloué `vus` :
    #code-extrait(c-src, ("dfs", "accessibles"), language: "c")
  ]

  #question(label: <q-ccinp-detoile>)[
    Écrire une fonction ```c int degre_etoile(graphe *g, int s)``` qui calcule $d^*(s)$ pour un graphe et un sommet passés en paramètre. Quelle est la complexité de cette fonction ?
  ][
    #code-extrait(c-src, "degre_etoile", language: "c")
    Le parcours en profondeur dans `accessibles` visite chaque sommet et chaque arc au plus une fois, pour un coût $cal(O)(S + A)$, et `degre_max` parcourt les $|S|$ sommets en $cal(O)(S)$. La complexité totale est donc $cal(O)(S + A)$.
  ]

  #question(label: <q-ccinp-topo>)[
    Donner un tri topologique du graphe `g_exemple` ci-dessus.
  ][
    L'ordre $1, 5, 2, 3, 0, 4, 6, 7, 8$ convient : pour chaque arc $(u, v)$, $u$ apparaît avant $v$ (les sommets $1, 3, 5$ sont de degré entrant nul et peuvent être placés en tête dans n'importe quel ordre avant $0$ et $2$).
  ]

  #question(label: <q-ccinp-dag>)[
    Dans cette question, on suppose que le graphe $G = (S, A)$ est acyclique. Décrire un algorithme permettant de calculer tous les $d^*(s)$ pour $s ∈ S$ en temps $cal(O)(S + A)$.
  ][
    On calcule d'abord un ordre topologique $(s_0, …, s_(n - 1))$ de $G$ en temps $cal(O)(S + A)$ (ordre inverse d'un parcours en profondeur postfixe). On remplit ensuite un tableau `d` (tel que `d[s]` $= d^*(s)$) par programmation dynamique en parcourant les sommets dans l'_ordre topologique inverse_ (de $s_(n - 1)$ à $s_0$) grâce à la relation :
    $ d^*(s) = max(d^+(s), max_((s, t) ∈ A) d^*(t)), $
    avec la convention $max ∅ = 0$. En effet, pour tout arc $(s, t) ∈ A$, $t$ apparaît après $s$ dans l'ordre topologique, donc `d[t]` est déjà calculé lorsqu'on traite $s$. Le calcul de l'ordre topologique coûte $cal(O)(S + A)$ et le remplissage examine chaque sommet et chaque arc exactement une fois, soit $cal(O)(S + A)$ au total.
  ]

  #question(label: <q-ccinp-cfc>)[
    On ne suppose plus le graphe acyclique. Décrire un algorithme permettant de calculer tous les $d^*(s)$ pour $s ∈ S$ en temps $cal(O)(S + A)$.
  ][
    Tous les sommets d'une même composante fortement connexe $C$ s'atteignent mutuellement, donc possèdent le même ensemble de sommets accessibles et par conséquent la même valeur commune $d^*(C)$. On procède en quatre étapes :
    + Calculer les composantes fortement connexes de $G$ avec l'algorithme de Kosaraju en temps $cal(O)(S + A)$.
    + Construire le graphe réduit (condensé) $G' = (S', A')$ des composantes fortement connexes, qui est un graphe orienté acyclique de taille $|S'| ≤ |S|$ et $|A'| ≤ |A|$ (sans dédupliquer les arcs multiples entre deux composantes, qui n'affectent pas le maximum et préservent la complexité linéaire).
    + Pour chaque composante $C ∈ S'$, calculer $d(C) = max {d^+(s) mid(|) s ∈ C}$ (à partir des degrés sortants dans le graphe initial $G$), en temps $cal(O)(S)$.
    + Appliquer l'algorithme de la @q-ccinp-dag sur le graphe acyclique $G'$ en parcourant les composantes dans un ordre topologique inverse avec la relation :
      $ d^*(C) = max(d(C), max_((C, C') ∈ A') d^*(C')), $
      puis affecter $d^*(s) ← d^*(C)$ pour chaque $s ∈ C$.

    Chaque étape s'exécute en $cal(O)(S + A)$, d'où une complexité totale linéaire $cal(O)(S + A)$.
  ]
]

#show: feuille.with(
  type: "tp",
  titre: ex.meta.titre,
  niveau: "MPI",
  concours: ex.meta.concours,
  exercices: (ex,),
  tp: (
    ouvrir: "degre_accessible.c",
    squelette: ((source: "degre_accessible.c"),),
    corrige: ((source: "ccinp-oral-degre-accessible-cor.c"),),
    tests: ((source: "degre-accessible-tests.c"),),
  ),
  corrige: est-corrige(),
)
