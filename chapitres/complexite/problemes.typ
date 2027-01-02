/// Définitions partagées des problèmes de décision classiques de complexité.
///
/// - Les noms en majuscules (`SAT`, `SAT3`, `CLIQUE`…) s'utilisent en texte (`#SAT3`) comme en mode math (`$SAT3 ≤_p COLOR3$`).
///   Ceux qui contiennent un tiret s'écrivent avec `#` en mode math (`$#FNC-SAT$`, `$#SUBSET-SUM$`, `$#k-SAT($k$)$`).
/// - Les fonctions en minuscules (`sat`, `sat3`, `clique`…) affichent un cadre `#probleme` et acceptent `..options`
///   (par exemple `pause: false`). Les étiquettes `<pb-...>` restent côté appelant pour éviter les doublons.

#import "/load.typ": cetz, pb, theoremes
#import theoremes: probleme

/// Met en forme le nom d'un problème paramétré (ex. `3-SAT`, `k-COLOR`).
#let pb-k(k, nom) = $#k#text[-]sans(nom)$

// --- Noms formatés ---

// Logique
#let SAT = pb("SAT")
#let FNC-SAT = pb("FNC-SAT")
#let k-SAT(k) = pb-k(k, "SAT")
#let SAT1 = k-SAT(1)
#let SAT2 = k-SAT(2)
#let SAT3 = k-SAT(3)
#let TAUTOLOGIE = pb("TAUTOLOGIE")
#let NAE-3SAT = pb("NAE-3SAT")

// Graphes : stables, cliques, couvertures, coloration
#let CLIQUE = pb("CLIQUE")
#let k-CLIQUE(k) = pb-k(k, "CLIQUE")
#let STABLE = pb("STABLE")
#let COUVERTURE = pb("COUVERTURE")
#let DOMINANT = pb("DOMINANT")
#let COLOR = pb("COLOR")
#let COLOR-OPT = pb("COLOR-OPT")
#let k-COLOR(k) = pb-k(k, "COLOR")
#let COLOR1 = k-COLOR(1)
#let COLOR2 = k-COLOR(2)
#let COLOR3 = k-COLOR(3)
#let FVS = pb("FVS")

// Graphes : eulériens, hamiltoniens, voyageur de commerce
#let CE = pb("CE")
#let CEO = pb("CEO")
#let CH = pb("CH")
#let CHO = pb("CHO")
#let ChH = pb("ChH")
#let TSP = pb("TSP")

// Arithmétique, sous-ensembles, programmation linéaire
#let PGCD = pb("PGCD")
#let PREMIER = pb("PREMIER")
#let SANS-CARRE = pb("SANS-CARRE")
#let SUBSET-SUM = pb("SUBSET-SUM")
#let SAC = pb("SAC")
#let SAC-DEC = pb("SAC-DEC")
#let PARTITION = pb("PARTITION")
#let PLNE = pb("PLNE")
#let BIN2 = pb("2-BIN")

// --- Encadrés #probleme ---

#let sat(..options) = probleme(..options)[SAT][
  - Instance : une formule propositionnelle $φ$.
  - Question : $φ$ est-elle satisfiable ?
]

#let fnc-sat(..options) = probleme(..options)[FNC-SAT][
  - Instance : une formule propositionnelle $φ$ en FNC.
  - Question : $φ$ est-elle satisfiable ?
]

#let k-sat(k: $k$, fixe: false, ..options) = probleme(
  ..options,
  if fixe { [#k-SAT(k) (#k fixé)] } else { k-SAT(k) },
)[
  - Instance : une FNC $φ$ d'au plus #k littéraux par clause.
  - Question : $φ$ est-elle satisfiable ?
]

#let sat3(..options) = k-sat(k: 3, ..options)

#let tautologie(..options) = probleme(..options)[TAUTOLOGIE][
  - Instance : une formule propositionnelle $φ$.
  - Question : $φ$ est-elle une tautologie (vraie sous toute valuation) ?
]

