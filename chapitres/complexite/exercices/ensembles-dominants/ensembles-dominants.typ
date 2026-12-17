#import "/load.typ": cetz, code, double-implication, exercice, question, sep
#import code: code-extrait
#import "/chapitres/complexite/problemes.typ": couverture, dominant

#let ocaml = read("ensembles-dominants-cor.ml")

#let c-bleu = rgb("#1d4ed8")
#let c-bleu-clair = rgb("#dbeafe")

#let dessin-chemin-dom = align(
  center,
  cetz.canvas(length: 8mm, {
    import cetz.draw: circle, content, line
    let n = 8
    line((0, 0), (n - 1, 0), stroke: 0.8pt)
    for i in range(n) {
      let pris = i in (1, 4, 7)
      circle(
        (i, 0),
        radius: 0.24,
        fill: if pris { c-bleu } else { white },
        stroke: 0.8pt + if pris { c-bleu } else { black },
      )
      content((i, -0.55), text(size: 0.8em)[$#i$])
    }
  }),
)

#let dessin-gadget-dom = align(
  center,
  cetz.canvas(length: 7.5mm, {
    import cetz.draw: circle, content, line
    let som(p, etiq, fill: white, stroke: 0.8pt + black) = {
      circle(p, radius: 0.32, fill: fill, stroke: stroke)
      content(p, text(size: 0.8em, etiq))
    }

    line((0.32, 0.5), (1.68, 0.5), stroke: 0.85pt)
    som((0, 0.5), $u$)
    som((2, 0.5), $v$)
    content((1, -0.15), text(size: 0.8em, fill: luma(40%))[arête $e$ de $G_0$])

    content((3.3, 0.5), $arrow.r.bar.long$)

    line((4.6, 0.2), (6.6, 0.2), stroke: 0.85pt)
    line((4.6, 0.2), (5.6, 1.55), stroke: 0.85pt + c-bleu)
    line((6.6, 0.2), (5.6, 1.55), stroke: 0.85pt + c-bleu)
    som((4.6, 0.2), $u$)
    som((6.6, 0.2), $v$)
    som((5.6, 1.55), $w_e$, fill: c-bleu-clair, stroke: 0.85pt + c-bleu)
    content((5.6, -0.35), text(size: 0.8em, fill: luma(40%))[triangle dans $G'$])
  }),
)

#let ex = exercice(
  meta: (
    titre: "Ensembles dominants",
    chapitres: ("graphes", "arbres", "decidabilite-et-classes-de-complexite"),
    competences: ("certificat-classe-np", "reduction-polynomiale", "np-completude"),
    algorithmes: ("parcours-en-profondeur", "programmation-dynamique"),
    structures: ("graphe", "arbre", "liste"),
    langages: ("OCaml",),
    niveaux: ("MPI",),
    difficulte: 3,
    duree: (1, 0),
    mots-cles: (
      "ensemble dominant",
      "ensemble dominant connexe",
      "arbre couvrant",
      "théorème d'Ore",
      "programmation dynamique",
      "COUVERTURE",
      "DOMINANT",
      "NP-complet",
    ),
  ),
)[
  Soit $G = (S, A)$ un graphe fini simple non orienté à $n = |S|$ sommets. Lorsque $S ≠ ∅$, on note $Δ(G) = max_(s ∈ S) deg(s)$ son degré maximum. On appelle _ensemble dominant_ de $G$ toute partie $D ⊆ S$ telle que tout sommet de $S ∖ D$ possède au moins un voisin dans $D$, et _nombre de domination_ de $G$, noté $γ(G)$, le cardinal minimum d'un ensemble dominant de $G$.

  = NP-complétude de DOMINANT

  On appelle _couverture par sommets_ de $G = (S, A)$ toute partie $C ⊆ S$ telle que toute arête ${u, v} ∈ A$ possède au moins une extrémité dans $C$. On étudie les deux problèmes de décision suivants :

  #block(
    breakable: false,
    grid(
      columns: (1fr, 1fr),
      gutter: 1em,
      align: left + top,
      [#couverture() <pb-couverture>], [#dominant() <pb-dominant>],
    ),
  )

  #question(label: <q-dom-np>)[
    Montrer que @pb-dominant appartient à NP.
  ][
    Un certificat d'une instance $(G, k)$ avec $G = (S, A)$ est un sous-ensemble $D ⊆ S$, codé par un tableau de $n$ booléens de taille polynomiale en $|G|$. Le vérificateur contrôle que $|D| ≤ k$ et que chaque sommet hors de $D$ possède au moins un voisin dans $D$, en temps $cal(O)(|S| + |A|)$ (ou $cal(O)(|S|^2)$ en matrice d'adjacence), polynomial en $|G| + |k|$. Ainsi $#[@pb-dominant] ∈ "NP"$.
  ]

  #question(label: <q-dom-couv-lien>)[
    On suppose $G$ sans sommet isolé. A-t-on une implication entre couverture par sommets et ensemble dominant ?
  ][
    Toute couverture par sommets de $G$ est un ensemble dominant de $G$ mais la réciproque est fausse

    Soit $C$ une couverture par sommets de $G$. Tout sommet $u ∈ S ∖ C$ n'est pas isolé, donc il est incident à au moins une arête ${u, v} ∈ A$. Comme $C$ couvre cette arête et que $u ∉ C$, on a $v ∈ C$, donc $u$ possède un voisin dans $C$. Ainsi $C$ est un ensemble dominant de $G$.

    Réciproquement, dans un triangle $K_3$, tout singleton ${u}$ est un ensemble dominant mais ne couvre pas l'arête opposée à $u$.
  ]

  #question(label: <q-dom-reduction>)[
    En admettant que @pb-couverture est NP-complet, montrer que @pb-dominant est NP-complet.

    // _Indication._ Retirer les sommets isolés de $G$, puis associer à chaque arête $e = {u, v}$ un nouveau sommet $w_e$ relié uniquement à $u$ et $v$.
  ][
    Soit $(G, k)$ une instance de @pb-couverture avec $G = (S, A)$.
    - Si $A = ∅$, la partie vide est une couverture par sommets de taille $0 ≤ k$ : on renvoie l'instance positive fixée $(K_1, 1)$ de @pb-dominant.
    - Sinon ($A ≠ ∅$), soit $G_0 = (S_0, A)$ le sous-graphe obtenu en retirant les sommets isolés de $G$. Comme un sommet isolé n'est incident à aucune arête, $G$ et $G_0$ possèdent exactement les mêmes couvertures par sommets de taille au plus $k$. On construit alors $G' = (S', A')$ depuis $G_0$ en ajoutant pour chaque arête $e = {u, v} ∈ A$ un nouveau sommet $w_e$ relié uniquement à $u$ et $v$, et l'on conserve $k' = k$ :
      $ S' = S_0 ⊔ {w_e mid(|) e ∈ A}, #sep A' = A ∪ union.big_(e = {u, v} ∈ A) {{u, w_e}, {v, w_e}}. $

      #dessin-gadget-dom

      Le graphe $G'$ compte $|S_0| + |A| ≤ |S| + |A|$ sommets et $3 |A|$ arêtes, donc la réduction s'effectue en temps $cal(O)(|S| + |A|)$, polynomial en $|G| + |k|$. Vérifions que $(G, k) ∈ #[@pb-couverture]^+ <==> (G', k) ∈ #[@pb-dominant]^+$ :
      #double-implication[
        Soit $C ⊆ S_0$ une couverture par sommets de $G_0$ de taille au plus $k$. Chaque sommet auxiliaire $w_e$ (pour $e = {u, v} ∈ A$) a pour voisins $u$ et $v$, dont au moins un appartient à $C$. De plus, tout sommet $u ∈ S_0$ est de degré au moins $1$ dans $G_0$, donc incident à au moins une arête ${u, v} ∈ A$ : comme $C$ couvre cette arête, $u ∈ C$ ou $v ∈ C$, si bien que $u$ est dominé par $C$. Ainsi $C$ est un ensemble dominant de $G'$ de taille au plus $k$.
      ][
        Soit $D ⊆ S'$ un ensemble dominant de $G'$ de taille au plus $k$. Pour chaque sommet auxiliaire $w_e ∈ D$ (avec $e = {u, v} ∈ A$), le voisinage fermé de $w_e$ dans $G'$ vaut ${u, v, w_e}$ et est inclus dans celui de $u$ (car $u$ est adjacent à $v$ et à $w_e$) : en remplaçant chaque $w_e ∈ D$ par $u$, on obtient donc un ensemble dominant $D' ⊆ S_0$ de $G'$ de taille $|D'| ≤ |D| ≤ k$. Pour toute arête $e = {u, v} ∈ A$, le sommet $w_e ∉ D'$ doit posséder un voisin dans $D'$, donc $u ∈ D'$ ou $v ∈ D'$. Ainsi $D'$ est une couverture par sommets de $G_0$, et donc de $G$, de taille au plus $k$.
      ]

    Comme @pb-couverture est NP-complet et $#[@pb-dominant] ∈ "NP"$ (@q-dom-np), @pb-dominant est NP-complet.
  ]

  = Résolution sur les arbres

  Bien que @pb-dominant soit NP-complet sur les graphes généraux, le calcul de $γ(t)$ s'effectue en temps linéaire sur les arbres par programmation dynamique. On représente un arbre enraciné non vide $t$ en OCaml par le type ```ocaml type arbre = N of arbre list```. Pour tout sous-arbre $t$ de racine $r$, on définit les trois quantités :
  - $a(t)$ : taille minimale d'un ensemble dominant de $t$ contenant $r$
  - $b(t)$ : taille minimale d'un ensemble dominant de $t$ ne contenant pas $r$ (et $+∞$ s'il n'en existe aucun)
  - $c(t)$ : taille minimale d'une partie $D$ des sommets de $t$ ne contenant pas $r$ et dominant tous les sommets de $t$ sauf éventuellement $r$

  #question(label: <q-dom-arbre-rec>)[
    Donner les valeurs de $a(t)$, $b(t)$ et $c(t)$ lorsque $t$ est réduit à une feuille (`N []`), puis établir des relations de récurrence exprimant $(a(t), b(t), c(t))$ en fonction des triplets $(a(t_i), b(t_i), c(t_i))$ des fils $t_1, …, t_k$ ($k ≥ 1$) de $t$.
  ][
    Pour une feuille $t = #`N []`$, le seul ensemble dominant est ${r}$, et l'ensemble vide domine tous les sommets sauf $r$ :
    $ a(t) = 1, #sep b(t) = +∞, #sep c(t) = 0. $

    Considérons maintenant un nœud interne $t$ de fils $t_1, …, t_k$ ($k ≥ 1$), et notons $r_i$ la racine de $t_i$. Remarquons d'abord que $c(s) ≤ b(s)$ pour tout arbre $s$, car tout ensemble dominant $s$ sans sa racine domine a fortiori tous les sommets de $s$ sauf éventuellement sa racine.
    - Si $r ∈ D$, la racine $r$ domine chacun de ses fils $r_i$. Dans chaque sous-arbre $t_i$, la restriction de $D$ est soit un ensemble dominant contenant $r_i$ (de taille minimale $a(t_i)$), soit une partie ne contenant pas $r_i$ et dominant $t_i$ sauf éventuellement $r_i$ (de taille minimale $c(t_i)$). Réciproquement, toute combinaison de tels choix forme avec $r$ un ensemble dominant de $t$, d'où :
      $ a(t) = 1 + sum_(i = 1)^k min(a(t_i), c(t_i)). $
    - Si $r ∉ D$ et que l'on ne cherche pas à dominer $r$, chaque sous-arbre $t_i$ doit être dominé indépendamment de $r$, soit avec $r_i ∈ D$ (coût $a(t_i)$) soit avec $r_i ∉ D$ (coût $b(t_i)$), d'où :
      $ c(t) = sum_(i = 1)^k min(a(t_i), b(t_i)). $
    - Si $r ∉ D$ et que $r$ doit être dominé, au moins un fils $r_j$ doit appartenir à $D$ (coût $a(t_j)$ dans $t_j$), les autres sous-arbres $t_i$ ($i ≠ j$) devant simplement être dominés (coût $min(a(t_i), b(t_i))$). En minimisant sur le choix de $j ∈ ⟦1, k⟧$ :
      $
        b(t) = min_(1 ≤ j ≤ k) (a(t_j) + sum_(i ≠ j) min(a(t_i), b(t_i))) = c(t) + min_(1 ≤ j ≤ k) (a(t_j) - min(a(t_j), b(t_j))).
      $
  ]

  #question(label: <q-dom-arbre-ocaml>)[
    En déduire une fonction OCaml ```ocaml dom_arbre : arbre -> int``` calculant $γ(t)$ en temps $cal(O)(|t|)$ (où $|t|$ est le nombre de nœuds de $t$), et justifier sa complexité.
  ][
    D'après la @q-dom-arbre-rec, pour tout arbre $t$, $a(t) ≤ |t|$ est fini et $min(a(t), b(t))$ est donc toujours fini (avec $b = #`max_int`$ pour représenter $+∞$ sur une feuille, sans risque de débordement puisque `af - min af bf` est fini pour chaque fils `f`). On obtient ainsi $γ(t) = min(a(t), b(t))$ par un unique parcours en profondeur :

    #code-extrait(ocaml, ("aux", "dom_arbre"), language: "ocaml")

    La fonction `aux` visite chaque nœud de $t$ une unique fois et effectue un travail en temps constant par fils dans `List.fold_left`. Comme un arbre à $|t|$ nœuds possède $|t| - 1$ arêtes, la complexité totale est $cal(O)(|t|)$.
  ]

  = Bornes sur le nombre de domination

  #question(label: <q-dom-minoration>)[
    Montrer que si $S ≠ ∅$ et $Δ = Δ(G)$ alors $γ(G) ≥ n / (Δ + 1)$.
  ][
    Chaque sommet $s ∈ S$ appartient à son propre voisinage fermé $N[s] = {s} ∪ N(s)$, de taille $deg(s) + 1 ≤ Δ + 1$. Soit $D$ un ensemble dominant de $G$. Tout sommet de $S$ appartient à $N[s]$ pour au moins un $s ∈ D$, donc $S = union.big_(s ∈ D) N[s]$ et :
    $ n = |S| ≤ sum_(s ∈ D) |N[s]| ≤ (Δ + 1) |D|. $
    En appliquant cette inégalité à un ensemble dominant de taille minimale, on obtient $γ(G) ≥ n / (Δ + 1)$.
  ]

  #question(label: <q-dom-chemin>)[
    Déterminer $γ(P_n)$ pour un chemin $P_n$ à $n ≥ 1$ sommets.
  ][
    Notons $0, 1, …, n - 1$ les sommets successifs de $P_n$. Pour $n = 1$, $γ(P_1) = 1 = ceil(1 / 3)$. Pour $n ≥ 2$, on a $Δ(P_n) ≤ 2$, donc $γ(P_n) ≥ ceil(n / 3)$ d'après la @q-dom-minoration.

    Réciproquement, posons $D = {3 j + 1 mid(|) 0 ≤ j < floor(n / 3)} ∪ R$ où $R = ∅$ si $n ≡ 0 mod 3$ et $R = {n - 1}$ sinon.
    - Si $n = 3 q$ ($q ≥ 1$), chaque sommet $3 j + 1$ ($0 ≤ j < q$) domine ${3 j, 3 j + 1, 3 j + 2}$, donc $D$ domine $⟦0, 3 q - 1⟧$ avec $|D| = q = ceil(n / 3)$.
    - Si $n = 3 q + 1$ ($q ≥ 0$), $D without {3 q}$ domine $⟦0, 3 q - 1⟧$ et $3 q$ domine lui-même, donc $D$ domine $P_n$ avec $|D| = q + 1 = ceil(n / 3)$.
    - Si $n = 3 q + 2$ ($q ≥ 0$), $D without {3 q + 1}$ domine $⟦0, 3 q - 1⟧$ et $3 q + 1$ domine ${3 q, 3 q + 1}$, donc $D$ domine $P_n$ avec $|D| = q + 1 = ceil(n / 3)$.

    Dans tous les cas, $γ(P_n) = ceil(n / 3)$.
    #dessin-chemin-dom
  ]

  #question(label: <q-dom-ore-connexe>)[
    On suppose $G$ connexe et $n ≥ 2$. À l'aide d'un arbre couvrant de $G$, montrer qu'il existe une partition $S = D_0 ⊔ D_1$ en deux ensembles dominants de $G$, puis en déduire $γ(G) ≤ floor(n / 2)$.
  ][
    Soit $T$ un arbre couvrant de $G$ enraciné en un sommet $r ∈ S$. Notons $D_0$ l'ensemble des sommets à distance paire de $r$ dans $T$ et $D_1$ l'ensemble des sommets à distance impaire de $r$ dans $T$, de sorte que $S = D_0 ⊔ D_1$.
    - Tout sommet $u ∈ D_1$ possède un père dans $T$, qui appartient à $D_0$.
    - Tout sommet $u ∈ D_0 ∖ {r}$ possède un père dans $T$, qui appartient à $D_1$. Quant à $r$, comme $n ≥ 2$ et $T$ est connexe, $r$ possède au moins un fils dans $T$, qui appartient à $D_1$.

    Ainsi $D_0$ et $D_1$ sont deux ensembles dominants de $T$, donc de $G$. Comme $|D_0| + |D_1| = n$, l'un des deux a pour cardinal au plus $floor(n / 2)$, d'où $γ(G) ≤ floor(n / 2)$.
  ]

  #question(label: <q-dom-ore>)[
    Étendre l'inégalité $γ(G) ≤ floor(n / 2)$ à tout graphe sans sommet isolé, puis donner une famille infinie de graphes connexes pour lesquels $γ(G) = floor(n / 2)$.
  ][
    Si $G$ ne possède aucun sommet isolé, chacune de ses composantes connexes $C_1, …, C_r$ vérifie $|C_i| ≥ 2$. En appliquant la @q-dom-ore-connexe à chaque sous-graphe induit $G[C_i]$, on obtient un ensemble dominant $D_i$ de $G[C_i]$ de taille au plus $floor(|C_i| / 2)$. L'union $union.big_(i = 1)^r D_i$ domine $G$ et a pour cardinal au plus :
    $ sum_(i = 1)^r floor(|C_i| / 2) ≤ floor(1 / 2 sum_(i = 1)^r |C_i|) = floor(n / 2). $

    Pour $k ≥ 1$, considérons le graphe $G_k$ obtenu à partir d'un chemin $(u_1, …, u_k)$ en attachant à chaque sommet $u_i$ une nouvelle feuille $v_i$ (de sorte que $n = 2 k$ et $G_k$ est connexe). Pour dominer $v_i$, tout ensemble dominant $D$ doit contenir $v_i$ ou $u_i$. Les $k$ paires ${u_i, v_i}$ étant deux à deux disjointes, on a $|D| ≥ k = floor(n / 2)$. Comme ${u_1, …, u_k}$ est dominant, $γ(G_k) = k = floor(n / 2)$.
  ]

  = Ensembles dominants connexes et arbres couvrants

  Lorsque $G$ est connexe et non vide, un ensemble dominant $D$ est dit _connexe_ si le sous-graphe induit $G[D]$ est connexe (et non vide). On note $γ_c (G)$ le cardinal minimum d'un ensemble dominant connexe de $G$.

  #question(label: <q-dom-connexe-feuilles>)[
    On suppose $G$ connexe et $n ≥ 3$, et l'on note $f(G)$ le nombre maximum de feuilles (sommets de degré $1$) d'un arbre couvrant de $G$. Montrer que :
    $ γ_c (G) + f(G) = n. $
  ][
    Démontrons les deux inégalités séparément.
    - Soit $T$ un arbre couvrant de $G$ possédant $f(G)$ feuilles, et soit $D$ l'ensemble des sommets internes de $T$ (de degré au moins $2$ dans $T$), de cardinal $n - f(G)$. Comme $n ≥ 3$, $T$ n'est pas réduit à une unique arête, donc aucune feuille de $T$ n'est adjacente dans $T$ à une autre feuille. Chaque feuille de $T$ possède donc son unique voisin dans $D$, si bien que $D$ domine $G$. De plus, $T[D]$ s'obtient à partir de l'arbre $T$ en retirant ses feuilles (et au moins un sommet interne existe puisque $n ≥ 3$), donc $T[D]$ est connexe et non vide, et par suite $G[D]$ aussi. Ainsi $γ_c (G) ≤ |D| = n - f(G)$, soit $γ_c (G) + f(G) ≤ n$.

    - Réciproquement, soit $D$ un ensemble dominant connexe de $G$ de taille $γ_c (G)$ (avec $D ≠ ∅$). Soit $T_D$ un arbre couvrant du sous-graphe connexe $G[D]$. Pour chaque sommet $v ∈ S ∖ D$, $v$ possède au moins un voisin $p(v) ∈ D$ : on ajoute à $T_D$ l'arête ${v, p(v)}$ pour chaque $v ∈ S ∖ D$. Le graphe $T$ ainsi obtenu est connexe, couvre $S$ et comporte $(|D| - 1) + (n - |D|) = n - 1$ arêtes : c'est donc un arbre couvrant de $G$. Comme chaque sommet de $S ∖ D$ est de degré $1$ dans $T$, $T$ compte au moins $n - |D|$ feuilles, d'où $f(G) ≥ n - γ_c (G)$, soit $γ_c (G) + f(G) ≥ n$.

    #underline[Remarque] : pour $n = 2$ ($G = K_2$), on a $γ_c (K_2) = 1$ et $f(K_2) = 2$, car les deux feuilles de $K_2$ sont adjacentes entre elles.
  ]

  #question(label: <q-dom-connexe-arbre-borne>)[
    Montrer que dans tout arbre $T$ à $n ≥ 2$ sommets de degré maximum au plus $Δ$ ($Δ ≥ 2$), le nombre $k$ de sommets internes vérifie $k ≥ (n - 2) / (Δ - 1)$.
  ][
    Les $n - k$ feuilles de $T$ sont de degré $1$ et les $k$ sommets internes sont de degré au plus $Δ$. Par le lemme des poignées de main appliqué aux $n - 1$ arêtes de $T$ :
    $ 2 (n - 1) = sum_(s ∈ S) deg_T (s) ≤ (n - k) · 1 + k · Δ = n + (Δ - 1) k. $
    On en déduit $(Δ - 1) k ≥ n - 2$, soit $k ≥ (n - 2) / (Δ - 1)$.
  ]

  #question(label: <q-dom-connexe-borne>)[
    En déduire que pour tout graphe connexe non vide $G$ de degré maximum au plus $Δ$ ($Δ ≥ 2$), on a $γ_c (G) ≥ (n - 2) / (Δ - 1)$.
  ][
    Si $n = 1$, $γ_c (G) = 1 > -1 / (Δ - 1)$. Si $n = 2$, $γ_c (G) = 1 ≥ 0$. Si $n ≥ 3$, d'après la @q-dom-connexe-feuilles, $γ_c (G) = n - f(G)$ est le nombre de sommets internes d'un arbre couvrant $T$ de $G$ ayant $f(G)$ feuilles. Comme $T$ est un sous-graphe de $G$, son degré maximum est au plus $Δ$, et la @q-dom-connexe-arbre-borne donne $γ_c (G) ≥ (n - 2) / (Δ - 1)$.
  ]

  #question(label: <q-dom-comparaison>)[
    Montrer que pour tout graphe connexe non vide $G$, on a :
    $ γ(G) ≤ γ_c (G) ≤ 3 γ(G) - 2. $
    Donner une famille infinie de graphes connexes pour lesquels $γ_c (G) = 3 γ(G) - 2$.
  ][
    Tout ensemble dominant connexe est en particulier dominant, donc $γ(G) ≤ γ_c (G)$.

    Posons $k = γ(G)$ et partons d'un ensemble dominant $D_0$ de $G$ de cardinal $k$. On construit une suite finie d'ensembles dominants $D_0 ⊂ D_1 ⊂ …$ en notant $c_i ≥ 1$ le nombre de composantes connexes de $G[D_i]$. Tant que $c_i ≥ 2$, comme $G$ est connexe, il existe des chemins dans $G$ reliant deux composantes connexes distinctes de $G[D_i]$ : choisissons un tel chemin $P = (u_0, u_1, …, u_ℓ)$ de longueur $ℓ$ minimale, avec $u_0 ∈ C_1$ et $u_ℓ ∈ C_2$ ($C_1 ≠ C_2$ composantes de $G[D_i]$).

    Par minimalité de $ℓ$, les sommets internes $u_1, …, u_(ℓ - 1)$ n'appartiennent pas à $D_i$. Supposons par l'absurde que $ℓ ≥ 4$. Comme $u_2 ∉ D_i$ et $D_i$ domine $G$, $u_2$ possède un voisin $v ∈ D_i$.
    - Si $v ∈ C_1$, le chemin $(v, u_2, …, u_ℓ)$ relie $C_1$ à $C_2$ avec une longueur $ℓ - 1 < ℓ$, contradiction.
    - Si $v ∉ C_1$, le chemin $(u_0, u_1, u_2, v)$ relie $C_1$ à la composante de $v$ avec une longueur $3 < ℓ$, contradiction.

    Ainsi $ℓ ≤ 3$, et $P$ comporte au plus $2$ sommets internes. En posant $D_(i + 1) = D_i ∪ {u_1, …, u_(ℓ - 1)}$, on réunit $C_1$ et $C_2$ dans une même composante connexe de $G[D_(i + 1)]$ sans scinder aucune composante existante, donc $c_(i + 1) ≤ c_i - 1$ et $|D_(i + 1)| ≤ |D_i| + 2$.

    Comme $c_0 ≤ |D_0| = k$, le processus se termine en $t ≤ k - 1$ étapes avec $c_t = 1$, c'est-à-dire un ensemble dominant connexe $D_t$ de taille :
    $ |D_t| ≤ k + 2 t ≤ k + 2 (k - 1) = 3 k - 2. $

    Pour $k ≥ 1$, le chemin $P_(3 k)$ à $3 k$ sommets vérifie $γ(P_(3 k)) = k$ (@q-dom-chemin). Par ailleurs, tout sous-graphe connexe de $P_(3 k)$ est un intervalle $⟦a, b⟧ ⊆ ⟦0, 3 k - 1⟧$ : pour dominer $0$ et $3 k - 1$, il doit vérifier $a ≤ 1$ et $b ≥ 3 k - 2$, donc contenir au moins $(3 k - 2) - 1 + 1 = 3 k - 2$ sommets (taille atteinte par $⟦1, 3 k - 2⟧$). D'où $γ_c (P_(3 k)) = 3 k - 2 = 3 γ(P_(3 k)) - 2$.
  ]

  #question(label: <q-dom-arbre-connexe>)[
    Déterminer $γ_c (T)$ lorsque $T$ est un arbre à $n ≥ 1$ sommets, et décrire un algorithme calculant $γ_c (T)$ en temps $cal(O)(n)$.
  ][
    Si $n ≤ 2$, tout singleton est un ensemble dominant connexe, donc $γ_c (T) = 1$. Si $n ≥ 3$, $T$ est son propre et unique arbre couvrant, donc $f(T)$ est le nombre de feuilles de $T$. D'après la @q-dom-connexe-feuilles, $γ_c (T) = n - f(T)$ est exactement le nombre de sommets de $T$ de degré au moins $2$.

    Lorsque $T$ est donné par ses listes d'adjacence, on renvoie $1$ si $n ≤ 2$, et sinon on compte les sommets dont la liste d'adjacence est de longueur au moins $2$. Comme $T$ possède $n - 1$ arêtes, ce calcul s'effectue en temps $cal(O)(n)$.
  ]
]
