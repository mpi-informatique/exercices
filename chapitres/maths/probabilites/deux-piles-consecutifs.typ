#import "/load.typ": exercice, question, sep

#let ex = exercice(
  meta: (
    titre: "Apparition de deux Piles consécutifs",
    chapitres: ("probabilites",),
    matiere: "mathématiques",
    niveaux: ("MP",),
    difficulte: 2,
    duree: (0, 25),
    mots-cles: ("probabilités totales", "continuité décroissante", "indépendance", "événement presque sûr"),
  ),
)[
  On lance indéfiniment une pièce donnant Pile avec probabilité $p ∈ ]0, 1[$ et Face avec probabilité $q = 1 - p$, les lancers étant mutuellement indépendants. On note $P_k$ l'événement « obtenir Pile au $k$-ième lancer ».

  Pour tout $n ∈ NN^*$, on note $A_n$ l'événement « ne jamais obtenir deux Piles consécutifs au cours des $n$ premiers lancers » et $a_n = bb(P)(A_n)$. On note également $A$ l'événement « ne jamais obtenir deux Piles consécutifs ».

  #question[
    Calculer $a_1$, $a_2$ et $a_3$.
  ][
    - Au cours d'un seul lancer, on ne peut pas obtenir deux Piles consécutifs, donc $A_1 = Ω$ et $a_1 = 1$.
    - Au cours des deux premiers lancers, le seul cas exclu est $P_1 ∩ P_2$, donc $a_2 = 1 - p^2$.
    - Au cours des trois premiers lancers, obtenir deux Piles consécutifs correspond à la réunion disjointe $(P_1 ∩ P_2) ∪ (overline(P_1) ∩ P_2 ∩ P_3)$, de probabilité $p^2 + q p^2$. On en déduit
      $ a_3 = 1 - p^2 - q p^2 = 1 - p^2 (1 + q). $
  ]

  #question[
    À l'aide du système complet d'événements $(overline(P_1), P_1 ∩ overline(P_2), P_1 ∩ P_2)$, montrer que pour tout $n ∈ NN^*$,
    $ a_(n + 2) = q a_(n + 1) + p q a_n. $
  ][
    Notons $A_(n + 1)^((2))$ l'événement « ne pas obtenir deux Piles consécutifs parmi les lancers $2, …, n + 2$ » et $A_n^((3))$ l'événement « ne pas obtenir deux Piles consécutifs parmi les lancers $3, …, n + 2$ ». Comme les lancers sont indépendants et de même probabilité $p$, on a $bb(P)(A_(n + 1)^((2))) = a_(n + 1)$ et $bb(P)(A_n^((3))) = a_n$.

    Examinons l'intersection de $A_(n + 2)$ avec chacun des trois événements du système complet :
    - $A_(n + 2) ∩ overline(P_1) = overline(P_1) ∩ A_(n + 1)^((2))$, où $overline(P_1)$ et $A_(n + 1)^((2))$ sont indépendants, donc $bb(P)(A_(n + 2) ∩ overline(P_1)) = q a_(n + 1)$
    - $A_(n + 2) ∩ (P_1 ∩ overline(P_2)) = P_1 ∩ overline(P_2) ∩ A_n^((3))$, où $P_1 ∩ overline(P_2)$ et $A_n^((3))$ sont indépendants, donc $bb(P)(A_(n + 2) ∩ P_1 ∩ overline(P_2)) = p q a_n$
    - $A_(n + 2) ∩ (P_1 ∩ P_2) = ∅$, donc $bb(P)(A_(n + 2) ∩ P_1 ∩ P_2) = 0$

    La formule des probabilités totales donne alors
    $ a_(n + 2) = q a_(n + 1) + p q a_n. $
  ]

  #question[
    Justifier que $bb(P)(A) = lim_(n → +∞) a_n$, puis montrer que $bb(P)(A) = 0$.

    _Indication._ On pourra utiliser la relation de récurrence précédente ou considérer les événements $B_k = P_(2 k - 1) ∩ P_(2 k)$ pour $k ∈ NN^*$.
  ][
    On a $A = inter.big_(n = 1)^(+∞) A_n$, et la suite $(A_n)_(n ≥ 1)$ est décroissante pour l'inclusion ($A_(n + 1) ⊂ A_n$). Par le théorème de continuité décroissante, $(a_n)$ converge et
    $ bb(P)(A) = lim_(n → +∞) a_n. $
    Notons $ℓ = bb(P)(A)$. En passant à la limite lorsque $n ⟶ +∞$ dans la relation $a_(n + 2) = q a_(n + 1) + p q a_n$, on obtient
    $ ℓ = q ℓ + p q ℓ = q(1 + p) ℓ = (1 - p)(1 + p) ℓ = (1 - p^2) ℓ, $
    d'où $p^2 ℓ = 0$. Comme $p > 0$, on conclut que $bb(P)(A) = ℓ = 0$. On obtient donc presque sûrement deux Piles consécutifs.

    _Autre preuve._ Pour tout $k ∈ NN^*$, posons $B_k = P_(2 k - 1) ∩ P_(2 k)$. Les événements $(B_k)_(k ≥ 1)$ portent sur des paires disjointes de lancers, donc sont mutuellement indépendants, avec $bb(P)(overline(B_k)) = 1 - p^2$. Pour tout $m ∈ NN^*$, on a $A ⊂ inter.big_(k = 1)^m overline(B_k)$, donc
    $ 0 ≤ bb(P)(A) ≤ bb(P)(inter.big_(k = 1)^m overline(B_k)) = (1 - p^2)^m. $
    Comme $0 < 1 - p^2 < 1$, le majorant tend vers $0$ lorsque $m ⟶ +∞$, d'où $bb(P)(A) = 0$.
  ]

  #question[
    Quelle est la probabilité d'obtenir une infinité de fois deux Piles consécutifs ?
  ][
    Pour tout $m ∈ NN$, notons $E_m$ l'événement « obtenir au moins une fois deux Piles consécutifs à partir du $(m + 1)$-ième lancer ». En appliquant le résultat de la question précédente à la suite des lancers $(P_k)_(k ≥ m + 1)$, on a $bb(P)(E_m) = 1$ pour tout $m ∈ NN$.

    Obtenir une infinité de fois deux Piles consécutifs équivaut à obtenir deux Piles consécutifs après tout rang $m$, c'est-à-dire à l'événement $E = inter.big_(m = 0)^(+∞) E_m$. Comme la suite $(E_m)_(m ≥ 0)$ est décroissante (on peut aussi invoquer la sous-additivité dénombrable sur le complémentaire), le théorème de continuité décroissante donne
    $ bb(P)(E) = lim_(m → +∞) bb(P)(E_m) = 1. $
    On obtient donc presque sûrement une infinité de fois deux Piles consécutifs.
  ]
]