#let nae-3sat(..options) = probleme(..options)[NAE-3SAT][
  - Instance : une FNC $φ$ d'au plus $3$ littéraux par clause.
  - Question : existe-t-il une valuation rendant, dans chaque clause de $φ$, au moins un littéral vrai et au moins un littéral faux ?
]

#let clique(..options) = probleme(..options)[CLIQUE][
  - Instance : graphe non orienté $G$, $k ∈ NN$.
  - Question : $G$ contient-il une clique de taille au moins $k$ ?
]

#let k-clique(k: $k$, fixe: false, ..options) = probleme(
  ..options,
  if fixe { [#k-CLIQUE(k) (#k fixé)] } else { k-CLIQUE(k) },
)[
  - Instance : un graphe non orienté $G$.
  - Question : $G$ contient-il une clique de taille #k ?
]

#let stable(..options) = probleme(..options)[STABLE][
  - Instance : graphe non orienté $G$, $k ∈ NN$.
  - Question : $G$ contient-il un stable de taille au moins $k$ ?
]

#let couverture(..options) = probleme(..options)[COUVERTURE][
  - Instance : graphe non orienté $G$ et $k ∈ NN$.
  - Question : $G$ a-t-il une couverture de taille au plus $k$ ?
]

#let dominant(..options) = probleme(..options)[DOMINANT][
  - Instance : graphe non orienté $G$, $k ∈ NN$.
  - Question : $G$ a-t-il un ensemble dominant de taille au plus $k$ ?
]

#let k-color(k: $k$, fixe: false, ..options) = probleme(
  ..options,
  if fixe { [#k-COLOR(k) (#k fixé)] } else { k-COLOR(k) },
)[
  - Instance : un graphe non orienté $G$.
  - Question : $G$ est-il #{ k }-coloriable ?
]

#let color3(..options) = k-color(k: 3, ..options)

#let color(..options) = probleme(..options)[COLOR][
  - Instance : un graphe non orienté $$ et un entier $k ∈ NN^*$.
  - Question : $G$ est-il $k$-coloriable ?
]

#let color-opt(..options) = probleme(..options)[COLOR-OPT][
  - Instance : un graphe non orienté $G = (S, A)$.
  - Solution : une $k$-coloration $c : S ⟶ ⟦1, k⟧$ telle que $c(u) ≠ c(v)$ pour toute arête ${u, v} ∈ A$.
  - Optimisation : minimiser $k$ (le _nombre chromatique_ $χ(G)$).
]

#let fvs(..options) = probleme(..options)[FVS (Feedback Vertex Set)][
  - Instance : graphe non orienté $G = (S, A)$, $k ∈ NN$.
  - Question : existe-t-il $F ⊂ S$ tel que $|F| ≤ k$ et $G ∖ F$ soit acyclique ?
]

#let ce(..options) = probleme(..options)[CE][
  - Instance : un graphe non orienté $G$.
  - Question : $G$ est-il eulérien ?
]

#let ceo(..options) = probleme(..options)[CEO][
  - Instance : un graphe orienté $G$.
  - Question : $G$ est-il eulérien ?
]

#let ce-ceo(..options) = probleme(..options)[CE / CEO][
  - Instance : graphe non orienté / orienté $G$.
  - Question : $G$ est-il eulérien ?
]

#let ch(..options) = probleme(..options)[CH][
  - Instance : un graphe non orienté $G$.
  - Question : $G$ est-il hamiltonien ?
]

#let cho(..options) = probleme(..options)[CHO][
  - Instance : un graphe orienté $G$.
  - Question : $G$ est-il hamiltonien ?
]

#let ch-cho(..options) = probleme(..options)[CH / CHO][
  - Instance : graphe non orienté / orienté $G$.
  - Question : $G$ est-il hamiltonien ?
]

#let chh(..options) = probleme(..options)[ChH][
  - Instance : un graphe non orienté $G$.
  - Question : $G$ admet-il un chemin passant une et une seule fois par chaque sommet de $S$ ?
]

