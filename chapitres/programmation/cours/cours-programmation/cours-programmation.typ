#import "/load.typ": colonnes-cours, cours-et-presentation, slide, theoremes
#import theoremes: definition, exercice, propriete

#show: cours-et-presentation.with(titre: "Programmation", niveau: "MPI", chapitres: ("methodes-de-programmation",))

= Commun

== Opérateurs de comparaison et connecteurs logiques

#table(
  columns: (1.3fr, 1fr, 1fr, 1fr, 1fr),
  align: center + horizon,
  [*Opération*], [*OCaml*], [*C*], [*Python*], [*SQL*],
  [Égalité], [```ocaml =```], [```c ==```], [```python ==```], [```sql =```],
  [Différence], [```ocaml <>```], [```c !=```], [```python !=```], [```sql <>```],
  [Comparaisons], [```ocaml < <= > >=```], [```c < <= > >=```], [```python < <= > >=```], [```sql < <= > >=```],
  [Et], [```ocaml &&```], [```c &&```], [```python and```], [```sql AND```],
  [Ou], [```ocaml ||```], [```c ||```], [```python or```], [```sql OR```],
  [Non], [```ocaml not```], [```c !```], [```python not```], [```sql NOT```],
  [Vrai / faux], [```ocaml true``` / ```ocaml false```], [```c 1``` / ```c 0```], [```python True``` / ```python False```], [```sql TRUE``` / ```sql FALSE```],
)

#slide()

- En OCaml, ```ocaml =``` et ```ocaml <>``` comparent les valeurs structurellement. Attention, ```ocaml ==``` et ```ocaml !=``` testent l'égalité et la différence *physiques* (détaillé dans la partie OCaml).
- En SQL, ```sql <>``` est l'opérateur standard de différence. Les comparaisons avec ```sql NULL``` donnent ```sql UNKNOWN``` : utiliser ```sql IS NULL``` ou ```sql IS NOT NULL``` pour tester l'absence de valeur.

== Passage par valeur et par référence

#propriete(coeur: true)[Passage des arguments][
  - Dans un *passage par valeur*, le paramètre reçoit la valeur de l'argument. Modifier le paramètre ne modifie pas la variable de l'appelant.
  - Dans un *passage par référence*, le paramètre désigne directement la variable de l'appelant. Modifier le paramètre modifie alors cette variable.
]

Un passage par valeur peut néanmoins permettre de modifier un objet partagé.

#slide()

*C* : les arguments sont passés par valeur, y compris les pointeurs. Copier un pointeur ne copie pas l'objet pointé.

#colonnes-cours(align: left + top, saut-slide: true)[
  ```c
  #include <stddef.h>

  void f(int x, int *p) {
    x = x + 1;
    *p = x;
    p = NULL;
  }
  ```
][
  ```c
  int main(void) {
    int n = 1, a = 0;
    int *p = &a;
    f(n, p); // n = 1, a = 2, p = &a
  }
  ```
]

Le passage de `&a` permet de modifier `a`, mais ce n'est pas un passage par référence : le pointeur lui-même est copié.

#slide()

*OCaml* : les arguments sont passés par valeur. Un tableau ou une référence peut être partagé sans être recopié.

```ocaml
let f x t =
  let x = x + 1 in
  t.(0) <- x

let n = 1
let t = [|0|]
let () = f n t  (* n vaut 1 et t vaut [|2|] *)
```

La liaison locale `x` masque le paramètre sans modifier `n`, tandis que `t.(0) <- x` modifie le tableau partagé. De même, `r := 2` modifie le contenu d'une référence `r` partagée.

#slide()

*Python* : le paramètre est lié au même objet que l'argument, sans copie de cet objet. On parle de *passage par partage d'objet*.

```python
def f(x, t):
    x = x + 1
    t[0] = x
    t = [9]

n = 1
t = [0]
f(n, t)  # n vaut 1 et t vaut [2]
```

La réaffectation locale de `x` ou `t` ne change pas les variables de l'appelant, mais `t[0] = x` modifie la liste partagée.

== Fermetures (_closures_)

#definition(coeur: true)[Fermeture (_closure_)][
  Une _fermeture_ est une fonction associée à son _environnement_ de définition, c'est-à-dire aux liaisons des variables libres capturées dans les portées englobantes. Cet environnement subsiste après la fin de l'appel qui a créé la fonction.
]

*C* : le C standard ne dispose pas de fermetures (ni de fonctions imbriquées). Un pointeur de fonction ne désigne qu'une adresse de code, sans environnement capturé : pour paramétrer un rappel (_callback_), on transmet explicitement le contexte via un argument supplémentaire (souvent `void *`).

#slide()

*OCaml* : toute fonction capture les liaisons lexicales de son environnement (valeurs immuables ou références partagées).

