#import "/load.typ": cetz

// Palette douce et helpers CeTZ.
#let c-bleu = rgb("#1d4ed8")
#let c-rouge = rgb("#b91c1c")
#let c-vert = rgb("#15803d")
#let c-ambre = rgb("#b45309")
#let c-gris = luma(58%)

#let sommet(
  pos,
  etiq,
  r: 0.30,
  fill: white,
  stroke: 0.75pt + black,
  texte: black,
  taille: 0.85em,
) = {
  import cetz.draw: circle, content
  circle(pos, radius: r, fill: fill, stroke: stroke)
  content(pos, text(size: taille, fill: texte, etiq))
}

#let arc(
  p1,
  p2,
  r1: 0.30,
  r2: 0.30,
  courbe: 0,
  stroke: 0.75pt + black,
  fleche: true,
  marque: none,
) = {
  import cetz.draw: bezier, line
  let (x1, y1) = p1
  let (x2, y2) = p2
  let dx = x2 - x1
  let dy = y2 - y1
  let d = calc.sqrt(dx * dx + dy * dy)
  if d == 0 { return }
  let ux = dx / d
  let uy = dy / d
  let col = if marque != none { marque } else if type(stroke) == color {
    stroke
  } else { black }
  let m = if fleche { (end: "stealth", fill: col, scale: 0.55) } else { (:) }
  if courbe == 0 {
    line(
      (x1 + ux * r1, y1 + uy * r1),
      (x2 - ux * r2, y2 - uy * r2),
      stroke: stroke,
      mark: m,
    )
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
    bezier(
      (x1 + d1x / n1 * r1, y1 + d1y / n1 * r1),
      (x2 - d2x / n2 * r2, y2 - d2y / n2 * r2),
      (mx, my),
      stroke: stroke,
      mark: m,
    )
  }
}

#let etiq-poids(pos, val, fill: black) = {
  import cetz.draw: content
  content(pos, box(fill: white, inset: 1.2pt, text(
    size: 0.78em,
    fill: fill,
    val,
  )))
}

// Figure 1 : graphe complet pondéré à 4 sommets.
#let dessin-fig1(poids-bd: 2, cycle: false) = align(center, cetz.canvas(
  length: 0.78cm,
  {
    let r = 0.28
    let a = (0, 2)
    let b = (2.2, 2)
    let c = (2.2, 0)
    let d = (0, 0)
    let s-norm = if cycle { 0.65pt + c-gris } else { 0.8pt + black }
    let s-cyc = 1.4pt + c-bleu
    arc(a, b, r1: r, r2: r, stroke: s-norm, fleche: false)
    arc(c, d, r1: r, r2: r, stroke: s-norm, fleche: false)
    arc(
      b,
      c,
      r1: r,
      r2: r,
      stroke: if cycle { s-cyc } else { s-norm },
      fleche: false,
    )
    arc(
      d,
      a,
      r1: r,
      r2: r,
      stroke: if cycle { s-cyc } else { s-norm },
      fleche: false,
    )
    arc(
      a,
      c,
      r1: r,
      r2: r,
      stroke: if cycle { s-cyc } else { s-norm },
      fleche: false,
    )
    arc(
      b,
      d,
      r1: r,
      r2: r,
      stroke: if cycle { s-cyc } else { s-norm },
      fleche: false,
    )
    etiq-poids((1.1, 2.25), $2$)
    etiq-poids((2.45, 1.0), $1$)
    etiq-poids((1.1, -0.25), $2$)
    etiq-poids((-0.25, 1.0), $1$)
    etiq-poids((0.68, 1.38), $1$)
    etiq-poids((1.52, 1.38), $#poids-bd$)
    sommet(a, $A$, r: r)
    sommet(b, $B$, r: r)
    sommet(c, $C$, r: r)
    sommet(d, $D$, r: r)
  },
))

