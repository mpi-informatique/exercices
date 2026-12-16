/// Définitions partagées des problèmes de décision classiques de complexité.
///
/// - Les noms en majuscules (`SAT`, `SAT3`, `CLIQUE`…) s'utilisent en texte (`#SAT3`) comme en mode math (`$SAT3 ≤_p COLOR3$`).
///   Ceux qui contiennent un tiret s'écrivent avec `#` en mode math (`$#FNC-SAT$`, `$#SUBSET-SUM$`, `$#k-SAT($k$)$`).
/// - Les fonctions en minuscules (`sat`, `sat3`, `clique`…) affichent un cadre `#probleme` et acceptent `..options`
///   (par exemple `pause: false`). Les étiquettes `<pb-...>` restent côté appelant pour éviter les doublons.

#import "/load.typ": pb, theoremes
#import theoremes: probleme

/// Met en forme le nom d'un problème paramétré (ex. `3-SAT`, `k-COLOR`).
#let pb-k(k, nom) = $#k#text[-]sans(nom)$

// --- Noms formatés ---

// Logique
#let SAT = pb("SAT")
#let FNC-SAT = pb("FNC-SAT")
#let k-SAT(k) = pb-k(k, "SAT")
#let SAT1 = k-SAT(1)
#let SAT2 = k-SAT(2)
#let SAT3 = k-SAT(3)
#let TAUTOLOGIE = pb("TAUTOLOGIE")
#let NAE-3SAT = pb("NAE-3SAT")

// Graphes : stables, cliques, couvertures, coloration
#let CLIQUE = pb("CLIQUE")
#let k-CLIQUE(k) = pb-k(k, "CLIQUE")
#let STABLE = pb("STABLE")
#let COUVERTURE = pb("COUVERTURE")
#let DOMINANT = pb("DOMINANT")
#let COLOR = pb("COLOR")
#let k-COLOR(k) = pb-k(k, "COLOR")
#let COLOR1 = k-COLOR(1)
#let COLOR2 = k-COLOR(2)
#let COLOR3 = k-COLOR(3)
#let FVS = pb("FVS")

// Graphes : eulériens, hamiltoniens, voyageur de commerce
#let CE = pb("CE")
#let CEO = pb("CEO")
#let CH = pb("CH")
#let CHO = pb("CHO")
#let ChH = pb("ChH")
#let PVC = pb("PVC")

// Arithmétique, sous-ensembles, programmation linéaire
#let PGCD = pb("PGCD")
#let PREMIER = pb("PREMIER")
#let SANS-CARRE = pb("SANS-CARRE")
#let SUBSET-SUM = pb("SUBSET-SUM")
#let PARTITION = pb("PARTITION")
#let PLNE = pb("PLNE")
#let BIN2 = pb("2-BIN")

// --- Encadrés #probleme ---

#let sat(..options) = probleme(..options)[SAT][
  - Instance : une formule propositionnelle $φ$.
  - Question : $φ$ est-elle satisfiable ?
]

#let fnc-sat(..options) = probleme(..options)[FNC-SAT][
  - Instance : une formule propositionnelle $φ$ en FNC.
  - Question : $φ$ est-elle satisfiable ?
]

#let k-sat(k: $k$, fixe: false, ..options) = probleme(
  ..options,
  if fixe { [#k-SAT(k) (#k fixé)] } else { k-SAT(k) },
)[
  - Instance : une FNC $φ$ d'au plus #k littéraux par clause.
  - Question : $φ$ est-elle satisfiable ?
]

#let sat3(..options) = k-sat(k: 3, ..options)

#let tautologie(..options) = probleme(..options)[TAUTOLOGIE][
  - Instance : une formule propositionnelle $φ$.
  - Question : $φ$ est-elle une tautologie (vraie sous toute valuation) ?
]

#let nae-3sat(..options) = probleme(..options)[NAE-3SAT][
  - Instance : une FNC $φ$ d'au plus $3$ littéraux par clause.
  - Question : existe-t-il une valuation rendant, dans chaque clause de $φ$, au moins un littéral vrai et au moins un littéral faux ?
]

#let clique(..options) = probleme(..options)[CLIQUE][
  - Instance : graphe non orienté $G = (S, A)$, $k ∈ NN$.
  - Question : $G$ contient-il une clique de taille au moins $k$ ?
]

#let k-clique(k: $k$, fixe: false, ..options) = probleme(
  ..options,
  if fixe { [#k-CLIQUE(k) (#k fixé)] } else { k-CLIQUE(k) },
)[
  - Instance : un graphe non orienté $G = (S, A)$.
  - Question : $G$ contient-il une clique de taille #k ?
]

#let stable(..options) = probleme(..options)[STABLE][
  - Instance : graphe non orienté $G = (S, A)$, $k ∈ NN$.
  - Question : $G$ contient-il un stable de taille au moins $k$ ?
]

