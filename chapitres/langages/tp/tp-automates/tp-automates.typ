#import "/load.typ": est-corrige
#import "/load.typ": exercice, feuille, question, code, automate
#import automate: LA, dessiner-automate
#import code: code-extrait
#let corrige = read("tp-automates-cor.ml")
#let squelette = read("tp-automates.ml")

#let sujet = exercice(
  meta: (
      titre: "TP – Automates",
      chapitres: ("automates-finis", "langages-reguliers"),
      algorithmes: ("parcours-en-profondeur",),
      langages: ("OCaml",),
      niveaux: ("MPI",),
      difficulte: 2,
    ),
)[
  Ce TP est à effectuer en OCaml, sous Visual Studio Code, dans Codespaces ou sur un ordinateur personnel.
  Compléter le fichier `tp-automates.ml` fourni. Pour exécuter les définitions dans utop, sélectionner les lignes puis appuyer sur Maj + Entrée.
  Ajouter `;;` pour terminer une saisie dans utop. Interrompre une boucle infinie avec Ctrl + C.

  = Automate déterministe
  On représente un ADC par le type suivant :
  #code-extrait(squelette, "adc")
  Les états sont numérotés de $0$ à $n - 1$ et les lettres sont des entiers : $a$ est représenté par $0$, $b$ par $1$, etc.
  Pour un automate `a`, `a.delta.(i).(j)` est l'état atteint depuis l'état $i$ en lisant la lettre $j$.
  Le nombre d'états est `Array.length a.delta`.

  #question[
        Définir en OCaml les automates `a1` et `a2` suivants :
        #grid(columns: (1fr, 1fr), align: center + horizon,
          figure(dessiner-automate(
            (("0", (0, 0), true, false), ("1", (3, 0), false, true)),
            (
              ("0", "0", "1", (:)),
              ("1", "1", "1", (:)),
              ("0", "1", "0", (curve: 0.5)),
              ("1", "0", "0", (curve: 0.5)),
            ),
          ), caption: [`a1`]),
          figure(dessiner-automate(
            (("0", (0, 0), true, false), ("1", (2.5, 2.5), false, false), ("2", (5, 0), false, true)),
            (
              ("0", "0", "0", (anchor: bottom)),
              ("1", "1", "0", (:)),
              ("2", "2", "0", (anchor: bottom)),
              ("0", "1", "1", (curve: 0)),
              ("1", "2", "1", (curve: 0)),
              ("2", "0", "1", (curve: 0)),
            ),
          ), caption: [`a2`]),
        )
      ][#code-extrait(corrige, ("a1", "a2"))]

  #question[
        Définir `delta_etoile : adc -> int -> int list -> int` telle que `delta_etoile a q m` renvoie l'état atteint depuis `q` après lecture de `m`, c'est-à-dire $δ^*(q, m)$. Vérifier avec `a1`.
      ][#code-extrait(corrige, "delta_etoile")]

  #question[
        Définir `accepte : adc -> int list -> bool` telle que `accepte a m` détermine si `m` est reconnu par `a`. Vérifier avec `a1`. Quelle est sa complexité ?
      ][
        #code-extrait(corrige, "accepte")
        La lecture du mot coûte $cal(O)(abs(m))$ et la recherche de l'état final coûte $cal(O)(abs(F))$.
        La complexité totale est $cal(O)(abs(m) + abs(F))$.
      ]

  #question[
        Définir `complementaire : adc -> adc` qui construit un automate reconnaissant le complémentaire du langage reconnu par `a`. Vérifier avec `a1`.
      ][#code-extrait(corrige, "complementaire")]

  #question[
        Définir `accessibles : adc -> int list` qui détermine les états accessibles de `a` par un parcours en profondeur. Vérifier sur des exemples.

        _Indication._ Utiliser un tableau `vus`, puis visiter récursivement chaque successeur non encore visité depuis l'état initial.
      ][#code-extrait(corrige, "accessibles")]

  #question[
        En déduire `vide : adc -> bool` qui détermine si le langage reconnu par `a` est vide.
      ][#code-extrait(corrige, "vide")]

  = Automate produit

  #question[
        Écrire `inter : adc -> adc -> adc` pour construire un automate reconnaissant l'intersection des langages reconnus par `a` et `b`, sur le même alphabet.
        Construire l'automate produit à $n p$ états, où $n$ et $p$ sont les nombres d'états de `a` et `b`.
        Numéroter l'état $(i, j)$ par $i × p + j$. Vérifier avec `a1` et `a2`.
      ][#code-extrait(corrige, "inter")]

  #question[
        En déduire `inclus : adc -> adc -> bool` qui teste l'inclusion des langages reconnus par `a` et `b`.
      ][
        On utilise $LA ⊂ cal(L)(B) ⟺ LA ∩ overline(cal(L)(B)) = ∅$.
        #code-extrait(corrige, "inclus")
      ]

  #question[
        En déduire `equivalent : adc -> adc -> bool` qui teste l'égalité des langages reconnus par `a` et `b`.
      ][#code-extrait(corrige, "equivalent")]
]

#show: feuille.with(
  type: "tp",
  titre: sujet.meta.titre,
  niveau: "MPI",
  exercices: (sujet,),
  tp: (
    ouvrir: "tp-automates.ml",
    squelette: ((source: "tp-automates.ml"),),
    corrige: ((source: "tp-automates-cor.ml"),),
    tests: ((source: "tp-automates-tests.ml"),),
  ),
  corrige: est-corrige(),
)