// Schéma de la réduction orienté -> non orienté (Q7).
#let dessin-triplet-oriente() = align(center, cetz.canvas(length: 0.78cm, {
  import cetz.draw: content, rect
  let r = 0.30
  let p = (0, 0.75)
  let q = (0, -0.75)
  let u = (1.6, 0)
  let v = (3.2, 0.75)
  let w = (3.2, -0.75)
  arc(p, u, r1: r, r2: r)
  arc(q, u, r1: r, r2: r)
  arc(u, v, r1: r, r2: r)
  arc(u, w, r1: r, r2: r)
  sommet(p, $p$, r: r)
  sommet(q, $q$, r: r)
  sommet(
    u,
    $u$,
    r: r,
    fill: rgb("#eff6ff"),
    stroke: 0.85pt + c-bleu,
    texte: c-bleu,
  )
  sommet(v, $v$, r: r)
  sommet(w, $w$, r: r)

  arc((4.1, 0), (5.2, 0), r1: 0, r2: 0, stroke: 0.9pt + black)

  let r2 = 0.34
  let pp = (6.2, 0.75)
  let qp = (6.2, -0.75)
  let um = (7.9, 0)
  let u0 = (9.1, 0)
  let up = (10.3, 0)
  let vm = (12.0, 0.75)
  let wm = (12.0, -0.75)
  rect(
    (7.35, -0.52),
    (10.85, 0.52),
    radius: 0.16,
    stroke: (paint: luma(68%), thickness: 0.6pt, dash: "dashed"),
    fill: luma(98%),
  )
  arc(pp, um, r1: r2, r2: r2, fleche: false)
  arc(qp, um, r1: r2, r2: r2, fleche: false)
  arc(um, u0, r1: r2, r2: r2, stroke: 1.1pt + c-bleu, fleche: false)
  arc(u0, up, r1: r2, r2: r2, stroke: 1.1pt + c-bleu, fleche: false)
  arc(up, vm, r1: r2, r2: r2, fleche: false)
  arc(up, wm, r1: r2, r2: r2, fleche: false)
  sommet(pp, $p^+$, r: r2, taille: 0.74em)
  sommet(qp, $q^+$, r: r2, taille: 0.74em)
  sommet(
    um,
    $u^-$,
    r: r2,
    taille: 0.74em,
    fill: rgb("#eff6ff"),
    stroke: 0.8pt + c-bleu,
    texte: c-bleu,
  )
  sommet(
    u0,
    $u^0$,
    r: r2,
    taille: 0.74em,
    fill: rgb("#fef3c7"),
    stroke: 0.8pt + c-ambre,
    texte: c-ambre,
  )
  sommet(
    up,
    $u^+$,
    r: r2,
    taille: 0.74em,
    fill: rgb("#eff6ff"),
    stroke: 0.8pt + c-bleu,
    texte: c-bleu,
  )
  sommet(vm, $v^-$, r: r2, taille: 0.74em)
  sommet(wm, $w^-$, r: r2, taille: 0.74em)
}))

// Figure 2 : gadget de clause A (mode: "base", "1", "2", "3").
#let dessin-gadget-a(mode: "base", unite: 0.76cm) = align(center, cetz.canvas(
  length: unite,
  {
    let r = 0.31
    let e1 = (0, 0.75)
    let e2 = (-0.75, -0.45)
    let e3 = (0.75, -0.45)
    let s1 = (0, 1.85)
    let s2 = (-1.70, -1.05)
    let s3 = (1.70, -1.05)

    let style-arc(id) = {
      if mode == "base" { (0.8pt + black, black) } else if mode == "1" {
        if id in ("e1e2", "e2e3", "e3s3", "s3s2", "s2s1") {
          (1.5pt + c-bleu, c-bleu)
        } else {
          (0.55pt + luma(72%), luma(72%))
        }
      } else if mode == "2" {
        if id == "e1s1" { (1.5pt + c-bleu, c-bleu) } else if (
          id in ("e2e3", "e3s3", "s3s2")
        ) {
          (1.5pt + c-rouge, c-rouge)
        } else { (0.55pt + luma(72%), luma(72%)) }
      } else {
        if id == "e1s1" { (1.5pt + c-bleu, c-bleu) } else if id == "e2s2" {
          (1.5pt + c-rouge, c-rouge)
        } else if (
          id == "e3s3"
        ) { (1.5pt + c-vert, c-vert) } else { (0.55pt + luma(72%), luma(72%)) }
      }
    }

    for (id, p, q) in (
      ("e1e2", e1, e2),
      ("e2e3", e2, e3),
      ("e3e1", e3, e1),
      ("e1s1", e1, s1),
      ("e2s2", e2, s2),
      ("e3s3", e3, s3),
      ("s1s3", s1, s3),
      ("s3s2", s3, s2),
      ("s2s1", s2, s1),
    ) {
      let (st, mk) = style-arc(id)
      arc(p, q, r1: r, r2: r, stroke: st, marque: mk)
    }

    sommet(e1, $e_1$, r: r, taille: 0.80em)
    sommet(e2, $e_2$, r: r, taille: 0.80em)
    sommet(e3, $e_3$, r: r, taille: 0.80em)
    sommet(s1, $s_1$, r: r, taille: 0.80em)
    sommet(s2, $s_2$, r: r, taille: 0.80em)
    sommet(s3, $s_3$, r: r, taille: 0.80em)
  },
))

