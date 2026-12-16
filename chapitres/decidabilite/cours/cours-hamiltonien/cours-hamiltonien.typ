#import "/load.typ": (
  article-only, cetz, colonnes-cours, cours-et-presentation, double-implication, est-presentation, only, pause, pb,
  saut-page-cours, slide, slides-only, solution, taille-presentation, theoremes, uncover,
)
#import theoremes: corollaire, definition, exercice, lemme, probleme, proposition, theoreme

#show: cours-et-presentation.with(titre: "Complexité : graphes hamiltoniens (bonus)", niveau: "MPI")

// Palette douce et helpers graphiques CeTZ à mise à l'échelle homothétique (cours / diapositives).
#let c-bleu = rgb("#1d4ed8")
#let c-rouge = rgb("#b91c1c")
#let c-vert = rgb("#15803d")
#let c-sep = rgb("#fef3c7")
#let c-sep-bord = rgb("#b45309")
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

  // Chaîne H1 : g1 -> v11 -> c1 -> f11 -> z11 -> v12 -> f12 -> d1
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
  let noms1 = ($g_1$, $v_(1,1)$, $f_(1,1)$, $z_(1,1)$, $v_(1,2)$, $f_(1,2)$, $d_1$)
  let noms2 = ($g_2$, $v_(2,1)$, $f_(2,1)$, $z_(2,1)$, $v_(2,2)$, $f_(2,2)$, $d_2$)
  for k in range(7) {
    if k == 3 {
      sommet(
        p1.at(k),
        noms1.at(k),
        r: r,
        taille: 0.70em,
        fill: c-sep,
        stroke: 0.8pt + c-sep-bord,
        texte: c-sep-bord,
      )
      sommet(
        p2.at(k),
        noms2.at(k),
        r: r,
        taille: 0.70em,
        fill: c-sep,
        stroke: 0.8pt + c-sep-bord,
        texte: c-sep-bord,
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
    sommet(z0, $z_(i,j-1)$, r: r, taille: 0.65em, fill: c-sep, stroke: 0.8pt + c-sep-bord, texte: c-sep-bord)
    sommet(a, $v_(i,j)$, r: r, taille: 0.75em)
    sommet(b, $f_(i,j)$, r: r, taille: 0.75em, fill: rgb("#fee2e2"), stroke: 1pt + c-rouge, texte: c-rouge)
    sommet(z1, $z_(i,j)$, r: r, taille: 0.75em, fill: c-sep, stroke: 0.8pt + c-sep-bord, texte: c-sep-bord)
    sommet(c, $c_j$, r: r, taille: 0.80em, fill: c-clause, stroke: 0.8pt + c-vert, texte: c-vert)
    content((4.55, 1.65), text(size: 0.85em, fill: c-bleu)[$w$])
    content((2.475, -0.82), text(size: 0.85em)[*Cas 1* : $f_(i, j)$ est piégé (un seul voisin libre)])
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
    sommet(bm, $f_(i,j-1)$, r: r, taille: 0.65em)
    sommet(z0, $z_(i,j-1)$, r: r, taille: 0.65em, fill: rgb("#fee2e2"), stroke: 1pt + c-rouge, texte: c-rouge)
    sommet(a, $v_(i,j)$, r: r, taille: 0.75em)
    sommet(b, $f_(i,j)$, r: r, taille: 0.75em)
    sommet(c, $c_j$, r: r, taille: 0.80em, fill: c-clause, stroke: 0.8pt + c-vert, texte: c-vert)
    content((5.95, 1.65), text(size: 0.85em, fill: c-rouge)[$w$])
    content((2.6, -0.82), text(size: 0.85em)[*Cas 2* : le séparateur $z_(i, j - 1)$ est piégé])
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
      fill: c-sep,
      stroke: 0.8pt + c-sep-bord,
      texte: c-sep-bord,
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

  content((8.75, -3.15), text(size: 0.85em)[Graphe non orienté $G'$])
})


= Cycle eulérien et cycle hamiltonien

#taille-presentation(18pt)[
  #definition[Graphe eulérien, graphe hamiltonien][
    Un cycle est _eulérien_ (resp. _hamiltonien_) s'il passe exactement une fois par chaque arête (resp. chaque sommet) du graphe.\
    Un graphe est dit _eulérien_ (resp. _hamiltonien_) s'il admet un cycle eulérien (resp. hamiltonien).
  ]

  Les problèmes de décision associés ont des énoncés très proches, mais des complexités très différentes :

  #colonnes-cours(
    empiler-presentation: false,
    column-gutter: 1em,
    align: left + top,
    [
      #probleme(pause: false)[CE / CEO][
        - Instance : graphe non orienté / orienté $G = (S, A)$.
        - Question : $G$ est-il eulérien ?
      ]
    ],
    [
      #probleme(pause: false)[CH / CHO][
        - Instance : graphe non orienté / orienté $G = (S, A)$.
        - Question : $G$ est-il hamiltonien ?
      ]
    ],
  )

  #pause
  #exercice[Graphe eulérien][
    + Y a-t-il une implication entre graphe eulérien et graphe hamiltonien ?
    + Donner et démontrer une caractérisation simple des graphes eulériens et en déduire #pb("CE") $∈$ P.
    + Adapter cette caractérisation aux graphes orientés pour montrer #pb("CEO") $∈$ P.
  ][
    + Non, aucune des deux implications n'est vraie (même constat en orienté) :

      #align(center, grid(
        columns: (auto, auto),
        column-gutter: 2.2cm,
        schema(0.68cm, {
          import cetz.draw: content
          let r = 0.24
          let pts = ((0, 1.4), (1.6, 1.4), (1.6, 0), (0, 0))
          for (i, j) in ((0, 2), (1, 3)) {
            arc(pts.at(i), pts.at(j), r1: r, r2: r, stroke: 0.75pt + c-gris, fleche: false)
          }
          for (i, j) in ((0, 1), (1, 2), (2, 3), (3, 0)) {
            arc(pts.at(i), pts.at(j), r1: r, r2: r, stroke: 1.35pt + c-bleu, fleche: false)
          }
          for p in pts { sommet(p, [], r: r) }
          content((0.8, -0.75), text(size: 0.85em)[Hamiltonien, non eulérien \ (sommets de degré $3$, impair)])
        }),
        schema(0.68cm, {
          import cetz.draw: content
          let r = 0.24
          let c = (1.6, 0.7)
          let g1 = (0, 1.4)
          let g2 = (0, 0)
          let d1 = (3.2, 1.4)
          let d2 = (3.2, 0)
          for (a, b) in ((g1, c), (c, g2), (g2, g1), (d1, c), (c, d2), (d2, d1)) {
            arc(a, b, r1: r, r2: r, stroke: 1.15pt + c-vert, fleche: false)
          }
          for p in (g1, g2, d1, d2) { sommet(p, [], r: r) }
          sommet(c, $c$, r: r, taille: 0.75em, fill: rgb("#fee2e2"), stroke: 0.9pt + c-rouge, texte: c-rouge)
          content((1.6, -0.75), text(size: 0.85em)[Eulérien, non hamiltonien \ (tout cycle repasse par $c$)])
        }),
      ))
    + Un graphe non orienté $G = (S, A)$ est eulérien (avec le cycle vide si $A = ∅$) si et seulement si tout sommet est de degré pair et tous les sommets de degré non nul sont dans une même composante connexe.

      #double-implication[
        Dans un cycle eulérien $C$, chaque passage par $v ∈ S$ emprunte $2$ arêtes incidentes distinctes, donc $d(v)$ est pair. Tout sommet de degré non nul est extrémité d'au moins une arête de $C$, donc visité par $C$.
      ][
        Récurrence forte sur $m = |A|$ (cycle vide pour $m = 0$). Pour $m ≥ 1$, une promenade maximale sans répétition d'arête depuis un sommet $v_0$ de degré non nul ne peut s'arrêter qu'en $v_0$ par parité des degrés, formant un cycle $C$. Dans $G' = (S, A ∖ A_C)$, les degrés restent pairs et chaque composante $G_i$ contenant au moins une arête a $< m$ arêtes, donc admet un cycle eulérien $C_i$ par hypothèse de récurrence. Par connexité dans $G$, chaque $G_i$ partage un sommet $s_i$ avec $C$ : insérer chaque $C_i$ dans $C$ lors d'un passage par $s_i$ produit un cycle eulérien de $G$.

        #v(-0.1em)
        #align(center, schema(0.65cm, {
          import cetz.draw: content
          let r = 0.28
          let v0 = (-1.6, 0.7)
          let s1 = (0, 1.35)
          let s2 = (1.6, 0.7)
          let v3 = (0, 0.05)
          let a1 = (-0.8, 2.55)
          let a2 = (0.8, 2.55)
          let b1 = (3.0, 1.35)
          let b2 = (3.0, 0.05)

          for (p, q) in ((v0, s1), (s1, s2), (s2, v3), (v3, v0)) {
            arc(p, q, r1: r, r2: r, stroke: 1.25pt + c-bleu, fleche: false)
          }
          for (p, q) in ((s1, a1), (a1, a2), (a2, s1)) {
            arc(p, q, r1: r, r2: r, stroke: 1.15pt + c-vert, fleche: false)
          }
          for (p, q) in ((s2, b1), (b1, b2), (b2, s2)) {
            arc(p, q, r1: r, r2: r, stroke: 1.15pt + c-rouge, fleche: false)
          }
          sommet(v0, $v_0$, r: r, taille: 0.72em)
          sommet(v3, [], r: 0.22)
          sommet(a1, [], r: 0.22)
          sommet(a2, [], r: 0.22)
          sommet(b1, [], r: 0.22)
          sommet(b2, [], r: 0.22)
          sommet(s1, $s_1$, r: r, taille: 0.72em, fill: c-clause, stroke: 0.9pt + c-vert, texte: c-vert)
          sommet(s2, $s_2$, r: r, taille: 0.72em, fill: rgb("#fee2e2"), stroke: 0.9pt + c-rouge, texte: c-rouge)
          content((0, 0.7), text(size: 0.85em, fill: c-bleu)[$C$])
          content((0, 2.08), text(size: 0.85em, fill: c-vert)[$C_1$])
          content((2.48, 0.7), text(size: 0.85em, fill: c-rouge)[$C_2$])
        }))
      ]

      En listes d'adjacence, tester la parité des degrés puis effectuer un parcours depuis un sommet de degré non nul coûte $cal(O)(|S| + |A|)$, donc $#pb("CE") ∈ "P"$.
    + Un graphe orienté $G = (S, A)$ est eulérien si et seulement si tout sommet $v ∈ S$ vérifie $d^+(v) = d^-(v)$ (degrés sortant et entrant égaux) et tous les sommets de degré non nul appartiennent à une même composante connexe du graphe non orienté sous-jacent (ou, de façon équivalente ici, à une même composante fortement connexe). La preuve s'adapte directement : à chaque passage par $v$, un cycle eulérien emprunte un arc entrant et un arc sortant, et dans la réciproque, la promenade orientée ne peut s'arrêter qu'en $v_0$ car en tout sommet $w ≠ v_0$ il reste au moins un arc sortant libre puisque $d^+(w) = d^-(w)$. On teste ces deux conditions (égalité des degrés puis parcours sur le graphe non orienté sous-jacent, ou composantes fortement connexes) en temps $cal(O)(|S| + |A|)$ en listes d'adjacence, d'où $#pb("CEO") ∈ "P"$.
  ]
]