```ocaml
let ajout k = fun x -> x + k
let plus3 = ajout 3   (* plus3 10 vaut 13 *)

let compteur () =
  let c = ref 0 in
  fun () -> incr c; !c

let c1 = compteur ()
let c2 = compteur ()  (* c1 () -> 1, c1 () -> 2, c2 () -> 1 *)
```

Chaque appel à `compteur ()` alloue une nouvelle référence `c` encapsulée dans la fermeture renvoyée : `c1` et `c2` possèdent des états indépendants.

#slide()

*Python* : les fonctions imbriquées et `lambda` forment des fermetures qui capturent les _variables_ (liaisons) de la portée englobante, et non leur valeur au moment de la définition.

#colonnes-cours(align: left + top, saut-slide: true)[
  ```python
  def compteur():
      c = 0
      def suivant():
          nonlocal c
          c += 1
          return c
      return suivant
  ```
][
  ```python
  # Piège : liaison tardive en boucle
  f = [lambda x: x + i for i in range(3)]
  # [g(10) for g in f] -> [12, 12, 12]

  # Capture par valeur (argument par défaut)
  f = [lambda x, i=i: x + i for i in range(3)]
  # [g(10) for g in f] -> [10, 11, 12]
  ```
]

Sans `nonlocal c`, l'affectation `c += 1` ferait de `c` une variable locale non initialisée (`UnboundLocalError`). Dans la boucle, les trois `lambda` partagent la même variable `i`, qui vaut `2` à la sortie de la boucle.

= C

== Types et tailles

En C, `sizeof` donne une taille en *octets C*. Un octet C contient `CHAR_BIT` bits, au moins $8$ et généralement $8$. Les tailles ci-dessous sont usuelles lorsque l'octet vaut $8$ bits, mais dépendent de l'implémentation.

#table(
  columns: (1fr, 0.9fr, 1.5fr),
  [*Type*], [*Taille usuelle*], [*Garantie*],
  [`char`], [1 octet], [`sizeof(char) = 1`],
  [`short`], [2 octets], [au moins 16 bits],
  [`int`], [4 octets], [au moins 16 bits],
  [`long`], [4 ou 8 octets], [au moins 32 bits],
  [`long long`], [8 octets], [au moins 64 bits],
)

Les variantes `unsigned` ont la même taille que les types signés correspondants.

#slide()

#table(
  columns: (1fr, 0.9fr, 1.5fr),
  [*Type*], [*Taille usuelle*], [*Rôle*],
  [`bool`], [1 octet], [booléen, via `stdbool.h`],
  [`float`], [4 octets], [flottant],
  [`double`], [8 octets], [flottant de précision au moins égale à `float`],
  [pointeur], [4 ou 8 octets], [adresse, taille dépendant de l'implémentation],
)

Les tailles des flottants et des pointeurs ne sont pas fixées par la norme. Dans `stdint.h`, les types `int8_t`, `int16_t`, `int32_t` et `int64_t` ont exactement $8$, $16$, $32$ et $64$ bits, mais ne sont définis que si l'implémentation les fournit. Il existe aussi leurs variantes non signées `uint8_t`, etc.

== Initialisation : variables, tableaux et structures

La valeur initiale d'une variable dépend de sa _durée de stockage_ :

#propriete(coeur: true)[Initialisation par défaut et comportement indéfini][
  - *Globale ou `static`* (stockage statique) : initialisée à zéro (`0`, `0.0`, `NULL`, récursivement pour tableaux et structures).
  - *Locale* (stockage automatique) ou *bloc `malloc`* : valeur _indéterminée_. La lire provoque un _comportement indéfini_.
  - *Initialisation partielle* : dès qu'un initialiseur `{...}` est fourni, les éléments ou champs omis sont initialisés à zéro.
]

#slide()

```c
int g;                     // globale : vaut 0
void f(void) {
  static int s;            // static : vaut 0
  int x;                   // locale : indéterminée (lire x -> comportement indéfini)
  int t[5] = {1, 2};       // {1, 2, 0, 0, 0}
  int z[5] = {0};          // toutes les cases à 0
  char a[] = "abc";        // {'a', 'b', 'c', '\0'} (taille 4)
  char b[3] = "abc";       // pas de '\0' : strlen(b) -> comportement indéfini
}
```

#underline[Remarque] : `int t[5] = {1};` met `t[0]` à `1` et les autres cases à `0`, pas toutes les cases à `1`. Pour un tableau à taille variable `int t[n];`, l'initialiseur `{0}` est interdit avant C23 et `n <= 0` provoque un comportement indéfini.

#slide()

Pour une structure, on peut initialiser par position, par *initialiseurs désignés* (`.champ = ...`), ou après déclaration via un *littéral composé* :

