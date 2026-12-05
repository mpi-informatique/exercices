#import "/load.typ": exercice, question, sep
#import "@preview/cetz:0.4.2" as cetz

#let dessiner-arbre(etiquettes, legende) = align(center)[
  #cetz.canvas(length: 0.72cm, {
    import cetz.draw: circle, content, line
    let pos = (
      r: (0, 0),
      g: (-2.2, -1.3),
      d: (2.2, -1.3),
      gg: (-3.4, -2.6),
      dg: (1.0, -2.6),
      dd: (3.4, -2.6),
      ggd: (-2.7, -3.9),
      ddg: (2.7, -3.9),
      ddd: (4.1, -3.9),
    )
    let aretes = (
      ("r", "g"),
      ("r", "d"),
      ("g", "gg"),
      ("gg", "ggd"),
      ("d", "dg"),
      ("d", "dd"),
      ("dd", "ddg"),
      ("dd", "ddd"),
    )
    for (u, v) in aretes {
      line(pos.at(u), pos.at(v), stroke: 0.6pt)
    }
    for (nom, p) in pos {
      circle(p, radius: 0.42, fill: white, stroke: 0.6pt)
      let etq = etiquettes.at(nom, default: none)
      if etq != none {
        content(p, text(size: 0.85em, etq))
      }
    }
  })
  #v(0.2em)
  #text(size: 0.9em, legende)
]

#let arbre-a = dessiner-arbre((:), [(a)])
#let arbre-b = dessiner-arbre(
  (r: $0$, g: $3$, d: $2$, gg: $-2$, dg: $8$, dd: $1$, ggd: $-4$, ddg: $6$, ddd: $4$),
  [(b)],
)
#let arbre-c = dessiner-arbre(
  (r: $0$, g: $-1$, d: $2$, gg: $1$, dg: $-3$, dd: $3$, ggd: $-2$, ddg: $-4$, ddd: $-5$),
  [(c)],
)

