#import "/load.typ": double-implication, exercice, pb, question

#let ex = exercice(
  meta: (
    titre: "Ensembles récursivement énumérables",
    chapitres: ("decidabilite-et-classes-de-complexite",),
    competences: ("probleme-decision-decidabilite", "reduction-indecidabilite"),
    difficulte: 3,
    niveaux: ("MPI",),
    duree: (0, 30),
  ),
)[
  Un sous-ensemble $E ⊂ NN$ est dit _récursivement énumérable_ s'il existe un algorithme (qui peut ne pas terminer) affichant successivement des entiers tels que tout entier affiché appartient à $E$ et tout entier de $E$ est affiché au bout d'un temps fini (répétitions autorisées).

  #question[
    Montrer que le problème $(NN, E)$ est semi-décidable si et seulement si $E$ est récursivement énumérable.
  ][
    #double-implication(inverser: true)[
      Si un algorithme $A$ énumère $E$, pour semi-décider $n ∈ E$, on exécute $A$ et on renvoie `true` dès que $n$ est affiché. Si $n ∈ E$ alors il finit par apparaître, sinon l'algorithme ne termine pas.
    ][
      Si $A$ semi-décide $(NN, E)$, on ne peut pas tester les entiers un par un car $A(0)$ peut boucler. On procède par simulation entrelacée : pour $t = 0, 1, 2, …$, on simule $A(k)$ pendant $t$ étapes pour chaque $k ∈ ⟦0, t⟧$, et on affiche $k$ dès que $A(k)$ renvoie `true`. Tout $k ∈ E$ accepté en $s$ étapes est affiché au plus tard à l'itération $t = max(k, s)$.
    ]
  ]

  #question(label: <q-re-image>)[
    Montrer qu'un ensemble non vide $E ⊂ NN$ est récursivement énumérable si et seulement s'il existe une fonction calculable $f : NN ⟶ NN$ (terminant sur toute entrée) telle que $E = f(NN)$.
  ][
    #double-implication(inverser: true)[
      Si $E = f(NN)$ où $f$ est calculable et termine sur tout entier, l'algorithme qui calcule et affiche successivement $f(0), f(1), f(2), …$ énumère $E$.
    ][
      Supposons $E ≠ ∅$ récursivement énumérable, et fixons $e_0 ∈ E$ ainsi qu'un semi-décideur $S$ de $(NN, E)$. On fixe une bijection calculable $n ⟼ (k, s)$ de $NN$ sur $NN^2$ (par exemple par diagonales successives). Pour calculer $f(n)$, on simule $S(k)$ pendant $s$ étapes : si $S(k)$ termine en renvoyant `true`, on renvoie $k$ ; sinon, on renvoie $e_0$. Alors $f$ termine toujours, prend toutes ses valeurs dans $E$, et tout $k ∈ E$ accepté en $s$ étapes est atteint comme image du couple $(k, s)$, d'où $E = f(NN)$.
    ]
  ]

  #question(label: <q-re-croissant>)[
    Montrer qu'un sous-ensemble infini $E ⊂ NN$ est décidable si et seulement s'il existe un algorithme qui énumère les éléments de $E$ dans l'ordre strictement croissant.
  ][
    #double-implication[
      Si $A$ décide $(NN, E)$, on teste successivement $n = 0, 1, 2, …$ et on affiche $n$ dès que $A(n) = #`true`$. Comme $A$ termine toujours, les éléments de $E$ sont affichés dans l'ordre strictement croissant.
    ][
      Si un algorithme énumère $E$ dans l'ordre strictement croissant, pour décider si $n ∈ E$, on lance l'énumération jusqu'à voir apparaître un entier $m ≥ n$ (ce qui arrive forcément car $E$ est infini). On renvoie alors `true` si $m = n$, et `false` si $m > n$.
    ]
  ]

  #question[
    En déduire que tout ensemble récursivement énumérable infini $E ⊂ NN$ contient un sous-ensemble infini décidable.
  ][
    Soit $A$ un algorithme qui énumère $E$. On construit un algorithme $B$ qui exécute $A$ en mémorisant le dernier entier affiché $m$ : le premier entier produit par $A$ est affiché et stocké dans $m$, puis chaque entier suivant $x$ produit par $A$ n'est affiché (avec mise à jour $m ← x$) que si $x > m$. Comme $E$ est infini, quel que soit $m$, il existe un élément de $E$ strictement supérieur à $m$, qui finit par être produit par $A$. L'algorithme $B$ énumère donc dans l'ordre strictement croissant un sous-ensemble infini $D ⊂ E$, qui est décidable d'après @q-re-croissant.
  ]

  #question[
    + Donner un exemple d'ensemble récursivement énumérable infini qui ne peut pas être énuméré dans l'ordre strictement croissant.
    + En déduire qu'il existe une fonction calculable $f : NN ⟶ NN$ (terminant sur toute entrée) dont l'image $f(NN)$ n'est pas décidable, alors que son graphe ${(n, f(n)) ∣ n ∈ NN}$ est décidable.
  ][
    + On encode chaque code source de programme (chaîne binaire finie) par un entier naturel (par exemple en ajoutant un bit `1` en tête puis en lisant l'entier en base $2$). L'ensemble $H ⊂ NN$ des entiers codant un programme qui termine sur l'entrée vide est infini et récursivement énumérable (car #pb("ARRET-VIDE") est semi-décidable), mais indécidable. D'après @q-re-croissant, $H$ ne peut donc pas être énuméré dans l'ordre strictement croissant.
    + D'après @q-re-image, il existe une fonction calculable $f : NN ⟶ NN$ (terminant sur toute entrée) telle que $f(NN) = H$, donc $f(NN)$ n'est pas décidable. En revanche, le graphe de $f$ est décidable : sur entrée $(n, y) ∈ NN^2$, il suffit de calculer $f(n)$ (ce qui termine) et de renvoyer `f(n) = y`.
  ]

  #question[
    Montrer que tout ensemble récursivement énumérable $E ⊂ NN$ peut être énuméré sans répétition. En déduire que si $E$ est infini, il existe une fonction calculable *injective* $f : NN ⟶ NN$ (terminant sur toute entrée) telle que $E = f(NN)$.
  ][
    On exécute un énumérateur $A$ de $E$ en mémorisant la liste $L$ des entiers déjà affichés : à chaque entier $x$ produit par $A$, si $x ∉ L$, on affiche $x$ et on l'ajoute à $L$. Chaque élément de $E$ est alors affiché une et une seule fois. Si de plus $E$ est infini, on définit $f(n)$ comme le $(n + 1)$-ième entier affiché par cet algorithme : le calcul termine pour tout $n ∈ NN$, $f$ est injective et $f(NN) = E$.
  ]
]