```c
typedef struct { int x; int y; } point;

point p = {1, 2};                 // positionnel
point q = {.y = 2};               // désigné : q.x vaut 0, q.y vaut 2
point r = {0};                    // tous les champs à 0
p = (point){.x = 3, .y = 4};      // réaffectation (p = {3, 4} est invalide)
```

#underline[Remarque] :
- `calloc(n, sizeof(int))` alloue et met les bits à zéro, contrairement à `malloc` dont le contenu est indéterminé.
- Une structure peut contenir des _octets de bourrage_ (_padding_) entre ses champs, de valeur indéterminée : comparer deux structures avec `memcmp` n'est pas fiable.

== Pointeurs et `const`

#propriete(coeur: true)[Pointeurs et `const`][
  On distingue la modification du pointeur `p` de celle de l'objet pointé `*p` :
  - `int *p` : `p` et `*p` peuvent être modifiés
  - `const int *p` (ou `int const *p`) : `p` peut être modifié, mais pas `*p` par ce pointeur
  - `int *const p` : `p` ne peut pas être modifié, mais `*p` peut l'être
  - `const int *const p` : `p` ne peut pas être modifié et `*p` ne peut pas l'être par ce pointeur
]

#slide()

```c
int a = 1, b = 2;
const int *p = &a; // *p = 3 est interdit
int *const q = &a; // q = &b est interdit

*q = 3;            // a vaut 3, donc *p aussi
p = &b;            // autorisé
```

Un pointeur vers `const` interdit la modification *par ce pointeur*, mais un autre accès peut modifier l'objet si celui-ci n'a pas été déclaré `const`. Modifier un objet lui-même déclaré `const`, même par transtypage, provoque un comportement indéfini.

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

== Débordement signé et non signé

#propriete(coeur: true)[Arithmétique signée vs non signée][
  - Le débordement d'un entier *signé* (`int`, `long`) est un _comportement indéfini_ : le compilateur peut par exemple supposer que `x + 1 > x` est toujours vrai.
  - L'arithmétique sur les entiers *non signés* (`unsigned`, `size_t`) est bien définie et s'effectue modulo $2^b$ (où $b$ est la taille en bits).
]

#slide()

```c
// Boucle infinie : après i = 0, i-- vaut SIZE_MAX (>= 0)
for (size_t i = n - 1; i >= 0; i--) {
  t[i] = 0;
}

// Valide : on teste avant de décrémenter
for (size_t i = n; i-- > 0;) {
  t[i] = 0;
}
```

== Ordre d'évaluation et effets de bord

En C, l'ordre d'évaluation des arguments d'une fonction (`f(a(), b())`) et des opérandes d'un opérateur binaire (`a() + b()`) n'est _pas spécifié_ (sauf pour `&&`, `||`, `?:` et `,`, qui évaluent de gauche à droite).

#propriete(coeur: true)[Modifications non séquencées][
  Modifier une même variable deux fois (ou la lire et la modifier) sans point de séquence intermédiaire provoque un _comportement indéfini_.
]

```c
t[i] = i++;        // comportement indéfini
int r = f() + g(); // ordre d'appel de f et g non spécifié
```

== Dégradation d'un tableau en pointeur et `sizeof`

Dans presque toutes les expressions, un tableau `t` de type `int[n]` se dégrade en un pointeur `int *` vers son premier élément. L'opérateur `sizeof` fait exception, mais uniquement dans la portée où `t` est déclaré comme tableau.

#underline[Remarque] : en paramètre de fonction, `int t[]` est strictement équivalent à `int *t` :

```c
void f(int t[]) {
  size_t s = sizeof(t); // taille d'un int *, pas du tableau
}

int a[10];
size_t n = sizeof(a) / sizeof(a[0]); // vaut 10 ici
```

== Booléens et idiome `!!x`

En C, dans une condition (`if`, `while`, `&&`, `||`, `!`), la valeur `0` (ou `NULL`) représente *faux* et _toute autre valeur_ représente *vrai*. Les opérateurs logiques et de comparaison (`!`, `&&`, `||`, `==`, `<`...) renvoient toujours un `int` égal à `0` ou `1`.

#propriete(coeur: true)[Normalisation en `0` ou `1`][
  - Le type `bool` (`_Bool` depuis C99, via `<stdbool.h>`, mot-clé en C23) ne peut contenir que `0` (`false`) ou `1` (`true`) : toute valeur non nulle convertie en `bool` vaut `1`.
  - L'idiome `!!x` (double négation logique) normalise n'importe quelle valeur scalaire `x` (entier, pointeur, flottant) en `int` valant `0` si `x == 0`, et `1` sinon.
]

#slide()