#let couverture(..options) = probleme(..options)[COUVERTURE][
  - Instance : graphe non orienté $G = (S, A)$, $k ∈ NN$.
  - Question : $G$ a-t-il une couverture par sommets de taille au plus $k$ ?
]

#let dominant(..options) = probleme(..options)[DOMINANT][
  - Instance : graphe non orienté $G = (S, A)$, $k ∈ NN$.
  - Question : $G$ a-t-il un ensemble dominant de taille au plus $k$ ?
]

#let k-color(k: $k$, fixe: false, ..options) = probleme(
  ..options,
  if fixe { [#k-COLOR(k) (#k fixé)] } else { k-COLOR(k) },
)[
  - Instance : un graphe non orienté $G = (S, A)$.
  - Question : $G$ est-il #{k}-coloriable ?
]

#let color3(..options) = k-color(k: 3, ..options)

#let color(..options) = probleme(..options)[COLOR][
  - Instance : un graphe non orienté $G = (S, A)$ et un entier $k ∈ NN^*$.
  - Question : $G$ est-il $k$-coloriable ?
]

#let fvs(..options) = probleme(..options)[FVS (Feedback Vertex Set)][
  - Instance : graphe non orienté $G = (S, A)$, $k ∈ NN$.
  - Question : existe-t-il $F ⊆ S$ tel que $|F| ≤ k$ et $G ∖ F$ soit acyclique ?
]

#let ce(..options) = probleme(..options)[CE][
  - Instance : un graphe non orienté $G = (S, A)$.
  - Question : $G$ est-il eulérien ?
]

#let ceo(..options) = probleme(..options)[CEO][
  - Instance : un graphe orienté $G = (S, A)$.
  - Question : $G$ est-il eulérien ?
]

#let ce-ceo(..options) = probleme(..options)[CE / CEO][
  - Instance : graphe non orienté / orienté $G = (S, A)$.
  - Question : $G$ est-il eulérien ?
]

#let ch(..options) = probleme(..options)[CH][
  - Instance : un graphe non orienté $G = (S, A)$.
  - Question : $G$ est-il hamiltonien ?
]

#let cho(..options) = probleme(..options)[CHO][
  - Instance : un graphe orienté $G = (S, A)$.
  - Question : $G$ est-il hamiltonien ?
]

#let ch-cho(..options) = probleme(..options)[CH / CHO][
  - Instance : graphe non orienté / orienté $G = (S, A)$.
  - Question : $G$ est-il hamiltonien ?
]

#let chh(..options) = probleme(..options)[ChH][
  - Instance : un graphe non orienté $G = (S, A)$.
  - Question : $G$ admet-il un chemin passant une et une seule fois par chaque sommet de $S$ ?
]

#let pvc(..options) = probleme(..options)[PVC][
  - Instance : un graphe complet non orienté $G = (S, A)$ muni de poids $w : A ⟶ NN$, et un seuil $k ∈ NN$.
  - Question : $G$ admet-il un cycle hamiltonien de poids total au plus $k$ ?
]

#let subset-sum(..options) = probleme(..options)[SUBSET-SUM][
  - Instance : des entiers $a_0, …, a_(n - 1) ∈ NN$ et $S ∈ NN$.
  - Question : existe-t-il $I ⊆ ⟦0, n - 1⟧$ tel que $sum_(i ∈ I) a_i = S$ ?
]

#let partition(..options) = probleme(..options)[PARTITION][
  - Instance : des entiers $a_0, …, a_(n - 1) ∈ NN$.
  - Question : existe-t-il $I ⊆ ⟦0, n - 1⟧$ tel que $sum_(i ∈ I) a_i = sum_(i ∉ I) a_i$ ?
]

#let plne(..options) = probleme(..options)[PLNE][
  - Instance : $M ∈ cal(M)_(p, n)(ZZ)$ et $b ∈ ZZ^p$.
  - Question : existe-t-il $x ∈ ZZ^n$ tel que $M x ≤ b$ (composante par composante) ?
]

#let bin2(..options) = probleme(..options)[2-BIN][
  - Instance : des entiers $a_0, …, a_(n - 1) ∈ NN$ et $C ∈ NN$.
  - Question : existe-t-il $I ⊆ ⟦0, n - 1⟧$ tel que $sum_(i ∈ I) a_i ≤ C$ et $sum_(i ∉ I) a_i ≤ C$ ?
]

#let pgcd(..options) = probleme(..options)[PGCD][
  - Instance : trois entiers $a$, $b$ et $d$.
  - Question : $d$ est-il le PGCD de $a$ et $b$ ?
]

#let premier(..options) = probleme(..options)[PREMIER][
  - Instance : un entier naturel $n$.
  - Question : $n$ est-il premier ?
]

#let sans-carre(..options) = probleme(..options)[SANS-CARRE][
  - Instance : un entier $n ≥ 1$.
  - Question : $n$ n'est-il divisible par aucun carré $d^2 > 1$ ?
]
