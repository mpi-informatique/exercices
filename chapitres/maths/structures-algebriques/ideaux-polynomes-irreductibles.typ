#import "/load.typ": exercice, question, sep

#let ex = exercice(
  meta: (
    titre: "Irréductibles, Bézout et idéaux dans R[X]",
    chapitres: (
      "structures-algebriques",
      "polynomes-et-fractions-rationnelles",
    ),
    matiere: "mathématiques",
    niveaux: ("MP",),
    difficulte: 2,
    duree: (0, 20),
    mots-cles: (
      "polynôme irréductible",
      "algorithme d'Euclide",
      "identité de Bézout",
      "idéal principal",
    ),
  ),
)[
  On considère les polynômes $A = X^4 + 1$ et $B = X^4 + X^2 + 1$ de $RR[X]$.

  #question[
    Décomposer $A$ en produit de polynômes irréductibles dans $CC[X]$, puis dans $RR[X]$.
  ][
    Dans $CC$, les racines de $A$ sont les solutions de $z^4 = -1 = e^(i π)$, c'est-à-dire les quatre nombres complexes
    $ z_k = e^(i (π / 4 + k π / 2)), #sep k ∈ {0, 1, 2, 3}. $
    Ce sont deux paires de nombres complexes conjugués : $e^(± i π / 4)$ et $e^(± 3 i π / 4)$. La décomposition en facteurs irréductibles dans $CC[X]$ est donc
    $
      A = (X - e^(i π / 4))(X - e^(-i π / 4))(X - e^(3 i π / 4))(X - e^(-3 i π / 4)).
    $

    En regroupant les facteurs conjugués deux à deux et en utilisant $2 cos(π / 4) = sqrt(2)$ et $2 cos(3 π / 4) = -sqrt(2)$, on obtient dans $RR[X]$ :
    $ A = (X^2 - sqrt(2) X + 1)(X^2 + sqrt(2) X + 1). $
    Ces deux facteurs de degré $2$ ont pour discriminant $Δ = 2 - 4 = -2 < 0$, donc ils sont irréductibles dans $RR[X]$.

    _Autre méthode dans $RR[X]$._ On peut aussi compléter le carré directement :
    $
      X^4 + 1 = (X^2 + 1)^2 - 2 X^2 = (X^2 - sqrt(2) X + 1)(X^2 + sqrt(2) X + 1).
    $

    #underline[Remarque] : $A$ n'a aucune racine réelle mais n'est pas irréductible dans $RR[X]$, contrairement aux polynômes de degré $2$ ou $3$.
  ]

  #question[
    Décomposer $B$ en produit de polynômes irréductibles dans $RR[X]$.
  ][
    En complétant le carré comme ci-dessus,
    $ B = X^4 + X^2 + 1 = (X^2 + 1)^2 - X^2 = (X^2 - X + 1)(X^2 + X + 1). $
    Les deux facteurs sont de degré $2$ et de discriminant $Δ = 1 - 4 = -3 < 0$, donc ils sont irréductibles dans $RR[X]$.
  ]

  #question[
    En déduire que $A$ et $B$ sont premiers entre eux, puis déterminer explicitement un couple $(U, V) ∈ RR[X]^2$ tel que $A U + B V = 1$.
  ][
    D'après les deux questions précédentes, les facteurs irréductibles unitaires de $A$ et $B$ dans $RR[X]$ sont deux à deux distincts, donc $op("PGCD")(A, B) = 1$.

    Appliquons l'algorithme d'Euclide à $B$ et $A$ :
    $ B = 1 · A + X^2, #sep A = X^2 · X^2 + 1. $
    En remontant, on obtient
    $ 1 = A - X^2 · X^2 = A - X^2 (B - A) = (X^2 + 1) A - X^2 B. $
    Le couple $(U, V) = (X^2 + 1, -X^2)$ convient (vérification : $(X^2 + 1)(X^4 + 1) - X^2(X^4 + X^2 + 1) = 1$).
  ]

  #question[
    On pose $I = A RR[X]$ et $J = B RR[X]$. Déterminer le générateur unitaire de l'idéal somme $I + J$ et celui de l'idéal intersection $I ∩ J$.
  ][
    Dans $RR[X]$, tout idéal est principal. On a $I + J = op("PGCD")(A, B) RR[X]$ et $I ∩ J = op("PPCM")(A, B) RR[X]$ :
    - D'après la question précédente, $1 = U A + V B ∈ I + J$, donc $I + J = RR[X]$, dont le générateur unitaire est $1$.
    - Comme $A$ et $B$ sont unitaires et premiers entre eux, leur PPCM unitaire vaut $A B$. En effet, l'inclusion $A B RR[X] ⊂ I ∩ J$ est immédiate, et réciproquement si $P ∈ I ∩ J$ alors $A ∣ P$ et $B ∣ P$, donc $A B ∣ P$ par le lemme de Gauss puisque $op("PGCD")(A, B) = 1$. Le générateur unitaire de $I ∩ J$ est donc
      $ A B = (X^4 + 1)(X^4 + X^2 + 1) = X^8 + X^6 + 2 X^4 + X^2 + 1. $
  ]
]