// Exemple illustré de la réduction 3-SAT -> chemin hamiltonien orienté.
// Formule : (x1 \/ x2 \/ x3) /\ (~x1 \/ x2 \/ ~x3).
#let dessin-exemple-3sat(montrer-chemin: false) = align(center, cetz.canvas(
  length: 0.78cm,
  {
    import cetz.draw: content, line, rect
    let r = 0.28
    let rp = 0.21
    let v1 = (0, 0)
    let v2 = (3.8, 0)
    let v3 = (7.6, 0)
    let v4 = (11.4, 0)

    // Boîtes schématiques A_1 (en haut) et A_2 (en bas), avec les 3 ports (e_p, s_p).
    let boite(y, titre, ports-actifs: ()) = {
      rect(
        (1.75, y - 0.58),
        (9.65, y + 0.58),
        radius: 0.16,
        fill: rgb("#f8fafc"),
        stroke: 0.75pt + luma(45%),
      )
      content((10.15, y), anchor: "west", text(size: 0.82em, titre))
      for (p, cx) in ((1, 3.0), (2, 5.7), (3, 8.4)) {
        let ep = (cx - 0.52, y)
        let sp = (cx + 0.52, y)
        let actif = p in ports-actifs
        let st = if montrer-chemin and actif {
          (paint: c-vert, thickness: 1.25pt, dash: "dotted")
        } else {
          (paint: luma(65%), thickness: 0.65pt, dash: "dotted")
        }
        arc(ep, sp, r1: rp, r2: rp, stroke: st, marque: if montrer-chemin and actif { c-vert } else { luma(65%) })
        sommet(
          ep,
          $e_#p$,
          r: rp,
          taille: 0.66em,
          fill: if montrer-chemin and actif { rgb("#dcfce7") } else { white },
          stroke: if montrer-chemin and actif { 0.8pt + c-vert } else {
            0.65pt + black
          },
        )
        sommet(
          sp,
          $s_#p$,
          r: rp,
          taille: 0.66em,
          fill: if montrer-chemin and actif { rgb("#dcfce7") } else { white },
          stroke: if montrer-chemin and actif { 0.8pt + c-vert } else {
            0.65pt + black
          },
        )
      }
    }

    let y1 = 1.95
    let y2 = -1.95
    let e11 = (2.48, y1)
    let s11 = (3.52, y1)
    let e12 = (5.18, y1)
    let s12 = (6.22, y1)
    let e13 = (7.88, y1)
    let s13 = (8.92, y1)
    let e21 = (2.48, y2)
    let s21 = (3.52, y2)
    let e22 = (5.18, y2)
    let s22 = (6.22, y2)
    let e23 = (7.88, y2)
    let s23 = (8.92, y2)

    // Chemin mis en valeur dans le corrigé : x1 = V, x2 = V, x3 = F (A_1 traversé par 2 chemins, A_2 par 2 chemins).
    let st-b(actif) = if not montrer-chemin { 0.85pt + c-bleu } else if actif {
      1.55pt + c-bleu
    } else {
      0.5pt + luma(74%)
    }
    let mk-b(actif) = if not montrer-chemin or actif { c-bleu } else {
      luma(74%)
    }
    let st-r(actif) = if not montrer-chemin {
      (paint: c-rouge, thickness: 0.85pt, dash: "dashed")
    } else if actif {
      1.55pt + c-rouge
    } else { (paint: luma(74%), thickness: 0.5pt, dash: "dashed") }
    let mk-r(actif) = if not montrer-chemin or actif { c-rouge } else {
      luma(74%)
    }

    boite(y1, [$A_1$ ($C_1$)], ports-actifs: if montrer-chemin { (1, 2) } else {
      ()
    })
    boite(y2, [$A_2$ ($C_2$)], ports-actifs: if montrer-chemin { (2, 3) } else {
      ()
    })

    // G_1+ (y1 = V : actif) et G_1-
    arc(
      v1,
      e11,
      r1: r,
      r2: rp,
      courbe: 0.25,
      stroke: st-b(true),
      marque: mk-b(true),
    )
    arc(
      s11,
      v2,
      r1: rp,
      r2: r,
      courbe: -0.10,
      stroke: st-b(true),
      marque: mk-b(true),
    )
    arc(
      v1,
      e21,
      r1: r,
      r2: rp,
      courbe: -0.25,
      stroke: st-r(false),
      marque: mk-r(false),
    )
    arc(
      s21,
      v2,
      r1: rp,
      r2: r,
      courbe: 0.10,
      stroke: st-r(false),
      marque: mk-r(false),
    )

    // G_2+ (y2 = V : actif, passe par A_1 puis A_2) et G_2- (arc direct l = 0)
    arc(
      v2,
      e12,
      r1: r,
      r2: rp,
      courbe: 0.12,
      stroke: st-b(true),
      marque: mk-b(true),
    )
    arc(
      s12,
      e22,
      r1: rp,
      r2: rp,
      courbe: 0,
      stroke: st-b(true),
      marque: mk-b(true),
    )
    arc(
      s22,
      v3,
      r1: rp,
      r2: r,
      courbe: -0.12,
      stroke: st-b(true),
      marque: mk-b(true),
    )
    arc(
      v2,
      v3,
      r1: r,
      r2: r,
      courbe: 0,
      stroke: st-r(false),
      marque: mk-r(false),
    )

    // G_3+ et G_3- (y3 = F : actif)
    arc(
      v3,
      e13,
      r1: r,
      r2: rp,
      courbe: 0.10,
      stroke: st-b(false),
      marque: mk-b(false),
    )
    arc(
      s13,
      v4,
      r1: rp,
      r2: r,
      courbe: -0.25,
      stroke: st-b(false),
      marque: mk-b(false),
    )
    arc(
      v3,
      e23,
      r1: r,
      r2: rp,
      courbe: -0.10,
      stroke: st-r(true),
      marque: mk-r(true),
    )
    arc(
      s23,
      v4,
      r1: rp,
      r2: r,
      courbe: 0.25,
      stroke: st-r(true),
      marque: mk-r(true),
    )

    sommet(v1, $v_1$, r: r, taille: 0.80em)
    sommet(v2, $v_2$, r: r, taille: 0.80em)
    sommet(v3, $v_3$, r: r, taille: 0.80em)
    sommet(v4, $v_4$, r: r, taille: 0.80em)

    // Légende compacte au-dessus
    line((1.8, 3.05), (2.5, 3.05), stroke: 0.95pt + c-bleu, mark: (
      end: "stealth",
      fill: c-bleu,
      scale: 0.5,
    ))
    content((2.65, 3.05), anchor: "west", text(
      size: 0.78em,
      fill: c-bleu,
    )[chaînes $G_k^+$ ($x_k$ vrai)])
    line(
      (6.2, 3.05),
      (6.9, 3.05),
      stroke: if montrer-chemin { 0.95pt + c-rouge } else {
        (paint: c-rouge, thickness: 0.95pt, dash: "dashed")
      },
      mark: (end: "stealth", fill: c-rouge, scale: 0.5),
    )
    content((7.05, 3.05), anchor: "west", text(
      size: 0.78em,
      fill: c-rouge,
    )[chaînes $G_k^-$ ($x_k$ faux)])
  },
))

