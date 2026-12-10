#import "/load.typ": double-implication, exercice, pb, question, theoremes
#import theoremes: probleme

#let ex = exercice(
  meta: (
    titre: "Problème de correspondance de Post",
    chapitres: ("decidabilite-et-classes-de-complexite", "grammaires-non-contextuelles"),
    competences: ("reduction-indecidabilite",),
    difficulte: 3,
    niveaux: ("MPI",),
    duree: (0, 45),
  ),
)[
  On admet que le _problème de correspondance de Post_ est indécidable :
  #probleme[PCP][
    - Instance : des couples de mots *non vides* $(u_1, v_1), …, (u_n, v_n)$ sur un alphabet fini $Σ$.
    - Question : existe-t-il une suite d'indices $i_1, …, i_m ∈ ⟦1, n⟧$ ($m ≥ 1$) telle que $u_(i_1) … u_(i_m) = v_(i_1) … v_(i_m)$ ?
  ] <pb-pcp>

  #question[
    Montrer que $((a, b a a), (a b, a a), (b b a, b b))$ est une instance positive de @pb-pcp.
  ][
    La suite d'indices $(3, 2, 3, 1)$ convient :
    $ u_3 u_2 u_3 u_1 = b b a · a b · b b a · a = b b a a b b b a a = b b · a a · b b · b a a = v_3 v_2 v_3 v_1 $
  ]

  On définit une variante de @pb-pcp imposant le premier couple (on suppose que $Σ$ ne contient ni `*` ni `$`) :
  #probleme[MPCP][
    - Instance : des couples de mots non vides $(u_1, v_1), …, (u_n, v_n)$ sur $Σ$.
    - Question : existe-t-il une suite d'indices $i_1, …, i_m ∈ ⟦1, n⟧$ ($m ≥ 1$) telle que $i_1 = 1$ et $u_(i_1) … u_(i_m) = v_(i_1) … v_(i_m)$ ?
  ] <pb-mpcp>

  #question[
    Montrer que $#[@pb-pcp] ≤_T #[@pb-mpcp]$. En déduire que @pb-mpcp est indécidable.
  ][
    En disposant d'un algorithme `mpcp` qui décide @pb-mpcp, pour décider une instance $((u_1, v_1), …, (u_n, v_n))$ de @pb-pcp, il suffit d'appeler `mpcp` $n$ fois en plaçant successivement chaque couple $(u_k, v_k)$ en première position, et de renvoyer `true` si au moins un appel renvoie `true`. Comme @pb-pcp est indécidable, @pb-mpcp l'est également.
  ]

  #question[
    Montrer que $#[@pb-mpcp] ≤_m #[@pb-pcp]$.
  ][
    Pour un mot non vide $w = a_1 … a_k ∈ Σ^+$, on définit sur l'alphabet $Σ ∪ {"*", "\$"}$ les mots :
    $
      "*" w = "*" a_1 "*" a_2 … "*" a_k, quad w "*" = a_1 "*" a_2 "*" … a_k "*", quad "*" w "*" = "*" a_1 "*" … "*" a_k "*"
    $
    À partir d'une instance $((u_1, v_1), …, (u_n, v_n))$ de @pb-mpcp, on construit l'instance de @pb-pcp composée des couples :
    - $("*" u_i, v_i "*")$ pour chaque $i ∈ ⟦1, n⟧$
    - $("*" u_1, "*" v_1 "*")$ (couple de départ)
    - $("*" "\$", "\$")$ (couple de fin)

    Cette transformation est calculable. Vérifions l'équivalence :
    #double-implication[
      Si $u_1 u_(i_2) … u_(i_m) = v_1 v_(i_2) … v_(i_m)$ alors l'enchaînement $("*" u_1, "*" v_1 "*"), ("*" u_(i_2), v_(i_2) "*"), …, ("*" u_(i_m), v_(i_m) "*"), ("*" "\$", "\$")$ forme le même mot en haut et en bas (chaque lettre est entourée de `*` et le mot se termine par `*$`).
    ][
      Réciproquement, considérons une solution minimale de l'instance de @pb-pcp construite. Le premier couple doit avoir la même première lettre en haut et en bas : comme seul $("*" u_1, "*" v_1 "*")$ commence par `*` sur les deux faces (les couples $("*" u_i, v_i "*")$ commençant par `*` en haut et une lettre de $Σ$ en bas, et $("*" "\$", "\$")$ par `*` et `$`), la suite commence forcément par $("*" u_1, "*" v_1 "*")$. De même, les autres couples se terminent tous par une lettre de $Σ$ en haut et `*` en bas, donc seul $("*" "\$", "\$")$ se termine par la même lettre (`$`) sur les deux faces. Comme `$` n'apparaît nulle part ailleurs, la minimalité assure que $("*" "\$", "\$")$ apparaît uniquement en dernière position. En supprimant les symboles `*` et `$` de la solution obtenue, on retrouve une solution de @pb-mpcp commençant par $(u_1, v_1)$.
    ]
  ]

  On s'intéresse désormais à plusieurs problèmes de décision sur les grammaires non contextuelles :
  #grid(
    columns: (1fr, 1fr),
    column-gutter: 1em,
    row-gutter: 0.6em,
    align: top,
    [
      #probleme[AMBIGUÏTÉ][
        - Instance : une grammaire non contextuelle $G$.
        - Question : existe-t-il un mot ayant deux arbres de dérivation distincts dans $G$ ?
      ] <pb-ambiguite>
    ],
    [
      #probleme[INTERSECTION][
        - Instance : deux grammaires non contextuelles $G_1, G_2$.
        - Question : $cal(L)(G_1) ∩ cal(L)(G_2) ≠ ∅$ ?
      ] <pb-intersection>
    ],
    [
      #probleme[UNIVERSALITÉ][
        - Instance : une grammaire non contextuelle $G$ sur $Γ$.
        - Question : $cal(L)(G) = Γ^*$ ?
      ] <pb-universalite>
    ],
    [
      #probleme[ÉQUIVALENCE-GNC][
        - Instance : deux grammaires non contextuelles $G_1, G_2$.
        - Question : $cal(L)(G_1) = cal(L)(G_2)$ ?
      ] <pb-equiv-gnc>
    ],
  )

  #question(label: <q-pcp-ambiguite>)[
    À partir d'une instance $((u_1, v_1), …, (u_n, v_n))$ de @pb-pcp sur $Σ$, on choisit $n$ lettres fraîches $A = {a_1, …, a_n}$ (disjointes de $Σ$) et on définit sur $Γ = Σ ∪ A$ les deux grammaires $G_U$ (d'axiome $U$) et $G_V$ (d'axiome $V$) par les règles :
    $ U ⟶ u_i U a_i ∣ u_i a_i, quad V ⟶ v_i V a_i ∣ v_i a_i quad (i ∈ ⟦1, n⟧) $
    Montrer que @pb-intersection et @pb-ambiguite sont indécidables.
  ][
    La grammaire $G_U$ engendre $L_U = {u_(i_1) … u_(i_m) a_(i_m) … a_(i_1) mid(|) m ≥ 1, thick i_1, …, i_m ∈ ⟦1, n⟧}$ et $G_V$ engendre $L_V = {v_(i_1) … v_(i_m) a_(i_m) … a_(i_1) mid(|) m ≥ 1, thick i_1, …, i_m ∈ ⟦1, n⟧}$.
    - *Indécidabilité de @pb-intersection.* Comme $Σ ∩ A = ∅$, la décomposition d'un mot de $L_U$ ou $L_V$ en un préfixe de $Σ^+$ et un suffixe de $A^+$ est unique. Un mot appartient donc à $L_U ∩ L_V$ si et seulement s'il existe $i_1, …, i_m$ ($m ≥ 1$) tels que $u_(i_1) … u_(i_m) = v_(i_1) … v_(i_m)$. La construction de $(G_U, G_V)$ étant calculable, on obtient $#[@pb-pcp] ≤_m #[@pb-intersection]$, donc @pb-intersection est indécidable.
    - *Indécidabilité de @pb-ambiguite.* On forme la grammaire $G$ d'axiome $S$ en réunissant les règles de $G_U$ et $G_V$ et en ajoutant $S ⟶ U ∣ V$. Dans $G_U$ comme dans $G_V$, le suffixe de lettres de $A$ détermine de manière unique la suite d'indices $(i_1, …, i_m)$ et donc l'arbre de dérivation. Un mot possède ainsi deux arbres de dérivation distincts dans $G$ si et seulement s'il appartient à $L_U ∩ L_V$. On obtient $#[@pb-pcp] ≤_m #[@pb-ambiguite]$, donc @pb-ambiguite est indécidable.
  ]

  #question(label: <q-pcp-universalite>)[
    Avec les notations de @q-pcp-ambiguite :
    + Montrer que $overline(L_U) = Γ^* ∖ L_U$ est non-contextuel et que l'on peut construire effectivement une grammaire l'engendrant à partir de $u_1, …, u_n$.

      _Indication._ Décomposer $overline(L_U)$ en trois cas selon qu'un mot n'appartient pas à $Σ^+ A^+$, possède un surplus dans $Σ^+$ après correspondance complète avec $A^+$, ou présente une première discordance sur un bloc $u_i$ (on observera que $R_i = Σ^* ∖ u_i Σ^*$ est régulier).
    + En déduire que @pb-universalite et @pb-equiv-gnc sont indécidables.
  ][
    + Montrons que $overline(L_U) = L_0 ∪ L_"long" ∪ L_"disc"$, où :
      - $L_0 = Γ^* ∖ Σ^+ A^+$ est régulier (complémentaire d'un langage régulier), donc on peut construire effectivement une grammaire non contextuelle pour $L_0$
      - $L_"long" = {u_(i_1) … u_(i_m) r a_(i_m) … a_(i_1) mid(|) m ≥ 1, thick r ∈ Σ^+}$, engendré par $S_"long" ⟶ u_i S_"long" a_i ∣ u_i X a_i$ ($i ∈ ⟦1, n⟧$) et $X ⟶ σ X ∣ σ$ ($σ ∈ Σ$)
      - $L_"disc" = {u_(i_1) … u_(i_k) r y' a_(i_(k + 1)) a_(i_k) … a_(i_1) mid(|) k ≥ 0, thick r ∈ R_(i_(k + 1)), thick y' ∈ A^*}$ où $R_j = Σ^* ∖ u_j Σ^*$ est régulier (donc engendré par une grammaire régulière d'axiome $N_j$ constructible depuis $u_j$) : $L_"disc"$ est engendré par $S_"disc" ⟶ u_i S_"disc" a_i ∣ N_i Y a_i$ ($i ∈ ⟦1, n⟧$) et $Y ⟶ a_i Y ∣ ε$

      Vérifions l'égalité par double inclusion :
      #double-implication[
        Soit $w ∈ overline(L_U)$. Si $w ∉ Σ^+ A^+$ alors $w ∈ L_0$. Sinon $w = x y$ avec $x ∈ Σ^+$ et $y = a_(i_m) … a_(i_1) ∈ A^+$ ($m ≥ 1$). Soit $k ∈ ⟦0, m⟧$ maximal tel que $u_(i_1) … u_(i_k)$ soit préfixe de $x$, et écrivons $x = u_(i_1) … u_(i_k) r$ avec $r ∈ Σ^*$. Si $k = m$ alors $r ≠ ε$ (car $w ∉ L_U$), donc $w ∈ L_"long"$. Si $k < m$ alors, par maximalité de $k$, $u_(i_(k + 1))$ n'est pas préfixe de $r$, d'où $r ∈ R_(i_(k + 1))$ et $w ∈ L_"disc"$ (avec $y' = a_(i_m) … a_(i_(k + 2))$).
      ][
        Clairement $L_0 ⊂ overline(L_U)$ car $L_U ⊂ Σ^+ A^+$. Par unicité du découpage entre $Σ^*$ et $A^*$, un mot de $L_"long"$ de suffixe $a_(i_m) … a_(i_1)$ a un préfixe dans $Σ^*$ strictement plus long que $u_(i_1) … u_(i_m)$, donc n'appartient pas à $L_U$. De même, si un mot $u_(i_1) … u_(i_k) r y' a_(i_(k + 1)) a_(i_k) … a_(i_1) ∈ L_"disc"$ appartenait à $L_U$ alors son préfixe dans $Σ^*$ serait de la forme $u_(i_1) … u_(i_k) u_(i_(k + 1)) … u_(i_m)$, ce qui imposerait $r ∈ u_(i_(k + 1)) Σ^*$ : contradiction avec $r ∈ R_(i_(k + 1))$.
      ]
      Par stabilité par union des grammaires non contextuelles, on construit effectivement une grammaire $G_(overline(U))$ engendrant $overline(L_U)$.

    + On construit symétriquement une grammaire $G_(overline(V))$ engendrant $overline(L_V)$, puis par union une grammaire $G_"comp"$ telle que $cal(L)(G_"comp") = overline(L_U) ∪ overline(L_V) = overline(L_U ∩ L_V)$. Alors :
      $ cal(L)(G_"comp") = Γ^* <==> L_U ∩ L_V = ∅ <==> ((u_1, v_1), …, (u_n, v_n)) ∈ overline(#[@pb-pcp])^+ $
      Cette construction réalise $overline(#[@pb-pcp]) ≤_m #[@pb-universalite]$. Comme @pb-pcp est indécidable, $overline(#[@pb-pcp])$ l'est aussi, donc @pb-universalite est indécidable. Enfin, en notant $G_(Γ^*)$ la grammaire fixe engendrant $Γ^*$ (règles $S_0 ⟶ γ S_0 ∣ ε$ pour $γ ∈ Γ$), l'application $G ⟼ (G, G_(Γ^*))$ réalise $#[@pb-universalite] ≤_m #[@pb-equiv-gnc]$, donc @pb-equiv-gnc est indécidable.
  ]

  #question[
    Parmi @pb-pcp, @pb-ambiguite, @pb-intersection, @pb-universalite et leurs complémentaires, lesquels sont semi-décidables ?
  ][
    - @pb-pcp est semi-décidable par énumération des suites finies non vides $(i_1, …, i_m)$ par longueur croissante.
    - @pb-ambiguite est semi-décidable par énumération des couples d'arbres de dérivation distincts $(T_1, T_2)$ de $G$ ayant le même mot de feuilles.
    - @pb-intersection est semi-décidable par énumération des mots $w ∈ Σ^*$ en testant $w ∈ cal(L)(G_1)$ et $w ∈ cal(L)(G_2)$ (décidable, par exemple par l'algorithme CYK).
    - Ces trois problèmes étant semi-décidables et indécidables, leurs complémentaires $overline(#[@pb-pcp])$, $overline(#[@pb-ambiguite])$ et $overline(#[@pb-intersection])$ ne sont pas semi-décidables.
    - En revanche, $overline(#[@pb-universalite])$ est semi-décidable (on énumère les mots $w ∈ Γ^*$ jusqu'à trouver $w ∉ cal(L)(G)$), tandis que @pb-universalite ne l'est pas (comme le confirme déjà $overline(#[@pb-pcp]) ≤_m #[@pb-universalite]$).
  ]
]
