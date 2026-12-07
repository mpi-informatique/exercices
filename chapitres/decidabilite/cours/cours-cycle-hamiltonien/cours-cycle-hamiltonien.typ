#import "/load.typ": (
  article-only, colonnes-cours, cours-et-presentation, double-implication, est-presentation, only, pause, pb, slide,
  slides-only, solution, taille-presentation, theoremes,
)
#import theoremes: corollaire, exercice, lemme, probleme, proposition, remarque, theoreme
#import "@preview/cetz:0.4.2" as cetz

#show: cours-et-presentation.with(titre: "Complexité : cycle hamiltonien (bonus)", niveau: "MPI")

// Palette douce et helpers graphiques CeTZ à mise à l'échelle homothétique (cours / diapositives).
#let c-bleu = rgb("#1d4ed8")
#let c-rouge = rgb("#b91c1c")
#let c-vert = rgb("#15803d")
#let c-tampon = rgb("#fef3c7")
#let c-tampon-bord = rgb("#b45309")
#let c-clause = rgb("#dcfce7")
#let c-gris = luma(55%)

// Compose un schéma CeTZ mis à l'échelle d'un facteur donné en présentation, police incluse.
#let schema(unite, facteur: 1.6, contenu) = {
  let k = if est-presentation() { facteur } else { 1 }
  set text(size: 10pt * k)
  align(center, cetz.canvas(length: unite * k, contenu))
}

#let legende(body) = if est-presentation() { none } else { body }

#let sommet(pos, etiq, r: 0.34, fill: white, stroke: 0.75pt + black, texte: black, taille: 0.85em) = {
  import cetz.draw: circle, content
  circle(pos, radius: r, fill: fill, stroke: stroke)
  content(pos, text(size: taille, fill: texte, etiq))
}

// Arc droit ou courbé (courbe != 0) s'arrêtant au bord des sommets de rayons r1, r2.
#let arc(p1, p2, r1: 0.34, r2: 0.34, courbe: 0, stroke: 0.75pt + black, fleche: true, marque: none) = {
  import cetz.draw: bezier, line
  let (x1, y1) = p1
  let (x2, y2) = p2
  let dx = x2 - x1
  let dy = y2 - y1
  let d = calc.sqrt(dx * dx + dy * dy)
  if d == 0 { return }
  let ux = dx / d
  let uy = dy / d
  let col = if marque != none { marque } else if type(stroke) == color { stroke } else { black }
  let m = if fleche { (end: "stealth", fill: col, scale: 0.55) } else { (:) }
  if courbe == 0 {
    let a = (x1 + ux * r1, y1 + uy * r1)
    let b = (x2 - ux * r2, y2 - uy * r2)
    line(a, b, stroke: stroke, mark: m)
  } else {
    let nx = -uy
    let ny = ux
    let mx = (x1 + x2) / 2 + nx * courbe
    let my = (y1 + y2) / 2 + ny * courbe
    let d1x = mx - x1
    let d1y = my - y1
    let n1 = calc.sqrt(d1x * d1x + d1y * d1y)
    let d2x = x2 - mx
    let d2y = y2 - my
    let n2 = calc.sqrt(d2x * d2x + d2y * d2y)
    let a = (x1 + d1x / n1 * r1, y1 + d1y / n1 * r1)
    let b = (x2 - d2x / n2 * r2, y2 - d2y / n2 * r2)
    bezier(a, b, (mx, my), stroke: stroke, mark: m)
  }
}

// Double arc bidirectionnel entre deux sommets consécutifs d'une chaîne.
#let bi-arc(p1, p2, r: 0.34, courbe: 0.22, haut: 0.65pt + black, bas: 0.65pt + black, m-haut: black, m-bas: black) = {
  arc(p1, p2, r1: r, r2: r, courbe: courbe, stroke: haut, marque: m-haut)
  arc(p2, p1, r1: r, r2: r, courbe: courbe, stroke: bas, marque: m-bas)
}

// Schémas de l'exemple complet (avec ou sans mise en valeur du cycle hamiltonien).
#let dessin-exemple(montrer-cycle: true, facteur: 1.55) = schema(0.82cm, facteur: facteur, {
  import cetz.draw: bezier, content
  let r = 0.31
  let xs = (0, 1.25, 2.5, 3.75, 5.0, 6.25, 7.5)
  let y1 = 1.90
  let y2 = -1.90
  let p1 = xs.map(x => (x, y1))
  let p2 = xs.map(x => (x, y2))
  let s1 = (3.75, 2.95)
  let t1 = (3.75, 0.92)
  let s2 = (3.75, -0.92)
  let t2 = (3.75, -2.95)
  let c1 = (1.875, 0)
  let c2 = (5.625, 0)

  let fin = if montrer-cycle { 0.5pt + luma(68%) } else { 0.75pt + luma(35%) }
  let mfin = if montrer-cycle { luma(68%) } else { luma(35%) }
  let fort-b = if montrer-cycle { 1.65pt + c-bleu } else { 0.75pt + luma(35%) }
  let fort-r = if montrer-cycle { 1.65pt + c-rouge } else { 0.75pt + luma(35%) }
  let fort-n = if montrer-cycle { 1.4pt + black } else { 0.75pt + luma(35%) }
  let mb = if montrer-cycle { c-bleu } else { mfin }
  let mr = if montrer-cycle { c-rouge } else { mfin }
  let mn = if montrer-cycle { black } else { mfin }

  // Chaîne H1 : g1 -> a11 -> c1 -> b11 -> z11 -> a12 -> b12 -> d1
  for k in range(6) {
    let actif = k != 1
    bi-arc(
      p1.at(k),
      p1.at(k + 1),
      r: r,
      courbe: 0.18,
      haut: if actif { fort-b } else { fin },
      bas: fin,
      m-haut: if actif { mb } else { mfin },
      m-bas: mfin,
    )
  }
  arc(s1, p1.first(), r1: r, r2: r, courbe: 0.28, stroke: fort-b, marque: mb)
  arc(p1.last(), t1, r1: r, r2: r, courbe: 0.28, stroke: fort-b, marque: mb)
  arc(s1, p1.last(), r1: r, r2: r, courbe: -0.28, stroke: fin, marque: mfin)
  arc(p1.first(), t1, r1: r, r2: r, courbe: -0.28, stroke: fin, marque: mfin)

  // Chaîne H2 : d2 -> b22 -> c2 -> a22 -> z21 -> b21 -> a21 -> g2
  for k in range(6) {
    let actif = k != 4
    bi-arc(
      p2.at(k),
      p2.at(k + 1),
      r: r,
      courbe: 0.18,
      haut: fin,
      bas: if actif { fort-r } else { fin },
      m-haut: mfin,
      m-bas: if actif { mr } else { mfin },
    )
  }
  arc(s2, p2.last(), r1: r, r2: r, courbe: -0.28, stroke: fort-r, marque: mr)
  arc(p2.first(), t2, r1: r, r2: r, courbe: -0.28, stroke: fort-r, marque: mr)
  arc(s2, p2.first(), r1: r, r2: r, courbe: 0.28, stroke: fin, marque: mfin)
  arc(p2.last(), t2, r1: r, r2: r, courbe: 0.28, stroke: fin, marque: mfin)

  // Liaisons entre gadgets : t1 -> s2 et retour t2 -> s1
  arc(t1, s2, r1: r, r2: r, stroke: fort-n, marque: mn)
  bezier((3.44, -2.95), (-1.15, 0), (-1.15, -2.95), (-1.15, -1.5), stroke: fort-n)
  bezier((-1.15, 0), (3.44, 2.95), (-1.15, 1.5), (-1.15, 2.95), stroke: fort-n, mark: (
    end: "stealth",
    fill: mn,
    scale: 0.55,
  ))

  // Arcs vers c1 (x1 \/ x2)
  arc(p1.at(1), c1, r1: r, r2: r, stroke: fort-b, marque: mb)
  arc(c1, p1.at(2), r1: r, r2: r, stroke: fort-b, marque: mb)
  arc(p2.at(1), c1, r1: r, r2: r, stroke: fin, marque: mfin)
  arc(c1, p2.at(2), r1: r, r2: r, stroke: fin, marque: mfin)

  // Arcs vers c2 (~x1 \/ ~x2)
  arc(p1.at(5), c2, r1: r, r2: r, stroke: fin, marque: mfin)
  arc(c2, p1.at(4), r1: r, r2: r, stroke: fin, marque: mfin)
  arc(p2.at(5), c2, r1: r, r2: r, stroke: fort-r, marque: mr)
  arc(c2, p2.at(4), r1: r, r2: r, stroke: fort-r, marque: mr)

  // Sommets
  let noms1 = ($g_1$, $a_(1,1)$, $b_(1,1)$, $z_(1,1)$, $a_(1,2)$, $b_(1,2)$, $d_1$)
  let noms2 = ($g_2$, $a_(2,1)$, $b_(2,1)$, $z_(2,1)$, $a_(2,2)$, $b_(2,2)$, $d_2$)
  for k in range(7) {
    if k == 3 {
      sommet(
        p1.at(k),
        noms1.at(k),
        r: r,
        taille: 0.70em,
        fill: c-tampon,
        stroke: 0.8pt + c-tampon-bord,
        texte: c-tampon-bord,
      )
      sommet(
        p2.at(k),
        noms2.at(k),
        r: r,
        taille: 0.70em,
        fill: c-tampon,
        stroke: 0.8pt + c-tampon-bord,
        texte: c-tampon-bord,
      )
    } else {
      sommet(p1.at(k), noms1.at(k), r: r, taille: 0.70em)
      sommet(p2.at(k), noms2.at(k), r: r, taille: 0.70em)
    }
  }
  sommet(s1, $s_1$, r: r, taille: 0.80em)
  sommet(t1, $t_1$, r: r, taille: 0.80em)
  sommet(s2, $s_2$, r: r, taille: 0.80em)
  sommet(t2, $t_2$, r: r, taille: 0.80em)
  sommet(c1, $c_1$, r: r, taille: 0.80em, fill: c-clause, stroke: 0.9pt + c-vert, texte: c-vert)
  sommet(c2, $c_2$, r: r, taille: 0.80em, fill: c-clause, stroke: 0.9pt + c-vert, texte: c-vert)

  content((8.05, y1), anchor: "west", text(size: 0.85em, fill: if montrer-cycle { c-bleu } else { black })[
    #if montrer-cycle [$H_1$ ($x_1 = ⊤$)] else [$H_1$ #hide[($x_1 = ⊤$)]]
  ])
  content((8.05, y2), anchor: "west", text(size: 0.85em, fill: if montrer-cycle { c-rouge } else { black })[
    #if montrer-cycle [$H_2$ ($x_2 = ⊥$)] else [$H_2$ #hide[($x_2 = ⊥$)]]
  ])
})

