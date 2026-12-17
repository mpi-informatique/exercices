#import "/load.typ": cetz, code, double-implication, est-corrige, exercice, feuille, partie, pb, question, sep
#import "/chapitres/complexite/problemes.typ": CH, SAT3
#import code: code-extrait

#let ChH = pb("ChH")
#let ChHO = pb("ChHO")
#let DVC = pb("DVC")

// Mettre `false` pour retirer la partie II (ou compiler avec `--input partie-2=false`).
#let partie-2-defaut = false
#let inclure-partie-2 = sys.inputs.at("partie-2", default: if partie-2-defaut { "true" } else { "false" }) == "true"

#let c-src = read("centrale-2023-mpi-informatique-cor.c")
#let ml-src = read("centrale-2023-mpi-informatique-cor.ml")
#let code-c(noms) = code-extrait(c-src, noms, language: "c")
#let code-ml(noms) = code-extrait(ml-src, noms)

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

#let concours = (nom: "Centrale", annee: 2023, filiere: "MPI")

#let construire(partie-2: inclure-partie-2) = {
  let partie-1 = (
    [
      On considère des graphes non orientés simples $G = (V, E)$, où $V$ est l'ensemble des sommets et $E$ l'ensemble des arêtes. On note $n = |V|$ le nombre de sommets.

      Un _chemin_ est une suite de sommets consécutivement reliés par des arêtes. Un _circuit_ est un chemin qui commence et se termine au même sommet. Un _chemin hamiltonien_ est un chemin qui passe une et une seule fois par chaque sommet du graphe. Un _circuit hamiltonien_ (pour $n ≥ 3$) est un circuit qui passe exactement une fois par chaque sommet du graphe, seul le sommet de départ étant répété à la fin.

      Le _problème du voyageur de commerce_ consiste, étant donné un graphe complet non orienté dont les arêtes portent des poids entiers strictement positifs, à trouver un circuit hamiltonien qui minimise la somme des poids de ses arêtes (appelée _poids du circuit_).

      #if partie-2 [Dans cette partie, on] else [On] représente les graphes en C par des matrices d'adjacence symétriques à diagonale nulle. Le poids d'une arête est un ```c int``` (`0` si l'arête est absente). Les sommets sont numérotés de `0` à `V - 1`, et le poids entre `i` et `j` dans `g` est stocké dans ```c g.adj[i * g.V + j]```. Dans ```c struct Chemin```, `longueur` est la taille de `l_sommets` (pour un circuit, le sommet de départ est répété à l'indice `longueur - 1`). On dispose des structures et des fonctions d'allocation sur le tas (sans initialisation) et de libération suivantes, supposées en temps constant :

      #block(
        breakable: false,
        grid(
          columns: (48fr, 52fr),
          column-gutter: 1em,
          align: left + top,
          ```c
          struct Graphe { int V; int* adj; };
          struct Graphe alloue_graphe(int V);
          void libere_graphe(struct Graphe g);
          ```,
          ```c
          struct Chemin { int longueur; int* l_sommets; };
          struct Chemin alloue_chemin(int longueur);
          void libere_chemin(struct Chemin c);
          ```,
        ),
      )
    ],
    partie("Prise en main du problème et appartenance à NP")[
      #dessin-fig1()
      #align(
        center,
      )[Figure 1 — Exemple d'instance du problème du voyageur de commerce.]

      #question(bareme: 0.5, label: <q-exemple-pvc>)[
        Donner une solution du problème du voyageur de commerce sur l'exemple de la figure 1 en précisant le poids du circuit trouvé.
      ][
        Les trois circuits hamiltoniens possibles (à point de départ et sens de parcours près) ont pour poids :
        - $(A, B, C, D, A)$ : $2 + 1 + 2 + 1 = 6$,
        - $(A, C, B, D, A)$ : $1 + 1 + 2 + 1 = 5$,
        - $(A, B, D, C, A)$ : $2 + 2 + 2 + 1 = 7$.

        Une solution optimale est donc le circuit $(A, C, B, D, A)$, de poids $5$.
      ]

      #question(bareme: 0.5, label: <q-nb-circuits>)[
        Pour $n ≥ 3$, donner le nombre de circuits hamiltoniens sur un graphe complet à $n$ sommets (à point de départ et sens de parcours près). Donner un exemple de pondération pour que chacun de ces circuits soit de poids minimal.
      ][
        En fixant arbitrairement un sommet de départ, il y a $(n - 1)!$ ordres possibles pour parcourir les $n - 1$ autres sommets. Comme le graphe est non orienté et $n ≥ 3$, chaque circuit est ainsi compté deux fois (une fois dans chaque sens), d'où exactement $(n - 1)! / 2$ circuits hamiltoniens (et $n!$ si l'on distingue le départ et le sens de parcours).

        Si toutes les arêtes ont le même poids $1$, chaque circuit hamiltonien a pour poids $n$ et est donc optimal.
      ]

      #question(bareme: 1.5, label: <q-held-karp>)[
        Une recherche exhaustive sur tous les circuits hamiltoniens a un coût en $Θ(n!)$. Proposer une approche par programmation dynamique permettant de calculer le poids minimal d'un circuit hamiltonien en temps $cal(O)(n^2 2^n)$ et espace $cal(O)(n 2^n)$.
      ][
        On fixe le sommet de départ $0$. Pour toute partie non vide $S ⊆ ⟦1, n - 1⟧$ et tout sommet $v ∈ S$, on note $D(S, v)$ le poids minimal d'un chemin élémentaire partant de $0$, visitant exactement les sommets de ${0} ∪ S$ et se terminant en $v$.
        - _Cas de base ($|S| = 1$)_ : pour tout $v ∈ ⟦1, n - 1⟧$, $D({v}, v) = w(0, v)$.
        - _Relation de récurrence ($|S| ≥ 2$)_ : le prédécesseur $u$ de $v$ sur un tel chemin appartient à $S ∖ {v}$, et le sous-chemin jusqu'à $u$ doit être de poids minimal sur $S ∖ {v}$ :
          $ D(S, v) = min_(u ∈ S ∖ {v}) lr((D(S ∖ {v}, u) + w(u, v))). $
        - _Conclusion_ : le poids minimal d'un circuit hamiltonien vaut
          $ min_(v ∈ ⟦1, n - 1⟧) lr((D(⟦1, n - 1⟧, v) + w(v, 0))). $

        Il y a $(n - 1) 2^(n - 2) = Θ(n 2^n)$ états $(S, v)$ (avec $v ∈ S$), que l'on calcule par cardinal croissant de $S$ (en représentant $S$ par un entier sur $n - 1$ bits) : l'espace est $cal(O)(n 2^n)$, et chaque état requiert un minimum sur $|S| - 1 ≤ n$ prédécesseurs, d'où une complexité temporelle en $cal(O)(n^2 2^n)$ (algorithme de Held-Karp).
      ]

      #question(bareme: 1, label: <q-poids-chemin>)[
        Écrire une fonction ```c int poids_chemin(struct Graphe g, struct Chemin c);``` qui renvoie le poids du chemin `c` dans le graphe `g`. Donner sa complexité.
      ][
        #code-c("poids_chemin")
        La boucle effectue `c.longueur - 1` itérations en temps constant chacune, donc la complexité temporelle est $cal(O)(#raw("c.longueur"))$.
      ]

      #question(bareme: 1, label: <q-dvc-np>)[
        Transformer le problème du voyageur de commerce en un problème de décision à l'aide d'un seuil. Montrer que ce problème, appelé _problème de décision du voyageur de commerce_ (noté #DVC), appartient à la classe NP.
      ][
        On définit le problème #DVC par :
        - Instance : un graphe complet non orienté $G = (V, E)$ muni de poids entiers strictement positifs et un seuil entier $k ∈ NN$ (encodés en binaire).
        - Question : existe-t-il un circuit hamiltonien dans $G$ de poids au plus $k$ ?

        Pour un graphe à $n = |V|$ sommets, on choisit comme certificat une suite $c = (s_0, s_1, …, s_n)$ de $n + 1$ sommets. Sa taille est $cal(O)(n log n)$, donc polynomiale en la taille de l'instance.

        Un vérificateur teste en temps polynomial que :
        - $n ≥ 3$ et $s_0 = s_n$,
        - les sommets $s_0, …, s_(n - 1)$ appartiennent tous à $⟦0, n - 1⟧$ et sont deux à deux distincts (ce qui se vérifie en $cal(O)(n)$ avec un tableau de booléens),
        - le poids $∑_(i = 0)^(n - 1) w(s_i, s_(i + 1))$ du circuit (calculé par la boucle de la @q-poids-chemin) est inférieur ou égal à $k$ (les additions portant sur des entiers de taille polynomiale en celle de l'instance).

        Un tel certificat existe si et seulement si l'instance est positive, donc $DVC ∈ "NP"$.
      ]

      #question(bareme: 1.5, label: <q-dvc-opt>)[
        Réciproquement, en supposant disposer d'un algorithme polynomial décidant #DVC, montrer que l'on peut calculer en temps polynomial le poids minimal $p^*$ d'un circuit hamiltonien de $G$, puis reconstruire un circuit hamiltonien optimal.
      ][
        Notons $w_max = max_(e ∈ E) w(e)$ le poids maximal d'une arête de $G$. Tout circuit hamiltonien comporte $n$ arêtes de poids dans $⟦1, w_max⟧$, donc $p^* ∈ ⟦n, n w_max⟧$.
        - _Calcul de $p^*$_ : par recherche dichotomique sur $k ∈ ⟦n, n w_max⟧$ à l'aide du décideur de #DVC, on détermine le plus petit seuil $k$ pour lequel l'instance $(G, k)$ est positive en $cal(O)(log(n w_max)) = cal(O)(log n + log w_max)$ appels, nombre polynomial en la taille binaire de l'instance.
        - _Reconstruction d'un circuit optimal_ : on parcourt successivement chaque arête $e ∈ E$ en maintenant un graphe courant $G'$ dont les circuits de poids $p^*$ forment un ensemble non vide de solutions optimales de $G$. Pour une arête $e$, on remplace temporairement son poids par $p^* + 1$ et l'on interroge le décideur sur $(G', p^*)$ :
          - si la réponse est positive, il existe encore un circuit optimal de poids $p^*$ n'empruntant pas $e$ (car tout circuit utilisant $e$ est de poids au moins $(n - 1) + (p^* + 1) > p^*$) ; on conserve alors le poids $p^* + 1$ pour exclure définitivement $e$,
          - si la réponse est négative, tout circuit optimal restant emprunte $e$ ; on rétablit son poids d'origine.

          À l'issue des $n(n - 1) / 2$ appels (avec des poids bornés par $max(w_max, p^* + 1) ≤ n w_max + 1$, de taille binaire polynomiale), les arêtes conservées à leur poids initial forment exactement un circuit hamiltonien optimal de $G$.
      ]
    ],
    partie("Étude de la complexité")[
      On considère trois problèmes de décision sur les graphes :
      - le _problème du chemin hamiltonien_ (noté #ChH) : étant donnés un graphe non orienté $G$ et deux sommets fixés $a$ et $b$, existe-t-il un chemin hamiltonien commençant en $a$ et finissant en $b$ ?
      - le _problème du chemin hamiltonien orienté_ (noté #ChHO) : même question dans un graphe orienté,
      - le _problème du circuit hamiltonien_ (noté #CH) : étant donné un graphe non orienté $G$, existe-t-il un circuit hamiltonien dans $G$ ?

      #partie("NP-complétude")[
        #question(bareme: 1, label: <q-ch-cih>)[
          Montrer que #ChH se réduit en temps polynomial à #CH.
        ][
          Soit $(G, a, b)$ avec $G = (V, E)$ une instance de #ChH.
          - Si $a = b$ et $|V| = 1$, l'instance est positive et on renvoie un triangle $K_3$. Si $a = b$ et $|V| ≥ 2$, l'instance est négative et on renvoie un graphe à $3$ sommets sans arête.
          - Si $a ≠ b$ (donc $|V| ≥ 2$), on construit le graphe non orienté $G' = (V', E')$ en ajoutant un nouveau sommet $z ∉ V$ relié uniquement à $a$ et $b$ :
            $ V' = V ∪ {z}, #sep E' = E ∪ {{a, z}, {b, z}}. $

          Cette construction s'effectue en temps $cal(O)(|V| + |E|)$ (ou $cal(O)(|V|^2)$ en matrice), donc polynomial. Montrons l'équivalence pour $a ≠ b$ :
          #double-implication[
            Si $(a = u_1, u_2, …, u_n = b)$ est un chemin hamiltonien de $G$ alors $(z, u_1, u_2, …, u_n, z)$ est un circuit hamiltonien de $G'$ (de longueur $|V'| = n + 1 ≥ 3$).
          ][
            Réciproquement, dans tout circuit hamiltonien de $G'$, le sommet $z$ est de degré $2$ : ses deux arêtes incidentes ${a, z}$ et ${b, z}$ figurent nécessairement dans le circuit. En retirant $z$ et ces deux arêtes, on obtient un chemin hamiltonien de $G$ d'extrémités $a$ et $b$.
          ]
        ]

        #question(bareme: 1, label: <q-cih-dvc>)[
          Montrer que #CH se réduit en temps polynomial à #DVC.
        ][
          Soit $G = (V, E)$ un graphe non orienté à $n = |V|$ sommets. Si $n ≤ 2$, l'instance est négative et on renvoie un triangle pondéré par $2$ avec le seuil $k = 1$. Pour $n ≥ 3$, on associe à $G$ l'instance $(G', k)$ de #DVC où $G'$ est le graphe complet sur $V$ muni des poids
          $ w(e) = cases(1 & "si" e ∈ E, 2 & "si" e ∉ E) $
          et le seuil vaut $k = n$. La matrice d'adjacence de $G'$ se construit en temps $cal(O)(n^2)$, donc polynomial.

          #double-implication[
            Tout circuit hamiltonien de $G$ est un circuit hamiltonien de $G'$ formé de $n$ arêtes de poids $1$, donc de poids total $n ≤ k$.
          ][
            Réciproquement, tout circuit hamiltonien de $G'$ possède $n$ arêtes de poids au moins $1$. S'il est de poids au plus $n$, toutes ses arêtes sont de poids $1$, donc appartiennent à $E$ : c'est un circuit hamiltonien de $G$.
          ]
        ]

        #question(bareme: 1.5, label: <q-cho-ch>)[
          Montrer que #ChHO se réduit en temps polynomial à #ChH.
        ][
          Soit $(G, a, b)$ avec $G = (V, E)$ une instance de #ChHO (sans boucle, une boucle ne pouvant figurer dans un chemin hamiltonien). On construit le graphe non orienté $G' = (V', E')$ en remplaçant chaque sommet $u ∈ V$ par un triplet $(u^-, u^0, u^+)$ :
          $
            V' = union.big_(u ∈ V) {u^-, u^0, u^+}, #sep E' = union.big_(u ∈ V) {{u^-, u^0}, {u^0, u^+}} ∪ {{u^+, v^-} mid(|) (u, v) ∈ E},
          $
          et l'on pose $a' = a^-$ et $b' = b^+$. Cette construction est linéaire en $|V| + |E|$ (ou en $cal(O)(|V|^2)$ en matrice), donc polynomiale.

          #dessin-triplet-oriente()

          #double-implication[
            Si $(u_1, …, u_n)$ est un chemin hamiltonien orienté de $a = u_1$ à $b = u_n$ dans $G$ alors $(u_1^-, u_1^0, u_1^+, …, u_n^-, u_n^0, u_n^+)$ est un chemin hamiltonien de $a^-$ à $b^+$ dans $G'$.
          ][
            Réciproquement, soit $P'$ un chemin hamiltonien de $a^-$ à $b^+$ dans $G'$. Pour tout $u ∈ V$, le sommet $u^0$ a pour seuls voisins $u^-$ et $u^+$, et n'est ni $a^-$ ni $b^+$ : chaque triplet est donc traversé d'un seul bloc, dans le sens $u^- - u^0 - u^+$ ou $u^+ - u^0 - u^-$. Comme $P'$ débute en $a^-$ et que les arêtes entre triplets distincts relient exclusivement un sommet $u^+$ à un sommet $v^-$, le premier triplet est nécessairement parcouru $a^- - a^0 - a^+$ (si $P'$ quittait $a^-$ vers un $u^+$, le sommet $a^0$ ne pourrait plus être traversé), puis chaque arête inter-triplets sort d'un sommet $+$ pour entrer dans un sommet $-$. De proche en proche, tous les triplets sont parcourus dans le sens $-$ vers $+$, et la suite des sommets correspondants forme un chemin hamiltonien orienté de $a$ à $b$ dans $G$.
          ]
        ]

        Le problème #SAT3 consiste, étant donnée une formule en forme normale conjonctive à $m$ clauses et $n$ variables $x_1, …, x_n$,
        $
          φ = C_1 ∧ C_2 ∧ ⋯ ∧ C_m #sep "avec" #sep C_i = ℓ_(i, 1) ∨ ℓ_(i, 2) ∨ ℓ_(i, 3),
        $
        où chaque littéral $ℓ_(i, p)$ vaut $x_k$ ou $¬ x_k$ pour un $k ∈ ⟦1, n⟧$, à déterminer s'il existe une valuation des $x_k$ qui satisfait $φ$. On admet que #SAT3 est NP-complet, et l'on va réduire #SAT3 à #ChHO.

        _Principe de la réduction._ On crée $n + 1$ sommets $v_1, …, v_(n + 1)$ : pour chaque variable $x_k$, le chemin devra choisir entre deux voies allant de $v_k$ à $v_(k + 1)$, l'une ($G_k^+$) reliant les clauses où $x_k$ apparaît positivement, l'autre ($G_k^-$) celles où $¬ x_k$ apparaît. Chaque clause $C_i$ est représentée par une copie du graphe $A$ ci-dessous, muni de trois entrées $e_1, e_2, e_3$ (une par littéral de $C_i$) et de trois sorties $s_1, s_2, s_3$. Le rôle du gadget $A$ est double : il doit pouvoir être entièrement couvert dès que $1$, $2$ ou $3$ de ses littéraux sont vrais, tout en empêchant un chemin qui entre par $e_p$ de ressortir par une sortie $s_q$ d'indice $q ≠ p$ (ce qui ferait changer de variable en cours de route).

        #dessin-gadget-a()
        #align(center)[Figure 2 — Graphe orienté $A$.]

        #question(bareme: 1, label: <q-gadget-a-aller>)[
          On considère le graphe $A$ (figure 2). Montrer qu'il existe :
          + un chemin orienté entrant par $e_1$, passant par tous les sommets de $A$ et sortant par $s_1$,
          + deux chemins orientés disjoints, l'un de $e_1$ à $s_1$ et l'autre de $e_2$ à $s_2$, couvrant ensemble tous les sommets de $A$,
          + trois chemins orientés disjoints, de $e_1$ à $s_1$, de $e_2$ à $s_2$ et de $e_3$ à $s_3$, couvrant tous les sommets de $A$.
        ][
          Les trois partitions suivantes conviennent (et par symétrie de rotation de $A$, il en existe une pour toute partie non vide de ${1, 2, 3}$) :
          + $e_1 ⟶ e_2 ⟶ e_3 ⟶ s_3 ⟶ s_2 ⟶ s_1$,
          + $e_1 ⟶ s_1$ et $e_2 ⟶ e_3 ⟶ s_3 ⟶ s_2$,
          + $e_1 ⟶ s_1$, $e_2 ⟶ s_2$ et $e_3 ⟶ s_3$.

          #grid(
            columns: (1fr, 1fr, 1fr),
            align: center,
            [#dessin-gadget-a(mode: "1", unite: 0.72cm) \ #text(
                size: 0.85em,
              )[$1$ chemin]],
            [#dessin-gadget-a(mode: "2", unite: 0.72cm) \ #text(
                size: 0.85em,
              )[$2$ chemins]],
            [#dessin-gadget-a(mode: "3", unite: 0.72cm) \ #text(
                size: 0.85em,
              )[$3$ chemins]],
          )
        ]

        #question(bareme: 1.5, label: <q-gadget-a-retour>)[
          On suppose que l'ensemble des sommets de $A$ est partitionné en un ou plusieurs chemins orientés élémentaires disjoints, chacun débutant dans $E = {e_1, e_2, e_3}$ et finissant dans $S = {s_1, s_2, s_3}$. Montrer que tout chemin qui entre dans $A$ par $e_p$ ressort nécessairement par $s_p$ (pour tout $p ∈ {1, 2, 3}$).
        ][
          Aucun arc de $A$ ne va de $S$ vers $E$. Chaque chemin parcourt donc d'abord des sommets du cycle interne $e_1 ⟶ e_2 ⟶ e_3 ⟶ e_1$, bascule une unique fois par un arc $e_q ⟶ s_q$, puis parcourt le cycle externe en sens inverse $s_1 ⟶ s_3 ⟶ s_2 ⟶ s_1$. Notons $I ⊆ {1, 2, 3}$ l'ensemble non vide des indices d'entrée. Par symétrie de rotation de $A$, trois cas se présentent :
          - Si $|I| = 1$, par exemple $I = {1}$ : l'unique chemin part de $e_1$, doit visiter $e_2$ puis $e_3$ avant de quitter $E$ (sinon un sommet de $E$ ne sera jamais visité), bascule par $e_3 ⟶ s_3$, puis parcourt obligatoirement $s_3 ⟶ s_2 ⟶ s_1$ pour visiter tout $S$. Il ressort donc en $s_1$.
          - Si $|I| = 2$, par exemple $I = {1, 2}$ : le sommet $e_3$ n'est pas une entrée et son seul prédécesseur est $e_2$, donc le chemin partant de $e_2$ emprunte $e_2 ⟶ e_3$, puis obligatoirement $e_3 ⟶ s_3$ (car $e_1$ est déjà visité). Le chemin partant de $e_1$ ne pouvant aller vers $e_2$, il emprunte $e_1 ⟶ s_1$ et ne peut poursuivre vers $s_3$ (déjà visité) : il ressort en $s_1$. Le sommet $s_2$ n'a plus pour seul prédécesseur libre que $s_3$, donc le second chemin suit $e_2 ⟶ e_3 ⟶ s_3 ⟶ s_2$ et ressort en $s_2$.
          - Si $|I| = 3$ : tous les sommets de $E$ sont des débuts de chemins, donc aucun arc de $E$ vers $E$ ne peut être utilisé. Les trois chemins commencent par $e_1 ⟶ s_1$, $e_2 ⟶ s_2$ et $e_3 ⟶ s_3$, ce qui couvre déjà tous les sommets de $S$ : ils ressortent respectivement en $s_1$, $s_2$ et $s_3$.

          Dans tous les cas, l'entrée $e_p$ est appariée à la sortie $s_p$.
        ]

        Étant donnée une formule $φ = C_1 ∧ ⋯ ∧ C_m$ sur $n$ variables $x_1, …, x_n$, on construit le graphe orienté $G$ suivant :
        - pour chaque variable $x_k$ ($1 ≤ k ≤ n$), on crée un sommet $v_k$, et l'on ajoute un sommet final $v_(n + 1)$,
        - pour chaque clause $C_i$ ($1 ≤ i ≤ m$), on ajoute une copie $A_i$ du graphe $A$,
        - pour chaque variable $x_k$, on énumère les occurrences $(i_1, p_1), …, (i_t, p_t)$ du littéral positif $x_k$ dans $φ$ (c'est-à-dire les couples $(i, p)$ tels que $ℓ_(i, p) = x_k$). Si $t = 0$, on ajoute l'arc direct $(v_k, v_(k + 1))$. Sinon, on ajoute l'arc de $v_k$ vers le sommet $e_(p_1)$ de $A_(i_1)$, puis pour chaque $1 ≤ r < t$ l'arc de la sortie $s_(p_r)$ de $A_(i_r)$ vers l'entrée $e_(p_(r + 1))$ de $A_(i_(r + 1))$, et enfin l'arc de la sortie $s_(p_t)$ de $A_(i_t)$ vers $v_(k + 1)$. On note $G_k^+$ le sous-graphe formé de $v_k$, $v_(k + 1)$, de ces copies $A_(i_r)$ et des arcs externes ainsi ajoutés,
        - on procède de même avec les occurrences du littéral négatif $¬ x_k$, en notant $G_k^-$ le sous-graphe correspondant entre $v_k$ et $v_(k + 1)$.

        À titre d'exemple, la figure 3 représente le graphe $G$ associé à la formule $φ = (x_1 ∨ x_2 ∨ x_3) ∧ (¬ x_1 ∨ x_2 ∨ ¬ x_3)$, où chaque copie $A_i$ est schématisée par ses trois paires entrée/sortie $(e_p, s_p)$. On observe notamment le chaînage de $G_2^+$ passant successivement par $A_1$ puis $A_2$, et l'arc direct $v_2 ⟶ v_3$ pour $G_2^-$ (car $¬ x_2$ n'apparaît dans aucune clause).

        #dessin-exemple-3sat(montrer-chemin: false)
        #align(
          center,
        )[Figure 3 — Schéma du graphe $G$ pour $φ = (x_1 ∨ x_2 ∨ x_3) ∧ (¬ x_1 ∨ x_2 ∨ ¬ x_3)$.]

        #question(bareme: 1.5, label: <q-3sat-aller>)[
          Montrer que pour toute valuation satisfaisant la formule $φ$, il existe un chemin hamiltonien orienté de $v_1$ à $v_(n + 1)$ dans le graphe $G$.
        ][
          Soit $ν$ une valuation satisfaisant $φ$. On sélectionne, pour chaque variable $x_k$ ($1 ≤ k ≤ n$), tous les arcs externes de $G_k^+$ si $ν(x_k) = ⊤$, et tous ceux de $G_k^-$ si $ν(x_k) = ⊥$.

          Considérons une clause quelconque $C_i$. Comme $ν$ satisfait $φ$, au moins un littéral $ℓ_(i, p)$ de $C_i$ vaut $⊤$ sous $ν$ : l'ensemble $I_i ⊆ {1, 2, 3}$ des positions des littéraux vrais de $C_i$ est donc non vide, et les arcs externes sélectionnés arrivent dans $A_i$ exactement sur ${e_p mid(|) p ∈ I_i}$ et en repartent depuis ${s_p mid(|) p ∈ I_i}$. D'après la @q-gadget-a-aller (et par symétrie de rotation de $A$), on peut choisir dans $A_i$ un ensemble de $|I_i|$ chemins orientés élémentaires disjoints reliant chaque $e_p$ à $s_p$ ($p ∈ I_i$) et couvrant exactement tous les sommets de $A_i$.

          En raccordant, de $v_1$ à $v_(n + 1)$, les arcs externes choisis avec ces traversées internes de chaque $A_i$, on suit successivement la voie choisie entre $v_k$ et $v_(k + 1)$ pour $k = 1, …, n$ : chaque sommet $v_k$ est visité une fois dans l'ordre $v_1, …, v_(n + 1)$, et chaque sommet de chaque $A_i$ est visité exactement une fois. On obtient ainsi un chemin hamiltonien orienté de $v_1$ à $v_(n + 1)$ dans $G$.

          Sur l'exemple de la figure 3, la valuation $x_1 = ⊤$, $x_2 = ⊤$, $x_3 = ⊥$ donne le chemin hamiltonien mis en valeur ci-dessous ($A_1$ est couvert par les deux chemins sur les ports $1$ et $2$, et $A_2$ par les deux chemins sur les ports $2$ et $3$) :
          #dessin-exemple-3sat(montrer-chemin: true)
        ]

        #question(bareme: 2, label: <q-3sat-retour>)[
          Réciproquement, montrer qu'à tout chemin hamiltonien orienté de $v_1$ à $v_(n + 1)$ dans $G$ correspond une valuation satisfaisant la formule $φ$.
        ][
          Soit $P$ un chemin hamiltonien orienté de $v_1$ à $v_(n + 1)$ dans $G$. Pour chaque clause $C_i$, le chemin $P$ ne débute ni ne finit dans $A_i$, les arcs entrants dans $A_i$ arrivent uniquement sur ${e_1, e_2, e_3}$ et les arcs sortants partent uniquement de ${s_1, s_2, s_3}$. La trace de $P$ sur $A_i$ forme donc une partition de $V(A_i)$ en chemins orientés élémentaires disjoints débutant dans $E$ et finissant dans $S$. D'après la @q-gadget-a-retour, tout passage de $P$ entrant dans $A_i$ par $e_p$ en ressort nécessairement par $s_p$.

          Suivons alors $P$ à partir de $v_1$. Par récurrence sur $k ∈ ⟦1, n⟧$, montrons que $P$ arrive en $v_k$ puis rejoint $v_(k + 1)$ en parcourant intégralement soit les arcs externes de $G_k^+$, soit ceux de $G_k^-$ :
          - Au départ de $v_k$, il n'existe que deux arcs sortants (ou un seul si les deux chaînes sont vides) : le premier arc de $G_k^+$ et celui de $G_k^-$. Supposons que $P$ emprunte le début de $G_k^+$ (le cas $G_k^-$ est symétrique).
          - Si $G_k^+$ est réduit à l'arc direct $(v_k, v_(k + 1))$, $P$ atteint directement $v_(k + 1)$. Sinon, à chaque copie $A_(i_r)$ rencontrée en $e_(p_r)$, la propriété précédente impose de ressortir en $s_(p_r)$, dont l'unique arc sortant externe mène à l'occurrence suivante (ou à $v_(k + 1)$ pour $r = t$). Ainsi $P$ suit toute la chaîne $G_k^+$ jusqu'à $v_(k + 1)$.
          - De plus, comme $P$ ne peut quitter $v_k$ qu'une fois, le premier arc de $G_k^-$ n'est pas emprunté. Or chaque entrée $e_p$ d'une copie $A_i$ possède un unique arc entrant externe (et chaque sortie $s_p$ un unique arc sortant externe) : par invariance entrée/sortie dans chaque $A_i$, aucun arc externe de $G_k^-$ n'est jamais emprunté par $P$.

          On définit alors une valuation $ν$ sans ambiguïté en posant $ν(x_k) = ⊤$ si $P$ suit $G_k^+$ entre $v_k$ et $v_(k + 1)$, et $ν(x_k) = ⊥$ sinon. Pour chaque clause $C_i$, le chemin $P$ étant hamiltonien, il visite les sommets de $A_i$ et y entre donc par au moins un port $e_p$. L'arc externe entrant en $e_p$ appartient à la chaîne $G_k^+$ (si $ℓ_(i, p) = x_k$) ou $G_k^-$ (si $ℓ_(i, p) = ¬ x_k$) empruntée par $P$, ce qui garantit que $ℓ_(i, p)$ vaut $⊤$ sous $ν$. Toutes les clauses sont satisfaites, donc $ν$ satisfait $φ$.
        ]

        #question(bareme: 1, label: <q-npc-conclusion>)[
          En déduire que #CH et #DVC sont NP-complets.
        ][
          Dans la réduction précédente, $G$ possède $n + 1 + 6m$ sommets, $9m$ arcs internes aux copies $A_i$ et au plus $3m + 2n$ arcs externes (chaque chaîne $G_k^+$ ou $G_k^-$ de $t$ occurrences comporte $t + 1$ arcs externes, soit $3m + 2n$ au total avant dédoublonnage éventuel d'arcs directs), soit un graphe de taille $cal(O)(n + m)$ construit en temps polynomial en la taille de $φ$. D'après la @q-3sat-aller et la @q-3sat-retour, $SAT3 ≤_p ChHO$.

          Par transitivité des réductions polynomiales (@q-cho-ch, @q-ch-cih et @q-cih-dvc), on obtient :
          $
            SAT3 ≤_p ChHO ≤_p ChH ≤_p CH ≤_p DVC.
          $
          Comme #SAT3 est NP-complet, #CH et #DVC sont tous deux NP-difficiles. Or $DVC ∈ "NP"$ d'après la @q-dvc-np, et $CH ∈ "NP"$ (pour un graphe $G = (V, E)$, un circuit hamiltonien sert de certificat de taille $cal(O)(|V| log |V|)$, vérifiable en temps polynomial). Les deux problèmes sont donc NP-complets.
        ]

        #question(bareme: 0.5, label: <q-dvc-metrique-npc>)[
          En examinant la réduction de la @q-cih-dvc, montrer que #DVC reste NP-complet même lorsqu'on impose aux poids des arêtes de vérifier l'_inégalité triangulaire_ ($w(u, v) ≤ w(u, t) + w(t, v)$ pour tous sommets $u, v, t$).
        ][
          Dans la réduction de la @q-cih-dvc, toutes les arêtes du graphe complet $G'$ ont pour poids $1$ ou $2$. Pour tous sommets distincts $u, v, t$, on a donc $w(u, v) ≤ 2 = 1 + 1 ≤ w(u, t) + w(t, v)$ : toute instance produite par la réduction vérifie automatiquement l'inégalité triangulaire. La restriction métrique de #DVC est donc NP-difficile. Elle reste de plus dans NP (avec le même certificat qu'à la @q-dvc-np), donc elle est NP-complète.
        ]
      ]

      #partie("Approximation")[
        Soit $ε > 0$. On rappelle qu'un algorithme polynomial est une _$(1 + ε)$-approximation_ pour un problème de minimisation lorsque, pour toute instance, la solution renvoyée de poids $p$ vérifie $p ≤ (1 + ε) p^*$, où $p^*$ désigne le poids d'une solution optimale.

        Soit $G = (V, E)$ un graphe non orienté à $n ≥ 3$ sommets. On pose $M = ceil(n(1 + ε)) + 1$ et l'on considère le graphe complet $G'$ sur $V$ obtenu en affectant le poids $1$ aux arêtes de $G$ et le poids $M$ aux arêtes absentes de $G$.

        #question(bareme: 0.5, label: <q-approx-oui>)[
          Montrer que si $G$ possède un circuit hamiltonien alors $G'$ possède un circuit hamiltonien de poids $n$.
        ][
          Un circuit hamiltonien de $G$ comporte $n$ arêtes appartenant toutes à $E$, donc toutes de poids $1$ dans $G'$ : c'est un circuit hamiltonien de $G'$ de poids $n$ (qui est même optimal, puisque toute arête de $G'$ est de poids au moins $1$).
        ]

        #question(bareme: 0.5, label: <q-approx-non>)[
          Montrer que si $G$ ne possède pas de circuit hamiltonien alors tout circuit hamiltonien de $G'$ est de poids au moins $n(2 + ε)$.
        ][
          Si $G$ n'admet pas de circuit hamiltonien, tout circuit hamiltonien de $G'$ emprunte au moins une arête hors de $E$ (de poids $M ≥ n(1 + ε) + 1$) et $n - 1$ autres arêtes de poids au moins $1$. Son poids total est donc au moins
          $ (n - 1) + M ≥ (n - 1) + n(1 + ε) + 1 = n(2 + ε). $
        ]

        #question(bareme: 1, label: <q-approx-concl>)[
          En déduire que, si $"P" ≠ "NP"$, il n'existe pas d'algorithme polynomial de $(1 + ε)$-approximation pour le problème du voyageur de commerce.
        ][
          Supposons par l'absurde qu'il existe un algorithme polynomial $cal(A)$ de $(1 + ε)$-approximation pour le problème du voyageur de commerce. Étant donné un graphe $G$ à $n ≥ 3$ sommets, on construit $G'$ en temps polynomial ($cal(O)(n^2)$ opérations, avec des poids de taille binaire $cal(O)(log n)$ pour $ε$ fixé) et l'on exécute $cal(A)$ sur $G'$, ce qui renvoie un circuit hamiltonien de poids $p$ :
          - si $G$ possède un circuit hamiltonien alors $p^* = n$ d'après la @q-approx-oui, donc $p ≤ (1 + ε) n$,
          - si $G$ ne possède pas de circuit hamiltonien alors $p ≥ n(2 + ε) > (1 + ε) n$ d'après la @q-approx-non.

          Tester si $p ≤ (1 + ε) n$ décide donc #CH en temps polynomial. Or #CH est NP-complet (@q-npc-conclusion), ce qui implique $"P" = "NP"$ : contradiction.
        ]

        #question(bareme: 1, label: <q-approx-limites>)[
          Expliquer pourquoi la démonstration précédente ne s'applique plus sous l'hypothèse d'inégalité triangulaire. Le résultat de la @q-approx-concl s'étend-il à l'absence d'algorithme polynomial de $2^n$-approximation dans le cas général ?
        ][
          - _Inégalité triangulaire_ : pour $n ≥ 3$ et $ε > 0$, on a $M ≥ 5 > 2$. Dès que deux sommets $u, v$ non reliés dans $G$ ont un voisin commun $w$, on a $w(u, v) = M > 2 = w(u, w) + w(w, v)$ : le graphe $G'$ viole l'inégalité triangulaire (et un graphe sans triplet de ce type est une union disjointe de cliques, pour laquelle #CH est trivial).
          - _Facteur $2^n$_ : oui. En posant $M = n · 2^n + 1$, la taille binaire de $M$ vaut $cal(O)(n)$, qui reste polynomiale en la taille de $G$. La construction de $G'$ s'effectue donc toujours en temps polynomial (en $cal(O)(n^3)$ opérations binaires). Si $G$ n'est pas hamiltonien, tout circuit de $G'$ est de poids au moins $(n - 1) + M = n(2^n + 1) > n · 2^n$, ce qui permet encore de décider #CH en temps polynomial. Si $"P" ≠ "NP"$, il n'existe donc pas non plus de $2^n$-approximation polynomiale dans le cas général.
        ]
      ]
    ],
    partie("Algorithme de Christofides")[
      On étudie maintenant une heuristique pour le problème du voyageur de commerce, l'_algorithme de Christofides_, qui constitue un algorithme d'approximation sous l'hypothèse d'inégalité triangulaire. Étant donné un graphe complet pondéré $G$, l'algorithme procède en cinq étapes :
      - calculer un arbre couvrant de poids minimal $T$ de $G$,
      - en notant $I$ l'ensemble des sommets de degré impair dans $T$, calculer un couplage parfait $M$ de poids minimal dans le sous-graphe induit $G_(|I)$,
      - construire le multigraphe $H$ ayant pour sommets ceux de $G$ et pour arêtes celles de $T$ et celles de $M$ (en conservant la multiplicité si une arête figure dans les deux),
      - trouver un cycle eulérien dans $H$,
      - transformer ce cycle eulérien en un circuit hamiltonien de $G$ en supprimant les doublons intermédiaires.

      #partie("Arbre couvrant")[
        Un _arbre couvrant_ est un sous-graphe connexe sans cycle contenant tous les sommets de $G$. On rappelle que l'algorithme de Kruskal trie les arêtes par poids croissant et ajoute chacune d'elles si elle ne crée pas de cycle avec les arêtes déjà retenues. On représente une arête par la structure :
        #code-c("Arete")

        #question(bareme: 1, label: <q-liste-aretes>)[
          Écrire une fonction ```c struct Arete* liste_aretes(struct Graphe g);``` qui prend en argument un graphe complet `g` et alloue puis renvoie un tableau contenant les $frac(#raw("g.V") (#raw("g.V") - 1), 2)$ arêtes du graphe.
        ][
          #code-c("liste_aretes")
        ]

        On dispose d'une fonction ```c void tri_aretes(struct Arete a[], int k);``` qui trie en place un tableau de `k` arêtes par ordre croissant de poids en complexité $cal(O)(k ln k)$.

        #question(bareme: 2, label: <q-kruskal>)[
          Écrire une fonction ```c struct Graphe kruskal(struct Graphe g);``` implémentant l'algorithme de Kruskal et renvoyant un arbre couvrant de poids minimal de `g` (représenté par une matrice d'adjacence à valeurs dans ${0, 1}$, `1` indiquant la présence d'une arête). Donner la complexité de `kruskal`.
        ][
          On maintient les composantes connexes à l'aide d'une structure union-find avec compression de chemin et union par rang :
          #code-c(("trouver", "unir"))
          #code-c("kruskal")
          Notons $n = #raw("g.V")$ et $m = n(n - 1) / 2 = Θ(n^2)$ le nombre d'arêtes du graphe complet. L'initialisation de la matrice et `liste_aretes` coûtent $cal(O)(n^2)$, le tri `tri_aretes` coûte $cal(O)(m ln m) = cal(O)(n^2 ln n)$, et la boucle effectue au plus $m$ opérations union-find de coût amorti $cal(O)(α(n))$ (ou $cal(O)(ln n)$ avec union par rang seule), soit $cal(O)(n^2 ln n)$ au plus. La complexité totale est donc $cal(O)(n^2 ln n)$.
        ]

        #question(bareme: 1.5, label: <q-correction-kruskal>)[
          Montrer la correction de l'algorithme de Kruskal, c'est-à-dire qu'il renvoie bien un arbre couvrant de poids minimal.
        ][
          Notons $e_1, …, e_m$ les arêtes de $G$ triées par poids croissant et $F_k$ l'ensemble des arêtes sélectionnées après examen des $k$ premières arêtes.

          - _Arbre couvrant_ : par construction, $F_k$ est acyclique à chaque étape. Si $F_m$ n'était pas connexe, comme $G$ est complet (donc connexe), il existerait une arête $e_j$ reliant deux composantes connexes distinctes de $F_m$. Lors de son examen, $e_j$ reliait deux composantes distinctes de $F_(j - 1)$ et aurait donc été ajoutée, contradiction. Ainsi $F_m$ est connexe et acyclique : c'est un arbre couvrant.
          - _Optimalité_ : montrons par récurrence sur $k ∈ ⟦0, m⟧$ l'invariant « il existe un arbre couvrant de poids minimal $T_k$ de $G$ tel que $F_k ⊆ T_k$ ».
            - Pour $k = 0$, $F_0 = ∅$ est inclus dans n'importe quel arbre couvrant minimal $T_0$.
            - Supposons $F_(k - 1) ⊆ T_(k - 1)$ pour un arbre couvrant minimal $T_(k - 1)$. Si $e_k$ n'est pas ajoutée, $F_k = F_(k - 1) ⊆ T_(k - 1)$. Si $e_k$ est ajoutée et $e_k ∈ T_(k - 1)$, on pose $T_k = T_(k - 1)$. Sinon, $T_(k - 1) ∪ {e_k}$ contient un unique cycle passant par $e_k$. Notons $C$ la composante connexe dans $F_(k - 1)$ d'une extrémité de $e_k$ (l'autre extrémité appartient à $V ∖ C$, puisque $e_k$ est ajoutée). Comme le cycle traverse la coupe $(C, V ∖ C)$ par $e_k$, il doit la retraverser par une autre arête $e' ∈ T_(k - 1) ∖ {e_k}$. Cette arête $e'$ relie deux composantes connexes distinctes de $F_(k - 1)$ : elle n'appartient donc pas à $F_(k - 1)$ et ne formait de cycle avec aucun $F_(j - 1)$ ($j < k$). Elle n'a donc pas pu être rejetée avant l'étape $k$ : elle apparaît après $e_k$ dans le tri, d'où $w(e_k) ≤ w(e')$. L'arbre couvrant $T_k = (T_(k - 1) ∖ {e'}) ∪ {e_k}$ vérifie alors $w(T_k) ≤ w(T_(k - 1))$, donc est encore minimal, et contient $F_k$.

          En fin d'algorithme, l'arbre couvrant $F_m$ est inclus dans un arbre couvrant minimal $T_m$ ayant le même nombre d'arêtes $n - 1$, d'où $F_m = T_m$.
        ]
      ]

      #partie("Couplage")[
        Un _couplage_ d'un graphe est un ensemble d'arêtes deux à deux sans sommet commun. Il est _parfait_ si tout sommet du graphe appartient à une arête du couplage.

        #question(bareme: 0.5, label: <q-degre>)[
          Écrire une fonction ```c int degre(struct Graphe g, int i);``` qui renvoie le degré du sommet `i` dans le graphe `g`.
        ][
          #code-c("degre")
        ]

        #question(bareme: 1, label: <q-sommets-impairs>)[
          Écrire une fonction ```c int* sommets_impairs(struct Graphe g, int* nb_sommets);``` qui alloue sur le tas un tableau contenant les indices des sommets de degré impair de `g`, renseigne `*nb_sommets` avec leur nombre et renvoie ce tableau.
        ][
          #code-c("sommets_impairs")
        ]

        #question(bareme: 1, label: <q-exist-couplage>)[
          Montrer l'existence d'un couplage parfait de poids minimal dans $G_(|I)$.
        ][
          D'après le lemme des poignées de main appliqué à l'arbre $T$,
          $ ∑_(v ∈ V) d_T (v) = 2 |E(T)| $
          est pair. Comme la somme des degrés des sommets de degré pair est paire, la somme $∑_(v ∈ I) d_T (v)$ est paire, ce qui impose que $|I|$ soit pair : $|I| = 2p$.

          Le graphe $G$ étant complet, le sous-graphe induit $G_(|I)$ est un graphe complet à $2p$ sommets. Il admet donc au moins un couplage parfait (par exemple en appariant arbitrairement ses sommets deux à deux : ${u_1, u_2}, …, {u_(2p - 1), u_(2p)}$, ou le couplage vide si $p = 0$). L'ensemble des couplages parfaits de $G_(|I)$ étant fini et non vide, il en existe un de poids minimal.
        ]

        On dispose des deux fonctions suivantes, supposées de complexité polynomiale :
        ```c
        struct Graphe graphe_induit(struct Graphe g, int nb_sommets, int* liste_sommets);
        struct Graphe couplage(struct Graphe g);
        ```
        La fonction `graphe_induit` renvoie le sous-graphe induit par les `nb_sommets` sommets donnés dans `liste_sommets` (numérotés de `0` à `nb_sommets - 1`, le sommet `k` correspondant à `liste_sommets[k]` dans `g`). La fonction `couplage` renvoie un couplage parfait de poids minimal s'il existe, sous forme d'une matrice d'adjacence à valeurs dans ${0, 1}$.
      ]

      #partie("Cycle eulérien")[
        Un _cycle eulérien_ est un circuit qui passe exactement une fois par chaque arête. On admet qu'un graphe ou multigraphe possède un cycle eulérien si et seulement s'il est connexe et tous ses sommets sont de degré pair (en comptant la multiplicité des arêtes).

        #question(bareme: 1, label: <q-h-eulerien>)[
          Montrer que le multigraphe $H$, défini dans l'introduction de la partie #if partie-2 [I.C] else [III], possède un cycle eulérien.
        ][
          Vérifions les deux conditions du théorème admis :
          - _Connexité_ : $H$ possède les mêmes sommets que $G$ et contient toutes les arêtes de l'arbre couvrant $T$, donc $H$ est connexe.
          - _Parité des degrés_ : si $v ∉ I$ alors $d_T (v)$ est pair et $v$ n'est incident à aucune arête de $M$, donc $d_H (v) = d_T (v)$ est pair. Si $v ∈ I$ alors $d_T (v)$ est impair et $v$ est incident à exactement une arête du couplage parfait $M$, donc $d_H (v) = d_T (v) + 1$ est pair.

          Le multigraphe $H$ admet donc un cycle eulérien.
        ]

        On dispose des trois fonctions suivantes, supposées de complexité polynomiale :
        ```c
        struct Multigraphe multigraphe(struct Graphe g1, struct Graphe g2);
        struct Chemin eulerien(struct Multigraphe h);
        void libere_multigraphe(struct Multigraphe h);
        ```
        La fonction `multigraphe` prend deux graphes sur les mêmes sommets et renvoie le multigraphe réunissant leurs arêtes, et `eulerien` renvoie un cycle eulérien d'un multigraphe sous forme d'un ```c struct Chemin```.

        #question(bareme: 1.5, label: <q-hierholzer>)[
          Décrire le principe d'un algorithme de complexité polynomiale (algorithme de Hierholzer) permettant d'implémenter la fonction `eulerien` sur un multigraphe connexe dont tous les sommets sont de degré pair.
        ][
          On maintient une copie modifiable du multigraphe (dont on supprime chaque arête dès qu'elle est empruntée) et une pile de sommets initialisée avec un sommet quelconque $v_0$ :
          - Tant que la pile est non vide, on regarde son sommet courant $u$.
          - S'il existe encore une arête incidente à $u$ non utilisée vers un voisin $v$, on retire cette arête (en décrémentant sa multiplicité) et l'on empile $v$.
          - Sinon, $u$ n'a plus d'arête incidente disponible : on dépile $u$ et on l'ajoute à la fin du cycle construit (puis on inverse l'ordre en fin d'algorithme).

          _Correction_ : comme tous les degrés initiaux sont pairs, la première promenade depuis $v_0$ ne peut se bloquer qu'en $v_0$, formant un premier circuit. La suppression de ses arêtes laisse encore tous les degrés pairs. Lors du dépilage, chaque sommet $u$ possédant encore des arêtes incidentes engendre un nouveau circuit fermé qui s'insère à l'emplacement de $u$ dans le cycle final. La connexité assure que toutes les arêtes sont finalement parcourues exactement une fois.

          _Complexité_ : chaque arête est empilée puis retirée une unique fois, d'où un coût en $cal(O)(|V| + |E|)$ avec des listes d'adjacence (ou $cal(O)(|V| · |E|)$ avec une matrice d'adjacence).
        ]

        #question(bareme: 1, label: <q-euler-to-ham>)[
          Écrire une fonction ```c struct Chemin euler_to_hamilton(struct Chemin c, int n);``` qui transforme un cycle eulérien `c` de $H$ (à `n` sommets numérotés de `0` à `n - 1`) en un circuit hamiltonien de $G$ en supprimant les doublons intermédiaires.
        ][
          #code-c("euler_to_hamilton")
        ]
      ]

      #partie("Implémentation")[
        #dessin-fig4-christofides()
        #align(
          center,
        )[Figure 4 — Graphe complet métrique $G_2$ (les deux diagonales non tracées vérifient $c(A, C) = c(B, D) = 6$).]

        #question(bareme: 1.5, label: <q-christofides-exemple>)[
          Sur le graphe $G_2$ de la figure 4, réaliser les différentes étapes de l'algorithme de Christofides (sans détailler le calcul du cycle eulérien) et préciser le poids du circuit hamiltonien obtenu.
        ][
          - _Arbre couvrant minimal $T$_ : les quatre arêtes de poids $3$ forment l'étoile centrée en $O$, $T = {{O, A}, {O, B}, {O, C}, {O, D}}$, unique arbre couvrant minimal (de poids $12$), puisque toutes les autres arêtes sont de poids au moins $4$.
          - _Sommets de degré impair_ : $d_T (O) = 4$ (pair) et $d_T (A) = d_T (B) = d_T (C) = d_T (D) = 1$, donc $I = {A, B, C, D}$.
          - _Couplage parfait minimal $M$ dans $G_(2|I)$_ : les trois couplages parfaits de $G_(2|I)$ ont pour poids $c(A, B) + c(C, D) = 8$, $c(B, C) + c(D, A) = 10$ et $c(A, C) + c(B, D) = 12$. L'unique couplage parfait minimal est donc $M = {{A, B}, {C, D}}$ (poids $8$).
          - _Multigraphe $H = T ∪ M$_ : deux triangles $(O, A, B)$ et $(O, C, D)$ partageant le sommet $O$, de poids total $12 + 8 = 20$.
          - _Cycle eulérien et suppression des doublons_ : un cycle eulérien de $H$ est par exemple $(O, A, B, O, C, D, O)$, dans lequel $O$ apparaît deux fois. En supprimant le second passage par $O$ (raccourci $B - O - C ↦ B - C$, qui réduit le coût de $6$ à $5$), on obtient le circuit hamiltonien $(O, A, B, C, D, O)$ de poids $3 + 4 + 5 + 4 + 3 = 19$ (optimal ici ; le cycle eulérien $(O, A, B, O, D, C, O)$ donnerait $(O, A, B, D, C, O)$ de poids $20$, qui vérifie encore $20 ≤ frac(3, 2) × 19$).

          #dessin-christofides-etapes()
        ]

        #question(bareme: 1.5, label: <q-christofides-code>)[
          Écrire une fonction ```c struct Chemin christofides(struct Graphe g);``` qui implémente l'algorithme de Christofides en libérant toute la mémoire allouée sur le tas qui n'est plus utilisée.
        ][
          Comme `graphe_induit` renumérote les sommets de $I$ entre `0` et `nb - 1`, on reporte les arêtes du couplage `mi` sur les `g.V` sommets d'origine avant de former le multigraphe avec `t` :
          #code-c("christofides")
        ]

        #question(bareme: 0.5, label: <q-christofides-corr>)[
          Justifier que la fonction `christofides` renvoie bien un circuit hamiltonien de `g`.
        ][
          D'après la @q-h-eulerien, `h` possède un cycle eulérien `ce`. Celui-ci emprunte toutes les arêtes de l'arbre couvrant `t`, donc passe au moins une fois par chacun des $n$ sommets de `g`. La fonction `euler_to_hamilton` conserve la première occurrence de chaque sommet puis répète le sommet initial à la fin : on obtient une suite de $n + 1$ sommets commençant et finissant au même sommet et passant une unique fois par chaque sommet de `g`. Comme `g` est complet, deux sommets consécutifs quelconques de cette suite sont reliés par une arête : c'est donc un circuit hamiltonien de `g`.
        ]

        #question(bareme: 1, label: <q-christofides-complexite>)[
          Montrer que la fonction `christofides` est de complexité polynomiale.
        ][
          Notons $n = #raw("g.V")$.
          - `kruskal(g)` s'exécute en $cal(O)(n^2 ln n)$ (@q-kruskal).
          - `sommets_impairs(t, &nb)` appelle `degre` ($cal(O)(n)$) pour chaque sommet, soit $cal(O)(n^2)$.
          - `graphe_induit` et `couplage` (sur au plus $n$ sommets) sont de complexité polynomiale par hypothèse.
          - La construction de `m` par report des arêtes de `mi` s'effectue en $cal(O)(n^2)$.
          - `multigraphe` et `eulerien` sont de complexité polynomiale par hypothèse. De plus, $H$ compte $|E(T)| + |E(M)| ≤ (n - 1) + n / 2 < 2n$ arêtes, donc le cycle eulérien `ce` est de longueur $cal(O)(n)$.
          - `euler_to_hamilton(ce, g.V)` s'exécute en $cal(O)(#raw("ce.longueur") + n) = cal(O)(n)$ et les libérations sont en temps constant.

          Par composition séquentielle d'un nombre fini d'opérations polynomiales en $n$, `christofides` est de complexité polynomiale en la taille de l'instance.
        ]
      ]

      #partie("Preuve de l'approximation")[
        On suppose désormais que les poids des arêtes vérifient l'_inégalité triangulaire_ : pour tous sommets $u, v, w ∈ V$, en notant $c_(i, j)$ le poids de l'arête ${i, j}$, on a $c_(u, v) ≤ c_(u, w) + c_(w, v)$. On note $U$ une solution optimale du problème du voyageur de commerce et $c(U)$ son poids.

        #question(bareme: 0.5, label: <q-cout-t>)[
          Montrer que $c(T) ≤ c(U)$, où $c(T)$ désigne le poids de l'arbre couvrant minimal $T$.
        ][
          En supprimant une arête quelconque du circuit hamiltonien optimal $U$, on obtient un chemin hamiltonien, donc un arbre couvrant $T_U$ de $G$. Les poids étant positifs, $c(T_U) ≤ c(U)$. Par minimalité de $T$, on conclut que $c(T) ≤ c(T_U) ≤ c(U)$.
        ]

        #question(bareme: 1, label: <q-approx-2>)[
          En remplaçant l'étape du couplage $M$ par le doublement de chaque arête de l'arbre couvrant minimal $T$, montrer que l'on obtient une $2$-approximation en temps $cal(O)(n^2 ln n)$. Quel est l'intérêt d'introduire le couplage $M$ dans l'algorithme de Christofides ?
        ][
          En doublant chaque arête de $T$, on obtient un multigraphe connexe $H_2$ dans lequel chaque sommet $v$ est de degré pair $2 d_T (v)$ : il admet un cycle eulérien de poids $2 c(T)$ (que l'on obtient directement par un parcours en profondeur de $T$, en $cal(O)(n)$). En supprimant les doublons intermédiaires, chaque raccourci diminue ou conserve le poids total par inégalité triangulaire : le circuit hamiltonien $K_2$ renvoyé vérifie donc $c(K_2) ≤ 2 c(T) ≤ 2 c(U)$ (@q-cout-t). Le coût total est dominé par l'algorithme de Kruskal, en $cal(O)(n^2 ln n)$, sans avoir besoin de calculer un couplage parfait de poids minimal.

          Remplacer la seconde copie de $T$ (de poids $c(T) ≤ c(U)$) par un couplage minimal $M$ sur les seuls sommets impairs (de poids $c(M) ≤ frac(1, 2) c(U)$, @q-cout-m) permet d'améliorer le facteur d'approximation de $2$ à $frac(3, 2)$.
        ]

        #question(bareme: 1.5, label: <q-cout-m>)[
          Montrer que $c(M) ≤ frac(1, 2) c(U)$, où $c(M)$ désigne le poids du couplage parfait minimal $M$ dans $G_(|I)$.
        ][
          Si $I = ∅$ alors $c(M) = 0 ≤ c(U) / 2$. Sinon, notons $|I| = 2p$ et $i_1, i_2, …, i_(2p)$ les sommets de $I$ dans l'ordre où ils apparaissent le long du circuit optimal $U$. Ce circuit se décompose en $2p$ chemins arête-disjoints reliant $i_1$ à $i_2$, $i_2$ à $i_3$, …, $i_(2p)$ à $i_1$.

          Par applications répétées de l'inégalité triangulaire sur chacun de ces sous-chemins, le circuit raccourci $C = (i_1, i_2, …, i_(2p), i_1)$ vérifie $c(C) ≤ c(U)$. Ses arêtes se partitionnent en deux couplages parfaits de $G_(|I)$ (avec répétition de l'unique arête ${i_1, i_2}$ si $p = 1$) :
          $
            M_1 = {{i_1, i_2}, {i_3, i_4}, …, {i_(2p - 1), i_(2p)}} #sep "et" #sep M_2 = {{i_2, i_3}, {i_4, i_5}, …, {i_(2p), i_1}}.
          $
          Comme $c(M_1) + c(M_2) = c(C) ≤ c(U)$, on a $min(c(M_1), c(M_2)) ≤ frac(1, 2) c(U)$. Par minimalité du couplage parfait $M$, il vient $c(M) ≤ frac(1, 2) c(U)$.
        ]

        #question(bareme: 1, label: <q-approx-32>)[
          Montrer que la solution construite par l'algorithme de Christofides est une $3 / 2$-approximation de $U$.
        ][
          Le cycle eulérien de $H$ parcourt exactement une fois chaque arête de $T$ et chaque arête de $M$, donc son poids vaut $c(T) + c(M)$. Lors de la suppression des doublons intermédiaires, chaque saut d'un ou plusieurs sommets entre $u$ et $v$ remplace un sous-chemin de $u$ à $v$ par l'arête directe ${u, v}$, ce qui ne peut que diminuer ou conserver le poids total d'après l'inégalité triangulaire. Le circuit hamiltonien $K$ renvoyé vérifie donc, d'après la @q-cout-t et la @q-cout-m :
          $ c(K) ≤ c(T) + c(M) ≤ c(U) + frac(1, 2) c(U) = frac(3, 2) c(U). $
        ]

        #question(bareme: 1.5, label: <q-approx-32-serre>)[
          Pour tout entier $k ≥ 2$, on considère le graphe pondéré $H_k$ à $n = 2k + 1$ sommets $s_0, s_1, …, s_(2k)$ possédant les arêtes ${s_i, s_(i + 1)}$ de poids $k$ (pour $0 ≤ i < 2k$) et ${s_i, s_(i + 2)}$ de poids $k + 1$ (pour $0 ≤ i < 2k - 1$), puis le graphe complet $G_k$ dans lequel le poids de ${s_i, s_j}$ est la distance de plus court chemin entre $s_i$ et $s_j$ dans $H_k$. Montrer que $G_k$ vérifie l'inégalité triangulaire et que le rapport $c(K_k) / c(U_k)$ entre la solution $K_k$ renvoyée par l'algorithme de Christofides et une solution optimale $U_k$ tend vers $3 / 2$ lorsque $k → +∞$.
        ][
          Comme les poids de $G_k$ sont les distances de plus court chemin dans le graphe connexe $H_k$ à poids strictement positifs, l'inégalité triangulaire est satisfaite par définition de la distance. Pour $0 ≤ i < j ≤ 2k$ avec $r = j - i$, le plus court chemin de $s_i$ à $s_j$ dans $H_k$ utilise le plus grand nombre possible d'arêtes de pas $2$ (poids $k + 1 < 2k$) et éventuellement une arête de pas $1$ (poids $k$), d'où :
          $ c(s_i, s_j) = floor(r / 2)(k + 1) + (r mod 2) k. $
          En particulier, les seules arêtes de poids $k$ sont les $2k$ arêtes ${s_i, s_(i + 1)}$ (toutes les autres sont de poids au moins $k + 1$).
          - L'unique arbre couvrant minimal $T_k$ est donc la chaîne $s_0 - s_1 - ⋯ - s_(2k)$, de poids $2k^2$.
          - Ses seuls sommets de degré impair sont $I = {s_0, s_(2k)}$, d'où l'unique couplage parfait $M_k = {{s_0, s_(2k)}}$, de poids $c(s_0, s_(2k)) = k(k + 1)$.
          - Le multigraphe $H = T_k ∪ M_k$ est le cycle simple $(s_0, s_1, …, s_(2k), s_0)$ : l'algorithme de Christofides renvoie nécessairement $K_k = (s_0, s_1, …, s_(2k), s_0)$, de poids $c(K_k) = 2k^2 + k(k + 1) = 3k^2 + k$.

          #dessin-famille-32()

          Or le circuit hamiltonien $C_k = (s_0, s_2, …, s_(2k), s_(2k - 1), s_(2k - 3), …, s_1, s_0)$ emprunte $2k - 1$ arêtes de pas $2$ (poids $k + 1$) et $2$ arêtes de pas $1$ (poids $k$), d'où
          $ c(U_k) ≤ c(C_k) = (2k - 1)(k + 1) + 2k = 2k^2 + 3k - 1. $
          D'après la @q-approx-32, on obtient donc
          $ frac(3k^2 + k, 2k^2 + 3k - 1) ≤ frac(c(K_k), c(U_k)) ≤ frac(3, 2). $
          Comme le membre de gauche tend vers $3 / 2$ lorsque $k → +∞$, le rapport $c(K_k) / c(U_k)$ tend vers $3 / 2$ : la constante $3 / 2$ est optimale.
        ]

        #question(bareme: 1, label: <q-contre-exemple>)[
          Sans l'hypothèse de l'inégalité triangulaire, cette solution est-elle toujours une $3 / 2$-approximation ? Proposer un contre-exemple ou une justification.
        ][
          Non. Reprenons le graphe de la figure 1 en remplaçant le poids de l'arête ${B, D}$ par $100$ (les autres poids restant inchangés : $A B = 2$, $B C = 1$, $C D = 2$, $D A = 1$, $A C = 1$).
          - L'unique arbre couvrant minimal reste $T = {{D, A}, {A, C}, {C, B}}$ (poids $3$), d'où $I = {B, D}$ et l'unique couplage parfait $M = {{B, D}}$ (poids $100$).
          - L'algorithme de Christofides renvoie le circuit $(D, A, C, B, D)$ de poids $103$.
          - Or le circuit $(A, B, C, D, A)$ est de poids $2 + 1 + 2 + 1 = 6$, et $103 > frac(3, 2) × 6 = 9$.

          (Par ailleurs, d'après la @q-approx-concl, aucun algorithme polynomial ne peut garantir une $(1 + ε)$-approximation dans le cas général si $"P" ≠ "NP"$.)
        ]
      ]
    ],
  )

  let partie-2-bloc = partie("Espaces d'arbres")[
    On considère des _arbres binaires non racinés_ à feuilles étiquetées : graphes connexes sans cycle dont tous les nœuds sont de degré $1$ (_feuilles_, étiquetées par les entiers distincts de $1$ à $n$) ou $3$ (_nœuds internes_). Un _arbre binaire raciné_ est un graphe connexe sans cycle dont les nœuds sont de degré $1$ ou $3$, sauf exactement un nœud de degré $2$ appelé _racine_ (un graphe réduit à un unique nœud est un arbre raciné à $1$ feuille, à la fois feuille et racine). Les arêtes sont appelées _branches_, et celles reliant deux nœuds internes _branches internes_. On note $B(n)$ l'ensemble des arbres binaires non racinés étiquetés à $n$ feuilles.

    On étudie deux opérations d'édition sur $B(n)$ :
    - _SPR_ (_Subtree Prune and Regraft_) : on choisit deux branches $e$ et $f$. En supprimant $e$, on obtient deux arbres racinés par ses extrémités, $T_1$ (contenant $f$) et $T_2$ (ne la contenant pas). On subdivise $f$ par un nouveau nœud $v$ auquel on rattache la racine de $T_2$ par une nouvelle branche, puis on supprime la racine de degré $2$ de $T_1$ en reliant directement ses deux voisins.
    - _NNI_ (_Nearest Neighbor Interchange_) : pour une branche interne $e = {a, b}$, où $a$ a pour autres voisins $a_1, a_2$ et $b$ a pour autres voisins $b_1, b_2$, on échange un $a_i$ et un $b_j$ (par exemple, on remplace ${a, a_1}$ et ${b, b_1}$ par ${a, b_1}$ et ${b, a_1}$).

    #dessin-arbres-enonce()
    #align(
      center,
    )[Figure 5 — Exemples d'arbres non racinés et d'opérations SPR et NNI.]

    Sur la figure 5 :
    - l'arbre 2 est obtenu depuis l'arbre 1 par un SPR en coupant la branche $e$ et en la greffant sur la branche $f$,
    - dans l'arbre 3, la branche interne $e$ sépare quatre sous-arbres racinés $A, B, C, D$, et l'arbre 4 résulte d'un NNI sur $e$ échangeant $B$ et $D$,
    - l'arbre 5 résulte de l'arbre 1 par un NNI sur $e$ échangeant la feuille $5$ et le sous-arbre portant les feuilles $1$ et $2$.

    On définit $G_"NNI" (n)$ (resp. $G_"SPR" (n)$) le graphe non orienté de sommets $B(n)$ dans lequel deux arbres distincts sont reliés par une arête si l'on passe de l'un à l'autre par un mouvement NNI (resp. SPR).

    #partie("Prise en main")[
      #question(bareme: 1, label: <q-voisins-a1>)[
        Montrer que l'on peut passer de l'arbre 1 à l'arbre 2 par une opération NNI. Dessiner tous les voisins de l'arbre 1 dans $G_"NNI" (5)$.
      ][
        Dans l'arbre 1, la branche interne reliant le nœud des feuilles $1, 2$ au nœud de la feuille $4$ sépare $(1, 2)$ et $(4, {3, 5})$. L'opération NNI sur cette branche qui échange les feuilles $2$ et $4$ donne exactement l'arbre 2.

        L'arbre 1 possède deux branches internes et chacune fournit deux mouvements NNI distincts, soit $4$ voisins (obtenus en échangeant la feuille centrale $4$ avec chacune des feuilles $1, 2, 3, 5$) :
        #align(center, grid(
          columns: (1fr, 1fr, 1fr, 1fr),
          align: center,
          mini-chenille5(1, 4, 2, 5, 3, legende: [Arbre 2]),
          mini-chenille5(2, 4, 1, 5, 3),
          mini-chenille5(1, 2, 3, 4, 5, legende: [Arbre 5]),
          mini-chenille5(1, 2, 5, 4, 3),
        ))
      ]

      #question(bareme: 0.5, label: <q-nb-branches>)[
        Donner le nombre de branches et de nœuds d'un arbre de $B(n)$, pour $n ≥ 2$.
      ][
        Notons $N$ le nombre de nœuds et $B$ le nombre de branches. Un arbre vérifie $B = N - 1$. Comme il compte $n$ feuilles de degré $1$ et $N - n$ nœuds internes de degré $3$, le lemme des poignées de main donne
        $ n + 3(N - n) = 2B = 2(N - 1), $
        d'où $N = 2n - 2$ nœuds (dont $n - 2$ nœuds internes) et $B = 2n - 3$ branches.
      ]

      #question(bareme: 1, label: <q-card-bn>)[
        On note $R B(n)$ l'ensemble des arbres binaires racinés à $n$ feuilles étiquetées. Montrer que $|R B(n)| = (2n - 3)|B(n)|$ (pour $n ≥ 2$) et que $|B(n)| = |R B(n - 1)|$ (pour $n ≥ 2$). En déduire $|B(n)|$ en fonction de $n$.
      ][
        - Pour $n ≥ 2$, chaque arbre de $B(n)$ possède $2n - 3$ branches (@q-nb-branches). Subdiviser l'une de ces branches par une racine de degré $2$ produit un arbre de $R B(n)$. Réciproquement, supprimer la racine de degré $2$ d'un arbre de $R B(n)$ en reliant directement ses deux voisins restitue de façon unique l'arbre de $B(n)$ et la branche choisie. Cette bijection entraîne $|R B(n)| = (2n - 3)|B(n)|$.
        - De même, pour $n ≥ 2$, attacher une nouvelle feuille d'étiquette $n$ à la racine d'un arbre de $R B(n - 1)$ établit une bijection de $R B(n - 1)$ sur $B(n)$ (la réciproque consistant à supprimer la feuille $n$ et sa branche incidente, son voisin devenant la racine). D'où $|B(n)| = |R B(n - 1)|$.

        On en déduit $|B(n)| = (2n - 5)|B(n - 1)|$ pour tout $n ≥ 3$, avec $|B(2)| = |B(3)| = 1$. Ainsi, pour tout $n ≥ 3$,
        $
          |B(n)| = product_(k = 1)^(n - 2) (2k - 1) = (2n - 5)!! = frac((2n - 4)!, 2^(n - 2) (n - 2)!).
        $
      ]

      #question(bareme: 0.5, label: <q-gnni4>)[
        Tracer $G_"NNI" (4)$.
      ][
        On a $|B(4)| = 3$, correspondant aux trois façons d'apparier les quatre feuilles autour de l'unique branche interne. Ces trois arbres sont deux à deux reliés par un mouvement NNI : $G_"NNI" (4)$ est le triangle $K_3$.
        #dessin-gnni4()
      ]

      #question(bareme: 0.5, label: <q-deg-gnni>)[
        Combien de voisins un arbre de $B(n)$ a-t-il dans $G_"NNI" (n)$ ?
      ][
        Pour $n = 2$, il n'y a aucune branche interne donc $0$ voisin. Pour $n ≥ 3$, un arbre de $B(n)$ possède $2n - 3$ branches dont $n$ branches incidentes aux feuilles, soit $n - 3$ branches internes. Autour de chaque branche interne $e$ séparant $(A, B)$ et $(C, D)$, il existe exactement $2$ mouvements NNI distincts (donnant $(A, C) - (B, D)$ et $(A, D) - (B, C)$). De plus, deux branches internes distinctes produisent des arbres différents, car un NNI sur $e$ modifie uniquement la bipartition des feuilles induite par $e$ et conserve celles de toutes les autres branches. Chaque sommet de $G_"NNI" (n)$ a donc exactement $2(n - 3)$ voisins (pour $n ≥ 3$).
      ]

      On appelle _arbre chenille_ un arbre binaire non raciné dans lequel il existe un chemin élémentaire passant par tous les nœuds internes.

      #question(bareme: 2, label: <q-gnni-connexe>)[
        Montrer que l'on peut passer de tout arbre de $B(n)$ à un arbre chenille en effectuant uniquement des mouvements NNI. En déduire que $G_"NNI" (n)$ est connexe.
      ][
        Pour $n ≤ 4$, tout arbre de $B(n)$ a au plus $2$ nœuds internes et est déjà une chenille. Soit $T ∈ B(n)$ avec $n ≥ 5$, et notons $L(T) ≤ n - 2$ le nombre maximal de nœuds internes d'un chemin élémentaire $P = (u_1, …, u_k)$ composé uniquement de nœuds internes. Si $k < n - 2$, $T$ n'est pas une chenille et il existe un nœud interne $x ∉ P$ adjacent à un nœud $u_i$ de $P$ (nécessairement $1 < i < k$, sinon $P$ pourrait être allongé). Notons $T_x$ le sous-arbre attaché à $u_i$ contenant $x$.
        - Tant que $i < k - 1$, un mouvement NNI sur l'arête ${u_i, u_(i + 1)}$ échangeant $T_x$ avec l'autre branche de $u_(i + 1)$ (celle ne contenant pas $u_(i + 2)$) conserve le chemin $(u_1, …, u_k)$ et rattache $T_x$ à $u_(i + 1)$, ce qui rapproche $T_x$ de $u_k$.
        - Une fois $T_x$ attaché à $u_(k - 1)$, le nœud $u_k$ (extrémité d'un plus long chemin interne) porte deux feuilles $f_1, f_2$ : le mouvement NNI sur ${u_(k - 1), u_k}$ échangeant $T_x$ et $f_1$ rattache $T_x$ à $u_k$. Le chemin $(u_1, …, u_k, x)$ contient alors $k + 1$ nœuds internes, donc $L(T)$ augmente strictement.

        En itérant, on atteint $L(T) = n - 2$, c'est-à-dire un arbre chenille.

        De plus, dans une chenille dont les feuilles se succèdent selon $(a_1, …, a_n)$ le long du chemin interne (avec ${a_1, a_2}$ et ${a_(n - 1), a_n}$ aux extrémités), deux feuilles consécutives $a_j, a_(j + 1)$ sont soit portées par le même nœud interne (l'arbre est invariant par leur échange), soit portées par deux nœuds internes adjacents (un mouvement NNI sur la branche qui les relie les échange). Les transpositions adjacentes engendrant toutes les permutations de $⟦1, n⟧$, on peut relier toute chenille à la chenille canonique $(1, 2, …, n)$. Les mouvements NNI étant réversibles, tout couple d'arbres de $B(n)$ peut être relié en passant par cette chenille canonique : $G_"NNI" (n)$ est connexe.
      ]

      #question(bareme: 1.5, label: <q-spr-nni>)[
        Montrer que tout mouvement SPR peut se décomposer en mouvements NNI, et que tout mouvement NNI est un mouvement SPR. En déduire que $G_"SPR" (n)$ est connexe.
      ][
        - _Tout NNI est un SPR_ : considérons un NNI sur $e = {a, b}$ (où $a$ porte les sous-arbres $A, B$ et $b$ porte $C, D$) qui échange $A$ et $C$. Couper la branche reliant $a$ à $A$ (ce qui rend $a$ de degré $2$ entre $B$ et $b$) puis greffer $A$ sur la branche reliant $b$ à $D$ et supprimer $a$ produit un arbre où $b$ porte $(B, C)$ et le nouveau nœud porte $(A, D)$ : c'est exactement le résultat du NNI échangeant $A$ et $C$.
        - _Tout SPR se décompose en NNI_ : soit un SPR coupant $e$ (détachant $T_2$ de son point d'attache $u_0$ dans $T_1$) et greffant $T_2$ sur une branche $f = {u_k, w}$ de $T_1$, où $(u_0, u_1, …, u_k)$ est l'unique chemin dans $T_1$ de $u_0$ à $f$. Montrons par récurrence sur $k ≥ 0$ que ce SPR se réalise en $k$ mouvements NNI :
          - si $k = 0$, $e$ et $f$ sont adjacentes et le SPR laisse l'arbre inchangé ($0$ NNI),
          - si $k = 1$, d'après le point précédent, le SPR coupant $e$ et greffant sur $f = {u_1, w}$ coïncide exactement avec le NNI sur ${u_0, u_1}$ échangeant $T_2$ avec le troisième voisin de $u_1$ (distinct de $u_0$ et $w$),
          - si $k ≥ 2$, le NNI sur ${u_0, u_1}$ échangeant $T_2$ avec la branche de $u_1$ ne contenant pas $f$ déplace l'attache de $T_2$ de $u_0$ à $u_1$, ramenant la distance à $k - 1$. L'hypothèse de récurrence conclut.
        - _Connexité_ : comme $G_"NNI" (n)$ est un sous-graphe couvrant connexe (@q-gnni-connexe) de $G_"SPR" (n)$, le graphe $G_"SPR" (n)$ est connexe.
      ]
    ]

    #partie("Étude du graphe NNI à 5 feuilles")[
      #question(bareme: 0.5, label: <q-gnni5-card>)[
        Combien de sommets possède $G_"NNI" (5)$ et quel est le degré de ces sommets ?
      ][
        D'après la @q-card-bn, $G_"NNI" (5)$ possède $|B(5)| = 5 × 3 × 1 = 15$ sommets. D'après la @q-deg-gnni, chaque sommet est de degré $2(5 - 3) = 4$.
      ]

      #question(bareme: 2, label: <q-gnni5-prop>)[
        Montrer que tout arbre de $G_"NNI" (5)$ appartient à des cycles de longueur $5$, à exactement deux cycles de longueur $3$, et qu'exactement deux arbres sont à distance $3$ de cet arbre.
      ][
        Tout arbre de $B(5)$ est une chenille à trois nœuds internes caractérisée par deux paires extrêmes et une feuille centrale, que l'on note ${a, b} - c - {d, e}$ (sans ordre entre les deux paires ni à l'intérieur d'une paire). Par symétrie des étiquettes, il suffit de raisonner sur $T_0 = {1, 2} - 3 - {4, 5}$. Un mouvement NNI consiste à échanger la feuille centrale avec l'une des quatre autres feuilles.

        - _Cycles de longueur $3$_ : les quatre voisins de $T_0$ se répartissent en deux paires :
          - $u_1 = {2, 3} - 1 - {4, 5}$ et $u_2 = {1, 3} - 2 - {4, 5}$ (qui conservent ${4, 5}$ et sont voisins entre eux),
          - $v_1 = {1, 2} - 4 - {3, 5}$ et $v_2 = {1, 2} - 5 - {3, 4}$ (qui conservent ${1, 2}$ et sont voisins entre eux).

          Aucun $u_i$ n'est voisin d'un $v_j$ (aucune paire commune). Ainsi $T_0$ appartient à exactement deux triangles : $(T_0, u_1, u_2)$ et $(T_0, v_1, v_2)$.
        - _Cycles de longueur $5$_ : en alternant les échanges de part et d'autre, on obtient par exemple le $5$-cycle
          $
            {1, 2} - 3 - {4, 5} & ⟶ {1, 3} - 2 - {4, 5} ⟶ {1, 3} - 4 - {2, 5} \
                                & ⟶ {3, 4} - 1 - {2, 5} ⟶ {3, 4} - 5 - {1, 2} ⟶ {1, 2} - 3 - {4, 5}.
          $
        - _Arbres à distance $3$_ : les voisins de $u_1$ hors de ${T_0, u_2}$ sont ${2, 3} - 4 - {1, 5}$ et ${2, 3} - 5 - {1, 4}$. De même, $u_2$, $v_1$ et $v_2$ donnent chacun $2$ nouveaux arbres, soit $8$ arbres distincts à distance $2$ de $T_0$ (ce sont exactement les arbres où $3$ n'est pas feuille centrale et qui ne contiennent ni la paire ${1, 2}$ ni la paire ${4, 5}$). Il reste $15 - 1 - 4 - 8 = 2$ arbres dans $B(5)$, à savoir les deux autres arbres de feuille centrale $3$ :
          $ {1, 4} - 3 - {2, 5} #sep "et" #sep {1, 5} - 3 - {2, 4}. $
          Chacun est voisin d'un arbre à distance $2$ (par exemple ${1, 4} - 3 - {2, 5}$ est voisin de ${1, 3} - 4 - {2, 5}$), donc ils sont exactement à distance $3$ de $T_0$.
      ]

      #question(bareme: 1.5, label: <q-gnni5-dessin>)[
        Tracer $G_"NNI" (5)$.
      ][
        Chaque arbre ${a, b} - c - {d, e}$ correspond bijectivement à une arête ${{a, b}, {d, e}}$ du graphe de Petersen (dont les $10$ sommets sont les paires de $⟦1, 5⟧$, reliées lorsqu'elles sont disjointes), et deux arbres sont voisins dans $G_"NNI" (5)$ si et seulement s'ils partagent une paire. Le graphe $G_"NNI" (5)$ est donc le graphe adjoint du graphe de Petersen, qui se trace avec une symétrie pentagonale en notant $a b"-"c"-"d e$ l'arbre ${a, b} - c - {d, e}$ :
        #dessin-gnni5()
      ]
    ]

    #partie("Construction du graphe NNI en OCaml")[
      On représente les arbres binaires (racinés ou non) en OCaml par le type :
      #code-ml("arbre")
      Un arbre non raciné à $n$ feuilles est représenté à partir d'une racine fictive ajoutée entre la feuille d'étiquette $n$ et le nœud auquel elle est reliée. Pour assurer l'unicité de cette représentation, on impose à chaque nœud interne `Noeud (g, d)` que la plus grande étiquette de `d` soit strictement supérieure à toutes les étiquettes de `g`. Par exemple, l'arbre 1 de la figure 5 est représenté par :
      ```ocaml
      Noeud (Noeud (Feuille 3,
                    Noeud (Noeud (Feuille 1, Feuille 2),
                           Feuille 4)),
             Feuille 5)
      ```
      On représente les graphes par listes d'adjacence :
      #code-ml("graphe")

      #question(bareme: 0.5, label: <q-feuilles>)[
        Écrire une fonction ```ocaml feuilles``` prenant un arbre et renvoyant la liste des étiquettes de ses feuilles.
      ][
        #code-ml("feuilles")
      ]

      #question(bareme: 0.5, label: <q-degres>)[
        Écrire une fonction ```ocaml degres``` prenant un graphe par listes d'adjacence et renvoyant la liste des degrés de ses sommets.
      ][
        #code-ml("degres")
      ]

      #question(bareme: 1, label: <q-egaux>)[
        Écrire une fonction ```ocaml egaux``` qui teste si deux arbres représentent le même arbre binaire non raciné étiqueté. Justifier sa correction.
      ][
        #code-ml("egaux")
        La racine fictive est fixée de façon unique sur la branche de la feuille $n$. En chaque nœud interne, les deux sous-arbres portent des ensembles de feuilles disjoints, donc ont des maxima distincts, ce qui détermine de façon unique lequel est le fils gauche et lequel est le fils droit. La représentation canonique étant unique, deux arbres non racinés sont égaux si et seulement si leurs représentations OCaml sont structurellement égales, ce que teste exactement `egaux`.
      ]

      #question(bareme: 0.5, label: <q-appartient>)[
        Étant donnés une liste d'arbres et un arbre, écrire une fonction ```ocaml appartient``` qui teste si l'arbre appartient à la liste.
      ][
        #code-ml("appartient")
      ]

      #question(bareme: 2, label: <q-voisins-nni>)[
        En remarquant que parmi les $4$ sous-arbres incidents à une branche interne on peut en laisser un fixe, écrire une fonction ```ocaml voisinsNNI``` qui renvoie la liste de tous les voisins d'un arbre dans $G_"NNI" (n)$ (en préservant la forme normalisée).
      ][
        Dans un arbre normalisé `Noeud (r, Feuille n)`, chaque branche interne correspond à une arête père–fils dans `r` dont le fils est un `Noeud`. En laissant fixe le sous-arbre situé au-dessus du père, les deux mouvements NNI autour de cette branche réarrangent localement un motif `Noeud (Noeud (x, y), z)` (fils gauche interne) ou `Noeud (x, Noeud (y, z))` (fils droit interne), en conservant le maximum des étiquettes du sous-arbre (donc la normalisation de tous les nœuds ancêtres). Seule la création du nœud regroupant `x` et `y` dans le second cas nécessite de comparer leurs maxima (situés au fond à droite par normalisation).
        #code-ml(("max_etq", "noeud", "nni", "voisinsNNI"))
      ]

      #question(bareme: 0.5, label: <q-chenille>)[
        Écrire une fonction ```ocaml chenille``` prenant un entier $n ≥ 1$ et renvoyant l'arbre chenille normalisé dans lequel les feuilles sont rangées de $1$ à $n$.
      ][
        #code-ml("chenille")
      ]

      #question(bareme: 0.5, label: <q-insere>)[
        Écrire une fonction ```ocaml insere``` prenant un arbre et un graphe et ajoutant l'arbre à la liste des sommets du graphe s'il n'y figure pas déjà.
      ][
        #code-ml("insere")
      ]

      #question(bareme: 1, label: <q-relie>)[
        Écrire une fonction ```ocaml relie``` prenant un graphe et deux arbres (déjà présents dans le graphe) et ajoutant une arête non orientée entre eux si elle n'est pas déjà présente.
      ][
        #code-ml("relie")
      ]

      #question(bareme: 1.5, label: <q-graphe-nni>)[
        Écrire une fonction ```ocaml grapheNNI``` prenant un entier $n ≥ 2$ et renvoyant $G_"NNI" (n)$ par listes d'adjacence. Justifier sa terminaison et sa correction.
      ][
        On effectue un parcours depuis `chenille n` en enregistrant chaque sommet et ses arêtes incidentes :
        #code-ml("grapheNNI")
        - _Terminaison_ : les arbres générés appartiennent tous à l'ensemble fini $B(n)$, et `vus` ne contient pas de doublon. À chaque appel récursif, soit le nombre $|B(n)| - |#raw("vus")|$ de sommets non encore explorés diminue strictement (branche d'un nouveau sommet), soit `vus` est inchangé et la longueur de la pile `q` diminue strictement (sommet déjà vu). Le couple $(|B(n)| - |#raw("vus")|, |#raw("q")|)$ décroît strictement pour l'ordre lexicographique sur $NN^2$, ce qui assure la terminaison.
        - _Correction_ : d'après la @q-gnni-connexe, $G_"NNI" (n)$ est connexe. Le parcours depuis `chenille n` explore donc tous les sommets de $B(n)$ exactement une fois et insère, pour chaque sommet `a`, toutes ses arêtes incidentes `{a, v}` (pour `v` dans `voisinsNNI a`) sans doublon via `insere` et `relie`. Le graphe renvoyé est bien $G_"NNI" (n)$.
      ]
    ]

    #partie("Caractère hamiltonien du graphe SPR")[
      Pour un arbre $t_i ∈ B(n)$ ($n ≥ 4$), on note $S_i ⊆ B(n + 1)$ l'ensemble des arbres obtenus à partir de $t_i$ en ajoutant une feuille d'étiquette $n + 1$ sur l'une de ses branches (en subdivisant cette branche par un nouveau nœud relié à la feuille $n + 1$).

      #question(bareme: 1, label: <q-si-complet>)[
        Montrer que le sous-graphe induit $G_"SPR" (n + 1)_(|S_i)$ est complet.
      ][
        Soient $a, b ∈ S_i$ deux arbres distincts, obtenus en insérant la feuille $n + 1$ respectivement sur deux branches distinctes $e$ et $f$ de $t_i$. Dans $a$, coupons par une opération SPR la branche incidente à la feuille $n + 1$ (le sous-arbre $T_2$ est réduit à la feuille $n + 1$, et la suppression de la racine de degré $2$ de $T_1$ redonne exactement $t_i$) et greffons-la sur la branche $f$ : on obtient exactement $b$. Deux sommets distincts quelconques de $S_i$ sont donc reliés dans $G_"SPR" (n + 1)$ : le sous-graphe induit sur $S_i$ est une clique de taille $2n - 3$.
      ]

      #question(bareme: 1, label: <q-aretes-si-sj>)[
        Soient $t_i$ et $t_j$ deux sommets reliés dans $G_"SPR" (n)$ ($n ≥ 4$). Montrer qu'il existe au moins $2n - 4$ arêtes deux à deux sans sommet commun entre $S_i$ et $S_j$ dans $G_"SPR" (n + 1)$.
      ][
        Puisque $t_i$ et $t_j$ sont distincts et reliés dans $G_"SPR" (n)$, $t_j$ s'obtient depuis $t_i$ par un mouvement SPR coupant une branche $e$ (détachant $T_2$ d'un nœud $r_1$ de $T_1$) et greffant $T_2$ sur une branche $f$ de $T_1$ (subdivisée en deux branches $f_1, f_2$ par un nouveau nœud $v$, relié à $T_2$ par une branche $e'$). Notons $h_1, h_2$ les deux autres branches de $t_i$ incidentes à $r_1$, qui fusionnent en une unique branche $h$ dans $t_j$ lors de la suppression de $r_1$. Comme $t_i ≠ t_j$, $f$ n'est pas adjacente à $e$, donc $e, f, h_1, h_2$ sont quatre branches distinctes de $t_i$.

        Pour une branche $b$ d'un arbre $t$, notons $t^((b))$ l'arbre obtenu en insérant la feuille $n + 1$ sur $b$. On exhibe $2n - 4$ arêtes deux à deux disjointes entre $S_i$ et $S_j$ :
        - pour chacune des $2n - 7$ branches $g ∉ {e, f, h_1, h_2}$ de $t_i$, inchangées dans $t_j$, le SPR $(e, f)$ transforme $t_i^((g))$ en $t_j^((g))$,
        - pour $h_1$, le SPR $(e, f)$ transforme $t_i^((h_1))$ en $t_j^((h))$ (on n'utilise pas $h_2$, qui donne aussi $t_j^((h))$),
        - pour $e$, qui est subdivisée en $e_a$ (côté $T_1$) et $e_b$ (côté $T_2$) dans $t_i^((e))$, le SPR coupant $e_a$ et greffant sur $f$ emporte la feuille $n + 1$ avec $T_2$ et produit $t_j^((e'))$,
        - pour $f$, qui est subdivisée en $f_a$ et $f_b$ dans $t_i^((f))$, le SPR coupant $e$ et greffant sur $f_a$ laisse la feuille $n + 1$ sur l'autre moitié et produit $t_j^((f_2))$.

        Les $(2n - 7) + 3 = 2n - 4$ origines dans $S_i$ et leurs $2n - 4$ images dans $S_j$ correspondent à des branches deux à deux distinctes de $t_i$ et de $t_j$ : ces $2n - 4$ arêtes sont donc deux à deux sans sommet commun.
      ]

      #question(bareme: 1.5, label: <q-gspr-ham>)[
        Démontrer par récurrence que, pour tout $n ≥ 4$, le graphe $G_"SPR" (n)$ est hamiltonien.
      ][
        Montrons par récurrence sur $n ≥ 4$ que $G_"SPR" (n)$ possède un circuit hamiltonien.
        - _Initialisation ($n = 4$)_ : d'après la @q-gnni4 et la @q-spr-nni, $G_"NNI" (4) = K_3$ est un sous-graphe couvrant de $G_"SPR" (4)$, donc $G_"SPR" (4) = K_3$ admet un circuit hamiltonien.
        - _Hérédité_ : soit $n ≥ 4$ et supposons que $G_"SPR" (n)$ possède un circuit hamiltonien $(t_1, t_2, …, t_N, t_1)$ avec $N = |B(n)| ≥ 3$. En supprimant la feuille $n + 1$ et son voisin de degré $2$, chaque arbre de $B(n + 1)$ provient d'un unique arbre de $B(n)$ (@q-card-bn) : les ensembles $S_1, …, S_N$ forment donc une partition de $B(n + 1)$, chacun de taille $2n - 3 ≥ 5$.

          Pour chaque $i ∈ ⟦1, N⟧$, les arbres $t_i$ et $t_(i + 1)$ (avec $t_(N + 1) = t_1$) sont reliés dans $G_"SPR" (n)$, donc d'après la @q-aretes-si-sj il existe entre $S_i$ et $S_(i + 1)$ au moins $2n - 4 ≥ 4$ arêtes deux à deux disjointes. On choisit successivement :
          - une arête ${y_1, x_2}$ entre $S_1$ et $S_2$,
          - pour $i = 2, …, N - 1$, une arête ${y_i, x_(i + 1)}$ entre $S_i$ et $S_(i + 1)$ telle que $y_i ≠ x_i$ (possible car au moins $4$ choix d'extrémités distinctes dans $S_i$),
          - entre $S_N$ et $S_1$, une arête ${y_N, x_1}$ telle que $y_N ≠ x_N$ et $x_1 ≠ y_1$ (possible car au moins $4$ arêtes disjointes entre $S_N$ et $S_1$, dont au plus une incidente à $x_N$ et au plus une à $y_1$).

          Pour chaque $i ∈ ⟦1, N⟧$, comme $G_"SPR" (n + 1)_(|S_i)$ est une clique (@q-si-complet) et $x_i ≠ y_i$, il existe un chemin hamiltonien $P_i$ de $x_i$ à $y_i$ dans $S_i$. La concaténation $P_1, P_2, …, P_N$ reliée par les arêtes ${y_i, x_(i + 1)}$ (et ${y_N, x_1}$) visite exactement une fois chaque sommet de $B(n + 1)$ : c'est un circuit hamiltonien de $G_"SPR" (n + 1)$.

        Par récurrence, $G_"SPR" (n)$ est hamiltonien pour tout $n ≥ 4$.
      ]
    ]
  ]

  exercice(
    meta: (
      titre: if partie-2 { "Problème du voyageur de commerce et espaces d'arbres" } else {
        "Problème du voyageur de commerce"
      },
      chapitres: (
        "decidabilite-et-classes-de-complexite",
        "algorithme-approximation",
        "graphes",
        "arbre-couvrant-minimum",
        "couplage",
        ..if partie-2 { ("arbres", "recursivite-et-induction", "structures") } else { () },
      ),
      algorithmes: (
        "kruskal",
        "algorithme-glouton",
        "dichotomie",
        "programmation-dynamique",
        ..if partie-2 { ("parcours-en-profondeur",) } else { () },
      ),
      structures: (
        "graphe",
        "arbre",
        "tableau",
        "unir-et-trouver",
        ..if partie-2 { ("arbre-binaire", "liste") } else { () },
      ),
      langages: if partie-2 { ("C", "OCaml") } else { ("C",) },
      competences: (
        "certificat-classe-np",
        "reduction-polynomiale",
        "np-completude",
      ),
      difficulte: 4,
      niveaux: ("MPI",),
      duree: if partie-2 { (4, 0) } else { (4, 0) },
      concours: concours,
    ),
    corrections: [
      - Introduction : corriger le sens de la réduction (réduire #SAT3 au problème du voyageur de commerce, et non l'inverse).
      - Partie I.A : rendre la figure 1 métrique ($C D = 2$), préciser dans `struct Chemin` que `longueur` désigne le nombre de sommets du tableau (le sommet de départ étant répété à la fin pour un circuit), supposer $n ≥ 3$ au dénombrement des circuits hamiltoniens (à départ et sens près), et ajouter l'algorithme de Held-Karp et le passage décision → optimisation.
      - Partie I.B.1 : adopter les notations standard ($n$ variables $x_1, …, x_n$, $m$ clauses, littéraux $ℓ_(i, p)$), ajouter une courte présentation de l'idée de la réduction, une question intermédiaire sur la propriété de non-croisement du gadget $A$ (indispensable à la réciproque), l'arc direct $(v_k, v_(k + 1))$ lorsqu'un littéral n'apparaît dans aucune clause ($t = 0$), le chaînage par occurrences et un petit exemple illustré, préciser « valuation satisfaisant la formule » dans les deux questions d'équivalence, et ajouter la NP-complétude du cas métrique.
      - Partie I.B.2 : préciser « algorithme polynomial », utiliser l'inégalité large $p ≤ (1 + ε) p^*$, choisir le poids entier $ceil(n(1 + ε)) + 1$ afin de respecter la contrainte de poids entiers strictement positifs, et ajouter la discussion sur l'inégalité triangulaire et le facteur $2^n$.
      - Partie I.C : préciser la numérotation des sommets renvoyée par `graphe_induit` (ce qui impose de reporter les arêtes du couplage sur les sommets d'origine avant l'appel à `multigraphe`), passer `int n` à `euler_to_hamilton`, corriger la coquille `christophides` en `christofides`, illustrer Christofides sur un graphe métrique à $5$ sommets faisant apparaître un doublon et un raccourci, et ajouter Hierholzer, la $2$-approximation par doublement de $T$ et l'optimalité du facteur $3 / 2$.
      #if partie-2 [
        - Partie II.D : préciser $n ≥ 4$ et faire établir l'existence d'au moins $2n - 4 ≥ 4$ arêtes deux à deux disjointes entre $S_i$ et $S_j$ (en évitant la fusion des deux branches adjacentes à $e$ dans $T_1$) pour assurer la fermeture du circuit dans la récurrence.
      ]
    ],
    if partie-2 {
      (
        [
          Le sujet est composé de deux parties indépendantes : la première utilise le langage C et la seconde le langage OCaml. Toutes deux traitent de graphes.

          La première partie se concentre sur un problème classique, le _problème du voyageur de commerce_. Elle étudie d'abord sa complexité, en le comparant aux problèmes du circuit et du chemin hamiltonien, en réduisant #SAT3 à ce problème, puis en établissant un résultat de non-approximabilité. On étudie ensuite une heuristique, l'_algorithme de Christofides_, qui repose sur les arbres couvrants, les couplages et les cycles eulériens, et l'on montre que sous l'hypothèse d'inégalité triangulaire cet algorithme est une $3 / 2$-approximation. Les graphes y sont représentés en C par des matrices d'adjacence.

          La deuxième partie s'intéresse à des processus d'édition sur des arbres binaires non racinés à feuilles étiquetées, utilisés en bio-informatique pour modéliser l'évolution des espèces. On étudie la structure des graphes d'arbres induits par ces opérations, on construit l'un d'eux en OCaml par listes d'adjacence et l'on montre que l'autre est hamiltonien.
        ],
        partie("Problème du voyageur de commerce", partie-1),
        partie-2-bloc,
      )
    } else {
      (
        [
          Ce sujet se concentre sur un problème classique, le _problème du voyageur de commerce_. Il étudie d'abord sa complexité, en le comparant aux problèmes du circuit et du chemin hamiltonien, en réduisant #SAT3 à ce problème, puis en établissant un résultat de non-approximabilité. On étudie ensuite une heuristique, l'_algorithme de Christofides_, qui repose sur les arbres couvrants, les couplages et les cycles eulériens, et l'on montre que sous l'hypothèse d'inégalité triangulaire cet algorithme est une $3 / 2$-approximation. Les graphes y sont représentés en C par des matrices d'adjacence.
        ],
        ..partie-1,
      )
    },
  )
}

#let ex = construire(partie-2: inclure-partie-2)

#show: feuille.with(
  type: "concours",
  titre: ex.meta.titre,
  niveau: ex.meta.niveaux.join(" / "),
  concours: none, //ex.meta.concours,
  exercices: (ex,),
  corrige: est-corrige(),
)