// Figure 4 : graphe métrique à 5 sommets pour illustrer Christofides avec doublon et raccourci.
#let dessin-fig4-christofides() = align(center, cetz.canvas(
  length: 0.72cm,
  {
    let r = 0.28
    let o = (0, 0)
    let a = (-1.65, 1.15)
    let b = (1.65, 1.15)
    let c = (1.65, -1.15)
    let d = (-1.65, -1.15)
    let st = 0.8pt + black
    for p in (a, b, c, d) {
      arc(o, p, r1: r, r2: r, stroke: st, fleche: false)
    }
    arc(a, b, r1: r, r2: r, stroke: st, fleche: false)
    arc(b, c, r1: r, r2: r, stroke: st, fleche: false)
    arc(c, d, r1: r, r2: r, stroke: st, fleche: false)
    arc(d, a, r1: r, r2: r, stroke: st, fleche: false)
    etiq-poids((-0.88, 0.62), $3$)
    etiq-poids((0.88, 0.62), $3$)
    etiq-poids((0.88, -0.62), $3$)
    etiq-poids((-0.88, -0.62), $3$)
    etiq-poids((0, 1.40), $4$)
    etiq-poids((0, -1.40), $4$)
    etiq-poids((1.93, 0), $5$)
    etiq-poids((-1.93, 0), $5$)
    sommet(o, $O$, r: r)
    sommet(a, $A$, r: r)
    sommet(b, $B$, r: r)
    sommet(c, $C$, r: r)
    sommet(d, $D$, r: r)
  },
))