// Schémas des deux cas de blocage local (lemme d'impossibilité de saut).
#let dessin-blocage(facteur: 1.55) = align(center, grid(
  columns: (1fr, 1fr),
  column-gutter: 0.5cm,
  schema(0.85cm, facteur: facteur, {
    import cetz.draw: content
    let r = 0.40
    let z0 = (0, 0)
    let a = (1.65, 0)
    let b = (3.3, 0)
    let z1 = (4.95, 0)
    let c = (2.475, 1.45)
    let w = (4.2, 1.65)
    arc(z0, a, r1: r, r2: r, stroke: 1.35pt + c-bleu, marque: c-bleu)
    arc(a, c, r1: r, r2: r, stroke: 1.35pt + c-bleu, marque: c-bleu)
    arc(c, w, r1: r, r2: 0.1, stroke: (paint: c-bleu, thickness: 1.35pt, dash: "dashed"), marque: c-bleu)
    bi-arc(b, z1, r: r, courbe: 0.2, haut: 0.65pt + c-gris, bas: 0.65pt + c-gris, m-haut: c-gris, m-bas: c-gris)
    arc(c, b, r1: r, r2: r, stroke: (paint: c-gris, thickness: 0.6pt, dash: "dotted"), marque: c-gris)
    bi-arc(
      a,
      b,
      r: r,
      courbe: 0.18,
      haut: (paint: c-gris, thickness: 0.6pt, dash: "dotted"),
      bas: (paint: c-gris, thickness: 0.6pt, dash: "dotted"),
      m-haut: c-gris,
      m-bas: c-gris,
    )
    sommet(z0, $z_(i,j-1)$, r: r, taille: 0.65em, fill: c-tampon, stroke: 0.8pt + c-tampon-bord, texte: c-tampon-bord)
    sommet(a, $a_(i,j)$, r: r, taille: 0.75em)
    sommet(b, $b_(i,j)$, r: r, taille: 0.75em, fill: rgb("#fee2e2"), stroke: 1pt + c-rouge, texte: c-rouge)
    sommet(z1, $z_(i,j)$, r: r, taille: 0.75em, fill: c-tampon, stroke: 0.8pt + c-tampon-bord, texte: c-tampon-bord)
    sommet(c, $c_j$, r: r, taille: 0.80em, fill: c-clause, stroke: 0.8pt + c-vert, texte: c-vert)
    content((4.55, 1.65), text(size: 0.85em, fill: c-bleu)[$w$])
    content((2.475, -0.82), text(size: 0.85em)[*Cas 1* : $b_(i, j)$ est piégé (un seul voisin libre)])
  }),
  schema(0.85cm, facteur: facteur, {
    import cetz.draw: content
    let r = 0.40
    let bm = (0, 0)
    let z0 = (1.65, 0)
    let a = (3.3, 0)
    let b = (4.95, 0)
    let c = (4.125, 1.45)
    let w = (5.6, 1.65)
    bi-arc(bm, z0, r: r, courbe: 0.2, haut: 0.65pt + c-gris, bas: 0.65pt + c-gris, m-haut: c-gris, m-bas: c-gris)
    bi-arc(
      z0,
      a,
      r: r,
      courbe: 0.18,
      haut: (paint: c-gris, thickness: 0.6pt, dash: "dotted"),
      bas: (paint: c-gris, thickness: 0.6pt, dash: "dotted"),
      m-haut: c-gris,
      m-bas: c-gris,
    )
    arc(b, a, r1: r, r2: r, stroke: 1.35pt + c-rouge, marque: c-rouge)
    arc(a, c, r1: r, r2: r, stroke: 1.35pt + c-rouge, marque: c-rouge)
    arc(c, w, r1: r, r2: 0.1, stroke: (paint: c-rouge, thickness: 1.35pt, dash: "dashed"), marque: c-rouge)
    sommet(bm, $b_(i,j-1)$, r: r, taille: 0.65em)
    sommet(z0, $z_(i,j-1)$, r: r, taille: 0.65em, fill: rgb("#fee2e2"), stroke: 1pt + c-rouge, texte: c-rouge)
    sommet(a, $a_(i,j)$, r: r, taille: 0.75em)
    sommet(b, $b_(i,j)$, r: r, taille: 0.75em)
    sommet(c, $c_j$, r: r, taille: 0.80em, fill: c-clause, stroke: 0.8pt + c-vert, texte: c-vert)
    content((5.95, 1.65), text(size: 0.85em, fill: c-rouge)[$w$])
    content((2.6, -0.82), text(size: 0.85em)[*Cas 2* : le tampon $z_(i, j - 1)$ est piégé])
  }),
))

