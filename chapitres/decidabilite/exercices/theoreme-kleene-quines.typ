#import "/load.typ": exercice, pb, question

#let ex = exercice(
  meta: (
    titre: "Théorème de récursion de Kleene et quines",
    chapitres: ("decidabilite-et-classes-de-complexite",),
    competences: ("arret", "reduction-indecidabilite"),
    langages: ("OCaml",),
    difficulte: 3,
    niveaux: ("MPI",),
    duree: (0, 40),
    mots-cles: ("Kleene", "point fixe", "quine", "auto-reproduction", "Rice", "spécialisation"),
  ),
)[
  On identifie un programme OCaml à son code source, vu comme une chaîne de caractères $p ∈ Σ^*$. On dispose d'une machine universelle $U$ telle que, pour un code $p$ de fonction à un argument et une entrée $x$, $U(p, x)$ simule l'exécution de $p$ sur $x$ (que l'on note simplement $p(x)$).

  Deux programmes $p$ et $q$ (à un argument) sont _sémantiquement équivalents_, ce que l'on note $p ≡ q$, si pour toute entrée $x$, soit $p(x)$ et $q(x)$ terminent tous deux (sans erreur) en renvoyant la même valeur, soit aucun des deux ne termine.

  On rappelle qu'en OCaml, dans `Printf.printf` ou `Printf.sprintf`, le spécificateur `%s` affiche une chaîne telle quelle tandis que `%S` l'affiche entre guillemets en échappant les caractères spéciaux (guillemets, antislashs…). Par exemple, ```ocaml Printf.printf "%S" "a\"b"``` affiche `"a\"b"`.

  #question(label: <q-kleene-quine>)[
    Un _quine_ est un programme qui, sans lire aucun fichier ni aucune entrée, affiche exactement son propre code source.
    + Expliquer brièvement pourquoi l'approche naïve consistant à écrire ```ocaml print_string "..."``` ne permet pas d'obtenir un quine.
    + Qu'affiche ```ocaml let f s = Printf.printf "%s %S" s s in f "bonjour"``` ?
    + En déduire un quine en OCaml de la forme ```ocaml let f s = Printf.printf "%s %S" s s in f "..."```.
  ][
    + Pour que ```ocaml print_string "..."``` affiche son propre code, la chaîne littérale entre guillemets devrait contenir tout le programme, donc être strictement plus longue qu'elle-même, ce qui est impossible.
    + Ce programme affiche `bonjour "bonjour"` : `%s` affiche `s` telle quelle, suivi d'une espace, puis `%S` affiche le littéral chaîne représentant `s` (avec ses guillemets et échappements).
    + Il suffit de choisir pour `s` le préfixe précédant le littéral chaîne, ce qui donne le quine d'une ligne suivant :
      ```ocaml
      let f s = Printf.printf "%s %S" s s in f "let f s = Printf.printf \"%s %S\" s s in f"
      ```
      En effet, `%s` affiche ```ocaml let f s = Printf.printf "%s %S" s s in f```, suivi d'une espace, puis `%S` affiche exactement le littéral `"let f s = Printf.printf \"%s %S\" s s in f"`.
  ]

  #question(label: <q-kleene-specialise>)[
    Écrire en OCaml une fonction ```ocaml specialise : string -> string -> string``` telle que, si `p` est le code source d'une fonction de deux arguments (de la forme ```ocaml fun a x -> ...``` où `a` est de type `string`) et `a` est une chaîne quelconque, alors `specialise p a` renvoie le code source d'une fonction d'un argument `x` calculant $p(a, x)$. Illustrer sur un exemple.
  ][
    Il suffit d'appliquer partiellement l'expression `p` au littéral chaîne représentant `a` :
    ```ocaml
    let specialise p a = Printf.sprintf "(%s) %S" p a
    ```
    Par exemple, pour ```ocaml p = "fun a x -> a ^ x"``` et ```ocaml a = "bonjour "```, ```ocaml specialise p a``` renvoie la chaîne `"(fun a x -> a ^ x) \"bonjour \""`, qui est bien le code source de la fonction ```ocaml fun x -> "bonjour " ^ x```. On note désormais $s(p, a)$ le code renvoyé par `specialise p a`.
  ]

  #question(label: <q-kleene-thm>)[
    Démontrer le _théorème de récursion de Kleene_ (ou _théorème du point fixe_) : pour toute fonction calculable $f : Σ^* ⟶ Σ^*$ (terminant sur toute entrée et transformant le code d'un programme à un argument en un autre code de programme à un argument), il existe un programme $p ∈ Σ^*$ tel que $p ≡ f(p)$.

    _Indication._ Considérer le code $q$ d'une fonction à deux arguments $(a, x)$ qui calcule $r = f(s(a, a))$ puis simule $r(x)$, et étudier le programme $p = s(q, q)$.
  ][
    Soit $f : Σ^* ⟶ Σ^*$ une fonction calculable qui termine sur toute entrée. On considère le programme $q$ à deux arguments $(a, x)$ défini comme suit :
    - calculer le code $c = s(a, a)$ à l'aide de `specialise`
    - calculer le code $r = f(c)$
    - simuler l'exécution de $r$ sur $x$ à l'aide de la machine universelle $U(r, x)$

    Posons $p = s(q, q)$. C'est bien le code source d'un programme à un argument $x$, qui exécute $q(q, x)$. Pour toute entrée $x$, l'exécution de $p(x)$ :
    1. calcule $c = s(q, q) = p$ (ce qui termine toujours)
    2. calcule $r = f(c) = f(p)$ (ce qui termine toujours par hypothèse sur $f$)
    3. exécute $U(f(p), x)$, c'est-à-dire simule $(f(p))(x)$

    Ainsi, pour toute entrée $x$, $p(x)$ et $(f(p))(x)$ ont exactement le même comportement (terminaison et valeur renvoyée). On en conclut $p ≡ f(p)$.
  ]

  #question(label: <q-kleene-applications>)[
    Déduire du théorème de récursion de Kleene les trois résultats suivants :
    + Il existe un programme $p$ qui, sur toute entrée $x$, termine et renvoie son propre code source $p$.
    + Le problème de l'arrêt #pb("ARRET") est indécidable (sans utiliser la fonction `paradoxe` du cours).
    + _Théorème de Rice_ : toute propriété sémantique non triviale $cal(P)$ des programmes (c'est-à-dire stable par $≡$, contenant au moins un programme $p_1 ∈ cal(P)$ et excluant au moins un programme $p_0 ∉ cal(P)$) est indécidable.
  ][
    + On définit la fonction calculable $f$ qui, à tout code $c ∈ Σ^*$, associe le code ```ocaml Printf.sprintf "fun _ -> %S" c``` de la fonction constante renvoyant la chaîne $c$. La fonction $f$ termine sur toute entrée. D'après @q-kleene-thm, il existe un programme $p$ tel que $p ≡ f(p)$. Pour toute entrée $x$, $(f(p))(x)$ termine et renvoie la chaîne $p$, donc $p(x)$ termine également et renvoie $p$ (son propre code source).

    + Supposons par l'absurde qu'un algorithme `arret` décide #pb("ARRET"). Fixons une entrée $x_0$ quelconque (par exemple `""`), un code `ok` de programme qui termine toujours (```ocaml fun _ -> ()```) et un code `boucle` de programme qui ne termine jamais (```ocaml let rec b x = b x in b```). On définit $f : Σ^* ⟶ Σ^*$ par :
      $ f(c) = cases("boucle" & "si" #`arret` c x_0 "renvoie" #`true`, "ok" & "sinon") $
      Comme `arret` termine sur toute entrée, $f$ est calculable et termine sur toute entrée. Par @q-kleene-thm, il existe un programme $p$ tel que $p ≡ f(p)$ :
      - si $p(x_0)$ termine alors `arret` sur $(p, x_0)$ renvoie `true`, donc $f(p) = "boucle"$ et $(f(p))(x_0)$ ne termine pas : contradiction avec $p ≡ f(p)$
      - si $p(x_0)$ ne termine pas alors `arret` sur $(p, x_0)$ renvoie `false`, donc $f(p) = "ok"$ et $(f(p))(x_0)$ termine : contradiction avec $p ≡ f(p)$

      Ainsi #pb("ARRET") est indécidable.

    + Supposons par l'absurde qu'un algorithme `decide` décide $cal(P)$. On définit $f : Σ^* ⟶ Σ^*$ par :
      $ f(c) = cases(p_0 & "si" #`decide` c "renvoie" #`true`, p_1 & "sinon") $
      La fonction $f$ est calculable et termine sur toute entrée (car `decide` termine toujours et $p_0, p_1$ sont fixés). D'après @q-kleene-thm, il existe un programme $p$ tel que $p ≡ f(p)$. Comme $cal(P)$ est sémantique, on a $p ∈ cal(P) <==> f(p) ∈ cal(P)$ :
      - si $p ∈ cal(P)$ alors `decide` sur $p$ renvoie `true`, donc $f(p) = p_0 ∉ cal(P)$ : contradiction
      - si $p ∉ cal(P)$ alors `decide` sur $p$ renvoie `false`, donc $f(p) = p_1 ∈ cal(P)$ : contradiction

      Dans les deux cas on aboutit à une contradiction, donc $cal(P)$ est indécidable.
  ]
]
