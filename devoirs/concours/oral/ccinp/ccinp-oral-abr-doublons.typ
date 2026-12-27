#import "/load.typ": cetz, exercice, question, sep, theoremes
#import theoremes: algorithme

#let dessiner-abr(noeuds, aretes, unite: 0.62cm, legende: none) = align(center)[
  #cetz.canvas(length: unite, {
    import cetz.draw: circle, content, line
    for (u, v) in aretes {
      line(noeuds.at(u).at(0), noeuds.at(v).at(0), stroke: 0.6pt)
    }
    for (_, (p, etq)) in noeuds {
      circle(p, radius: 0.42, fill: white, stroke: 0.6pt)
      content(p, text(size: 0.85em, etq))
    }
  })
  #if legende != none [
    #v(0.15em)
    #text(size: 0.88em, legende)
  ]
]

#let abr-q2 = dessiner-abr(
  (
    r: ((0, 0), $b$),
    a1: ((-2.4, -1.2), $a$),
    a2: ((-3.5, -2.4), $a$),
    a3: ((-4.3, -3.6), $a$),
    b2: ((-1.3, -2.4), $b$),
    b3: ((-2.1, -3.6), $b$),
    c: ((2.0, -1.2), $c$),
    d1: ((3.2, -2.4), $d$),
    d2: ((2.1, -3.6), $d$),
    d3: ((1.3, -4.8), $d$),
    e: ((4.3, -3.6), $e$),
  ),
  (
    ("r", "a1"),
    ("a1", "a2"),
    ("a2", "a3"),
    ("a1", "b2"),
    ("b2", "b3"),
    ("r", "c"),
    ("c", "d1"),
    ("d1", "d2"),
    ("d2", "d3"),
    ("d1", "e"),
  ),
)

#let abr-apres-b1 = dessiner-abr(
  (
    r: ((0, 0), $b$),
    a1: ((-2.0, -1.2), $a$),
    a2: ((-3.0, -2.4), $a$),
    a3: ((-3.8, -3.6), $a$),
    b2: ((-1.0, -2.4), $b$),
    c: ((1.8, -1.2), $c$),
    d1: ((2.9, -2.4), $d$),
    d2: ((1.9, -3.6), $d$),
    d3: ((1.1, -4.8), $d$),
  ),
  (
    ("r", "a1"),
    ("a1", "a2"),
    ("a2", "a3"),
    ("a1", "b2"),
    ("r", "c"),
    ("c", "d1"),
    ("d1", "d2"),
    ("d2", "d3"),
  ),
  unite: 0.52cm,
  legende: [Après `e`, puis premier `b`],
)

#let abr-final = dessiner-abr(
  (
    r: ((0, 0), $b$),
    a1: ((-1.7, -1.2), $a$),
    a2: ((-2.6, -2.4), $a$),
    a3: ((-3.4, -3.6), $a$),
    d2: ((1.7, -1.2), $d$),
    d3: ((0.8, -2.4), $d$),
  ),
  (
    ("r", "a1"),
    ("a1", "a2"),
    ("a2", "a3"),
    ("r", "d2"),
    ("d2", "d3"),
  ),
  unite: 0.56cm,
  legende: [Après `b`, `c` et `d`],
)