// Schéma de la transformation orienté -> non orienté (avec ou sans cycle surligné).
#let dessin-non-oriente(montrer-cycle: true, facteur: 1.55) = schema(0.78cm, facteur: facteur, {
  import cetz.draw: bezier, content, rect
  let r = 0.31
  let fort = if montrer-cycle { 1.5pt + c-bleu } else { 0.85pt + black }
  let mfort = if montrer-cycle { c-bleu } else { black }
  let discret = if montrer-cycle { 0.7pt + c-gris } else { 0.85pt + black }
  let mdiscret = if montrer-cycle { c-gris } else { black }

  // Graphe orienté G à gauche
  let u = (0, 1.45)
  let v = (1.85, 0)
  let w = (0, -1.45)
  arc(u, v, r1: r, r2: r, stroke: fort, marque: mfort)
  arc(v, w, r1: r, r2: r, stroke: fort, marque: mfort)
  arc(w, u, r1: r, r2: r, stroke: fort, marque: mfort)
  arc(u, w, r1: r, r2: r, courbe: -0.45, stroke: discret, marque: mdiscret)
  sommet(u, $u$, r: r, taille: 0.80em)
  sommet(v, $v$, r: r, taille: 0.80em)
  sommet(w, $w$, r: r, taille: 0.80em)
  content((0.92, -2.35), text(size: 0.85em)[Graphe orienté $G$])

  // Flèche de transformation
  arc((2.7, 0), (3.8, 0), r1: 0, r2: 0, stroke: 1pt + black, marque: black)

  // Graphe non orienté G' à droite
  let r2 = 0.37
  let dx = 1.18
  let triplet(x, y, nom) = {
    let p-in = (x - dx, y)
    let p-mid = (x, y)
    let p-out = (x + dx, y)
    rect(
      (x - dx - 0.50, y - 0.50),
      (x + dx + 0.50, y + 0.50),
      radius: 0.16,
      stroke: (paint: luma(70%), thickness: 0.6pt, dash: "dashed"),
      fill: luma(98%),
    )
    arc(p-in, p-mid, r1: r2, r2: r2, stroke: fort, fleche: false)
    arc(p-mid, p-out, r1: r2, r2: r2, stroke: fort, fleche: false)
    sommet(p-in, $#nom _"in"$, r: r2, taille: 0.65em)
    sommet(
      p-mid,
      $#nom _"mid"$,
      r: r2,
      taille: 0.62em,
      fill: c-tampon,
      stroke: 0.8pt + c-tampon-bord,
      texte: c-tampon-bord,
    )
    sommet(p-out, $#nom _"out"$, r: r2, taille: 0.62em)
  }

  let cx1 = 6.55
  let cx2 = 10.95
  let u-in = (cx1 - dx, 1.50)
  let u-out = (cx1 + dx, 1.50)
  let v-in = (cx2 - dx, 0)
  let v-out = (cx2 + dx, 0)
  let w-in = (cx1 - dx, -1.50)
  let w-out = (cx1 + dx, -1.50)

  // Arêtes inter-triplets (courbées nettement à l'extérieur des boîtes)
  arc(u-out, v-in, r1: r2, r2: r2, stroke: fort, fleche: false)
  bezier((v-out.at(0), v-out.at(1) - r2), (w-in.at(0), w-in.at(1) - r2), (12.1, -2.85), (5.37, -2.85), stroke: fort)
  bezier((w-out.at(0), w-out.at(1) + r2), (u-in.at(0), u-in.at(1) - r2), (7.6, -0.3), (5.5, 0.3), stroke: fort)
  arc(u-out, w-in, r1: r2, r2: r2, stroke: discret, fleche: false)

  triplet(cx1, 1.50, $u$)
  triplet(cx2, 0, $v$)
  triplet(cx1, -1.50, $w$)

  content((8.75, -3.15), text(size: 0.85em)[Graphe non orienté $G'$ (les sommets `mid` sont de degré $2$)])
})

#slides-only[== Plan de la démonstration]

On veut montrer que les problèmes #pb("CHO") et #pb("CH") sont NP-complets par réduction depuis 3#text[-]#pb("SAT") :
$ 3#text[-]#pb("SAT") quad ≤_p quad #pb("CHO") quad ≤_p quad #pb("CH") $

= Cycle eulérien et cycle hamiltonien

#taille-presentation(18pt)[
  Dans un graphe $G = (S, A)$, un _cycle eulérien_ est un cycle passant une et une seule fois par chaque arête (ou arc) de $A$, et un _cycle hamiltonien_ est un cycle passant une et une seule fois par chaque sommet de $S$.

  Les problèmes de décision associés ont des énoncés très proches, mais des complexités très différentes :

  #colonnes-cours(
    empiler-presentation: false,
    column-gutter: 1em,
    align: left + top,
    [
      #probleme(pause: false)[CE / CEO][
        - Instance : graphe non orienté (resp. orienté) $G = (S, A)$.
        - Question : $G$ admet-il un cycle eulérien ?
      ]
    ],
    [
      #probleme(pause: false)[CH / CHO][
        - Instance : graphe non orienté (resp. orienté) $G = (S, A)$.
        - Question : $G$ admet-il un cycle hamiltonien ?
      ]
    ],
  )

  #pause
  #exercice[][
    + Donner et démontrer une caractérisation simple des graphes non orientés admettant un cycle eulérien, puis en déduire que #pb("CE") appartient à P.
    + Adapter cette caractérisation aux graphes orientés pour montrer que #pb("CEO") appartient à P.
  ][
    + Un graphe non orienté $G = (S, A)$ admet un cycle eulérien (en convenant qu'un graphe sans arête admet le cycle vide) si et seulement si tout sommet de $G$ est de degré pair et tous les sommets de degré non nul appartiennent à une même composante connexe.

      #double-implication[
        Supposons que $G$ admette un cycle eulérien $C$. Si $A = ∅$, la propriété est immédiate. Sinon, chaque arête de $G$ est parcourue une et une seule fois par $C$. À chaque passage par un sommet $v ∈ S$, le cycle $C$ emprunte deux arêtes distinctes incidentes à $v$ (une en entrant et une en sortant, y compris au sommet de départ). Comme toutes les arêtes incidentes à $v$ figurent dans $C$, le degré de $v$ est pair. De plus, tout sommet de degré non nul est extrémité d'au moins une arête de $C$, donc visité par $C$ : tous les sommets de degré non nul appartiennent à une même composante connexe.
      ][
        Montrons par récurrence forte sur $m = |A|$ que tout graphe non orienté $G = (S, A)$ vérifiant les deux conditions admet un cycle eulérien.
        - _Cas de base ($m = 0$)_ : le cycle vide est un cycle eulérien de $G$.
        - _Hérédité_ : soit $m ≥ 1$ et supposons la propriété vraie pour tout graphe ayant strictement moins de $m$ arêtes. Soit $G = (S, A)$ vérifiant les deux conditions avec $|A| = m$. On construit une promenade sans répétition d'arête depuis un sommet $v_0$ de degré non nul, en empruntant une arête libre tant que c'est possible. La promenade s'arrête en un sommet $w$ dont toutes les arêtes incidentes ont été empruntées. Si $w ≠ v_0$ alors $w$ a un nombre impair d'arêtes incidentes empruntées, ce qui contredit la parité de son degré. Ainsi $w = v_0$ et la promenade forme un cycle $C$ sans répétition d'arête comportant au moins une arête.

          Notons $A_C$ l'ensemble des arêtes de $C$ et $G' = (S, A ∖ A_C)$. Dans $G'$, chaque sommet reste de degré pair (puisque $C$ entre autant de fois dans chaque sommet qu'il en sort). Soient $G_1, …, G_k$ les composantes connexes de $G'$ contenant au moins une arête. Chacune est connexe, a tous ses sommets de degré pair et possède strictement moins de $m$ arêtes : par hypothèse de récurrence, chaque $G_i$ admet un cycle eulérien $C_i$. De plus, $G_i$ partage au moins un sommet $s_i$ avec $C$ : sinon, comme les sommets de degré non nul de $G$ forment une unique composante connexe, un chemin dans $G$ d'un sommet de $G_i$ vers un sommet de $C$ quitterait $G_i$ par une arête de $A_C$, dont l'extrémité dans $G_i$ appartiendrait aussi à $C$, contradiction. En insérant chaque cycle $C_i$ dans $C$ lors d'un passage par $s_i$, on parcourt chaque arête de $A_C$ et de chaque composante $G_i$ une et une seule fois : on obtient ainsi un cycle eulérien de $G$.
      ]

      Pour décider #pb("CE") sur $G = (S, A)$, on vérifie d'abord que tous les sommets sont de degré pair, puis (s'il existe un sommet $s$ de degré non nul) on lance un parcours depuis $s$ pour vérifier que tous les sommets de degré non nul sont atteints. En listes d'adjacence, chaque étape s'exécute en temps $cal(O)(|S| + |A|)$ (et en $cal(O)(|S|^2)$ en matrice d'adjacence), donc en temps polynomial en la taille de $G$. Ainsi $#pb("CE") ∈ "P"$.
    + Un graphe orienté $G = (S, A)$ admet un cycle eulérien si et seulement si tout sommet $v ∈ S$ vérifie $d^+(v) = d^-(v)$ (degrés sortant et entrant égaux) et tous les sommets de degré non nul appartiennent à une même composante connexe du graphe non orienté sous-jacent (ou, de façon équivalente ici, à une même composante fortement connexe). La preuve s'adapte directement : à chaque passage par $v$, un cycle eulérien emprunte un arc entrant et un arc sortant, et dans la réciproque, la promenade orientée ne peut s'arrêter qu'en $v_0$ car en tout sommet $w ≠ v_0$ il reste au moins un arc sortant libre puisque $d^+(w) = d^-(w)$. On teste ces deux conditions (égalité des degrés puis parcours sur le graphe non orienté sous-jacent, ou composantes fortement connexes) en temps $cal(O)(|S| + |A|)$ en listes d'adjacence, d'où $#pb("CEO") ∈ "P"$.
  ]
]