#slides-only[== Plan de la démonstration]

On veut montrer que les problèmes #pb("CHO") et #pb("CH") sont NP-complets par réduction depuis 3#text[-]#pb("SAT") :

$ 3#text[-]#pb("SAT") quad ≤_p quad #pb("CHO") quad ≤_p quad #pb("CH") $
#v(-0.25cm)

#pause
#theoreme[
  Les problèmes #pb("CHO") et #pb("CH") appartiennent à NP.
]
#solution(cours: false)[
  Soit $G = (S, A)$ un graphe à $n = |S|$ sommets. On choisit pour certificat une suite $c = (u_1, …, u_n)$ de $n$ sommets. La taille de $c$ est $cal(O)(n log n)$, donc polynomiale en la taille de $G$. Le vérificateur teste en temps polynomial que $n ≥ 2$ (ou $n ≥ 3$ dans le cas non orienté), que les $n$ sommets de $c$ appartiennent à $S$ et sont deux à deux distincts, et que pour tout $1 ≤ k ≤ n$, l'arc $(u_k, u_(k + 1))$ (ou l'arête ${u_k, u_(k + 1)}$) appartient à $A$, avec la convention $u_(n + 1) = u_1$. Un tel certificat existe si et seulement si $G$ est hamiltonien.
]