```c
#include <stdbool.h>

bool b = 42;        // vaut 1 (true), pas 42
int n = !!42;       // vaut 1 (!42 vaut 0, donc !!42 vaut 1)
int z = !!0;        // vaut 0

// Piège : comparer des valeurs de vérité non normalisées
int x = 2, y = 5;
x == true;          // faux (2 != 1), alors que if (x) est vrai
x == y;             // faux (2 != 5), mais !!x == !!y est vrai
```

= OCaml

== Types et tailles

Les tailles de valeurs ci-dessous ne comprennent pas nécessairement le coût de leur représentation en mémoire.

#table(
  columns: (1fr, 2.3fr),
  [*Type*], [*Taille ou valeurs*],
  [`int`], [31 bits sur une plateforme 32 bits, 63 bits sur une plateforme 64 bits],
  [`int32`, `int64`], [entiers signés de 32 et 64 bits],
  [`float`], [flottant IEEE 754 double précision sur 64 bits],
  [`bool`], [`true` ou `false`],
  [`char`], [un octet, soit 8 bits],
  [`string`], [suite d'octets de taille variable],
)

`Sys.int_size` donne la taille des entiers en bits. Certaines implémentations autres que l'environnement d'exécution OCaml habituel peuvent utiliser une taille différente.

== Filtrage par motifs (_pattern matching_)

Le *filtrage par motifs* (_pattern matching_) analyse la forme d'une valeur pour choisir une branche et lier des variables à ses composantes, avec ```ocaml match e with ...``` (ou ```ocaml function ...```, raccourci pour ```ocaml fun x -> match x with ...```). Les motifs sont testés dans l'ordre jusqu'au premier qui correspond.

#propriete(coeur: true)[Motifs en OCaml][
  - *Constante, joker, variable* : littéral (```ocaml 0```, ```ocaml 'a'```, ```ocaml true```), joker ```ocaml _``` ou identifiant (lie une nouvelle variable).
  - *Structures* : tuple ```ocaml (x, y)```, liste ```ocaml []```, ```ocaml x :: q```, ```ocaml [a; b]```, constructeur ```ocaml Some x```, enregistrement ```ocaml { x = a; y = b }``` (raccourci ```ocaml { x; y }```, ou partiel ```ocaml { x; _ }```).
  - *Combinaisons* : disjonction ```ocaml p1 | p2``` (mêmes variables liées) et alias ```ocaml p as v``` (nomme tout le sous-motif).
]

#slide()

Les motifs se composent sur *plusieurs niveaux* : un même motif décompose en une fois constructeurs, listes, tuples et enregistrements, évitant d'enchaîner des accès ou des ```ocaml match``` imbriqués.

```ocaml
type point = { x : int; y : int }
type seg = { a : point; b : point }

let est_horizontal = function (* enregistrements imbriqués *)
  | { a = { y = y1; _ }; b = { y = y2; _ } } -> y1 = y2

let premier_y = function (* option, liste, tuple et enregistrement *)
  | Some (({ y; _ }, true) :: _) -> Some y
  | _ -> None
```

#slide()

Pour les types à un seul constructeur (tuples, enregistrements), on peut aussi décomposer sur plusieurs niveaux directement dans ```ocaml let``` ou en paramètre de fonction :

```ocaml
let dx { a = { x = x1; _ }; b = { x = x2; _ } } = x2 - x1
let ({ x; _ }, (u, v)) = ({ x = 1; y = 2 }, (3, 4))
```

#underline[Remarque] : le compilateur avertit si un filtrage n'est pas *exhaustif* (cas manquant) ou comporte une branche *redondante*.

#slide()