#slide()
Pour démontrer la NP-complétude de #pb("CH"), on passe par sa version orientée #pb("CHO").

#pause
#theoreme[
  Les problèmes #pb("CHO") et #pb("CH") appartiennent à NP.
]
#solution(cours: true)[
  Soit $G = (S, A)$ un graphe à $n = |S|$ sommets. On choisit pour certificat une suite $c = (u_1, …, u_n)$ de $n$ sommets. La taille de $c$ est $cal(O)(n log n)$, donc polynomiale en la taille de $G$. Le vérificateur teste en temps polynomial que $n ≥ 2$ (ou $n ≥ 3$ dans le cas non orienté), que les $n$ sommets de $c$ appartiennent à $S$ et sont deux à deux distincts, et que pour tout $1 ≤ k ≤ n$, l'arc $(u_k, u_(k + 1))$ (ou l'arête ${u_k, u_(k + 1)}$) appartient à $A$, avec la convention $u_(n + 1) = u_1$. Un tel certificat existe si et seulement si $G$ admet un cycle hamiltonien.
]

= Réduction de $3$-SAT vers CHO

Soit $φ = C_1 ∧ ⋯ ∧ C_m$ une formule en $3$-FNC portant sur $n$ variables $x_1, …, x_n$. \
Quitte à les retirer, on suppose qu'aucune clause ne contient simultanément une variable $x_i$ et sa négation $¬ x_i$. \
On construit en temps polynomial un graphe orienté $G_φ$ qui admet un cycle hamiltonien si et seulement si $φ$ est satisfiable.

== Encoder une valuation : les gadgets de variables

#taille-presentation(19pt)[
  Pour chaque variable $x_i$, on construit un sous-graphe $H_i$ en forme de losange, composé de :
  - un sommet d'entrée $s_i$ et un sommet de sortie $t_i$,
  - une chaîne horizontale bidirectionnelle (deux arcs opposés entre chaque paire de sommets voisins) reliant $g_i$ à $d_i$ :
    $ g_i ⇄ a_(i, 1) ⇄ b_(i, 1) ⇄ z_(i, 1) ⇄ a_(i, 2) ⇄ b_(i, 2) ⇄ ⋯ ⇄ z_(i, m - 1) ⇄ a_(i, m) ⇄ b_(i, m) ⇄ d_i, $
  - quatre arcs de branchement : $(s_i, g_i)$, $(s_i, d_i)$, $(g_i, t_i)$ et $(d_i, t_i)$.

  Chaque clause $C_j$ dispose sur cette chaîne de sa propre paire $(a_(i, j), b_(i, j))$. Entre deux paires consécutives $(a_(i, j), b_(i, j))$ et $(a_(i, j + 1), b_(i, j + 1))$, on intercale un _sommet tampon_ $z_(i, j)$ dont le rôle sera d'empêcher tout « saut » illégal d'une variable à une autre.
]

#slide()
#figure(
  schema(0.90cm, facteur: 2.0, {
    import cetz.draw: content
    let xs = (0, 1.35, 2.7, 4.05, 5.4, 6.75, 8.1)
    let pts = xs.map(x => (x, 0))
    let s = (4.05, 1.05)
    let t = (4.05, -1.05)
    let r = 0.35

    for k in range(pts.len() - 1) {
      bi-arc(
        pts.at(k),
        pts.at(k + 1),
        r: r,
        courbe: 0.21,
        haut: 0.8pt + c-bleu,
        bas: 0.8pt + c-rouge,
        m-haut: c-bleu,
        m-bas: c-rouge,
      )
    }
    arc(s, pts.first(), r1: r, r2: r, courbe: 0.26, stroke: 0.9pt + c-bleu, marque: c-bleu)
    arc(pts.last(), t, r1: r, r2: r, courbe: 0.26, stroke: 0.9pt + c-bleu, marque: c-bleu)
    arc(s, pts.last(), r1: r, r2: r, courbe: -0.26, stroke: 0.9pt + c-rouge, marque: c-rouge)
    arc(pts.first(), t, r1: r, r2: r, courbe: -0.26, stroke: 0.9pt + c-rouge, marque: c-rouge)

    let noms = ($g_i$, $a_(i,1)$, $b_(i,1)$, $z_(i,1)$, $a_(i,2)$, $b_(i,2)$, $d_i$)
    for (k, p) in pts.enumerate() {
      if k == 3 {
        sommet(p, noms.at(k), r: r, fill: c-tampon, stroke: 0.9pt + c-tampon-bord, texte: c-tampon-bord)
      } else {
        sommet(p, noms.at(k), r: r)
      }
    }
    sommet(s, $s_i$, r: r)
    sommet(t, $t_i$, r: r)

    content((4.05, 1.62), text(size: 0.85em, [
      #text(fill: c-bleu)[$⟶$ gauche vers droite ($x_i = ⊤$)]
      #h(1.8em)
      #text(fill: c-rouge)[$⟵$ droite vers gauche ($x_i = ⊥$)]
      #h(1.8em)
      #text(fill: c-tampon-bord)[tampon $z_(i, 1)$]
    ]))
  }),
  caption: legende([Gadget $H_i$ associé à la variable $x_i$ pour $m = 2$ clauses.]),
) <fig-gadget>