= Réduction de $3$-SAT vers CHO

Soit $φ = C_1 ∧ ⋯ ∧ C_p ∈ 3$-SAT portant sur $n$ variables $V = {x_1, …, x_n}$. #pause\
Quitte à les retirer, on suppose qu'aucune clause ne contient simultanément une variable $x_i$ et sa négation $¬ x_i$. #pause\
On va construire un graphe orienté $G_φ$ qui est hamiltonien si et seulement si $φ$ est satisfiable.

== Encodage des valuations

#taille-presentation(19pt)[
  Pour chaque variable $x_i$, on construit un sous-graphe $H_i$ (un _gadget_), composé de :
  - un sommet d'entrée $s_i$ et un sommet de sortie $t_i$,
  - un chemin dans les deux sens reliant $g_i$ à $d_i$ :
  $ g_i ⇄ v_(i, 1) ⇄ f_(i, 1) ⇄ z_(i, 1) ⇄ v_(i, 2) ⇄ f_(i, 2) ⇄ ⋯ ⇄ z_(i, p - 1) ⇄ v_(i, p) ⇄ f_(i, p) ⇄ d_i, $
  - quatre arcs de branchement : $(s_i, g_i)$, $(s_i, d_i)$, $(g_i, t_i)$ et $(d_i, t_i)$.#pause

  Chaque clause $C_j$ dispose sur cette chaîne de sa propre paire $(v_(i, j), f_(i, j))$. Entre deux paires consécutives $(v_(i, j), f_(i, j))$ et $(v_(i, j + 1), f_(i, j + 1))$, on intercale un _sommet séparateur_ $z_(i, j)$ dont le rôle sera d'empêcher tout « saut » illégal d'une variable à une autre.
]

#slide()
#colonnes-cours(
  empiler-presentation: false,
  columns: (1.75fr, 1fr),
  column-gutter: 0.6cm,
  align: center + horizon,
  [
    #figure(
      schema(0.8cm, facteur: 1.8, {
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
        arc(s, pts.first(), r1: r, r2: r, courbe: -0.5, stroke: 0.9pt + c-bleu, marque: c-bleu)
        arc(pts.last(), t, r1: r, r2: r, courbe: 0.5, stroke: 0.9pt + c-bleu, marque: c-bleu)
        arc(s, pts.last(), r1: r, r2: r, courbe: 0.5, stroke: 0.9pt + c-rouge, marque: c-rouge)
        arc(pts.first(), t, r1: r, r2: r, courbe: -0.5, stroke: 0.9pt + c-rouge, marque: c-rouge)

        let noms = ($g_i$, $v_(i,1)$, $f_(i,1)$, $z_(i,1)$, $v_(i,2)$, $f_(i,2)$, $d_i$)
        for (k, p) in pts.enumerate() {
          if k == 3 {
            sommet(p, noms.at(k), r: r, fill: c-sep, stroke: 0.9pt + c-sep-bord, texte: c-sep-bord)
          } else {
            sommet(p, noms.at(k), r: r)
          }
        }
        sommet(s, $s_i$, r: r)
        sommet(t, $t_i$, r: r)

        content((4.05, 1.85), text(size: 0.82em, [
          #text(fill: c-bleu)[$⟶$ gauche vers droite ($x_i = ⊤$)] #h(1.2em) #text(
            fill: c-rouge,
          )[$⟵$ droite vers gauche ($x_i = ⊥$)] \
        ]))
      }),
      caption: [Gadget $H_i$ associé à $x_i$ ($p = 2$ clauses).],
    ) <fig-gadget>
  ],
  [
    #uncover("2-")[#figure(
      schema(0.8cm, facteur: 1.55, {
        import cetz.draw: bezier, content
        let r = 0.27
        let ys = (2.45, 0.65, -2.05)
        let noms = ($H_1$, $H_2$, $H_n$)
        for (idx, cy) in ys.enumerate() {
          let s = (0, cy + 0.52)
          let t = (0, cy - 0.52)
          let g = (-0.95, cy)
          let d = (0.95, cy)
          arc(s, g, r1: r, r2: 0.16, stroke: 0.8pt + c-bleu, marque: c-bleu)
          arc(d, t, r1: 0.16, r2: r, stroke: 0.8pt + c-bleu, marque: c-bleu)
          arc(s, d, r1: r, r2: 0.16, stroke: 0.8pt + c-rouge, marque: c-rouge)
          arc(g, t, r1: 0.16, r2: r, stroke: 0.8pt + c-rouge, marque: c-rouge)
          arc(
            (-0.78, cy + 0.08),
            (0.78, cy + 0.08),
            r1: 0,
            r2: 0,
            stroke: (paint: c-bleu, thickness: 0.8pt, dash: "dashed"),
            marque: c-bleu,
          )
          arc(
            (0.78, cy - 0.08),
            (-0.78, cy - 0.08),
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
          content((1.3, cy), anchor: "west", text(size: 0.85em, noms.at(idx)))
        }
        // Liaisons descendantes t_1 -> s_2 -> ... -> s_n
        arc((0, 1.93), (0, 1.17), r1: r, r2: r, stroke: 0.75pt + black, marque: black)
        arc((0, 0.13), (0, -0.35), r1: r, r2: 0, stroke: 0.75pt + black, marque: black)
        content((0, -0.68), $⋮$)
        arc((0, -1.03), (0, -1.53), r1: 0, r2: r, stroke: 0.75pt + black, marque: black)
        // Arc de retour t_n -> s_1 par la gauche
        bezier((-0.27, -2.57), (-1.70, 0.2), (-1.70, -2.57), (-1.70, -1.2), stroke: 0.75pt + black)
        bezier((-1.70, 0.2), (-0.27, 2.97), (-1.70, 1.6), (-1.70, 2.97), stroke: 0.75pt + black, mark: (
          end: "stealth",
          fill: black,
          scale: 0.55,
        ))
      }),
      caption: [Assemblage des $n$ gadgets en $G_0$.],
    ) <fig-boucle>]
  ],
)