#let ex = exercice(
  meta: (
    titre: "Arbres binaires de recherche avec doublons",
    chapitres: ("arbres", "recursivite-et-induction"),
    algorithmes: ("parcours-infixe",),
    structures: ("arbre-binaire-de-recherche",),
    difficulte: 2,
    niveaux: ("MP2I", "MPI"),
    concours: (nom: "CCINP", annee: 2022, filiere: "MPI", oral: true),
    mots-cles: ("arbre binaire de recherche", "doublons", "parcours infixe", "suppression", "induction structurelle"),
  ),
)[
  Dans cet exercice, on autorise les doublons dans un arbre binaire de recherche et pour le cas d'égalité on choisit le sous-arbre gauche. On ne cherche pas à équilibrer les arbres.

  #question[
    Rappeler la définition d'un arbre binaire de recherche.
  ][
    Étant donné un ensemble muni d'un ordre total $≤$, un _arbre binaire de recherche_ (avec doublons à gauche) est un arbre binaire étiqueté par des éléments de cet ensemble tel que, pour tout nœud d'étiquette $x$ :
    - toutes les étiquettes de son sous-arbre gauche sont inférieures ou égales à $x$
    - toutes les étiquettes de son sous-arbre droit sont strictement supérieures à $x$
  ]

  #question(label: <q-abr-ins>)[
    Insérer successivement et une à une dans un arbre binaire de recherche initialement vide toutes les lettres du mot `bacddabdbae`, en utilisant l'ordre alphabétique sur les lettres. Quelle est la hauteur de l'arbre ainsi obtenu ?
  ][
    En plaçant à gauche toute lettre inférieure ou égale à l'étiquette courante et à droite toute lettre strictement supérieure, on obtient l'arbre suivant :
    #abr-q2
    Le plus long chemin de la racine à une feuille est $b ⟶ c ⟶ d ⟶ d ⟶ d$, qui comporte $4$ arêtes (et $5$ nœuds). La hauteur de l'arbre est donc $4$ (avec la convention où la hauteur d'une feuille vaut $0$ et celle de l'arbre vide $-1$).
  ]

  #question[
    Montrer que le parcours en profondeur infixe d'un arbre binaire de recherche de lettres est un mot dont les lettres sont rangées dans l'ordre croissant. On pourra procéder par induction structurelle.
  ][
    Notons $P(T)$ la propriété : « si $T$ est un arbre binaire de recherche de lettres, alors le mot $I(T)$ produit par le parcours infixe de $T$ a ses lettres rangées dans l'ordre croissant (au sens large) ». On démontre $P(T)$ par induction structurelle sur l'arbre binaire $T$.
    - *Cas de base* : si $T$ est l'arbre vide, $I(T) = ε$ est vide, donc trivialement croissant.
    - *Hérédité* : soit $T = (g, x, d)$ un arbre binaire de recherche de racine $x$, de sous-arbre gauche $g$ et de sous-arbre droit $d$. Les sous-arbres $g$ et $d$ sont eux-mêmes des arbres binaires de recherche. Par hypothèse d'induction, les mots $I(g)$ et $I(d)$ sont croissants. De plus, les lettres de $I(g)$ sont exactement celles de $g$, qui sont toutes inférieures ou égales à $x$, et les lettres de $I(d)$ sont exactement celles de $d$, qui sont toutes strictement supérieures à $x$. Par concaténation, le mot $I(T) = I(g) x I(d)$ a donc toutes ses lettres rangées dans l'ordre croissant.

    Par induction structurelle, le parcours infixe de tout arbre binaire de recherche est croissant.
  ]

  #question[
    Proposer un algorithme qui permet de compter le nombre d'occurrences d'une lettre dans un arbre binaire de recherche de lettres. Quelle est sa complexité ?
  ][
    Comme les doublons d'une lettre $x$ sont toujours stockés dans le sous-arbre gauche d'un nœud d'étiquette $x$ (et jamais dans son sous-arbre droit), la recherche descend le long d'une unique branche :
    #algorithme[
      + *Fonction* `nb_occurrences`($T$, $x$) :
        + *Si* $T$ est vide *alors* renvoyer $0$.
        + Soit $(g, e, d) = T$.
        + *Si* $x = e$ *alors* renvoyer $1 +$ `nb_occurrences`($g$, $x$).
        + *Si* $x < e$ *alors* renvoyer `nb_occurrences`($g$, $x$).
        + *Sinon* renvoyer `nb_occurrences`($d$, $x$).
    ]
    À chaque appel récursif, on descend d'un niveau vers un unique sous-arbre en effectuant un temps constant. La complexité en temps est donc $cal(O)(h)$ où $h$ est la hauteur de l'arbre, soit $cal(O)(n)$ dans le pire cas (arbre peigne à $n$ nœuds) et $cal(O)(log n)$ si l'arbre est équilibré. L'algorithme s'écrit aussi directement de manière itérative avec une complexité spatiale auxiliaire en $cal(O)(1)$.
  ]

  #question[
    On souhaite supprimer _une_ occurrence d'une lettre donnée d'un arbre binaire de recherche de lettres. Expliquer le principe d'un algorithme permettant de résoudre ce problème et le mettre en œuvre sur l'arbre obtenu à la @q-abr-ins en supprimant successivement une occurrence des lettres `e`, `b`, `b`, `c` et `d`. Quelle en est la complexité ?
  ][
    On commence par descendre dans l'arbre jusqu'à la première rencontre d'un nœud $u$ d'étiquette $x$ (à gauche si $x < e$, à droite si $x > e$, et si l'arbre vide est atteint la lettre est absente et l'arbre est inchangé). Une fois $u$ trouvé, on distingue trois cas :
    - si $u$ est une feuille, on le remplace par l'arbre vide
    - si $u$ n'a qu'un seul sous-arbre non vide, on le remplace par ce sous-arbre
    - si $u$ a deux sous-arbres non vides $g$ et $d$, on recherche le nœud d'étiquette maximale $m$ dans le sous-arbre gauche $g$ (en descendant toujours à droite dans $g$), on remplace l'étiquette de $u$ par $m$, puis on supprime ce nœud maximal dans $g$ (ce qui relève d'un des deux premiers cas puisqu'il n'a pas de fils droit)

    #underline[Remarque] : avec des doublons rangés à gauche, il faut bien utiliser le maximum du sous-arbre gauche (et non le minimum du sous-arbre droit), car toutes les étiquettes restantes de $g$ sont $≤ m$ et toutes celles de $d$ sont $> x ≥ m$, ce qui préserve l'invariant.

    Sur l'arbre de la @q-abr-ins :
    - `e` est une feuille, donc supprimé directement
    - le premier `b` est la racine (deux fils) : le maximum de son sous-arbre gauche est le nœud `b` fils droit du premier `a`, remplacé ensuite par son propre fils gauche `b`
    - le second `b` est à nouveau la racine (deux fils) : le maximum de son sous-arbre gauche est la feuille `b`, qui remplace la racine et est supprimée
    - `c` n'a qu'un fils droit (`d`), donc `c` est remplacé par ce sous-arbre
    - `d` (désormais fils droit de la racine) n'a plus qu'un fils gauche (`d`), donc il est remplacé par ce fils gauche

    #grid(
      columns: (1fr, 1fr),
      column-gutter: 1em,
      align: center + bottom,
      abr-apres-b1,
      abr-final,
    )

    La recherche du nœud à supprimer puis celle éventuelle du maximum dans son sous-arbre gauche suivent un seul chemin descendant de la racine vers une feuille. La complexité en temps est donc $cal(O)(h)$ où $h$ est la hauteur de l'arbre, soit $cal(O)(n)$ dans le pire cas et $cal(O)(log n)$ si l'arbre est équilibré.
  ]
]