#slide()
On assemble ensuite les $n$ gadgets $H_1, …, H_n$ en boucle par les arcs $(t_i, s_(i + 1))$ ($1 ≤ i < n$) et $(t_n, s_1)$ pour former $G_0$.

#figure(
  schema(0.78cm, facteur: 1.85, {
    import cetz.draw: bezier, content
    let r = 0.27
    let centres = (0, 3.4, 8.2)
    let noms = ($H_1$, $H_2$, $H_n$)
    for (idx, cx) in centres.enumerate() {
      let s = (cx, 0.78)
      let t = (cx, -0.78)
      let g = (cx - 0.95, 0)
      let d = (cx + 0.95, 0)
      arc(s, g, r1: r, r2: 0.16, stroke: 0.8pt + c-bleu, marque: c-bleu)
      arc(d, t, r1: 0.16, r2: r, stroke: 0.8pt + c-bleu, marque: c-bleu)
      arc(s, d, r1: r, r2: 0.16, stroke: 0.8pt + c-rouge, marque: c-rouge)
      arc(g, t, r1: 0.16, r2: r, stroke: 0.8pt + c-rouge, marque: c-rouge)
      arc(
        (cx - 0.78, 0.09),
        (cx + 0.78, 0.09),
        r1: 0,
        r2: 0,
        stroke: (paint: c-bleu, thickness: 0.8pt, dash: "dashed"),
        marque: c-bleu,
      )
      arc(
        (cx + 0.78, -0.09),
        (cx - 0.78, -0.09),
        r1: 0,
        r2: 0,
        stroke: (paint: c-rouge, thickness: 0.8pt, dash: "dashed"),
        marque: c-rouge,
      )
      let ind = if idx == 2 { $n$ } else { idx + 1 }
      sommet(s, $s_#ind$, r: r, taille: 0.75em)
      sommet(t, $t_#ind$, r: r, taille: 0.75em)
      sommet(g, [], r: 0.14, fill: white)
      sommet(d, [], r: 0.14, fill: white)
      content((cx, 1.28), text(size: 0.85em, noms.at(idx)))
    }
    // Liaisons t_i -> s_{i+1}
    bezier((0.27, -0.78), (3.13, 0.78), (1.7, -0.78), (1.7, 0.78), stroke: 0.75pt + black, mark: (
      end: "stealth",
      fill: black,
      scale: 0.55,
    ))
    bezier((3.67, -0.78), (5.2, 0), (4.7, -0.78), (4.85, 0), stroke: 0.75pt + black, mark: (
      end: "stealth",
      fill: black,
      scale: 0.55,
    ))
    content((5.8, 0), $⋯$)
    bezier((6.4, 0), (7.93, 0.78), (6.95, 0), (7.1, 0.78), stroke: 0.75pt + black, mark: (
      end: "stealth",
      fill: black,
      scale: 0.55,
    ))
    // Arc de retour t_n -> s_1 contournant librement par le bas et la gauche
    bezier((8.2, -1.05), (-1.55, -1.42), (8.2, -1.50), (3.0, -1.42), stroke: 0.75pt + black)
    bezier((-1.55, -1.42), (-0.27, 0.78), (-2.05, -1.42), (-2.05, 0.78), stroke: 0.75pt + black, mark: (
      end: "stealth",
      fill: black,
      scale: 0.55,
    ))
  }),
  caption: legende([Graphe intermédiaire $G_0$ : enchaînement en boucle des $n$ gadgets $H_1, …, H_n$.]),
) <fig-boucle>

#article-only[
  Dans $G_0$, un cycle hamiltonien entrant dans $H_i$ par $s_i$ part vers $g_i$ ou vers $d_i$. S'il suit $(s_i, g_i)$, il ne peut pas enchaîner immédiatement par $(g_i, t_i)$, sinon $d_i$ n'aurait plus que $b_(i, m)$ comme voisin disponible et ne pourrait pas être traversé. Il s'engage donc sur la chaîne vers la droite, et chaque sommet interne n'ayant que deux voisins, le parcours se poursuit de proche en proche jusqu'à $d_i$ puis $t_i$ (codant $x_i = ⊤$). Symétriquement, depuis $(s_i, d_i)$, il parcourt la chaîne de droite à gauche jusqu'à $g_i$ puis $t_i$ (codant $x_i = ⊥$). Le graphe $G_0$ possède ainsi exactement $2^n$ cycles hamiltoniens, en bijection avec les $2^n$ valuations de ${x_1, …, x_n}$.
]

#slides-only[
  #pause
  Chaque $H_i$ est traversé intégralement dans un seul sens ($g_i ⟶ ⋯ ⟶ d_i$ ou $d_i ⟶ ⋯ ⟶ g_i$) : $G_0$ possède exactement *$2^n$ cycles hamiltoniens*, en bijection avec les $2^n$ valuations de ${x_1, …, x_n}$.
]

== Encodage des clauses

#taille-presentation(18pt)[
  Pour obtenir $G_φ$ à partir de $G_0$, on ajoute un sommet $c_j$ par clause $C_j$ ($1 ≤ j ≤ m$). Puis, pour chaque variable $x_i$ apparaissant dans $C_j$ :
  - si $x_i$ figure _positivement_ dans $C_j$, on ajoute les arcs $(a_(i, j), c_j)$ et $(c_j, b_(i, j))$ (détour permis dans le sens gauche vers droite, soit $x_i = ⊤$),
  - si $¬ x_i$ figure dans $C_j$, on ajoute les arcs $(b_(i, j), c_j)$ et $(c_j, a_(i, j))$ (détour permis dans le sens droite vers gauche, soit $x_i = ⊥$).
]