#article-only[
  Un cycle hamiltonien de $G_0$ doit passer par $H_i$ de gauche à droite (encodant $x_i = ⊤$) ou de droite à gauche (encodant $x_i = ⊥$). Le graphe $G_0$ possède ainsi exactement $2^n$ cycles hamiltoniens, en bijection avec les valuations de $V$.
]

#slides-only[
  #pause
  Chaque $H_i$ est traversé intégralement dans un seul sens ($g_i ⟶ ⋯ ⟶ d_i$ ou $d_i ⟶ ⋯ ⟶ g_i$) : $G_0$ possède exactement $2^n$ cycles hamiltoniens, en bijection avec les $2^n$ valuations de $V$.
]

#saut-page-cours()
== Encodage des clauses

#taille-presentation(18pt)[
  Pour obtenir $G_φ$ à partir de $G_0$, on ajoute un sommet $c_j$ par clause $C_j$ et, pour chaque variable $x_i$ :
  - si $x_i$ apparaît dans $C_j$, on ajoute les arcs $(v_(i, j), c_j)$ et $(c_j, f_(i, j))$,
  - si $¬ x_i$ apparaît dans $C_j$, on ajoute les arcs $(f_(i, j), c_j)$ et $(c_j, v_(i, j))$.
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
      sommet(a, $v_(i,j)$, r: r)
      sommet(b, $f_(i,j)$, r: r)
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
      sommet(a, $v_(i,j)$, r: r)
      sommet(b, $f_(i,j)$, r: r)
      sommet(c, $c_j$, r: r, fill: c-clause, stroke: 0.9pt + c-vert, texte: c-vert)
      content((1.05, -0.72), text(size: 0.85em)[Si $¬ x_i ∈ C_j$ : détour permis quand $x_i = ⊥$])
    }),
  ),
  caption: none,
) <fig-clause>

== Exemple complet

#article-only[
  // Considérons la formule $φ = underbrace((x_1 ∨ x_2), C_1) ∧ underbrace((¬ x_1 ∨ ¬ x_2), C_2)$, satisfaite par la valuation $x_1 = ⊤$ et $x_2 = ⊥$. Le graphe $G_φ$ complet est dessiné ci-dessous : en trait épais figure le cycle hamiltonien correspondant, qui parcourt $H_1$ de gauche à droite en faisant le détour par $c_1$ (car $x_1 ∈ C_1$), puis $H_2$ de droite à gauche en faisant le détour par $c_2$ (car $¬ x_2 ∈ C_2$).

  #figure(
    dessin-exemple(montrer-cycle: true),
    caption: [Graphe $G_φ$ pour $φ = (x_1 ∨ x_2) ∧ (¬ x_1 ∨ ¬ x_2)$ et cycle hamiltonien associé à $x_1 = ⊤$, $x_2 = ⊥$.],
  ) <fig-exemple>
]

#slides-only[
  #taille-presentation(18pt)[
    Formule $φ = underbrace((x_1 ∨ x_2), C_1) ∧ underbrace((¬ x_1 ∨ ¬ x_2), C_2)$ #only(2)[et cycle hamiltonien associé à $x_1 = ⊤$, $x_2 = ⊥$]
  ]
  #v(0.2em)
  #only(1, dessin-exemple(montrer-cycle: false, facteur: 1.55))
  #only(2, dessin-exemple(montrer-cycle: true, facteur: 1.55))
]

== Correction et complexité de la réduction