Un identifiant dans un motif lie toujours une *nouvelle variable* : il ne teste pas l'égalité avec une variable déjà définie, qu'il masque. Pour tester une condition sur les valeurs extraites, on utilise ```ocaml if``` ou une *garde* ```ocaml when``` (si la garde est fausse, l'évaluation passe au motif suivant).

```ocaml
let commence_par x l = match l with
  | y :: _ when y = x -> true
  | _ -> false

(* L'alias as conserve la valeur entière tout en la décomposant *)
let rec insere x = function
  | [] -> [x]
  | y :: _ as l when x <= y -> x :: l
  | y :: q -> y :: insere x q
```

#slide()

Quand un ```ocaml match``` reste imbriqué dans une branche (par exemple après un appel de fonction), on le parenthèse pour délimiter ses branches. Sans parenthèses, les branches suivantes peuvent être rattachées au ```ocaml match``` intérieur :

```ocaml
let cherche_tete f a = match a with
  | Some l -> (match f l with
      | [] -> None
      | y :: _ -> Some y)
  | None -> None
```

== Mise à jour d'un enregistrement avec `with`

La syntaxe ```ocaml { p with x = v }``` crée un nouvel enregistrement en recopiant les champs de ```ocaml p```, sauf ```ocaml x``` qui prend la valeur ```ocaml v```. L'enregistrement initial n'est pas modifié.

```ocaml
type point = { x : int; y : int }

let p = { x = 1; y = 2 }
let q = { p with x = 3 }  (* q = { x = 3; y = 2 }, p inchangé *)
```

La copie est superficielle : si un champ conservé contient un objet mutable, cet objet est partagé entre les deux enregistrements.

== Curryfication

Une fonction à plusieurs arguments est une fonction qui prend son premier argument et renvoie une fonction attendant les suivants. C'est la *curryfication* :

```ocaml
let ajoute x y = x + y
(* équivalent à : let ajoute = fun x -> fun y -> x + y *)

let ajoute_deux = ajoute 2
let cinq = ajoute_deux 3  (* 5, comme ajoute 2 3 *)
```

Le type de ```ocaml ajoute``` est ```ocaml int -> int -> int```, lu ```ocaml int -> (int -> int)```. L'*application partielle* ```ocaml ajoute 2``` est une fonction de type ```ocaml int -> int```. À distinguer d'une fonction prenant un couple, comme ```ocaml fun (x, y) -> x + y```, de type ```ocaml int * int -> int```.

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

#underline[Remarque] : la réciproque est fausse — une fonction qui ne termine jamais n'a pas nécessairement le type `'a -> 'b`. En particulier, le cas ci-dessus ne vaut que pour la constante littérale `true` :

```ocaml
let f x = while 1 = 1 do () done             (* 'a -> unit *)
let g x = let b = true in while b do () done (* 'a -> unit *)
```

Déterminer si une condition reste toujours vraie étant indécidable, le typeur attribue par défaut `unit` à `while`. De même, `let rec r x = 1 + r x` a pour type `'a -> int` et `let rec s n = s (n + 1)` a pour type `int -> 'a`.

== Comparaison polymorphe : `<`

En OCaml, `<` (comme `=`, `<=`, `>`, `>=` et `compare`) est une fonction polymorphe de type `'a -> 'a -> bool` qui effectue une comparaison structurelle générique.

#propriete(coeur: true)[Ordre structurel de `<`][
  - *Tuples, listes, tableaux, enregistrements* : ordre lexicographique (`[]` est plus petit que toute liste non vide).
  - *Types sommes* : les constructeurs sans argument sont toujours plus petits que ceux avec arguments ; dans chaque catégorie, ils suivent l'ordre de déclaration, puis les arguments sont comparés lexicographiquement.
]

#slide()

```ocaml
(1, 5) < (2, 0)         (* true *)
[1; 2] < [1; 2; 0]      (* true *)

type t = A of int | B | C of int
(* B < A 0  -> true  (sans argument < avec argument) *)
(* A 5 < C 0 -> true (ordre de déclaration) *)
(* A 1 < A 2 -> true (comparaison des arguments) *)
```

#underline[Remarque] :
- *Échec à l'exécution* : comparer deux fonctions lève `Invalid_argument "compare: functional value"`, par exemple `(fun x -> x) < (fun x -> x)`.
- *Non-terminaison* : sur des valeurs cycliques (`let rec l = 1 :: l in l < l`), la comparaison boucle indéfiniment.
- *Redéfinition* : `<` est un identifiant ordinaire que l'on peut redéfinir (`let (<) a b = ...`), mais cela masque la comparaison polymorphe dans la suite de la portée (y compris pour `int`, `float`, etc.).

== Types cycliques

Par défaut, l'inférence de types d'OCaml rejette les _types cycliques_ (ou infinis) grâce au test d'occurrence lors de l'unification : une variable de type `'a` ne peut pas être unifiée avec un type qui la contient.

```ocaml
let f x = x x      (* rejeté : 'a apparaît dans 'a -> 'b *)
let rec g x = g    (* rejeté : 'b apparaît dans 'a -> 'b *)
let rec l = [l]    (* rejeté : 'a apparaît dans 'a list *)
```

#slide()

#underline[Remarque] :
- L'option `-rectypes` autorise ces types (notés avec `as`, ex. `('a -> 'b as 'a) -> 'b` pour `f`), mais elle est désactivée par défaut car elle masque de nombreuses erreurs (argument oublié, liste mal formée).
- Un type récursif standard doit passer par un constructeur nommé (type somme ou enregistrement) : `type 'a liste = V | C of 'a * 'a liste`.
- Un type fini peut en revanche contenir des _valeurs_ cycliques : `let rec ones = 1 :: ones` est valide et de type `int list`.

== Égalité structurelle `=` et physique `==`

#propriete(coeur: true)[`=` vs `==`][
  - `=` (et `<>`) teste l'*égalité structurelle* : compare récursivement les valeurs (lève une exception sur les fonctions, boucle sur les cycles).
  - `==` (et `!=`) teste l'*égalité physique* : compare les adresses en mémoire (ou les valeurs immédiates pour `int`, `bool`, constructeurs sans argument).
]