#figure(
  grid(
    columns: (1fr, 1fr),
    column-gutter: 1cm,
    align: center,
    schema(0.92cm, facteur: 1.7, {
      import cetz.draw: content
      let r = 0.34
      let a = (0, 0)
      let b = (2.1, 0)
      let c = (1.05, 1.3)
      bi-arc(a, b, r: r, courbe: 0.2, haut: 0.7pt + c-gris, bas: 0.7pt + c-gris, m-haut: c-gris, m-bas: c-gris)
      arc(a, c, r1: r, r2: r, stroke: 1.1pt + c-bleu, marque: c-bleu)
      arc(c, b, r1: r, r2: r, stroke: 1.1pt + c-bleu, marque: c-bleu)
      arc((-1.1, 0), a, r1: 0, r2: r, stroke: 0.8pt + c-bleu, marque: c-bleu)
      arc(b, (3.2, 0), r1: r, r2: 0, stroke: 0.8pt + c-bleu, marque: c-bleu)
      sommet(a, $a_(i,j)$, r: r)
      sommet(b, $b_(i,j)$, r: r)
      sommet(c, $c_j$, r: r, fill: c-clause, stroke: 0.9pt + c-vert, texte: c-vert)
      content((1.05, -0.72), text(size: 0.85em)[Si $x_i ∈ C_j$ : détour permis quand $x_i = ⊤$])
    }),
    schema(0.92cm, facteur: 1.7, {
      import cetz.draw: content
      let r = 0.34
      let a = (0, 0)
      let b = (2.1, 0)
      let c = (1.05, 1.3)
      bi-arc(a, b, r: r, courbe: 0.2, haut: 0.7pt + c-gris, bas: 0.7pt + c-gris, m-haut: c-gris, m-bas: c-gris)
      arc(b, c, r1: r, r2: r, stroke: 1.1pt + c-rouge, marque: c-rouge)
      arc(c, a, r1: r, r2: r, stroke: 1.1pt + c-rouge, marque: c-rouge)
      arc((3.2, 0), b, r1: 0, r2: r, stroke: 0.8pt + c-rouge, marque: c-rouge)
      arc(a, (-1.1, 0), r1: r, r2: 0, stroke: 0.8pt + c-rouge, marque: c-rouge)
      sommet(a, $a_(i,j)$, r: r)
      sommet(b, $b_(i,j)$, r: r)
      sommet(c, $c_j$, r: r, fill: c-clause, stroke: 0.9pt + c-vert, texte: c-vert)
      content((1.05, -0.72), text(size: 0.85em)[Si $¬ x_i ∈ C_j$ : détour permis quand $x_i = ⊥$])
    }),
  ),
  caption: legende(
    [Connexion du sommet de clause $c_j$ à la paire $(a_(i, j), b_(i, j))$ selon la polarité du littéral.],
  ),
) <fig-clause>

== Exemple complet

#article-only[
  Considérons la formule $φ = underbrace((x_1 ∨ x_2), C_1) ∧ underbrace((¬ x_1 ∨ ¬ x_2), C_2)$, satisfaite par la valuation $x_1 = ⊤$ et $x_2 = ⊥$. Le graphe $G_φ$ complet est dessiné ci-dessous : en trait épais figure le cycle hamiltonien correspondant, qui parcourt $H_1$ de gauche à droite en faisant le détour par $c_1$ (car $x_1 ∈ C_1$), puis $H_2$ de droite à gauche en faisant le détour par $c_2$ (car $¬ x_2 ∈ C_2$).

  #figure(
    dessin-exemple(montrer-cycle: true),
    caption: [Graphe $G_φ$ pour $φ = (x_1 ∨ x_2) ∧ (¬ x_1 ∨ ¬ x_2)$ et cycle hamiltonien associé à $x_1 = ⊤$, $x_2 = ⊥$.],
  ) <fig-exemple>
]

#slides-only[
  #taille-presentation(18pt)[
    Formule $φ = underbrace((x_1 ∨ x_2), C_1) ∧ underbrace((¬ x_1 ∨ ¬ x_2), C_2)$ #only(2)[— valuation $x_1 = ⊤$, $x_2 = ⊥$]
  ]
  #v(0.2em)
  #only(1, dessin-exemple(montrer-cycle: false, facteur: 1.55))
  #only(2, dessin-exemple(montrer-cycle: true, facteur: 1.55))
]

== Correction et complexité de la réduction

Avant de démontrer l'équivalence, un point subtil mérite toute notre attention : qu'est-ce qui empêche un cycle hamiltonien d'entrer dans un sommet de clause $c_j$ depuis un gadget $H_i$ et d'en ressortir vers un _autre_ gadget $H_(i')$ ? C'est précisément le rôle des sommets tampons $z_(i, j)$.

#lemme[Impossibilité de sauter d'une variable à une autre][
  Dans tout cycle hamiltonien de $G_φ$, si le cycle entre dans un sommet $c_j$ depuis une paire $(a_(i, j), b_(i, j))$ de $H_i$ alors il ressort immédiatement de $c_j$ vers l'autre sommet de cette même paire.
] <lem-pas-de-saut>
#solution(cours: true)[
  Traitons le cas où $x_i ∈ C_j$ et où le cycle emprunte $(a_(i, j), c_j)$ (le cas $¬ x_i ∈ C_j$ avec $(b_(i, j), c_j)$ est symétrique). Supposons par l'absurde que le cycle sorte de $c_j$ vers un sommet $w ≠ b_(i, j)$. Posons $z_(i, 0) = g_i$ et $z_(i, m) = d_i$. Le cycle ne peut être entré dans $a_(i, j)$ que par l'un de ses deux voisins sur la chaîne :

  #dessin-blocage()

  - *Cas 1 : entrée depuis $z_(i, j - 1)$* ($z_(i, j - 1) ⟶ a_(i, j) ⟶ c_j$). Les sommets $a_(i, j)$ et $c_j$ sont déjà traversés. Or les seuls voisins de $b_(i, j)$ dans $G_φ$ sont $a_(i, j)$, $c_j$ et $z_(i, j)$. Il ne reste donc qu'un seul voisin disponible pour $b_(i, j)$, ce qui empêche le cycle de le traverser.
  - *Cas 2 : entrée depuis $b_(i, j)$* ($b_(i, j) ⟶ a_(i, j) ⟶ c_j$). Le sommet $a_(i, j)$ est déjà traversé.
    - Si $j ≥ 2$, le sommet tampon $z_(i, j - 1)$ n'a pour voisins que $b_(i, j - 1)$ et $a_(i, j)$ : privé de $a_(i, j)$, il ne lui reste qu'un seul voisin disponible, ce qui est impossible.
    - Si $j = 1$, les seuls arcs entrants dans $g_i$ sont $(s_i, g_i)$ et $(a_(i, 1), g_i)$, et ses seuls arcs sortants sont $(g_i, t_i)$ et $(g_i, a_(i, 1))$. Comme $a_(i, 1)$ est déjà traversé, le cycle doit suivre $s_i ⟶ g_i ⟶ t_i$. Les sommets $s_i$ et $t_i$ sont alors occupés, si bien que $d_i$ n'a plus que $b_(i, m)$ comme voisin disponible, ce qui est encore impossible.
]

#slides-only[
  #slide()
  #dessin-blocage(facteur: 1.55)
  #v(0.5em)
  #pause
]

#taille-presentation(18pt)[
  #remarque[
    Sans les sommets tampons $z_(i, j)$, le cas 2 ne bloquerait plus localement : $a_(i, j)$ serait directement voisin de $b_(i, j - 1)$, qui pourrait malgré tout être traversé en entrant depuis $c_(j - 1)$ (si $x_i ∈ C_(j - 1)$) puis en poursuivant vers $a_(i, j - 1)$. L'ajout d'un tampon de degré $2$ entre deux paires consécutives verrouille localement tout contournement.
  ]
]