Les sommets séparateurs $z_(i, j)$ servent à empêcher un cycle hamiltonien d'entrer dans un sommet de clause $c_j$ depuis un gadget $H_i$ et d'en ressortir vers un autre gadget $H_(i')$ (un chemin comme $v_(1, 1) ⟶ c_1 ⟶ f_(2, 1)$ sur le graphe précédent) :

#lemme[Impossibilité de sauter d'une variable à une autre][
  Un cycle hamiltonien de $G_φ$ qui entre dans un sommet $c_j$ depuis une paire $(v_(i, j), f_(i, j))$ de $H_i$ doit ressortir immédiatement de $c_j$ vers l'autre sommet de cette même paire.
] <lem-pas-de-saut>
#solution(cours: false)[
  Traitons le cas où $x_i ∈ C_j$ et où le cycle emprunte $(v_(i, j), c_j)$ (le cas $¬ x_i ∈ C_j$ avec $(f_(i, j), c_j)$ est symétrique). Supposons par l'absurde que le cycle sorte de $c_j$ vers un sommet $w ≠ f_(i, j)$. Posons $z_(i, 0) = g_i$ et $z_(i, p) = d_i$. Le cycle ne peut être entré dans $v_(i, j)$ que par l'un de ses deux voisins sur la chaîne :

  #dessin-blocage()

  - *Cas 1 : entrée depuis $z_(i, j - 1)$* ($z_(i, j - 1) ⟶ v_(i, j) ⟶ c_j$). Les sommets $v_(i, j)$ et $c_j$ sont déjà traversés. Or les seuls voisins de $f_(i, j)$ dans $G_φ$ sont $v_(i, j)$, $c_j$ et $z_(i, j)$. Il ne reste donc qu'un seul voisin disponible pour $f_(i, j)$, ce qui empêche le cycle de le traverser.
  - *Cas 2 : entrée depuis $f_(i, j)$* ($f_(i, j) ⟶ v_(i, j) ⟶ c_j$). Le sommet $v_(i, j)$ est déjà traversé.
    - Si $j ≥ 2$, le sommet séparateur $z_(i, j - 1)$ n'a pour voisins que $f_(i, j - 1)$ et $v_(i, j)$ : privé de $v_(i, j)$, il ne lui reste qu'un seul voisin disponible, ce qui est impossible.
    - Si $j = 1$, les seuls arcs entrants dans $g_i$ sont $(s_i, g_i)$ et $(v_(i, 1), g_i)$, et ses seuls arcs sortants sont $(g_i, t_i)$ et $(g_i, v_(i, 1))$. Comme $v_(i, 1)$ est déjà traversé, le cycle doit suivre $s_i ⟶ g_i ⟶ t_i$. Les sommets $s_i$ et $t_i$ sont alors occupés, si bien que $d_i$ n'a plus que $f_(i, p)$ comme voisin disponible, ce qui est encore impossible.
]

#slides-only[
  #pause
  #v(0.3em)
  #dessin-blocage(facteur: 1.35)
]

// #taille-presentation(18pt)[
//   #underline[Remarque] : sans les sommets séparateurs $z_(i, j)$, le cas 2 ne bloquerait plus localement : $v_(i, j)$ serait directement voisin de $f_(i, j - 1)$, qui pourrait malgré tout être traversé en entrant depuis $c_(j - 1)$ (si $x_i ∈ C_(j - 1)$) puis en poursuivant vers $v_(i, j - 1)$. L'ajout d'un séparateur de degré $2$ entre deux paires consécutives verrouille localement tout contournement.
// ]

#slide()
#theoreme[NP-complétude de CHO][
  Le problème #pb("CHO") est NP-complet.
] <thm-cho>
#slides-only[
  Taille de $G_φ$ :
  - $n(3p + 3) + p$ sommets et au plus $n(6p + 5) + 6p$ arcs, soit $cal(O)(n p)$.
  - La réduction $3#text[-]#pb("SAT") ≤_p #pb("CHO")$ s'effectue en temps polynomial.
]
#solution(cours: false)[
  On sait déjà que $#pb("CHO") ∈ "NP"$. Chaque gadget $H_i$ compte $3p + 3$ sommets ($s_i$, $t_i$, $g_i$, $d_i$, $2p$ sommets de clauses et $p - 1$ séparateurs) et $6p + 4$ arcs ($6p$ arcs sur la chaîne bidirectionnelle et $4$ arcs de branchement). En comptant les $n$ liaisons $(t_i, s_(i + 1))$ (et $(t_n, s_1)$), les $p$ sommets $c_j$ et au plus $6p$ arcs vers les clauses, $G_φ$ possède $n(3p + 3) + p$ sommets et au plus $n(6p + 5) + 6p$ arcs : il se construit en temps polynomial $cal(O)(n p)$ en la taille de $φ$. Montrons l'équivalence :

  #double-implication[
    Supposons qu'une valuation $ν$ satisfasse $φ$. Pour chaque variable $x_i$, on choisit de parcourir $H_i$ de gauche à droite si $ν(x_i) = ⊤$, et de droite à gauche si $ν(x_i) = ⊥$. Pour chaque clause $C_j$, on sélectionne un de ses littéraux rendu vrai par $ν$, portant sur une variable $x_i$, et l'on remplace dans $H_i$ la traversée directe entre $v_(i, j)$ et $f_(i, j)$ par le détour via $c_j$ (qui est bien orienté dans le sens de parcours de $H_i$). En reliant les gadgets par les arcs $(t_i, s_(i + 1))$ et $(t_n, s_1)$, on obtient un cycle hamiltonien de $G_φ$.
  ][
    Réciproquement, soit $Γ$ un cycle hamiltonien de $G_φ$. Par le @lem-pas-de-saut, chaque sommet $c_j$ est visité par un détour local entre $v_(i, j)$ et $f_(i, j)$ au sein d'un même gadget $H_i$. En remplaçant chaque détour par l'arc direct correspondant entre $v_(i, j)$ et $f_(i, j)$, on obtient un cycle hamiltonien du graphe sans clauses $G_0$. Chaque gadget $H_i$ est donc parcouru intégralement de $s_i$ à $t_i$ dans un unique sens. On définit une valuation $ν$ en posant $ν(x_i) = ⊤$ si $H_i$ est parcouru de gauche à droite et $ν(x_i) = ⊥$ sinon. Pour chaque clause $C_j$, le détour par $c_j$ s'effectue dans le sens de parcours d'un gadget $H_i$, ce qui assure que le littéral correspondant de $C_j$ est vrai sous $ν$. La valuation $ν$ satisfait donc $φ$.
  ]

  On a ainsi $3#text[-]#pb("SAT") ≤_p #pb("CHO")$. Comme $3$-#pb("SAT") est NP-complet, le problème #pb("CHO") est NP-complet.
]

