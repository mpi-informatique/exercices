#import "/load.typ": cours-et-presentation, slide, theoremes
#import theoremes: propriete, remarque

#show: cours-et-presentation.with(titre: "Programmation", niveau: "MPI")

= Le type `'a -> 'b`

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