#slide()
#theoreme[NP-complétude de CHO][
  Le problème #pb("CHO") est NP-complet.
] <thm-cho>
#slides-only[
  Taille de $G_φ$ :
  - $n(3m + 3) + m$ sommets et au plus $n(6m + 5) + 6m$ arcs, soit $cal(O)(n m)$.
  - La réduction $3#text[-]#pb("SAT") ≤_p #pb("CHO")$ s'effectue en temps polynomial.
]
#solution(cours: true)[
  On sait déjà que $#pb("CHO") ∈ "NP"$. Chaque gadget $H_i$ compte $3m + 3$ sommets ($s_i$, $t_i$, $g_i$, $d_i$, $2m$ sommets de clauses et $m - 1$ tampons) et $6m + 4$ arcs ($6m$ arcs sur la chaîne bidirectionnelle et $4$ arcs de branchement). En comptant les $n$ liaisons $(t_i, s_(i + 1))$ (et $(t_n, s_1)$), les $m$ sommets $c_j$ et au plus $6m$ arcs vers les clauses, $G_φ$ possède $n(3m + 3) + m$ sommets et au plus $n(6m + 5) + 6m$ arcs : il se construit en temps polynomial $cal(O)(n m)$ en la taille de $φ$. Montrons l'équivalence :

  #double-implication[
    Supposons qu'une valuation $ν$ satisfasse $φ$. Pour chaque variable $x_i$, on choisit de parcourir $H_i$ de gauche à droite si $ν(x_i) = ⊤$, et de droite à gauche si $ν(x_i) = ⊥$. Pour chaque clause $C_j$, on sélectionne un de ses littéraux rendu vrai par $ν$, portant sur une variable $x_i$, et l'on remplace dans $H_i$ la traversée directe entre $a_(i, j)$ et $b_(i, j)$ par le détour via $c_j$ (qui est bien orienté dans le sens de parcours de $H_i$). En reliant les gadgets par les arcs $(t_i, s_(i + 1))$ et $(t_n, s_1)$, on obtient un cycle hamiltonien de $G_φ$.
  ][
    Réciproquement, soit $Γ$ un cycle hamiltonien de $G_φ$. Par le @lem-pas-de-saut, chaque sommet $c_j$ est visité par un détour local entre $a_(i, j)$ et $b_(i, j)$ au sein d'un même gadget $H_i$. En remplaçant chaque détour par l'arc direct correspondant entre $a_(i, j)$ et $b_(i, j)$, on obtient un cycle hamiltonien du graphe sans clauses $G_0$. Chaque gadget $H_i$ est donc parcouru intégralement de $s_i$ à $t_i$ dans un unique sens. On définit une valuation $ν$ en posant $ν(x_i) = ⊤$ si $H_i$ est parcouru de gauche à droite et $ν(x_i) = ⊥$ sinon. Pour chaque clause $C_j$, le détour par $c_j$ s'effectue dans le sens de parcours d'un gadget $H_i$, ce qui assure que le littéral correspondant de $C_j$ est vrai sous $ν$. La valuation $ν$ satisfait donc $φ$.
  ]

  On a ainsi $3#text[-]#pb("SAT") ≤_p #pb("CHO")$. Comme $3$-#pb("SAT") est NP-complet, le problème #pb("CHO") est NP-complet.
]

= Passage au cas non orienté

#taille-presentation(18pt)[
  Il reste à supprimer l'orientation des arcs pour obtenir $#pb("CHO") ≤_p #pb("CH")$. L'idée est d'éclater chaque sommet en un petit chemin de trois sommets dont le sommet central, de degré $2$, force une traversée en bloc.

  Soit $G = (S, A)$ un graphe orienté simple. On construit le graphe non orienté $G' = (S', A')$ défini par :
  - $S' = union.big_(u ∈ S) {u_"in", u_"mid", u_"out"}$ (chaque sommet $u$ est remplacé par un triplet),
  - $A' = union.big_(u ∈ S) {{u_"in", u_"mid"}, {u_"mid", u_"out"}} ∪ {{u_"out", v_"in"} mid(|) (u, v) ∈ A}$.
]

#article-only[
  #figure(
    dessin-non-oriente(montrer-cycle: true),
    caption: [Transformation d'un graphe orienté $G$ en un graphe non orienté $G'$ préservant l'existence d'un cycle hamiltonien.],
  ) <fig-non-oriente>
]

#slides-only[
  #slide()
  #only(1, dessin-non-oriente(montrer-cycle: false, facteur: 1.65))
  #only(2, dessin-non-oriente(montrer-cycle: true, facteur: 1.65))
]

#slide()
#theoreme[NP-complétude de CH][
  Le problème #pb("CH") est NP-complet.
] <thm-ch>
#slides-only[
  - $G'$ possède $3 |S|$ sommets et $2 |S| + |A|$ arêtes : construction linéaire $cal(O)(|S| + |A|)$.
  - Les sommets `mid` (degré $2$) imposent de traverser chaque triplet d'un bloc, et les liaisons `out`–`in` propagent un même sens à tout le cycle.
]
#solution(cours: true)[
  On sait déjà que $#pb("CH") ∈ "NP"$. Le graphe $G'$ compte $3 |S|$ sommets et $2 |S| + |A|$ arêtes, et se construit en temps linéaire $cal(O)(|S| + |A|)$. Si $|S| ≤ 1$, ni $G$ ni $G'$ n'admet de cycle hamiltonien. Pour $|S| ≥ 2$, montrons que $G$ admet un cycle hamiltonien orienté si et seulement si $G'$ admet un cycle hamiltonien non orienté :

  #double-implication[
    Si $(u_1, …, u_n)$ est un cycle hamiltonien orienté de $G$ alors
    $
      (u_(1, "in"), u_(1, "mid"), u_(1, "out"), u_(2, "in"), u_(2, "mid"), u_(2, "out"), …, u_(n, "in"), u_(n, "mid"), u_(n, "out"))
    $
    est un cycle hamiltonien non orienté de $G'$ (de longueur $3n ≥ 6$).
  ][
    Réciproquement, soit $Γ'$ un cycle hamiltonien de $G'$. Pour tout sommet $u ∈ S$, le sommet $u_"mid"$ est de degré $2$ dans $G'$, avec pour seuls voisins $u_"in"$ et $u_"out"$. Le cycle $Γ'$ doit donc traverser chaque triplet d'un seul bloc, soit dans le sens `in – mid – out`, soit dans le sens `out – mid – in`. Comme les arêtes reliant deux triplets distincts connectent exclusivement un sommet `out` à un sommet `in`, le sens de traversée d'un triplet impose le même sens au triplet suivant, et de proche en proche à tout le cycle. En parcourant le cycle non orienté $Γ'$ dans le sens où les triplets sont lus `in – mid – out`, chaque arête de liaison ${u_"out", v_"in"}$ correspond à un arc $(u, v) ∈ A$ : la suite des sommets $u$ ainsi rencontrés forme un cycle hamiltonien orienté de $G$.
  ]

  On a donc $#pb("CHO") ≤_p #pb("CH")$. Par le @thm-cho, le problème #pb("CH") est NP-complet.
]

= Deux applications classiques

La NP-complétude de #pb("CH") entraîne rapidement celle du _problème du voyageur de commerce_ (PVC, ou _TSP_) et celle du _chemin hamiltonien_ non orienté.

#taille-presentation(17pt)[
  #colonnes-cours(
    empiler-presentation: false,
    column-gutter: 1em,
    align: left + top,
    [
      #probleme(pause: false)[PVC][
        - Instance : un graphe complet non orienté $K = (S, A)$ muni de poids $w : A ⟶ NN$, et un seuil $k ∈ NN$.
        - Question : $K$ admet-il un cycle hamiltonien de poids total au plus $k$ ?
      ] <pb-pvc>
    ],
    [
      #probleme(pause: false)[CHEMIN-HAM][
        - Instance : un graphe non orienté $G = (S, A)$.
        - Question : $G$ admet-il un chemin élémentaire passant une et une seule fois par chaque sommet de $S$ ?
      ] <pb-chemin-ham>
    ],
  )
]