```ocaml
[1; 2] = [1; 2]      (* true  : mêmes éléments *)
[1; 2] == [1; 2]     (* false : deux blocs distincts en mémoire *)
ref 0 = ref 0        (* true  : même contenu *)
ref 0 == ref 0       (* false : deux références distinctes *)
nan = nan            (* false : norme IEEE 754 *)
```

#slide()

Sur une structure récursive comme une formule propositionnelle, une même sous-formule peut être _partagée_ en mémoire (représentation en graphe acyclique) ou dupliquée :

```ocaml
type formule = Var of string | Et of formule * formule

let f = Et (Var "p", Var "q")
let g = Et (f, f)
let h = Et (Et (Var "p", Var "q"), Et (Var "p", Var "q"))
(* g = h vaut true, g == h vaut false.
   Dans g, les deux fils sont physiquement égaux (==), pas dans h. *)
```

#slide()

Ce partage change radicalement le coût d'une comparaison : si l'on définit `let rec chaine n = if n = 0 then Var "p" else let f = chaine (n - 1) in Et (f, f)`, la valeur `c = chaine 30` n'occupe que $31$ blocs en mémoire, mais `c = c` parcourt l'arbre déplié de $2^30$ feuilles alors que `c == c` répond en $cal(O)(1)$. De même, lors d'une simplification ou substitution, tester `f1' == f1 && f2' == f2` en $cal(O)(1)$ permet de renvoyer le nœud d'origine sans réallocation.

#slide()

#exercice[Détection de cycle (algorithme de Floyd)][
  On souhaite tester si une liste OCaml `l : 'a list` contient un cycle (comme `let rec l = 1 :: 2 :: l`), en temps linéaire et en espace auxiliaire $cal(O)(1)$, à l'aide de deux pointeurs _tortue_ (qui avance d'un maillon) et _lièvre_ (qui avance de deux maillons).
  + Écrire une fonction `a_cycle : 'a list -> bool` mettant en œuvre cet algorithme.
  + Expliquer pourquoi il faut comparer la tortue et le lièvre avec `==` et non `=`.
  + Justifier la terminaison, la correction et la complexité de `a_cycle`.
][
  + On fait avancer `tortue` d'un maillon et `lievre` de deux maillons à chaque appel récursif terminal :
    ```ocaml
    let a_cycle l =
      let rec aux tortue lievre = match tortue, lievre with
        | _, [] | _, [_] -> false
        | _ :: t, _ :: _ :: h -> t == h || aux t h
        | [], _ -> false
      in
      aux l l
    ```
  + L'opérateur `=` compare les valeurs récursivement : sur une liste cyclique, `t = h` ne termine pas. Même sur une liste acyclique (par exemple `[1; 1; ...; 1]`), chaque appel à `t = h` parcourt le reste de la liste et fait passer la complexité de linéaire à quadratique. L'opérateur `==` compare directement les adresses des deux maillons en $cal(O)(1)$.
  + *Sans cycle*, le lièvre atteint `[]` ou `[_]` en au plus $floor(n / 2)$ étapes, où $n$ est la taille de `l`. Comme il reste strictement en avance sur la tortue après le premier pas, `t == h` ne vaut jamais `true` et la fonction renvoie `false`.

    *Avec cycle*, notons $μ ≥ 0$ le nombre de maillons avant l'entrée du cycle et $λ ≥ 1$ la taille du cycle. Après $k ≥ μ$ étapes, la tortue et le lièvre sont tous deux dans le cycle, aux positions $(k - μ) mod λ$ et $(2k - μ) mod λ$ depuis l'entrée. Ils coïncident si et seulement si $2k ≡ k [λ]$, soit $λ mid(|) k$. Le plus petit entier $k ≥ max(1, μ)$ multiple de $λ$ vérifie $k ≤ μ + λ$, donc les deux pointeurs se rencontrent en au plus $μ + λ$ étapes et `a_cycle` renvoie `true`.

    Chaque étape s'exécute en $cal(O)(1)$ et la récursion est terminale, d'où une complexité en temps $cal(O)(μ + λ)$ et en espace auxiliaire $cal(O)(1)$.
]

== Valeurs _boxed_ et _unboxed_

Pour le polymorphisme paramétrique, toute valeur OCaml occupe un mot machine (64 bits). Le bit de poids faible distingue les valeurs immédiates des pointeurs pour le ramasse-miettes.

#propriete(coeur: true)[Représentation _unboxed_ vs _boxed_][
  - *Valeurs immédiates (_unboxed_)* : bit de poids faible à `1`, stockées directement dans le mot sans allocation (`int` sur 63 bits d'où `max_int` $= 2^62 - 1$, `bool`, `char`, `unit`, constructeurs sans argument comme `[]`, `None`).
  - *Valeurs sur le tas (_boxed_)* : bit de poids faible à `0`, pointeur vers un bloc alloué sur le tas (`float`, `string`, `int64`, tuples, enregistrements, tableaux, références, fonctions, constructeurs avec arguments).
]