// Étapes de Christofides sur le graphe métrique à 5 sommets.
#let dessin-christofides-etapes() = {
  let mini(titre, aretes-norm, aretes-fort, impairs: false, cacher-o: false) = cetz.canvas(
    length: 0.54cm,
    {
      import cetz.draw: content
      let r = 0.34
      let pts = (
        O: (0, 0),
        A: (-1.65, 1.20),
        B: (1.65, 1.20),
        C: (1.65, -1.20),
        D: (-1.65, -1.20),
      )
      let w = (
        OA: ((-0.86, 0.63), $3$),
        OB: ((0.86, 0.63), $3$),
        OC: ((0.86, -0.63), $3$),
        OD: ((-0.86, -0.63), $3$),
        AB: ((0, 1.48), $4$),
        CD: ((0, -1.48), $4$),
        BC: ((1.96, 0), $5$),
        DA: ((-1.96, 0), $5$),
      )
      for (u, v) in aretes-norm {
        arc(
          pts.at(u),
          pts.at(v),
          r1: r,
          r2: r,
          stroke: (paint: luma(74%), thickness: 0.55pt, dash: "dashed"),
          fleche: false,
        )
      }
      for (u, v, col) in aretes-fort {
        arc(
          pts.at(u),
          pts.at(v),
          r1: r,
          r2: r,
          stroke: 1.4pt + col,
          fleche: false,
        )
        let cle = if (u + v) in w { u + v } else { v + u }
        let (pos, val) = w.at(cle)
        etiq-poids(pos, val, fill: col)
      }
      let etiqs = (O: $O$, A: $A$, B: $B$, C: $C$, D: $D$)
      for (nom, pos) in pts {
        if cacher-o and nom == "O" { continue }
        let imp = impairs and nom != "O"
        sommet(
          pos,
          etiqs.at(nom),
          r: r,
          taille: 0.72em,
          fill: if imp { rgb("#fee2e2") } else { white },
          stroke: if imp { 0.85pt + c-rouge } else { 0.7pt + black },
        )
      }
      content((0, -2.05), text(size: 0.80em, titre))
    },
  )
  align(center, grid(
    columns: (1fr, 1fr, 1fr, 1fr),
    align: center,
    mini(
      [$T$ (poids $12$)],
      (("A", "B"), ("B", "C"), ("C", "D"), ("D", "A")),
      (
        ("O", "A", c-bleu),
        ("O", "B", c-bleu),
        ("O", "C", c-bleu),
        ("O", "D", c-bleu),
      ),
    ),
    mini(
      [$M$ sur $I$ (poids $8$)],
      (),
      (("A", "B", c-rouge), ("C", "D", c-rouge)),
      impairs: true,
      cacher-o: true,
    ),
    mini(
      [$H = T ∪ M$ (poids $20$)],
      (),
      (
        ("O", "A", c-bleu),
        ("O", "B", c-bleu),
        ("O", "C", c-bleu),
        ("O", "D", c-bleu),
        ("A", "B", c-rouge),
        ("C", "D", c-rouge),
      ),
    ),
    mini(
      [$K$ raccourci (poids $19$)],
      (("O", "B"), ("O", "C")),
      (
        ("O", "A", c-bleu),
        ("A", "B", c-rouge),
        ("B", "C", c-vert),
        ("C", "D", c-rouge),
        ("D", "O", c-bleu),
      ),
    ),
  ))
}

