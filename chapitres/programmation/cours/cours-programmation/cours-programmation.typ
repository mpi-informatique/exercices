#import "/load.typ": cours-et-presentation, slide, theoremes
#import theoremes: propriete, remarque

#show: cours-et-presentation.with(titre: "Programmation", niveau: "MPI")

= C

== Pointeur _one past the end_

Pour un tableau `t` de taille `n`, la norme C autorise à former les adresses `t + i` pour $0 ≤ i < n$, ainsi que le pointeur `t + n` (ou `&t[n]`) situé juste après le dernier élément (_one past the end_).

#propriete(coeur: true)[Pointeur _one past the end_][
  - Le pointeur `t + n` est valide pour la comparaison et l'arithmétique (ex. `p < t + n`), mais son déréférencement (`*(t + n)` ou `t[n]`) provoque un _comportement indéfini_.
  - Former un pointeur avant `t` (comme `t - 1`) ou au-delà de `t + n` (comme `t + n + 1`) provoque déjà un comportement indéfini, même sans déréférencement.
]

#slide()

```c
// Valide : p atteint t + n en fin de boucle sans être déréférencé
for (int *p = t; p < t + n; p++) {
  *p = 0;
}

// Comportement indéfini : forme t - 1 à la dernière itération
for (int *p = t + n - 1; p >= t; p--) {
  *p = 0;
}
```

= OCaml

== Le type `'a -> 'b`

En OCaml, une fonction polymorphe de type `'a -> 'b` doit pouvoir produire une valeur de _n'importe quel_ type `'b` à partir d'un argument de type quelconque `'a`, sans rien connaître de `'b`. Si `'b` est instancié par un type vide ou inconnu de la fonction, aucune valeur de ce type ne peut être construite.

#propriete(coeur: true)[Fonctions de type `'a -> 'b`][
  Une fonction OCaml de type `'a -> 'b` ne peut jamais renvoyer de valeur : lors d'un appel, soit elle lève une exception (ou interrompt le programme), soit elle ne termine pas.
]

#slide()

```ocaml
let f _ = failwith "erreur"      (* 'a -> 'b : lève une exception *)
let g _ = assert false           (* 'a -> 'b : lève Assert_failure *)
let h _ = exit 0                 (* 'a -> 'b : termine le programme *)
let rec loop x = loop x          (* 'a -> 'b : boucle infinie *)
let w x = while true do () done  (* 'a -> 'b : cas particulier *)
```

Dans `loop`, l'appel récursif `loop x` n'impose aucune contrainte sur le type de retour, qui reste donc une variable de type libre `'b`.

Quant à `while true do () done`, le typeur d'OCaml le traite comme un cas particulier syntaxique de type `'a` (et non `unit`), car cette boucle ne peut jamais terminer normalement.

#slide()

#remarque[La réciproque est fausse][
  Une fonction qui ne termine jamais n'a pas nécessairement le type `'a -> 'b`. En particulier, le cas ci-dessus ne vaut que pour la constante littérale `true` :
  ```ocaml
  let f x = while 1 = 1 do () done             (* 'a -> unit *)
  let g x = let b = true in while b do () done (* 'a -> unit *)
  ```
  Déterminer si une condition reste toujours vraie étant indécidable, le typeur attribue par défaut `unit` à `while`. De même, `let rec r x = 1 + r x` a pour type `'a -> int` et `let rec s n = s (n + 1)` a pour type `int -> 'a`.
]

= Python

== Comparaisons chaînées : `if 1 in L == True`

En Python, `in` est un opérateur de comparaison au même titre que `==`, `<` ou `is`. Or les opérateurs de comparaison sont _chaînés_ : `a op1 b op2 c` s'évalue comme `(a op1 b) and (b op2 c)` (en n'évaluant `b` qu'une fois).

#remarque[Piège de `1 in L == True`][
  L'expression `1 in L == True` est interprétée comme `(1 in L) and (L == True)`, et non comme `(1 in L) == True`.
  ```python
  L = [1, 2]
  if 1 in L == True:   # False, car L == True est False
      ...
  if 1 in L:           # True (forme à privilégier)
      ...
  ```
]

= SQL

_À compléter._