#pause
#corollaire[
  Les problèmes @pb-pvc et @pb-chemin-ham sont NP-complets.
]
#solution(cours: true)[
  L'appartenance à NP est immédiate pour les deux problèmes : un cycle (resp. un chemin) hamiltonien sert de certificat polynomial, vérifiable en temps polynomial (y compris la somme des poids pour @pb-pvc).

  - *Réduction $#pb("CH") ≤_p #[@pb-pvc]$* : à $G = (S, A)$, on associe le graphe complet $K$ sur $S$ muni des poids $w(e) = 1$ si $e ∈ A$ et $w(e) = 2$ si $e ∉ A$, avec le seuil $k = |S|$ (construction en $cal(O)(|S|^2)$). Un cycle hamiltonien de $K$ comporte $|S|$ arêtes de poids au moins $1$ : son poids total vaut au plus $|S|$ si et seulement si toutes ses arêtes sont de poids $1$, donc s'il s'agit d'un cycle hamiltonien de $G$. (Les poids $1$ et $2$ vérifient même l'inégalité triangulaire : @pb-pvc reste NP-complet dans le cas métrique.)
  - *Réduction $#pb("CH") ≤_p #[@pb-chemin-ham]$* : si $|S| ≤ 2$, on renvoie deux sommets isolés (instance négative). Sinon ($|S| ≥ 3$), on fixe $s ∈ S$, on le duplique en $s'$ de même voisinage et l'on accroche deux feuilles $u$ (à $s$) et $v$ (à $s'$) :
    $ S' = S ∪ {s', u, v}, quad A' = A ∪ {{s', w} mid(|) {s, w} ∈ A} ∪ {{u, s}, {s', v}}. $
    Si $(s_1, …, s_n)$ est un cycle hamiltonien de $G$ avec $s_1 = s$ alors $(u, s, s_2, …, s_n, s', v)$ est un chemin hamiltonien de $G'$. Réciproquement, dans tout chemin hamiltonien de $G'$, les feuilles $u$ et $v$ sont nécessairement les deux extrémités : le chemin s'écrit $(u, s, s_2, …, s_n, s', v)$ (ou son inverse) et, comme $n ≥ 3$ et ${s_n, s} ∈ A$, $(s, s_2, …, s_n)$ est un cycle hamiltonien de $G$.

  #align(center, grid(
    columns: (1fr, 1fr),
    column-gutter: 0.8cm,
    schema(0.74cm, {
      import cetz.draw: content
      let r = 0.28
      let pts(dx) = ((dx, 0.95), (dx + 1.8, 0.95), (dx + 1.8, -0.65), (dx, -0.65))
      let g = pts(0)
      let k = pts(4.5)

      for (i, j) in ((0, 1), (1, 2), (2, 3), (3, 0), (0, 2)) {
        arc(
          g.at(i),
          g.at(j),
          r1: r,
          r2: r,
          stroke: if (i, j) == (0, 2) { 0.7pt + c-gris } else { 1.25pt + c-bleu },
          fleche: false,
        )
      }
      for (i, n) in ($a$, $b$, $c$, $d$).enumerate() { sommet(g.at(i), n, r: r, taille: 0.75em) }
      content((0.9, -1.25), text(size: 0.80em)[$G$])

      arc((2.45, 0.15), (3.85, 0.15), r1: 0, r2: 0, stroke: 0.9pt + black, marque: black)

      for (i, j) in ((0, 1), (1, 2), (2, 3), (3, 0), (0, 2)) {
        arc(
          k.at(i),
          k.at(j),
          r1: r,
          r2: r,
          stroke: if (i, j) == (0, 2) { 0.7pt + c-gris } else { 1.25pt + c-bleu },
          fleche: false,
        )
      }
      arc(k.at(1), k.at(3), r1: r, r2: r, stroke: (paint: c-rouge, thickness: 0.8pt, dash: "dashed"), fleche: false)
      content((5.4, 1.22), text(size: 0.70em, fill: c-bleu)[$1$])
      content((6.56, 0.15), text(size: 0.70em, fill: c-bleu)[$1$])
      content((5.4, -0.92), text(size: 0.70em, fill: c-bleu)[$1$])
      content((4.24, 0.15), text(size: 0.70em, fill: c-bleu)[$1$])
      content((4.90, 0.58), box(fill: white, inset: 1pt, text(size: 0.70em, fill: c-gris)[$1$]))
      content((5.90, 0.58), box(fill: white, inset: 1pt, text(size: 0.70em, fill: c-rouge)[$2$]))
      for (i, n) in ($a$, $b$, $c$, $d$).enumerate() { sommet(k.at(i), n, r: r, taille: 0.75em) }
      content((5.4, -1.25), text(size: 0.80em)[$K$ ($k = 4$, #pb("PVC"))])
    }),
    schema(0.74cm, {
      import cetz.draw: content
      let r = 0.28
      let u = (0, 0.90)
      let s = (1.35, 0.90)
      let b = (3.0, 0.90)
      let c = (3.0, -0.60)
      let sp = (1.35, -0.60)
      let v = (0, -0.60)

      arc(u, s, r1: r, r2: r, stroke: 1.25pt + c-bleu, fleche: false)
      arc(s, b, r1: r, r2: r, stroke: 1.25pt + c-bleu, fleche: false)
      arc(b, c, r1: r, r2: r, stroke: 1.25pt + c-bleu, fleche: false)
      arc(c, sp, r1: r, r2: r, stroke: 1.25pt + c-bleu, fleche: false)
      arc(sp, v, r1: r, r2: r, stroke: 1.25pt + c-bleu, fleche: false)
      arc(s, c, r1: r, r2: r, stroke: 0.7pt + c-gris, fleche: false)
      arc(sp, b, r1: r, r2: r, stroke: 0.7pt + c-gris, fleche: false)

      sommet(u, $u$, r: r, taille: 0.75em, fill: c-tampon, stroke: 0.8pt + c-tampon-bord, texte: c-tampon-bord)
      sommet(s, $s$, r: r, taille: 0.75em)
      sommet(b, $b$, r: r, taille: 0.75em)
      sommet(c, $c$, r: r, taille: 0.75em)
      sommet(sp, $s'$, r: r, taille: 0.75em, fill: c-clause, stroke: 0.8pt + c-vert, texte: c-vert)
      sommet(v, $v$, r: r, taille: 0.75em, fill: c-tampon, stroke: 0.8pt + c-tampon-bord, texte: c-tampon-bord)
      content((1.5, -1.25), text(size: 0.80em)[$G'$ pour un triangle $(s, b, c)$ (#pb("CHEMIN-HAM"))])
    }),
  ))
]

#slide()
#taille-presentation(18pt)[
  #remarque[Centrale-Supélec MPI 2023][
    La partie I du #link("https://www.concours-centrale-supelec.fr/sites/default/files/documents/I012.pdf")[sujet Centrale-Supélec MPI 2023] propose une autre réduction de $3$-#pb("SAT") vers #pb("CH") et @pb-pvc, en passant par le chemin hamiltonien orienté à extrémités fixées et un gadget de clause à $6$ sommets (de taille linéaire en celle de la formule). Elle prolonge ensuite la réduction vers @pb-pvc pour montrer qu'il n'existe pas d'approximation de facteur $1 + ε$ (si $"P" ≠ "NP"$) sans inégalité triangulaire, puis étudie dans le cas métrique l'_algorithme de Christofides_ ($3 / 2$-approximation reposant sur un arbre couvrant minimal, un couplage parfait minimal et un cycle eulérien).
  ]
]