// Famille serrée pour le facteur 3/2 de Christofides (illustré pour k = 3, n = 7).
#let dessin-famille-32() = align(center, cetz.canvas(length: 0.82cm, {
  import cetz.draw: content
  let r = 0.28
  let pts = range(7).map(i => (i * 1.55, 0))
  // Arêtes de pas 2 (poids k + 1)
  for i in range(5) {
    let c = if calc.rem(i, 2) == 0 { 0.82 } else { -0.82 }
    arc(pts.at(i), pts.at(i + 2), r1: r, r2: r, courbe: c, stroke: 0.75pt + luma(45%), fleche: false)
  }
  // Arêtes de pas 1 (poids k) : unique ACM T
  for i in range(6) {
    arc(pts.at(i), pts.at(i + 1), r1: r, r2: r, stroke: 1.35pt + c-bleu, fleche: false)
    etiq-poids(((i + 0.5) * 1.55, 0), $k$, fill: c-bleu)
  }
  // Couplage M = {s_0, s_6}
  arc(
    pts.at(0),
    pts.at(6),
    r1: r,
    r2: r,
    courbe: -2.05,
    stroke: (paint: c-rouge, thickness: 1.2pt, dash: "dashed"),
    fleche: false,
  )
  etiq-poids((3 * 1.55, -1.18), $k(k + 1)$, fill: c-rouge)
  etiq-poids((1 * 1.55, 0.58), $k + 1$, fill: luma(35%))
  etiq-poids((3 * 1.55, 0.58), $k + 1$, fill: luma(35%))
  etiq-poids((5 * 1.55, 0.58), $k + 1$, fill: luma(35%))
  for i in range(7) {
    let imp = i == 0 or i == 6
    sommet(
      pts.at(i),
      $s_#i$,
      r: r,
      taille: 0.78em,
      fill: if imp { rgb("#fee2e2") } else { white },
      stroke: if imp { 0.85pt + c-rouge } else { 0.75pt + black },
    )
  }
}))

