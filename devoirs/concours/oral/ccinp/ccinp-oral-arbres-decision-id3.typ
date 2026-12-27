#import "/load.typ": exercice, question, sep, theoremes
#import theoremes: algorithme
#import "@preview/tdtr:0.6.1": tidy-tree-graph

#let arbre-decision(..args) = tidy-tree-graph.with(
  text-size: 0.9em,
  spacing: (1.0em, 1.3em),
  node-inset: 0.25em,
  draw-node: (stroke: 0.5pt + black, fill: white),
  draw-edge: (marks: "-", stroke: 0.04em),
)(..args)

#let ex = exercice(
  meta: (
    titre: "Apprentissage supervisé, arbres de décision et ID3",
    chapitres: ("intelligence-artificielle", "arbres"),
    structures: ("arbre-binaire",),
    difficulte: 2,
    niveaux: ("MPI",),
    concours: (nom: "CCINP", annee: 2022, filiere: "MPI", oral: true),
    mots-cles: ("apprentissage supervisé", "arbre de décision", "entropie", "gain d'information", "ID3"),
  ),
  corrections: [
    - Algorithme 1 : dans l'énoncé d'origine, la deuxième condition indiquait « l'ensemble $A$ des attributs » au lieu de l'ensemble $D$.
  ],
)[
  On considère un problème d'apprentissage supervisé à deux classes dont les données d'apprentissage sont de la forme $Z = (bold(x)_i, y_i)_(i ∈ ⟦1, n⟧)$ avec $∀ i ∈ ⟦1, n⟧, #sep bold(x)_i ∈ BB^d, #sep y_i ∈ {+, -}$, où $d$ est le nombre d'attributs binaires d'un exemple et $BB = {"YES", "NO"}$ les valeurs possibles pour les attributs.

  Par exemple, le tableau ci-dessous est un échantillon $Z$ de données relatif aux infections à la COVID-19. La première colonne indique l'identifiant d'un exemple $bold(x)$ (qui comporte trois attributs $F$, $T$ et $R$) et la dernière colonne son étiquette $y$ (ici $I$).

  #align(center, table(
    columns: 5,
    align: center,
    inset: (x: 0.6em, y: 0.35em),
    table.header([ID], [Fièvre ($F$)], [Toux ($T$)], [Problèmes respiratoires ($R$)], [Infecté ($I$)]),
    [1], [NO], [NO], [NO], [$-$],
    [2], [YES], [YES], [YES], [$+$],
    [3], [YES], [YES], [NO], [$-$],
    [4], [YES], [NO], [YES], [$+$],
    [5], [YES], [YES], [YES], [$+$],
    [6], [NO], [YES], [NO], [$-$],
    [7], [YES], [NO], [YES], [$+$],
    [8], [YES], [NO], [YES], [$+$],
    [9], [NO], [YES], [YES], [$+$],
    [10], [YES], [YES], [NO], [$+$],
    [11], [NO], [YES], [NO], [$-$],
    [12], [NO], [YES], [YES], [$-$],
    [13], [NO], [YES], [YES], [$-$],
    [14], [YES], [YES], [NO], [$-$],
  ))

  #question[
    Rappeler le principe de l'apprentissage supervisé.
  ][
    En _apprentissage supervisé_, on dispose d'un jeu de données d'entraînement composé d'exemples décrits par leurs attributs et munis chacun d'une étiquette connue (ici une classe dans ${+, -}$). L'objectif est de construire à partir de cet échantillon un modèle (ou classifieur) capable de prédire l'étiquette de nouvelles données inconnues, tout en évitant le surapprentissage afin de généraliser correctement au-delà des exemples d'entraînement.
  ]

  #question[
    Dessiner l'arbre de décision obtenu en considérant successivement et dans l'ordre les attributs $F$, $T$ et $R$. Commenter.

    _On rappelle qu'un arbre de décision est un arbre binaire dont les nœuds internes sont étiquetés par les attributs et les feuilles par ${+, -}$. Les fils gauches correspondent à une réponse NO et les fils droits à une réponse YES._
  ][
    En partitionnant les $14$ exemples selon $F$, puis $T$, puis $R$ (fils gauche pour `NO`, fils droit pour `YES`), chaque feuille reçoit les exemples suivants :
    - `(NO, NO, NO)` : ${1 (-)}$ $⟶$ feuille $-$
    - `(NO, NO, YES)` : $∅$ (aucun exemple) $⟶$ on choisit la classe majoritaire du nœud parent `(NO, NO)`, soit $-$
    - `(NO, YES, NO)` : ${6 (-), 11 (-)}$ $⟶$ feuille $-$
    - `(NO, YES, YES)` : ${9 (+), 12 (-), 13 (-)}$ $⟶$ classe majoritaire $-$
    - `(YES, NO, NO)` : $∅$ $⟶$ classe majoritaire du parent `(YES, NO)`, soit $+$
    - `(YES, NO, YES)` : ${4 (+), 7 (+), 8 (+)}$ $⟶$ feuille $+$
    - `(YES, YES, NO)` : ${3 (-), 10 (+), 14 (-)}$ $⟶$ classe majoritaire $-$
    - `(YES, YES, YES)` : ${2 (+), 5 (+)}$ $⟶$ feuille $+$

    #align(center, arbre-decision[
      - $F$
        - $T$
          - $R$
            - $-$
            - $-$
          - $R$
            - $-$
            - $-$
        - $T$
          - $R$
            - $+$
            - $+$
          - $R$
            - $-$
            - $+$
    ])

    *Commentaires* :
    - Deux feuilles sont impures : les exemples $9$ ($+$) et $12, 13$ ($-$) ont les mêmes attributs `(NO, YES, YES)`, et les exemples $10$ ($+$) et $3, 14$ ($-$) ont les mêmes attributs `(YES, YES, NO)`. L'échantillon n'est donc pas parfaitement séparable par ces trois attributs : même un arbre complet commet au moins $2$ erreurs d'apprentissage sur $14$.
    - Deux combinaisons (`(NO, NO, YES)` et `(YES, NO, NO)`) ne contiennent aucun exemple, ce qui impose une règle par défaut (étiquette majoritaire du parent).
    - L'arbre obtenu est inutilement profond : tout le sous-arbre $F = "NO"$ prédit $-$ et tout le sous-arbre `(YES, NO)` prédit $+$. Un meilleur choix d'ordre des attributs (ou un élagage) produit un arbre beaucoup plus compact.
  ]

  L'entropie d'un ensemble $S$ d'exemples est définie par :
  $ H(S) = - n_+ / n log_2 (n_+ / n) - n_- / n log_2 (n_- / n) $
  où $n_+$, $n_-$ et $n$ désignent respectivement le nombre d'éléments de $S$ dont l'étiquette est $+$, le nombre d'éléments de $S$ dont l'étiquette est $-$ et le nombre total d'éléments de $S$. Dans le cas où $k = 0$, on prend la convention $k log_2(k) = 0$. Par exemple, l'entropie de l'ensemble de toutes les données $Z$ ci-dessus est $1,00$.

  Étant donné un attribut $A$, on définit le gain de $A$ par rapport à $S$ par :
  $ G(S, A) = H(S) - n_(A = "YES") / n H(S_(A = "YES")) - n_(A = "NO") / n H(S_(A = "NO")) $
  où $S_(A = "YES")$ désigne le sous-ensemble des éléments de $S$ dont l'attribut $A$ est `YES` et $n_(A = "YES")$ désigne son cardinal, de même pour `NO`, et $n$ désigne toujours le cardinal de $S$. Par exemple, $G(Z, F) = 0,26$, $G(Z, T) = 0,07$ et $G(Z, R) = 0,26$ (les valeurs données sont approchées au centième).

  Si l'on considère le sous-ensemble $Z_(F = "YES")$ des individus qui ont eu de la fièvre, et en supprimant l'attribut $F$, on obtient le sous-tableau ci-dessous. Le gain d'information de l'attribut $T$ est alors $G(Z_(F = "YES"), T) = 0,20$.

  #align(center, table(
    columns: 4,
    align: center,
    inset: (x: 0.6em, y: 0.35em),
    table.header([ID], [Toux ($T$)], [Problèmes respiratoires ($R$)], [Infecté ($I$)]),
    [2], [YES], [YES], [$+$],
    [3], [YES], [NO], [$-$],
    [4], [NO], [YES], [$+$],
    [5], [YES], [YES], [$+$],
    [7], [NO], [YES], [$+$],
    [8], [NO], [YES], [$+$],
    [10], [YES], [NO], [$+$],
    [14], [YES], [NO], [$-$],
  ))

  #question[
    Calculer le gain d'entropie $G(Z_(F = "YES"), R)$ de l'attribut problèmes respiratoires pour le sous-ensemble des individus qui ont eu de la fièvre.
  ][
    Notons $S = Z_(F = "YES")$. L'ensemble $S$ contient $8$ exemples dont $6$ étiquetés $+$ et $2$ étiquetés $-$, donc :
    $ H(S) = - 6 / 8 log_2 (6 / 8) - 2 / 8 log_2 (2 / 8) = - 3 / 4 (log_2 3 - 2) - 1 / 4 (-2) = 2 - 3 / 4 log_2 3 ≈ 0,811. $
    On partitionne ensuite $S$ selon l'attribut $R$ :
    - $S_(R = "YES")$ comporte $5$ exemples (ID $2, 4, 5, 7, 8$), tous étiquetés $+$, donc $H(S_(R = "YES")) = 0$
    - $S_(R = "NO")$ comporte $3$ exemples (ID $3, 10, 14$), dont $1$ étiqueté $+$ et $2$ étiquetés $-$, donc :
      $ H(S_(R = "NO")) = - 1 / 3 log_2 (1 / 3) - 2 / 3 log_2 (2 / 3) = log_2 3 - 2 / 3 ≈ 0,918. $

    On en déduit :
    $ G(S, R) = H(S) - 5 / 8 × 0 - 3 / 8 H(S_(R = "NO")) = (2 - 3 / 4 log_2 3) - 3 / 8 (log_2 3 - 2 / 3) = 9 / 4 - 9 / 8 log_2 3 ≈ 0,47. $
    Comme $G(Z_(F = "YES"), R) ≈ 0,47 > 0,20 = G(Z_(F = "YES"), T)$, l'algorithme ID3 choisira l'attribut $R$ plutôt que $T$ dans la branche $F = "YES"$.
  ]

  L'algorithme _Iterative Dichotomiser 3_ (ID3) peut être utilisé pour construire un arbre de décision. Pour l'appel initial, il suffit de prendre l'ensemble de tous les exemples pour $S_p$ et pour $S$, et l'ensemble de tous les attributs pour $D$.

  #algorithme[Algorithme ID3][
    + *Fonction* `ID3`($S_p$, $S$, $D$) :
      + *Si* l'ensemble des exemples $S$ est vide *alors*
        + *Retourner* `. . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .`
      + *Si* l'ensemble $D$ des attributs est vide *alors*
        + *Retourner* `. . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .`
      + *Si* tous les exemples de $S$ ont une même étiquette $y$ *alors*
        + *Retourner* `. . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .`
      + *Sinon* :
        + Soit $A ∈ D$ l'attribut de plus grand gain $G(S, A)$.
        + Construire et retourner l'arbre de racine $A$, de sous-arbre gauche `ID3`($S$, $S_(A = "NO")$, $D ∖ {A}$) et de sous-arbre droit `ID3`($S$, $S_(A = "YES")$, $D ∖ {A}$).
  ]

  #question[
    Indiquer comment compléter l'algorithme ID3 ci-dessus.
  ][
    Les trois cas de base renvoient une feuille :
    - *Si $S$ est vide* : retourner une feuille étiquetée par la classe majoritaire dans $S_p$ (l'ensemble des exemples du nœud parent, qui est non vide)
    - *Si $D$ est vide* : retourner une feuille étiquetée par la classe majoritaire dans $S$ (en tranchant arbitrairement en cas d'égalité)
    - *Si tous les exemples de $S$ ont une même étiquette $y$* : retourner une feuille étiquetée par $y$

    #underline[Remarque] : on peut aussi placer le test d'homogénéité (tous les exemples de $S$ ont la même étiquette $y$) avant le test $D = ∅$, ce qui donne le même résultat.
  ]
]
