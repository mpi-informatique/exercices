#import "/load.typ": exercice, question

#let ex = exercice(
  meta: (
    titre: "Concurrence, compteur partagé et algorithme de Peterson",
    chapitres: ("concurrence",),
    langages: ("OCaml",),
    difficulte: 2,
    niveaux: ("MPI",),
    concours: (nom: "CCINP", annee: 2022, filiere: "MPI", oral: true),
    mots-cles: ("fils d'exécution", "section critique", "verrou", "mutex", "exclusion mutuelle", "famine", "Peterson", "boulangerie de Lamport"),
  ),
)[
  On considère le programme suivant, ici en OCaml, dans lequel $n$ fils d'exécution incrémentent tous un même compteur partagé.

  ```ocaml
  (* Nombre de fils d'exécution *)
  let n = 100

  (* Un même compteur partagé *)
  let compteur = ref 0

  (* Chaque fil d'exécution de numéro i va incrémenter le compteur *)
  let f i = compteur := !compteur + 1

  (* Création de n fils exécutant f associant à chaque fil son numéro *)
  let threads = Array.init n (fun i -> Thread.create f i)

  (* Attente de la fin des n fils d'exécution *)
  let () = Array.iter (fun t -> Thread.join t) threads
  ```

  On rappelle que l'on dispose en OCaml des trois fonctions ```ocaml Mutex.create : unit -> Mutex.t``` pour la création d'un verrou, ```ocaml Mutex.lock : Mutex.t -> unit``` pour le verrouillage et ```ocaml Mutex.unlock : Mutex.t -> unit``` pour le déverrouillage, du module `Mutex` pour manipuler des verrous.

  #question[
    Quelles sont les valeurs possibles que peut prendre le compteur à la fin de ce programme ?
  ][
    L'instruction ```ocaml compteur := !compteur + 1``` n'est pas atomique : elle se décompose en une lecture de `!compteur`, une addition et une écriture dans `compteur`. Les valeurs possibles à la fin du programme sont tous les entiers de $⟦1, n⟧$ (ici de $1$ à $100$).

    En effet, chaque fil écrit une valeur strictement positive (au moins $0 + 1 = 1$) et augmente le compteur d'au plus $1$ par rapport à la valeur qu'il a lue, donc la valeur finale appartient à $⟦1, n⟧$. Réciproquement, toute valeur $k ∈ ⟦1, n⟧$ est atteignable : il suffit que $k - 1$ fils s'exécutent séquentiellement jusqu'à porter le compteur à $k - 1$, puis que les $n - k + 1$ fils restants lisent tous $k - 1$ avant d'écrire chacun $k$ (en particulier, pour $k = 1$, tous les fils lisent $0$ avant d'écrire $1$).
  ]

  #question[
    Identifier la section critique et indiquer comment et à quel endroit ajouter des verrous pour garantir que la valeur du compteur à la fin du programme soit $n$ de manière certaine.
  ][
    La section critique est l'accès concurrent en lecture-écriture à la variable partagée `compteur`, c'est-à-dire l'instruction ```ocaml compteur := !compteur + 1```. On crée un unique verrou global partagé par tous les fils d'exécution et on encadre la section critique par son verrouillage puis son déverrouillage :
    ```ocaml
    let verrou = Mutex.create ()

    let f i =
      Mutex.lock verrou;
      compteur := !compteur + 1;
      Mutex.unlock verrou
    ```
    Ainsi, les $n$ incrémentations s'exécutent en exclusion mutuelle et la valeur finale du compteur vaut nécessairement $n$.
  ]

  Dans la suite de l'exercice, on suppose que l'on ne dispose pas d'une implémentation des verrous. On se limite au cas de deux fils d'exécution, numérotés $0$ et $1$. Nous cherchons à garantir deux propriétés :
  - _Exclusion mutuelle_ : un seul fil d'exécution à la fois ne peut se trouver dans la section critique
  - _Absence de famine_ : tout fil d'exécution qui cherche à rentrer dans la section critique pourra le faire à un moment

  On utilise pour cela un tableau `veut_entrer` qui indique pour chaque fil d'exécution s'il souhaite entrer en section critique ainsi qu'une variable `tour` qui indique quel fil d'exécution peut effectivement entrer dans la section critique. On propose ci-dessous deux versions modifiées `f_a` et `f_b` de la fonction `f`, l'objectif étant de pouvoir exécuter `f_a 0` et `f_a 1` de manière concurrente, et de même pour `f_b`.

  ```ocaml
  let veut_entrer = [| false; false |]
  let tour = ref 0

  let f_a i =
    let autre = 1 - i in
    veut_entrer.(i) <- true;
    while veut_entrer.(autre) do () done;
    (* section critique *)
    veut_entrer.(i) <- false

  let f_b i =
    let autre = 1 - i in
    veut_entrer.(i) <- true;
    tour := i;
    while veut_entrer.(autre) && !tour = autre do () done;
    (* section critique *)
    veut_entrer.(i) <- false
  ```

  #question[
    Expliquer pourquoi aucune de ces deux versions ne convient, en indiquant la propriété qui est violée.
  ][
    - *Version `f_a`* : elle viole l'_absence de famine_ (il y a même risque d'interblocage). Si le fil $0$ exécute `veut_entrer.(0) <- true` puis est préempté par le fil $1$ qui exécute `veut_entrer.(1) <- true`, les deux fils entrent dans la boucle `while` et restent bloqués indéfiniment car `veut_entrer.(autre)` vaut `true` pour chacun d'eux.
    - *Version `f_b`* : elle viole l'_exclusion mutuelle_. Supposons que le fil $0$ exécute `veut_entrer.(0) <- true` et `tour := 0`, puis que le fil $1$ exécute `veut_entrer.(1) <- true` et `tour := 1`. Alors `!tour` vaut $1$, donc le fil $1$ vérifie `!tour = 0` qui est faux et entre en section critique. Si le fil $0$ avait déjà évalué `!tour = 1` avant que le fil $1$ n'affecte `tour := 1` (juste après `tour := 0`), le fil $0$ a vu `!tour = 1` faux lui aussi et entre simultanément en section critique.
  ]

  #question[
    Proposer une version `f_c` qui permet de garantir les deux propriétés. Il s'agit de l'_algorithme de Peterson_.
  ][
    Il suffit de laisser la priorité à l'autre fil en affectant `tour := autre` (au lieu de `tour := i`) :
    ```ocaml
    let f_c i =
      let autre = 1 - i in
      veut_entrer.(i) <- true;
      tour := autre;
      while veut_entrer.(autre) && !tour = autre do () done;
      (* section critique *)
      veut_entrer.(i) <- false
    ```
    *Justification* :
    - *Exclusion mutuelle* : si les deux fils étaient simultanément en section critique, le dernier à avoir écrit dans `tour` (disons le fil $i$, qui a écrit `tour := autre`) aurait vu `veut_entrer.(autre)` vrai et `!tour = autre` vrai, donc n'aurait pas pu sortir de la boucle tant que `autre` n'avait pas quitté sa section critique.
    - *Absence de famine* : si les deux fils attendent simultanément dans la boucle, `!tour` vaut soit $0$ soit $1$, donc un des deux fils sort immédiatement de sa boucle. De plus, dès que ce fil quitte sa section critique, il passe son `veut_entrer` à `false` (et s'il redemande aussitôt l'accès, il rend la priorité en écrivant `tour := autre`), ce qui débloque l'autre fil.
  ]

  #question[
    Connaissez-vous un algorithme permettant de généraliser à $n$ fils d'exécution ? Rappeler très succinctement son principe.
  ][
    On peut utiliser l'_algorithme de la boulangerie de Lamport_ (ou l'algorithme du filtre, qui généralise Peterson par $n - 1$ niveaux successifs). Dans l'algorithme de la boulangerie, chaque fil qui souhaite entrer en section critique indique qu'il choisit un ticket, puis tire un numéro strictement supérieur au maximum des numéros déjà attribués. Il attend ensuite que tous les autres fils aient fini de tirer leur ticket et qu'aucun autre fil demandeur ne possède un couple `(ticket, identifiant)` strictement inférieur au sien pour l'ordre lexicographique. À sa sortie de section critique, il remet son ticket à $0$.
  ]
]