// Figure 5 (figure 3 du sujet) : les 5 arbres non racinés.
#let dessin-arbres-enonce() = align(center, cetz.canvas(length: 0.72cm, {
  import cetz.draw: content, line
  let st = 0.75pt + black
  let lbl(p, s) = content(p, text(size: 0.82em, s))

  // Arbre 1 : ({1, 2}) -- 4 -- ({5, 3}), branche e entre 4 et {5, 3}, branche f vers 2
  {
    let dx = 0
    let u = (dx + 0.9, 0.95)
    let v = (dx + 1.1, 2.05)
    let w = (dx + 2.35, 2.50)
    line(u, (dx + 0.45, 0.2), stroke: st)
    line(u, (dx + 1.4, 0.2), stroke: st)
    line(u, v, stroke: st)
    line(v, (dx + 0.25, 2.55), stroke: st)
    line(v, w, stroke: st)
    line(w, (dx + 2.6, 3.25), stroke: st)
    line(w, (dx + 3.2, 2.35), stroke: st)
    lbl((dx + 0.35, 0.0), $1$)
    lbl((dx + 1.45, 0.0), $2$)
    lbl((dx + 0.05, 2.75), $4$)
    lbl((dx + 2.65, 3.5), $5$)
    lbl((dx + 3.45, 2.3), $3$)
    lbl((dx + 1.68, 2.52), $e$)
    lbl((dx + 1.42, 0.65), $f$)
    lbl((dx + 1.6, -0.7), [Arbre 1])
  }

  // Arbre 2 : ({4, 1}) -- 2 -- ({5, 3})
  {
    let dx = 4.2
    let u = (dx + 0.85, 1.55)
    let x = (dx + 1.25, 1.15)
    let w = (dx + 2.25, 1.40)
    line(u, (dx + 0.3, 3.05), stroke: st)
    line(u, (dx + 0.2, 0.65), stroke: st)
    line(u, x, stroke: st)
    line(x, (dx + 1.65, 0.5), stroke: st)
    line(x, w, stroke: st)
    line(w, (dx + 2.7, 2.65), stroke: st)
    line(w, (dx + 3.2, 1.2), stroke: st)
    lbl((dx + 0.5, 3.2), $4$)
    lbl((dx + 0.1, 0.4), $1$)
    lbl((dx + 1.75, 0.25), $2$)
    lbl((dx + 2.75, 2.9), $5$)
    lbl((dx + 3.45, 1.15), $3$)
    lbl((dx + 1.7, -0.7), [Arbre 2])
  }

  // Sous-arbre triangulaire orienté depuis son sommet d'attache p dans la direction (ux, uy).
  let tri(p, dir, nom) = {
    let (px, py) = p
    let (dx, dy) = dir
    let n = calc.sqrt(dx * dx + dy * dy)
    let ux = dx / n
    let uy = dy / n
    let nx = -uy
    let ny = ux
    let h = 1.05
    let w = 0.52
    let p1 = (px + ux * h + nx * w, py + uy * h + ny * w)
    let p2 = (px + ux * h - nx * w, py + uy * h - ny * w)
    line(p, p1, p2, close: true, stroke: st, fill: luma(97%))
    lbl((px + ux * h * 0.68, py + uy * h * 0.68), nom)
  }

  // Arbre 3 : e sépare (A, B) et (C, D)
  {
    let dx = 9.4
    let a = (dx + 0.8, 2.15)
    let b = (dx + 0.95, 1.35)
    line(a, b, stroke: st)
    let pa = (dx + 0.15, 2.65)
    let pb-pt = (dx + 1.45, 2.65)
    let pc = (dx + 0.35, 0.75)
    let pd = (dx + 1.75, 1.05)
    line(a, pa, stroke: st)
    line(a, pb-pt, stroke: st)
    line(b, pc, stroke: st)
    line(b, pd, stroke: st)
    tri(pa, (-0.75, 0.6), $A$)
    tri(pb-pt, (0.65, 0.65), $B$)
    tri(pc, (-0.65, -0.45), $C$)
    tri(pd, (0.85, -0.35), $D$)
    lbl((dx + 1.15, 1.80), $e$)
    lbl((dx + 0.9, -0.7), [Arbre 3])
  }

  // Arbre 4 : B et D échangés
  {
    let dx = 13.8
    let a = (dx + 0.8, 2.15)
    let b = (dx + 0.95, 1.35)
    line(a, b, stroke: st)
    let pa = (dx + 0.15, 2.65)
    let pb-pt = (dx + 1.45, 2.65)
    let pc = (dx + 0.35, 0.75)
    let pd = (dx + 1.75, 1.05)
    line(a, pa, stroke: st)
    line(a, pb-pt, stroke: st)
    line(b, pc, stroke: st)
    line(b, pd, stroke: st)
    tri(pa, (-0.75, 0.6), $A$)
    tri(pb-pt, (0.65, 0.65), $D$)
    tri(pc, (-0.65, -0.45), $C$)
    tri(pd, (0.85, -0.35), $B$)
    lbl((dx + 1.15, 1.80), $e$)
    lbl((dx + 0.9, -0.7), [Arbre 4])
  }

  // Arbre 5 : ({4, 5}) -- 3 -- ({1, 2})
  {
    let dx = 17.5
    let u = (dx + 0.65, 0.95)
    let v = (dx + 1.9, 1.40)
    let w = (dx + 2.35, 2.25)
    line(u, (dx + 0.05, 1.45), stroke: st)
    line(u, (dx + 0.5, 0.15), stroke: st)
    line(u, v, stroke: st)
    line(v, (dx + 2.9, 1.15), stroke: st)
    line(v, w, stroke: st)
    line(w, (dx + 1.75, 3.1), stroke: st)
    line(w, (dx + 2.6, 3.25), stroke: st)
    lbl((dx - 0.1, 1.65), $4$)
    lbl((dx + 0.45, -0.05), $5$)
    lbl((dx + 3.15, 1.1), $3$)
    lbl((dx + 1.6, 3.3), $1$)
    lbl((dx + 2.65, 3.48), $2$)
    lbl((dx + 1.18, 1.42), $e$)
    lbl((dx + 1.5, -0.7), [Arbre 5])
  }
}))

