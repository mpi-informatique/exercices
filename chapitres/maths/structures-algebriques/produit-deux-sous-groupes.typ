#import "/load.typ": double-implication, exercice, question, sep

#let ex = exercice(
  meta: (
    titre: "Produit de deux sous-groupes",
    chapitres: ("structures-algebriques", "groupe-symetrique"),
    matiere: "mathématiques",
    niveaux: ("MP",),
    difficulte: 2,
    duree: (0, 20),
    mots-cles: ("sous-groupe", "groupe symétrique", "cardinal", "fibres"),
  ),
)[
  Soit $(G, ·)$ un groupe d'élément neutre $e$, et soient $H$ et $K$ deux sous-groupes de $G$. On pose
  $
    H K = {h k mid(|) h ∈ H, #sep k ∈ K} #sep "et" #sep K H = {k h mid(|) k ∈ K, #sep h ∈ H}.
  $

  #question[
    Montrer que $H K$ est un sous-groupe de $G$ si et seulement si $H K = K H$.
  ][
    #double-implication[
      Supposons que $H K$ est un sous-groupe de $G$.

      Soit $x ∈ K H$ : il existe $k ∈ K$ et $h ∈ H$ tels que $x = k h$. Alors $x^(-1) = h^(-1) k^(-1) ∈ H K$ (puisque $H$ et $K$ sont des sous-groupes). Comme $H K$ est stable par passage à l'inverse, $x = (x^(-1))^(-1) ∈ H K$. Ainsi $K H ⊂ H K$.

      Réciproquement, soit $y ∈ H K$. Comme $H K$ est un sous-groupe, $y^(-1) ∈ H K$, donc il existe $h ∈ H$ et $k ∈ K$ tels que $y^(-1) = h k$. En inversant, $y = k^(-1) h^(-1) ∈ K H$. Ainsi $H K ⊂ K H$, d'où $H K = K H$.
    ][
      Supposons que $H K = K H$. Comme $e ∈ H$ et $e ∈ K$, on a $e = e · e ∈ H K$, donc $H K$ est non vide.

      Soient $x = h_1 k_1$ et $y = h_2 k_2$ deux éléments de $H K$, avec $h_1, h_2 ∈ H$ et $k_1, k_2 ∈ K$. Alors
      $ x y^(-1) = h_1 k_1 (h_2 k_2)^(-1) = h_1 (k_1 k_2^(-1)) h_2^(-1). $
      Comme $k_1 k_2^(-1) ∈ K$ et $h_2^(-1) ∈ H$, l'élément $(k_1 k_2^(-1)) h_2^(-1)$ appartient à $K H = H K$. Il existe donc $h_3 ∈ H$ et $k_3 ∈ K$ tels que $(k_1 k_2^(-1)) h_2^(-1) = h_3 k_3$. On en déduit
      $ x y^(-1) = (h_1 h_3) k_3 ∈ H K, $
      car $h_1 h_3 ∈ H$. Ainsi $H K$ est un sous-groupe de $G$.
    ]
  ]

  #question[
    Dans le groupe symétrique $frak(S)_3$, donner un exemple de deux sous-groupes $H$ et $K$ tels que $H K$ ne soit pas un sous-groupe de $frak(S)_3$.
  ][
    Prenons les deux sous-groupes d'ordre $2$ engendrés par deux transpositions distinctes :
    $ H = {"id", (1 thin 2)} #sep "et" #sep K = {"id", (1 thin 3)}. $
    On calcule $(1 thin 2) ∘ (1 thin 3) = (1 thin 3 thin 2)$ et $(1 thin 3) ∘ (1 thin 2) = (1 thin 2 thin 3)$. Par conséquent,
    $
      H K = {"id", (1 thin 2), (1 thin 3), (1 thin 3 thin 2)} #sep "et" #sep K H = {"id", (1 thin 2), (1 thin 3), (1 thin 2 thin 3)}.
    $
    Comme $H K ≠ K H$, l'ensemble $H K$ n'est pas un sous-groupe de $frak(S)_3$ (on constate aussi directement que $(1 thin 3 thin 2)^(-1) = (1 thin 2 thin 3) ∉ H K$).
  ]

  #question[
    On suppose désormais que $H$ et $K$ sont finis (sans supposer que $H K$ soit un sous-groupe). En considérant l'application $Φ : H × K ⟶ H K$ définie par $Φ(h, k) = h k$, montrer que
    $ abs(H K) = (abs(H) · abs(K)) / abs(H ∩ K). $

    _Indication._ Déterminer le cardinal de l'image réciproque $Φ^(-1) ({x})$ pour tout $x ∈ H K$.
  ][
    L'application $Φ : H × K ⟶ H K$ est surjective par définition de $H K$. Fixons $x ∈ H K$ et choisissons un antécédent $(h_0, k_0) ∈ H × K$ tel que $x = h_0 k_0$.

    Pour tout couple $(h, k) ∈ H × K$, on a
    $ Φ(h, k) = x <==> h k = h_0 k_0 <==> h_0^(-1) h = k_0 k^(-1). $
    Si cette égalité est vérifiée, l'élément commun $u = h_0^(-1) h = k_0 k^(-1)$ appartient à la fois à $H$ et à $K$, donc à $H ∩ K$, et l'on a $h = h_0 u$ et $k = u^(-1) k_0$.

    Réciproquement, pour tout $u ∈ H ∩ K$, le couple $(h_0 u, u^(-1) k_0)$ appartient à $H × K$ et vérifie $(h_0 u)(u^(-1) k_0) = h_0 k_0 = x$. De plus, l'application
    $
      ψ : H ∩ K & ⟶ Φ^(-1) ({x}) \
              u & ⟼ (h_0 u, u^(-1) k_0)
    $
    est injective (si $h_0 u = h_0 u'$ alors $u = u'$ par simplification à gauche) et surjective d'après ce qui précède : c'est donc une bijection.

    Chaque image réciproque $Φ^(-1) ({x})$ est donc de cardinal $abs(H ∩ K)$. Comme la famille $(Φ^(-1) ({x}))_(x ∈ H K)$ forme une partition de $H × K$, on obtient
    $
      abs(H) · abs(K) = abs(H × K) = ∑_(x ∈ H K) abs(Φ^(-1) ({x})) = abs(H K) · abs(H ∩ K),
    $
    d'où $abs(H K) = (abs(H) · abs(K)) / abs(H ∩ K)$ (le dénominateur est non nul car $e ∈ H ∩ K$).
  ]
]