#slide()

```ocaml
max_int               (* 2^62 - 1 : int sur 63 bits *)
1 == 1                (* true  : int est unboxed *)
None == None          (* true  : constructeur sans argument *)
Some 1 == Some 1      (* false : deux blocs sur le tas *)
float_of_int 1 == 1.0 (* false : float est boxed *)
```

#slide()

#underline[Remarque] :
- Bien que `float` soit _boxed_ en général (un flottant IEEE 754 utilise 64 bits complets), les tableaux `float array` et les enregistrements composés uniquement de `float` stockent leurs flottants de façon contiguë sans indirection.
- L'attribut `[@@unboxed]` sur un type somme à un seul constructeur d'un argument (ou un enregistrement à un seul champ), comme `type id = Id of int [@@unboxed]`, supprime le bloc d'indirection à l'exécution tout en préservant le typage fort (`Id 1 == Id 1` vaut alors `true`).

== Restriction de valeur (_value restriction_)

Pour préserver la sûreté du typage en présence d'état mutable, OCaml ne généralise le type d'une déclaration `let x = e` que si `e` est syntaxiquement une _valeur_ (constante, variable, fonction `fun ... -> ...`, constructeur appliqué à des valeurs) et non un appel de fonction.

```ocaml
let r = ref []          (* '_weak1 list ref : monomorphe ! *)
let () = r := [1]       (* fixe '_weak1 = int *)
(* r := ["a"]           -> erreur de typage *)

let id x = x
let f = List.map id     (* '_weak2 list -> '_weak2 list *)
let g l = List.map id l (* 'a list -> 'a list : η-expansion *)
```

#slide()

#underline[Remarque] : si `r` avait le type polymorphe `'a list ref`, on pourrait écrire `r := [1]` (en instanciant `'a = int`) puis lire `!r` comme une `string list`, ce qui briserait la sûreté du typage. Pour une fonction obtenue par application partielle (`f`), l'η-expansion (`fun l -> ... l`) rétablit le polymorphisme.

== Partage involontaire avec `Array.make`

`Array.make n v` évalue `v` _une seule fois_ et remplit les `n` cases avec la même référence. Si `v` est mutable (tableau, référence, enregistrement mutable), toutes les cases partagent le même objet.

```ocaml
let m = Array.make 3 (Array.make 3 0)
let () = m.(0).(0) <- 1
(* m = [|[|1; 0; 0|]; [|1; 0; 0|]; [|1; 0; 0|]|] *)

let m = Array.make_matrix 3 3 0
let m = Array.init 3 (fun _ -> Array.make 3 0)
```

== Ordre d'évaluation non spécifié