// Dessin d'une chenille à 5 feuilles {a, b} -- c -- {d, e}.
#let mini-chenille5(a, b, c, d, e, legende: none) = cetz.canvas(
  length: 0.62cm,
  {
    import cetz.draw: content, line
    let st = 0.75pt + black
    let u = (1.0, 0.75)
    let v = (2.1, 0.75)
    let w = (3.2, 0.75)
    line(u, (0.2, 1.35), stroke: st)
    line(u, (0.2, 0.15), stroke: st)
    line(u, v, stroke: st)
    line(v, (2.1, 1.5), stroke: st)
    line(v, w, stroke: st)
    line(w, (4.0, 1.35), stroke: st)
    line(w, (4.0, 0.15), stroke: st)
    content((0.0, 1.5), text(size: 0.78em, $#a$))
    content((0.0, 0.0), text(size: 0.78em, $#b$))
    content((2.1, 1.78), text(size: 0.78em, $#c$))
    content((4.2, 1.5), text(size: 0.78em, $#d$))
    content((4.2, 0.0), text(size: 0.78em, $#e$))
    if legende != none { content((2.1, -0.45), text(size: 0.76em, legende)) }
  },
)

// Graphe G_NNI(4) : triangle K_3 (corrigé Q34).
#let dessin-gnni4() = align(center, cetz.canvas(length: 0.85cm, {
  import cetz.draw: circle, content, line
  let st = 0.7pt + black
  let box-arbre(pos, a, b, c, d) = {
    let (x, y) = pos
    circle(pos, radius: 0.96, fill: white, stroke: 0.75pt + black)
    let u = (x - 0.24, y)
    let v = (x + 0.24, y)
    line(u, v, stroke: st)
    line(u, (x - 0.52, y + 0.28), stroke: st)
    line(u, (x - 0.52, y - 0.28), stroke: st)
    line(v, (x + 0.52, y + 0.28), stroke: st)
    line(v, (x + 0.52, y - 0.28), stroke: st)
    content((x - 0.64, y + 0.40), text(size: 0.72em, $#a$))
    content((x - 0.64, y - 0.40), text(size: 0.72em, $#b$))
    content((x + 0.64, y + 0.40), text(size: 0.72em, $#c$))
    content((x + 0.64, y - 0.40), text(size: 0.72em, $#d$))
  }
  let p1 = (0, 1.85)
  let p2 = (-2.1, -0.9)
  let p3 = (2.1, -0.9)
  line(p1, p2, stroke: 0.9pt + c-bleu)
  line(p2, p3, stroke: 0.9pt + c-bleu)
  line(p3, p1, stroke: 0.9pt + c-bleu)
  box-arbre(p1, 1, 2, 3, 4)
  box-arbre(p2, 1, 3, 2, 4)
  box-arbre(p3, 1, 4, 2, 3)
}))

// Graphe G_NNI(5) : graphe adjoint du graphe de Petersen (15 sommets, 30 arêtes, symétrie d'ordre 5).
#let dessin-gnni5() = align(center, cetz.canvas(length: 0.95cm, {
  import cetz.draw: content, line, rect
  let pos-pol(r, deg) = (r * calc.cos(deg * 1deg), r * calc.sin(deg * 1deg))

  let o-pos = range(5).map(i => pos-pol(4.25, 90 + 36 + 72 * i))
  let r-pos = range(5).map(i => pos-pol(2.75, 90 + 72 * i))
  let i-pos = range(5).map(i => pos-pol(1.38, 90 + 72 * (i + 1)))

  let o-lbl = ("12-5-34", "15-2-34", "15-4-23", "23-1-45", "12-3-45")
  let r-lbl = ("12-4-35", "25-1-34", "15-3-24", "14-5-23", "13-2-45")
  let i-lbl = ("24-1-35", "14-3-25", "13-5-24", "14-2-35", "13-4-25")

  // 5 triangles extérieurs (O_{i-1}, O_i, R_i) et 5 triangles intérieurs (R_i, I_i, I_{i-2})
  for k in range(5) {
    let km1 = calc.rem(k + 4, 5)
    let km2 = calc.rem(k + 3, 5)
    line(o-pos.at(km1), o-pos.at(k), stroke: 0.85pt + c-bleu)
    line(r-pos.at(k), o-pos.at(km1), stroke: 0.75pt + luma(35%))
    line(r-pos.at(k), o-pos.at(k), stroke: 0.75pt + luma(35%))
    line(r-pos.at(k), i-pos.at(k), stroke: 0.7pt + luma(45%))
    line(r-pos.at(k), i-pos.at(km2), stroke: 0.7pt + luma(45%))
    line(i-pos.at(k), i-pos.at(km2), stroke: 0.8pt + c-rouge)
  }

  let noeud-etq(pos, s, fill: white, stroke: 0.65pt + black) = {
    let (x, y) = pos
    rect(
      (x - 0.56, y - 0.20),
      (x + 0.56, y + 0.20),
      radius: 0.10,
      fill: fill,
      stroke: stroke,
    )
    content(pos, text(size: 0.66em, s))
  }
  for k in range(5) {
    noeud-etq(
      o-pos.at(k),
      o-lbl.at(k),
      fill: rgb("#eff6ff"),
      stroke: 0.65pt + c-bleu,
    )
    noeud-etq(r-pos.at(k), r-lbl.at(k), fill: white, stroke: 0.7pt + black)
    noeud-etq(
      i-pos.at(k),
      i-lbl.at(k),
      fill: rgb("#fef2f2"),
      stroke: 0.65pt + c-rouge,
    )
  }
}))