#let tsp(..options) = probleme(..options)[TSP][
  - Instance : un graphe complet non orienté $G$ muni de poids $w : A ⟶ NN$, et un seuil $k ∈ NN$.
  - Question : $G$ admet-il un cycle hamiltonien de poids total au plus $k$ ?
]

#let subset-sum(..options) = probleme(..options)[SUBSET-SUM][
  - Instance : des entiers $a_0, …, a_(n - 1) ∈ NN$ et $S ∈ NN$.
  - Question : existe-t-il $I ⊂ ⟦0, n - 1⟧$ tel que $sum_(i ∈ I) a_i = S$ ?
]

#let sac(..options) = probleme(..options)[SAC][
  - Instance : capacité $C ∈ NN$, $n$ objets de poids $p_1, …, p_n ∈ ⟦1, C⟧$ et valeurs $v_1, …, v_n ∈ NN$.
  - Solution : une partie $S' ⊂ ⟦1, n⟧$ telle que $sum_(i ∈ S') p_i ≤ C$.
  - Optimisation : maximiser $sum_(i ∈ S') v_i$.
]

#let partition(..options) = probleme(..options)[PARTITION][
  - Instance : des entiers $a_0, …, a_(n - 1) ∈ NN$.
  - Question : existe-t-il $I ⊂ ⟦0, n - 1⟧$ tel que $sum_(i ∈ I) a_i = sum_(i ∉ I) a_i$ ?
]

#let plne(..options) = probleme(..options)[PLNE][
  - Instance : $M ∈ cal(M)_(p, n)(ZZ)$ et $b ∈ ZZ^p$.
  - Question : existe-t-il $x ∈ ZZ^n$ tel que $M x ≤ b$ (composante par composante) ?
]

#let bin2(..options) = probleme(..options)[2-BIN][
  - Instance : des entiers $a_0, …, a_(n - 1) ∈ NN$ et $C ∈ NN$.
  - Question : existe-t-il $I ⊂ ⟦0, n - 1⟧$ tel que $sum_(i ∈ I) a_i ≤ C$ et $sum_(i ∉ I) a_i ≤ C$ ?
]

#let pgcd(..options) = probleme(..options)[PGCD][
  - Instance : trois entiers $a$, $b$ et $d$.
  - Question : $d$ est-il le PGCD de $a$ et $b$ ?
]

#let premier(..options) = probleme(..options)[PREMIER][
  - Instance : un entier naturel $n$.
  - Question : $n$ est-il premier ?
]

#let sans-carre(..options) = probleme(..options)[SANS-CARRE][
  - Instance : un entier $n ≥ 1$.
  - Question : $n$ n'est-il divisible par aucun carré $d^2 > 1$ ?
]