= Passage au cas non orienté

#taille-presentation(18pt)[
  Pour réduire $#pb("CHO")$ à #pb("CH"), on remplace chaque sommet en un chemin de trois sommets dont le sommet central, de degré $2$, force une traversée en bloc.

  Soit $G = (S, A)$ un graphe orienté simple. On construit le graphe non orienté $G' = (S', A')$ défini par :
  - $S' = union.big_(u ∈ S) {u_"in", u_"mid", u_"out"}$ (chaque sommet $u$ est remplacé par un triplet),
  - $A' = union.big_(u ∈ S) {{u_"in", u_"mid"}, {u_"mid", u_"out"}} ∪ {{u_"out", v_"in"} mid(|) (u, v) ∈ A}$.
]

#article-only[
  #figure(
    dessin-non-oriente(montrer-cycle: true),
    caption: [Transformation d'un graphe orienté $G$ en un graphe non orienté $G'$ préservant le caractère hamiltonien.],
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
#solution(cours: false)[
  On sait déjà que $#pb("CH") ∈ "NP"$. Le graphe $G'$ compte $3 |S|$ sommets et $2 |S| + |A|$ arêtes, et se construit en temps linéaire $cal(O)(|S| + |A|)$. Si $|S| ≤ 1$, ni $G$ ni $G'$ n'est hamiltonien. Pour $|S| ≥ 2$, montrons que $G$ est hamiltonien si et seulement si $G'$ l'est :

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

#saut-page-cours()
= Applications classiques

La NP-complétude de #pb("CH") entraîne celle du _problème du voyageur de commerce_ (_PVC_, ou _TSP_) et celle du _chemin hamiltonien_.

#taille-presentation(17pt)[
  #colonnes-cours(
    empiler-presentation: false,
    column-gutter: 1em,
    align: left + top,
    [
      #probleme(pause: false)[PVC][
        - Instance : un graphe complet non orienté $G = (S, A)$ muni de poids $w : A ⟶ NN$, et un seuil $k ∈ NN$.
        - Question : $G$ admet-il un cycle hamiltonien de poids total au plus $k$ ?
      ] <pb-pvc>
    ],
    [
      #probleme(pause: false)[ChH][
        - Instance : un graphe non orienté $G = (S, A)$.
        - Question : $G$ admet-il un chemin passant une et une seule fois par chaque sommet de $S$ ?
      ] <pb-chh>
    ],
  )
]

#pause
#corollaire[
  Les problèmes @pb-pvc et @pb-chh sont NP-complets.
]
#solution(cours: false)[
  L'appartenance à NP est immédiate pour les deux problèmes : un cycle (resp. un chemin) hamiltonien sert de certificat polynomial, vérifiable en temps polynomial (y compris la somme des poids pour @pb-pvc).

  - *Réduction $#pb("CH") ≤_p #[@pb-pvc]$* : à $G = (S, A)$, on associe le graphe complet $G'$ sur $S$ muni des poids $w(e) = 1$ si $e ∈ A$ et $w(e) = 2$ si $e ∉ A$, avec le seuil $k = |S|$ (construction en $cal(O)(|S|^2)$). Un cycle hamiltonien de $G'$ comporte $|S|$ arêtes de poids au moins $1$ : son poids total vaut au plus $|S|$ si et seulement si toutes ses arêtes sont de poids $1$, donc s'il s'agit d'un cycle hamiltonien de $G$. (Les poids $1$ et $2$ vérifient même l'inégalité triangulaire : @pb-pvc reste NP-complet dans le cas métrique.)
  - *Réduction $3#text[-]#pb("SAT") ≤_p #[@pb-chh]$* : on reprend le graphe $G_φ$ de la preuve du @thm-cho en supprimant l'arc de retour $(t_n, s_1)$, puis on applique la transformation vers le cas non orienté (@thm-ch), ce qui revient à retirer l'arête $e = {t_(n, "out"), s_(1, "in")}$ de $G'_φ$. Dans $G'_φ$, les sommets $s_(1, "in")$ et $t_(n, "out")$ sont de degré $2$, donc tout cycle hamiltonien de $G'_φ$ emprunte $e$ et fournit en la retirant un chemin hamiltonien de $G'_φ ∖ {e}$. Réciproquement, dans $G'_φ ∖ {e}$, ces deux sommets sont de degré $1$ : ils sont nécessairement les extrémités de tout chemin hamiltonien, que l'arête $e$ referme en un cycle hamiltonien de $G'_φ$.

  #align(center, schema(0.74cm, {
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
    content((5.4, -1.25), text(size: 0.80em)[$G'$ ($k = 4$, #pb("PVC"))])
  }))
]

#slide()
#taille-presentation(18pt)[
  #underline[Remarque] : la partie I du #link("https://www.concours-centrale-supelec.fr/sites/default/files/documents/I012.pdf")[sujet Centrale-Supélec MPI 2023] propose une autre réduction de $3$-#pb("SAT") vers #pb("CH") et @pb-pvc, en passant par le chemin hamiltonien orienté à extrémités fixées et un gadget de clause à $6$ sommets (de taille linéaire en celle de la formule). Elle prolonge ensuite la réduction vers @pb-pvc pour montrer qu'il n'existe pas d'approximation de facteur $1 + ε$ (si $"P" ≠ "NP"$) sans inégalité triangulaire, puis étudie dans le cas métrique l'_algorithme de Christofides_ ($3 / 2$-approximation reposant sur un arbre couvrant minimal, un couplage parfait minimal et un cycle eulérien).
]

= Condition suffisante : théorème de Dirac