#let ex = exercice(
  meta: (
    titre: "Minima locaux dans des arbres",
    chapitres: ("arbres", "algorithmique"),
    structures: ("arbre-binaire",),
    difficulte: 2,
    niveaux: ("MP2I", "MPI"),
    concours: (nom: "CCINP", annee: 2023, filiere: "MPI", oral: true),
  ),
)[
  Dans cet exercice, on considère des arbres binaires étiquetés par des entiers relatifs deux à deux distincts.
  Un nœud est un _minimum local_ d'un arbre si son étiquette est plus petite que celle de son éventuel père et celles de ses éventuels fils.
  Considérons par exemple l'étiquetage (b) de l'arbre binaire non étiqueté (a) :

  #grid(
    columns: (1fr, 1fr),
    column-gutter: 1em,
    align: center + bottom,
    arbre-a,
    arbre-b,
  )

  #question(
    jury: [On attend simplement du candidat qu'il propose les minima trouvés sans justification. Une réponse orale suffit. En cas d'erreur, le candidat est invité à expliquer son raisonnement.],
  )[
    Déterminer le ou les minima locaux de l'arbre (b).
  ][
    Les nœuds d'étiquettes $-4$, $0$ et $1$ sont les trois minima locaux.
  ]

  #question(
    jury: [Dans le cas où le candidat propose une définition inductive des arbres avec une feuille pour cas de base, il est guidé vers une définition dont le cas de base est l'arbre vide de sorte à rendre compte du fait que les arbres considérés ne sont pas binaires stricts.],
  )[
    Donner une définition inductive permettant de définir les arbres binaires ainsi que la définition de la hauteur d'un arbre.
    Quelle est la hauteur de l'arbre (b) ?
  ][
    Un arbre binaire étiqueté par des éléments d'un ensemble $E$ est soit l'arbre vide $⊥$, soit un triplet $(e, g, d)$ formé d'une étiquette $e ∈ E$ et de deux arbres binaires $g$ et $d$ (ses sous-arbres gauche et droit).

    La _hauteur_ d'un arbre binaire non vide est la profondeur maximale d'une feuille, c'est-à-dire la taille maximale (en nombre d'arêtes) d'un chemin de la racine à une feuille.
    Par convention, un arbre vide a pour hauteur $-1$ et un arbre réduit à une feuille a pour hauteur $0$.
    La hauteur de l'arbre (b) est $3$.
  ]

  #question(
    jury: [Plusieurs stratégies sont acceptées (preuve par induction ou existence d'un minimum global qui est local par exemple).],
  )[
    Montrer que tout arbre non vide possède un minimum local.
  ][
    Un arbre binaire non vide possède un ensemble fini non vide d'étiquettes dans $ZZ$.
    Cet ensemble admet donc un plus petit élément.
    Le nœud portant cette étiquette est un minimum global, donc en particulier un minimum local.
  ]

  #question(
    jury: [Si le candidat propose une solution linéaire en la taille de l'arbre, il est guidé vers une solution linéaire en la hauteur.],
  )[
    Proposer un algorithme permettant de trouver un minimum local d'un arbre non vide et déterminer sa complexité.
  ][
    Si la racine de l'arbre est un minimum local, on renvoie cette racine.
    Sinon, l'un de ses deux fils est non vide et porte une étiquette strictement plus petite que celle de la racine.
    On appelle récursivement l'algorithme sur ce sous-arbre.

    Par induction sur la hauteur de l'arbre, l'algorithme termine et renvoie un minimum local du sous-arbre :
    - s'il s'agit d'un descendant strict de la racine du sous-arbre, ses voisins dans l'arbre complet sont les mêmes que dans le sous-arbre, donc c'est un minimum local de l'arbre complet
    - s'il s'agit de la racine du sous-arbre, son étiquette est par hypothèse strictement inférieure à celle de la racine de l'arbre (son père) et à celles de ses propres fils, donc c'est aussi un minimum local de l'arbre complet

    Chaque appel récursif descend d'un niveau dans l'arbre et effectue un nombre constant de comparaisons.
    La complexité est donc en $cal(O)(h)$, linéaire en la hauteur $h$ de l'arbre.
  ]

  On considère un arbre binaire non étiqueté que l'on souhaite étiqueter par des entiers relatifs deux à deux distincts de manière à maximiser le nombre de minima locaux de cet arbre.

  #question(
    jury: [Proposer un étiquetage correct suffit à obtenir tous les points.],
  )[
    Proposer sans justifier un étiquetage de l'arbre (a) qui maximise le nombre de minima locaux.
  ][
    On propose l'étiquetage (c) ci-dessous, dans lequel les $5$ minima locaux sont les nœuds étiquetés par des entiers strictement négatifs :
    #arbre-c
  ]

  #question(
    jury: [Le jury attend une complexité linéaire. Des indications peuvent être apportées pour aiguiller le candidat vers une telle solution.],
  )[
    Proposer un algorithme qui, étant donné un arbre binaire non étiqueté en entrée, permet de calculer le nombre maximal de minima locaux qu'il est possible d'obtenir pour cet arbre.
    Déterminer la complexité de votre algorithme.
  ][
    On remarque qu'un sous-ensemble $X$ de nœuds d'un arbre $a$ peut être l'ensemble des minima locaux d'un étiquetage si et seulement si $X$ est un ensemble indépendant (deux nœuds adjacents ne peuvent pas être tous deux dans $X$, et réciproquement, si $X$ est indépendant, on peut attribuer aux nœuds de $X$ les plus petites étiquettes, par exemple strictement négatives, et aux autres nœuds des étiquettes strictement positives).

    On propose une fonction récursive qui, pour un arbre $a$, renvoie simultanément le couple $(m(a), m_-(a))$ où :
    - $m(a)$ est le nombre maximal de minima locaux dans un étiquetage de $a$
    - $m_-(a)$ est le nombre maximal de minima locaux dans un étiquetage de $a$ dont la racine n'est pas un minimum local

    Pour un arbre vide, on renvoie $(0, 0)$.
    Pour un arbre non vide $a$ de fils gauche $f_g$ et de fils droit $f_d$, on calcule récursivement $(m(f_g), m_-(f_g))$ et $(m(f_d), m_-(f_d))$, puis :
    $ m_-(a) = m(f_g) + m(f_d) $
    $ m(a) = max(m_-(a), 1 + m_-(f_g) + m_-(f_d)). $
    Chaque nœud de l'arbre est visité exactement une fois avec un nombre constant d'opérations, donc la complexité est linéaire en la taille $n$ de l'arbre, soit $cal(O)(n)$.
  ]

  #question(
    jury: [Très peu de candidats ont pu aborder cette question.],
  )[
    Montrer que, pour un arbre de taille $n ∈ NN$, le nombre maximal de minima locaux est majoré par $floor((2 n + 1) / 3)$.
    _On pourra remarquer que les nœuds non minimaux couvrent l'ensemble des arêtes de l'arbre._
  ][
    Le résultat est immédiat pour $n = 0$ ($0 ≤ floor(1 / 3) = 0$).
    Supposons désormais $n ≥ 1$.
    Considérons un étiquetage de l'arbre, notons $X$ l'ensemble des nœuds qui sont des minima locaux et $Y$ l'ensemble de ceux qui ne le sont pas (de sorte que $|X| + |Y| = n$).

    Deux nœuds adjacents ne peuvent pas être tous les deux des minima locaux puisque toutes les étiquettes sont deux à deux distinctes.
    Ainsi toute arête de l'arbre possède au moins une extrémité dans $Y$ : l'ensemble $Y$ couvre les $n - 1$ arêtes de l'arbre.
    Or chaque nœud d'un arbre binaire a au plus un père et au plus deux fils, donc est incident à au plus $3$ arêtes.
    On en déduit :
    $ n - 1 ≤ 3 |Y|, #sep "d'où" #sep |Y| ≥ (n - 1) / 3. $
    Par conséquent :
    $ |X| = n - |Y| ≤ n - (n - 1) / 3 = (2 n + 1) / 3. $
    Comme $|X|$ est entier, on obtient $|X| ≤ floor((2 n + 1) / 3)$.
  ]
]