En OCaml, l'ordre d'évaluation des arguments d'une fonction, des opérandes d'un opérateur et des composantes d'un tuple n'est _pas spécifié_ (en pratique, l'implémentation évalue souvent de droite à gauche).

```ocaml
let x = ref 0
let p = ((incr x; !x), !x) (* dépend de l'ordre : (1, 0) en OCaml *)

(* À privilégier : expliciter l'ordre avec let ... in *)
let a = (incr x; !x) in
let b = !x in
(a, b)
```

= Python

== Types et tailles

Python ne fixe pas de taille mémoire commune à toutes les implémentations pour ses objets.

#table(
  columns: (1fr, 2.3fr),
  [*Type*], [*Taille ou valeurs*],
  [`int`], [entier de précision arbitraire, limité par la mémoire disponible],
  [`float`], [flottant, généralement représenté en double précision sur 64 bits],
  [`bool`], [`True` ou `False`],
  [`str`], [suite de caractères Unicode de taille variable],
  [`bytes`], [suite d'octets de taille variable],
  [`list`], [liste de taille variable],
)

`sys.getsizeof(x)` donne une taille en octets propre à l'implémentation, sans inclure récursivement la taille des objets référencés par `x`.

== Comparaisons chaînées : `if 1 in L == True`

En Python, `in` est un opérateur de comparaison au même titre que `==`, `<` ou `is`. Or les opérateurs de comparaison sont _chaînés_ : `a op1 b op2 c` s'évalue comme `(a op1 b) and (b op2 c)` (en n'évaluant `b` qu'une fois).

#underline[Remarque] : l'expression `1 in L == True` est interprétée comme `(1 in L) and (L == True)`, et non comme `(1 in L) == True`.

```python
L = [1, 2]
if 1 in L == True:   # False, car L == True est False
    ...
if 1 in L:           # True (forme à privilégier)
    ...
```

= SQL

== Types et tailles

Les types SQL décrivent les valeurs d'une colonne. Leur taille de stockage et parfois leur comportement dépendent du système de gestion de base de données.

#table(
  columns: (1.2fr, 2.1fr),
  [*Type*], [*Taille ou valeurs*],
  [`SMALLINT`, `INTEGER`, `BIGINT`], [entiers, souvent sur 2, 4 et 8 octets respectivement],
  [`NUMERIC(p, s)`], [nombre exact d'au plus $p$ chiffres, dont $s$ après la virgule],
  [`REAL`, `DOUBLE PRECISION`], [flottants de précision dépendant du système],
  [`CHAR(n)`, `VARCHAR(n)`], [texte de $n$ caractères ou d'au plus $n$ caractères],
  [`BOOLEAN`], [valeur booléenne],
)

Par exemple, SQLite utilise un typage flexible : hors tables `STRICT`, une colonne `INTEGER` peut aussi contenir du texte, et `VARCHAR(n)` n'impose pas la limite $n$.

== Logique trivaluée et `NULL`

En SQL, `NULL` représente une valeur inconnue ou absente. Toute comparaison avec `NULL` (y compris `NULL = NULL` et `NULL <> NULL`) s'évalue à `UNKNOWN`, et non `TRUE` ou `FALSE`. Or `WHERE` ne conserve que les lignes où la condition vaut `TRUE`.

#propriete(coeur: true)[Manipuler `NULL`][
  - Utiliser `IS NULL` et `IS NOT NULL` pour tester l'absence de valeur.
  - `x NOT IN (SELECT y FROM t)` équivaut à `x <> y1 AND x <> y2 AND ...` : dès qu'un seul `y` vaut `NULL`, l'expression ne vaut jamais `TRUE` et la requête ne renvoie *aucune ligne*.
]

#slide()

```sql
-- Piège : renvoie 0 ligne si B.x contient au moins un NULL
SELECT * FROM A WHERE A.x NOT IN (SELECT B.x FROM B);

-- Correct : filtrer les NULL ou utiliser NOT EXISTS
SELECT * FROM A WHERE NOT EXISTS (
  SELECT 1 FROM B WHERE B.x = A.x
);
```

== Ordre logique d'exécution : `WHERE` et `HAVING`

Une requête `SELECT` s'évalue logiquement dans l'ordre suivant (différent de l'ordre d'écriture) :

#align(center)[
  `FROM` / `JOIN` $→$ `WHERE` $→$ `GROUP BY` $→$ `HAVING` $→$ `SELECT` $→$ `DISTINCT` $→$ `ORDER BY` $→$ `LIMIT`
]

#propriete(coeur: true)[`WHERE` vs `HAVING`][
  - `WHERE` filtre les *lignes* avant le regroupement : il ne peut pas contenir de fonction d'agrégation (`COUNT`, `SUM`, `AVG`...).
  - `HAVING` filtre les *groupes* après `GROUP BY` et peut utiliser des agrégats.
]

```sql
SELECT dept, AVG(salaire)
FROM employes
WHERE actif = 1
GROUP BY dept
HAVING COUNT(*) >= 5;
```

== `LEFT JOIN` : condition dans `ON` ou dans `WHERE`

Lors d'une jointure externe `A LEFT JOIN B ON ...`, une ligne de `A` sans correspondance dans `B` est conservée avec des `NULL` pour les colonnes de `B`.

#underline[Remarque] : une condition sur `B` placée dans `WHERE` s'applique _après_ la jointure : elle rejette les lignes où `B` vaut `NULL` et transforme silencieusement le `LEFT JOIN` en `INNER JOIN`.

```sql
-- Conserve tous les clients (même sans commande en 2026)
SELECT c.nom, k.id
FROM clients c
LEFT JOIN commandes k ON k.client_id = c.id AND k.annee = 2026;

-- Élimine les clients sans commande en 2026 (devient un INNER JOIN)
SELECT c.nom, k.id
FROM clients c
LEFT JOIN commandes k ON k.client_id = c.id
WHERE k.annee = 2026;
```

== `COUNT(*)` et `COUNT(col)`

#propriete(coeur: true)[Comportement des agrégats et `NULL`][
  - `COUNT(*)` compte toutes les lignes, y compris celles contenant des `NULL`.
  - `COUNT(col)` (et `SUM`, `AVG`, `MIN`, `MAX`) ignore les valeurs `NULL` ; `COUNT(DISTINCT col)` compte les valeurs non nulles distinctes.
  - Sur une table vide, `SELECT COUNT(*) FROM t` renvoie une ligne (`0`) et `SELECT SUM(col) FROM t` renvoie une ligne (`NULL`), mais avec un `GROUP BY` le résultat contient *0 ligne*.
]