#taille-presentation(16.5pt)[
  #exercice[Théorème de Dirac][
    Soit $G = (S, A)$ un graphe non orienté simple à $n ≥ 3$ sommets tel que $d(v) ≥ n / 2$ pour tout $v ∈ S$.
    + Montrer que $G$ est connexe.
    + Soit $P = (v_1, …, v_k)$ un chemin élémentaire (ne passant par le même sommet deux fois) de longueur maximum dans $G$. Montrer que $G$ possède un cycle élémentaire $C$ passant par les mêmes sommets $v_1, …, v_k$.
    + En déduire que $G$ est hamiltonien, et expliquer comment construire un cycle hamiltonien en temps polynomial.
    + Montrer que la borne $n / 2$ est optimale : pour tout $n ≥ 3$, construire un graphe non hamiltonien de degré minimal $floor((n - 1) / 2)$.
  ][
    + Si $G$ n'était pas connexe, sa plus petite composante connexe compterait au plus $floor(n / 2)$ sommets, donc chacun de ses sommets serait de degré au plus $floor(n / 2) - 1 < n / 2$, contradiction.

    + Par maximalité de $P$, aucun voisin de $v_1$ ou de $v_k$ n'est hors de ${v_1, …, v_k}$ (sinon on prolongerait $P$). En particulier, $k ≥ d(v_1) + 1 ≥ 3$. Si ${v_1, v_k} ∈ A$, on referme directement $P$ en un cycle. Sinon, posons $I = {i ∈ ⟦1, k - 1⟧ mid(|) {v_1, v_(i + 1)} ∈ A}$ et $J = {i ∈ ⟦1, k - 1⟧ mid(|) {v_i, v_k} ∈ A}$. Comme tous les voisins de $v_1$ et $v_k$ sont dans $P$, on a $|I| = d(v_1) ≥ n / 2$ et $|J| = d(v_k) ≥ n / 2$, donc $|I| + |J| ≥ n ≥ k > k - 1$. Comme $I ∪ J ⊆ ⟦1, k - 1⟧$, le principe des tiroirs donne $i ∈ I ∩ J$, d'où le cycle élémentaire $C = (v_1, …, v_i, v_k, v_(k - 1), …, v_(i + 1), v_1)$ :

      #v(-0.2em)
      #align(center, schema(0.58cm, {
        import cetz.draw: content
        let r = 0.40
        let pts = ((0, 0.72), (1.9, 0.72), (3.8, 0.72), (3.8, -0.66), (1.9, -0.66), (0, -0.66))
        let noms = ($v_1$, $v_2$, $v_i$, $v_(i+1)$, $v_(k-1)$, $v_k$)
        // Chemin P à gauche
        arc(pts.at(0), pts.at(1), r1: r, r2: r, stroke: 0.8pt + black, fleche: false)
        arc(pts.at(1), pts.at(2), r1: r, r2: r, stroke: (paint: black, thickness: 0.8pt, dash: "dotted"), fleche: false)
        arc(pts.at(2), pts.at(3), r1: r, r2: r, stroke: 0.8pt + luma(55%), fleche: false)
        arc(pts.at(3), pts.at(4), r1: r, r2: r, stroke: (paint: black, thickness: 0.8pt, dash: "dotted"), fleche: false)
        arc(pts.at(4), pts.at(5), r1: r, r2: r, stroke: 0.8pt + black, fleche: false)
        arc(pts.at(0), pts.at(3), r1: r, r2: r, stroke: 1.2pt + c-vert, fleche: false)
        arc(pts.at(2), pts.at(5), r1: r, r2: r, stroke: 1.2pt + c-vert, fleche: false)
        for (idx, p) in pts.enumerate() { sommet(p, noms.at(idx), r: r, taille: 0.62em) }

        arc((4.65, 0.03), (5.75, 0.03), r1: 0, r2: 0, stroke: 0.9pt + black, marque: black)

        // Cycle C à droite
        let dx = 6.6
        let pts2 = pts.map(p => (p.at(0) + dx, p.at(1)))
        let noms2 = ($v_1$, $v_2$, $v_i$, $v_k$, $v_(k-1)$, $v_(i+1)$)
        arc(pts2.at(0), pts2.at(1), r1: r, r2: r, stroke: 0.8pt + black, fleche: false)
        arc(
          pts2.at(1),
          pts2.at(2),
          r1: r,
          r2: r,
          stroke: (paint: black, thickness: 0.8pt, dash: "dotted"),
          fleche: false,
        )
        arc(pts2.at(2), pts2.at(3), r1: r, r2: r, stroke: 1.3pt + c-vert, fleche: false)
        arc(
          pts2.at(3),
          pts2.at(4),
          r1: r,
          r2: r,
          stroke: (paint: black, thickness: 0.8pt, dash: "dotted"),
          fleche: false,
        )
        arc(pts2.at(4), pts2.at(5), r1: r, r2: r, stroke: 0.8pt + black, fleche: false)
        arc(pts2.at(5), pts2.at(0), r1: r, r2: r, stroke: 1.3pt + c-vert, fleche: false)
        for (idx, p) in pts2.enumerate() { sommet(p, noms2.at(idx), r: r, taille: 0.62em) }
      }))
      #v(-0.2em)

    + Si $k < n$, la connexité de $G$ fournit une arête ${u, v_j}$ reliant un sommet $u ∉ C$ à un sommet $v_j$ du cycle $C$. En partant de $u$ puis en parcourant $C$ depuis $v_j$, on obtient un chemin élémentaire à $k + 1$ sommets, contredisant la maximalité de $P$. Ainsi $k = n$ et $C$ est hamiltonien.

      Pour le construire en $cal(O)(n^2)$ : on part d'un sommet et l'on prolonge un chemin élémentaire $P$ tant qu'une extrémité a un voisin extérieur. Quand plus aucun prolongement n'est possible, on referme $P$ en un cycle $C$ comme en Q2 (en $cal(O)(n)$) ; si $k < n$, on trouve une arête reliant un sommet extérieur à $C$, on ouvre $C$ en un chemin à $k + 1$ sommets et l'on recommence (au plus $n$ étapes).

    + Pour $n ≥ 3$, posons $k = floor((n - 1) / 2)$ et considérons le graphe biparti complet $K_(k, n - k)$. Comme $k < n - k$ et que tout cycle d'un graphe biparti alterne entre les deux classes, $K_(k, n - k)$ n'est pas hamiltonien, bien que chaque sommet soit de degré $k$ ou $n - k > k$, donc au moins $floor((n - 1) / 2)$.
  ]
]