/// Schéma récapitulatif des réductions polynomiales entre problèmes NP-complets.
#let dessin-reductions(unite: 1cm) = {
  let k = unite / 1cm
  let sommets = (
    sat: (
      pos: (5.6, 15.4),
      w: 4.8,
      h: 2.05,
      racine: true,
      titre: [#SAT #text(weight: "regular", size: 0.88em)[(Cook-Levin)]],
      question: [La formule propositionnelle $φ$ #box[est-elle] satisfiable ?],
    ),
    "3sat": (
      pos: (14.0, 15.4),
      w: 4.8,
      h: 2.05,
      titre: [#SAT3],
      question: [La $3$-FNC $φ$ #box[est-elle] satisfiable ?],
    ),
    plne: (
      pos: (22.4, 15.4),
      w: 4.8,
      h: 2.05,
      titre: [#PLNE #text(weight: "regular", size: 0.86em)[(prog. lin. entière)]],
      question: [Existe-t-il $x ∈ ℤ^n$ tel que #box[$M x ≤ b$ ?]],
    ),
    "3col": (
      pos: (2.3, 11.1),
      w: 4.4,
      h: 2.05,
      titre: [#COLOR3 #text(weight: "regular", size: 0.86em)[(3-coloration)]],
      question: [$G$ est-il $3$-coloriable ?],
    ),
    stable: (
      pos: (9.25, 11.1),
      w: 4.4,
      h: 2.05,
      titre: [#STABLE #text(weight: "regular", size: 0.86em)[(indépendant)]],
      question: [$G$ a-t-il un stable de taille $k$ ?],
    ),
    cho: (
      pos: (16.35, 11.1),
      w: 4.5,
      h: 2.05,
      titre: [#CHO #text(weight: "regular", size: 0.86em)[(cycle ham. orienté)]],
      question: [Le graphe orienté $G$ a-t-il un cycle hamiltonien ?],
    ),
    ss: (
      pos: (23.45, 11.1),
      w: 4.7,
      h: 2.05,
      titre: [#SUBSET-SUM],
      question: [Un sous-ensemble de $(a_i)$ a-t-il pour somme $S$ ?],
    ),
    kcol: (
      pos: (2.175, 6.4),
      w: 4.35,
      h: 2.15,
      titre: [#k-COLOR($k$) #text(weight: "regular", size: 0.86em)[($k ≥ 3$)]],
      question: [$G$ est-il $k$-coloriable ?],
    ),
    clique: (
      pos: (6.905, 6.4),
      w: 4.35,
      h: 2.15,
      titre: [#CLIQUE],
      question: [$G$ a-t-il une clique de taille $k$ ?],
    ),
    couv: (
      pos: (11.635, 6.4),
      w: 4.35,
      h: 2.15,
      titre: [#COUVERTURE],
      question: [$G$ a-t-il une couverture par sommets de taille $k$ ?],
    ),
    ch: (
      pos: (16.365, 6.4),
      w: 4.35,
      h: 2.15,
      titre: [#CH #text(weight: "regular", size: 0.86em)[(cycle hamiltonien)]],
      question: [$G$ a-t-il un cycle hamiltonien ?],
    ),
    sac: (
      pos: (21.095, 6.4),
      w: 4.35,
      h: 2.15,
      titre: [#pb("SAC") #text(weight: "regular", size: 0.86em)[(sac à dos)]],
      question: [Des objets ont-ils un poids total $≤ P$ et une valeur $≥ V$ ?],
    ),
    part: (
      pos: (25.825, 6.4),
      w: 4.35,
      h: 2.15,
      titre: [#PARTITION],
      question: [Peut-on partager $(a_i)$ en deux parts de même somme ?],
    ),
    dom: (
      pos: (10.45, 1.6),
      w: 4.8,
      h: 2.25,
      titre: [#DOMINANT],
      question: [$G$ a-t-il un ensemble dominant de taille au plus $k$ ?],
    ),
    chh: (
      pos: (15.5, 1.6),
      w: 4.3,
      h: 2.25,
      titre: [#ChH #text(weight: "regular", size: 0.86em)[(chemin hamiltonien)]],
      question: [$G$ a-t-il un chemin hamiltonien ?],
    ),
    tsp: (
      pos: (20.4, 1.6),
      w: 4.5,
      h: 2.25,
      titre: [#TSP #text(weight: "regular", size: 0.86em)[(voyageur de commerce)]],
      question: [$G$ complet pondéré a-t-il un cycle hamiltonien de poids #box[$≤ k$ ?]],
    ),
    bin: (
      pos: (25.6, 1.6),
      w: 4.8,
      h: 2.25,
      titre: [#pb("BIN") #text(weight: "regular", size: 0.86em)[(bin packing)]],
      question: [Peut-on ranger des objets de poids $(p_i)$ dans $k$ boîtes de capacité $C$ ?],
    ),
  )

  let aretes = (
    ("sat", "3sat", "droite", "gauche", 0, 0, [Tseytin], 0.50),
    ("3sat", "plne", "droite", "gauche", 0, 0, [$x_i ∈ {0, 1}$], 0.50),
    ("3sat", "3col", "bas", "haut", -1.65, 0, [gadgets OU], 0.52),
    ("3sat", "stable", "bas", "haut", -0.55, 0, [occurrences\ variables], 0.52),
    ("3sat", "cho", "bas", "haut", 0.55, 0, [gadgets $H_i$], 0.52),
    ("3sat", "ss", "bas", "haut", 1.65, 0, [base $10$], 0.52),
    ("3col", "kcol", "bas", "haut", 0, 0, [sommet universel], 0.50),
    ("stable", "clique", "bas", "haut", -0.7, 0, [complémentaire $overline(G)$], 0.50),
    ("stable", "couv", "bas", "haut", 0.7, 0, [$n - k$], 0.50),
    ("couv", "dom", "bas", "haut", 0, 0, [triangles], 0.50),
    ("cho", "ch", "bas", "haut", 0, 0, [triplets], 0.50),
    ("ch", "chh", "bas", "haut", -0.7, 0, [duplication], 0.50),
    ("ch", "tsp", "bas", "haut", 0.7, 0, [poids $1$ et $2$], 0.50),
    ("ss", "sac", "bas", "haut", -0.8, 0, [$p_i = v_i = a_i$], 0.50),
    ("ss", "part", "bas", "haut", 0.8, 0, [ajout $|T - 2 S|$], 0.50),
    ("part", "bin", "bas", "haut", 0, 0, [$k = 2$, $C = T / 2$], 0.50),
  )

  let point-bord(s, bord, decalage) = {
    let (x, y) = s.pos
    if bord == "haut" { (x + decalage, y + s.h / 2) } else if bord == "bas" {
      (x + decalage, y - s.h / 2)
    } else if bord == "gauche" { (x - s.w / 2, y + decalage) } else { (x + s.w / 2, y + decalage) }
  }

  set par(justify: false)
  cetz.canvas(length: unite, {
    import cetz.draw: content, line

    for (src, dst, b1, b2, d1, d2, etiq, t) in aretes {
      let p1 = point-bord(sommets.at(src), b1, d1)
      let p2 = point-bord(sommets.at(dst), b2, d2)
      let trait = 0.85pt * k + luma(30%)
      line(p1, p2, stroke: trait, mark: (end: "stealth", fill: luma(30%), scale: 0.5 * k))
      let mx = p1.at(0) + (p2.at(0) - p1.at(0)) * t
      let my = p1.at(1) + (p2.at(1) - p1.at(1)) * t
      content(
        (mx, my),
        box(
          fill: white,
          inset: (x: 2.5pt * k, y: 1.5pt * k),
          radius: 2pt * k,
          text(size: 7.6pt * k, fill: luma(20%), etiq),
        ),
      )
    }

    for (_, s) in sommets {
      let racine = s.at("racine", default: false)
      let fond-titre = if racine { luma(18%) } else { luma(93%) }
      let couleur-titre = if racine { white } else { black }
      let epaisseur = if racine { 1.2pt * k } else { 0.85pt * k }
      content(
        s.pos,
        block(
          width: s.w * unite,
          height: s.h * unite,
          radius: 0.14 * unite,
          clip: true,
          fill: white,
          stroke: epaisseur + black,
          {
            set par(justify: false, leading: 0.45em)
            stack(
              dir: ttb,
              block(
                width: 100%,
                fill: fond-titre,
                inset: (x: 5pt * k, y: 3.5pt * k),
                stroke: (bottom: 0.6pt * k + black),
                align(center, text(size: 8.5pt * k, weight: "bold", fill: couleur-titre, s.titre)),
              ),
              block(
                width: 100%,
                height: 1fr,
                inset: (x: 5.5pt * k, y: 3pt * k),
                align(center + horizon, text(size: 8.3pt * k, s.question)),
              ),
            )
          },
        ),
      )
    }
  })
}