#let dessin-reductions(unite: 1cm) = {
  let k = unite / 1cm
  let sommets = (
    sat: (
      pos: (5.6, 15.4),
      w: 4.8,
      h: 2.05,
      racine: true,
      titre: [#pb("SAT") #text(weight: "regular", size: 0.88em)[(Cook-Levin)]],
      question: [La formule propositionnelle $φ$ #box[est-elle] satisfiable ?],
    ),
    "3sat": (
      pos: (14.0, 15.4),
      w: 4.8,
      h: 2.05,
      titre: [$3$-#pb("SAT")],
      question: [La $3$-FNC $φ$ #box[est-elle] satisfiable ?],
    ),
    plne: (
      pos: (22.4, 15.4),
      w: 4.8,
      h: 2.05,
      titre: [#pb("PLNE") #text(weight: "regular", size: 0.86em)[(prog. lin. entière)]],
      question: [Existe-t-il $x ∈ ℤ^n$ tel que #box[$M x ≤ b$ ?]],
    ),
    "3col": (
      pos: (2.3, 11.1),
      w: 4.4,
      h: 2.05,
      titre: [$3$-#pb("COL") #text(weight: "regular", size: 0.86em)[(3-coloration)]],
      question: [$G$ est-il $3$-coloriable ?],
    ),
    stable: (
      pos: (9.25, 11.1),
      w: 4.4,
      h: 2.05,
      titre: [#pb("STABLE") #text(weight: "regular", size: 0.86em)[(indépendant)]],
      question: [$G$ a-t-il un stable de taille $k$ ?],
    ),
    cho: (
      pos: (16.35, 11.1),
      w: 4.5,
      h: 2.05,
      titre: [#pb("CHO") #text(weight: "regular", size: 0.86em)[(cycle ham. orienté)]],
      question: [Le graphe orienté $G$ a-t-il un cycle hamiltonien ?],
    ),
    ss: (
      pos: (23.45, 11.1),
      w: 4.7,
      h: 2.05,
      titre: [#pb("SUM")],
      question: [Un sous-ensemble de $(a_i)$ a-t-il pour somme $S$ ?],
    ),
    kcol: (
      pos: (2.175, 6.4),
      w: 4.35,
      h: 2.15,
      titre: [$k$-#pb("COL") #text(weight: "regular", size: 0.86em)[($k ≥ 3$)]],
      question: [$G$ est-il $k$-coloriable ?],
    ),
    clique: (
      pos: (6.905, 6.4),
      w: 4.35,
      h: 2.15,
      titre: [#pb("CLIQUE")],
      question: [$G$ a-t-il une clique de taille $k$ ?],
    ),
    couv: (
      pos: (11.635, 6.4),
      w: 4.35,
      h: 2.15,
      titre: [#pb("VC") #text(weight: "regular", size: 0.86em)[(vertex cover)]],
      question: [$G$ a-t-il une couverture par sommets de taille $k$ ?],
    ),
    ch: (
      pos: (16.365, 6.4),
      w: 4.35,
      h: 2.15,
      titre: [#pb("CH") #text(weight: "regular", size: 0.86em)[(cycle hamiltonien)]],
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
      titre: [#pb("PARTITION")],
      question: [Peut-on partager $(a_i)$ en deux parts de même somme ?],
    ),
    fvs: (
      pos: (10.45, 1.6),
      w: 4.8,
      h: 2.25,
      titre: [#pb("FVS") #text(weight: "regular", size: 0.86em)[(feedback vertex set)]],
      question: [Peut-on rendre $G$ acyclique en retirant au plus $k$ sommets ?],
    ),
    chh: (
      pos: (15.5, 1.6),
      w: 4.3,
      h: 2.25,
      titre: [#pb("ChH") #text(weight: "regular", size: 0.86em)[(chemin hamiltonien)]],
      question: [$G$ a-t-il un chemin hamiltonien ?],
    ),
    pvc: (
      pos: (20.4, 1.6),
      w: 4.5,
      h: 2.25,
      titre: [#pb("PVC") #text(weight: "regular", size: 0.86em)[(voyageur de commerce)]],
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
    ("couv", "fvs", "bas", "haut", 0, 0, [triangles], 0.50),
    ("cho", "ch", "bas", "haut", 0, 0, [triplets], 0.50),
    ("ch", "chh", "bas", "haut", -0.7, 0, [duplication], 0.50),
    ("ch", "pvc", "bas", "haut", 0.7, 0, [poids $1$ et $2$], 0.50),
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

#slides-only[
  == Graphe des réductions NP-complètes
  #v(0.1em)
  #align(center, dessin-reductions(unite: 0.81cm))
]

#article-only[
  #page(flipped: true, margin: 8mm)[
    #set block(above: 0pt, below: 0pt)
    #stack(
      dir: ttb,
      spacing: 0.5em,
      align(center, text(size: 1.15em, weight: "bold")[Graphe des réductions de problèmes de décision NP-complets]),
      line(length: 100%, stroke: 0.5pt + black),
    )
    #v(1fr)
    #align(center, dessin-reductions(unite: 1.01cm))
    #v(1fr)
  ]
]
