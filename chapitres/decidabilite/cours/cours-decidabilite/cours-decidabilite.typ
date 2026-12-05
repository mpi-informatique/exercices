#import "/load.typ": (
  colonnes-cours, competence, competences-cours, cours-et-presentation, double-implication, est-presentation,
  extrait-programme, hp, liste-cours, pb, slide, slides-only, solution, tableau, taille-presentation, theoremes,
)
#import theoremes: definition, exercice, methode, probleme, theoreme

#let competences = competences-cours(
  titre: "Décidabilité",
  cours: "cours-decidabilite",
  programme: extrait-programme(
    reference: "§ 9",
    lignes: (
      (
        [Problème de décision.],
        [La notion de machine de Turing est hors programme. On s'en tient à une présentation intuitive du modèle de calcul (code exécuté avec une machine à mémoire infinie).],
      ),
      ([Notion de machine universelle. Problème de l'arrêt.], []),
    ),
    mise-en-oeuvre: [Le modèle de calcul est une machine à mémoire infinie qui exécute un programme rédigé en OCaml ou en C. La maîtrise ou la technicité dans des formalismes avancés n'est pas un objectif du programme.],
  ),
  competence("probleme-decision-decidabilite", [Formaliser un problème de décision et montrer qu'il est décidable])[
  ],
  competence("arret", [Savoir que le problème de l'arrêt est indécidable et pouvoir le démontrer])[
    Savoir refaire la preuve par argument diagonal (`paradoxe <paradoxe>`) que #pb("ARRET") est indécidable.
  ],
  competence("reduction-indecidabilite", [Démontrer l'indécidabilité d'un problème $Π$ par réduction])[
    Réduire un problème indécidable connu vers $Π$ : $#pb("ARRET") scripts(≤)_m Π$ (ou $scripts(≤)_T Π$).\
    Savoir montrer une réduction en vérifiant toutes les conditions.
  ],
)
#show: cours-et-presentation.with(titre: competences.titre, niveau: "MPI", competences: competences)

= Problèmes de décision

#definition(coeur: true)[Problème de décision][
  Un _problème de décision_ est un couple $(I, I^+)$ où $I$ est l'ensemble des _instances_ et $I^+ ⊂ I$ l'ensemble des _instances positives_, pour lesquelles la réponse est « oui ».
]
On définit souvent $I^+$ par une question binaire sur les instances. \
Toute instance $x$ (entier, graphe, formule, programme…) peut être _encodée_ par un mot $⟨x⟩$ sur un alphabet fini $Σ$ : on peut donc voir un problème de décision comme le langage ${⟨x⟩ ∣ x ∈ I^+} ⊂ Σ^*$.

#slide()
#colonnes-cours(
  [
    #probleme[SAT][
      - Instance : une formule propositionnelle $φ$.
      - Question : $φ$ est-elle satisfiable ?
    ] <pb-sat>
    $I$ = ensemble des formules propositionnelles.\
    $I^+$ = ensemble des formules satisfiables.
  ],
  [
    #probleme[APPARTIENT][
      - Instance : un mot $m$ et un automate $A$.
      - Question : $m ∈ cal(L)(A)$ ?
    ] <pb-appartient>
    $I = {(m, A) ∣ m ∈ Σ^*, thick A "est un automate"}$.\
    $I^+ = {(m, A) ∈ I ∣ m ∈ cal(L)(A)}$.
  ],
)

= Algorithme

#definition(coeur: true)[Algorithme][
  Un _algorithme_ $A$ est une suite finie d'instructions qui s'applique à une entrée $i$, avec une mémoire disponible illimitée.\
  Sur une entrée $x$, $A(x)$ peut _terminer_ (renvoyer un résultat), s'arrêter sur une erreur ou s'exécuter indéfiniment.
]
#v(-.4em)
#definition[Programme][
  Un _programme_ est l'implémentation d'un algorithme dans un langage de programmation (OCaml, C...), encodée comme un mot fini appelé _code source_.
]

#let definition-machine-turing(hp: false, deterministe: false, langage: true) = definition(
  hp: hp,
)[Machine de Turing (MT)][
  Une _machine de Turing_ est un $8$-uplet $M = (Q, Σ, Γ, □, q_0, q_"oui", q_"non", δ)$ où :
  - $Q$ est un ensemble fini d'états, contenant un état initial $q_0$ et deux états d'arrêt distincts $q_"oui"$ et $q_"non"$
  - $Σ$ (alphabet d'entrée) et $Γ$ (alphabet du ruban) sont finis avec $Σ ⊂ Γ$ et $□ ∈ Γ ∖ Σ$ (symbole _blanc_)
  - #if deterministe [$δ : Q × Γ ⟶ Q × Γ × {-1, +1}$] else [$δ : Q × Γ ⟶ Q × Γ × {-1, +1}$ (déterministe) ou $δ : Q × Γ ⟶ cal(P)(Q × Γ × {-1, +1})$ (non-déterministe)]
  En l'état $q$ avec $a ∈ Γ$ en case $i$, #if deterministe [si $δ(q, a) = (q', b, μ)$, ] else [pour $(q', b, μ) = δ(q, a)$ (ou un choix $(q', b, μ) ∈ δ(q, a)$), ]$M$ écrit $b$ en case $i$, se déplace en case $i + μ$ et passe dans l'état $q'$. Le calcul s'arrête dès que $q_"oui"$ (acceptation) ou $q_"non"$ (rejet) est atteint.#if langage [\
    Le _langage reconnu_ par $M$ est $cal(L)(M) = {m ∈ Σ^* ∣ M$ accepte $m}$.]
]

#slide()
#taille-presentation(17pt)[
  On peut formaliser la notion d'algorithme par une machine de Turing (MT) munie d'un ruban infini de cases (contenant l'entrée complétée par des blancs $□$) et d'une tête de lecture/écriture guidée par un état interne :
  #v(-.5em)
  #definition-machine-turing(hp: true)
]

La _thèse de Church-Turing_ affirme que tout modèle de calcul raisonnable (OCaml, C, MT, grammaire contextuelle, $λ$-calcul…) définit les mêmes fonctions calculables et les mêmes problèmes décidables.

= Décidabilité

#definition(coeur: true)[Décidabilité][
  On dit qu'un algorithme $A$ _décide_ un problème de décision $Π = (I, I^+)$ si :
  - Pour toute instance $x ∈ I$, $A(x)$ termine.
  - $A(x)$ renvoie `true` si et seulement si $x ∈ I^+$.
]

#hp[Une MT décide $Π = (I, I^+)$ (encodé comme un langage) si $M$ s'arrête sur toute entrée et $cal(L)(M) = I^+$.]

#definition(coeur: true)[Problème décidable][
  Un problème de décision est _décidable_ (ou : _récursif_) s'il existe un algorithme qui le décide. \
  Sinon, il est est _indécidable_.
]

Pour montrer qu'un problème est décidable, il suffit d'exhiber un algorithme (ou programme) qui termine sur toutes les instances et répond correctement, quelle que soit sa complexité.

#slide()
#underline[Exemples] :
- @pb-sat est décidable : tester les $2^n$ valuations des $n$ variables de $φ$.
- @pb-appartient est décidable : lire chaque lettre de $m$ en maintenant l'ensemble des états atteints dans $A$.
- Si $I^+$ est fini alors $Π$ est décidable, en testant l'égalité de l'instance avec chaque élément de $I^+$ (stocké en dur).

#slide()
#exercice[Décidabilité non constructive][
  #colonnes-cours(
    columns: (auto, 1fr),
    [Montrer que @pb-sept-pi est décidable.],
    [
      #probleme(pause: false)[SEPT-DANS-PI][
        - Instance : un entier $k ∈ NN$.
        - Question : existe-t-il $k$ chiffres $7$ consécutifs dans le développement décimal de $π$ ?
      ] <pb-sept-pi>
    ],
  )
][
  On distingue deux cas, sans avoir besoin de savoir lequel est réalisé :
  - Si pour tout $k ∈ NN$ il existe $k$ chiffres $7$ consécutifs dans le développement décimal de $π$, alors $I^+ = NN$ et l'algorithme qui renvoie toujours `true` décide @pb-sept-pi.
  - Sinon, il existe un plus grand entier $k_max ∈ NN$ tel que $k_max$ chiffres $7$ consécutifs apparaissent dans $π$. Alors $I^+ = {0, …, k_max}$ est fini et l'algorithme qui renvoie `k <= k_max` décide @pb-sept-pi.
  Dans les deux cas, il existe un algorithme qui décide @pb-sept-pi, même si l'on ne sait pas aujourd'hui lequel.
]

#slides-only[== Semi-décidabilité]

#let definition-semi-decidable(hp: false) = definition(hp: hp)[Problème semi-décidable][
  $Π = (I, I^+)$ est un _problème semi-décidable_ (ou : _récursivement énumérable_) s'il existe un algorithme qui, pour tout $x ∈ I$, termine et renvoie `true` si $x ∈ I^+$, et renvoie `false` ou ne termine pas si $x ∉ I^+$.
]
#definition-semi-decidable(hp: true)
#underline[Remarque] : tout problème décidable est semi-décidable.

#exercice[Existence de problèmes indécidables][
  Par un argument de dénombrement, montrer qu'il existe des problèmes qui ne sont pas décidables.
][
  Un programme est un mot fini sur un alphabet fini $Σ$. Comme $Σ^* = union.big_(n ∈ NN) Σ^n$ est une union dénombrable d'ensembles finis, l'ensemble des programmes est dénombrable. Or l'ensemble des problèmes de décision $(NN, E)$ pour $E ⊂ NN$ est en bijection avec $cal(P)(NN)$, qui n'est pas dénombrable. Comme un même programme ne peut pas semi-décider deux problèmes $(NN, E)$ et $(NN, E')$ avec $E ≠ E'$ (l'ensemble des entrées sur lesquelles il renvoie `true` détermine $E$), il existe des problèmes qui ne sont pas semi-décidables, et a fortiori indécidables.
]

#slide()
#exercice[Complémentaire d'un problème][
  On note $overline(Π) = (I, I ∖ I^+)$ le _problème complémentaire_ de $Π = (I, I^+)$.
  + Montrer que $Π$ est décidable si et seulement si $overline(Π)$ est décidable.
  + Montrer que $Π$ est décidable si et seulement si $Π$ et $overline(Π)$ sont tous deux semi-décidables.
][
  + Si $A$ décide $Π$, l'algorithme qui exécute $A(x)$ puis renvoie sa négation termine toujours et décide $overline(Π)$. La réciproque s'obtient de même puisque $overline(overline(Π)) = Π$.
  + Si $Π$ est décidable alors $Π$ et $overline(Π)$ sont décidables, donc semi-décidables. Réciproquement, soient $A_1$ un semi-décideur de $Π$ et $A_2$ un semi-décideur de $overline(Π)$. Sur une instance $x ∈ I$, on simule $A_1(x)$ et $A_2(x)$ en parallèle (en alternant une étape de chaque calcul) : on renvoie `true` dès que $A_1(x)$ termine en renvoyant `true`, et `false` dès que $A_2(x)$ termine en renvoyant `true`. Comme $x ∈ I^+$ ou $x ∈ I ∖ I^+$, l'un des deux termine forcément en renvoyant `true`, donc cet algorithme décide $Π$.
] <ex-complementaire>

#slide()
#exercice[Union et intersection][
  Soient $Π_1 = (I, I_1^+)$ et $Π_2 = (I, I_2^+)$ deux problèmes de décision.
  + Montrer que si $Π_1$ et $Π_2$ sont décidables alors $(I, I_1^+ ∩ I_2^+)$ et $(I, I_1^+ ∪ I_2^+)$ sont décidables.
  + Montrer que si $Π_1$ et $Π_2$ sont semi-décidables alors $(I, I_1^+ ∩ I_2^+)$ et $(I, I_1^+ ∪ I_2^+)$ sont semi-décidables.
][
  + Soient $A_1$ et $A_2$ des décideurs respectifs de $Π_1$ et $Π_2$. Sur $x ∈ I$, on exécute $A_1(x)$ puis $A_2(x)$ et on renvoie `A_1(x) && A_2(x)` pour l'intersection, ou `A_1(x) || A_2(x)` pour l'union.
  + Soient $A_1$ et $A_2$ des semi-décideurs respectifs de $Π_1$ et $Π_2$.
    - Pour l'intersection, on exécute $A_1(x)$ puis, s'il termine en renvoyant `true`, on exécute $A_2(x)$ et on renvoie son résultat.
    - Pour l'union, on simule $A_1(x)$ et $A_2(x)$ en parallèle (en alternant une étape de chaque calcul) et on renvoie `true` dès que l'un des deux termine en renvoyant `true`.
]

#slide()
#theoreme(hp: true)[Semi-décidabilité et certificat][
  $Π = (I, I^+)$ est semi-décidable si et seulement s'il existe un alphabet fini $Σ ≠ ∅$ et un algorithme $V$ qui termine sur toute entrée $(x, c) ∈ I × Σ^*$ tels que :
  $ ∀ x ∈ I, thick x ∈ I^+ <==> ∃ c ∈ Σ^*, thick V(x, c) = #`true` $
][
  #double-implication[
    Si $A$ semi-décide $Π$, on définit $V(x, c)$ en simulant $A(x)$ pendant au plus $|c|$ étapes : $V$ renvoie `true` si $A(x)$ termine en renvoyant `true` dans ce délai, et `false` sinon. Alors $V$ termine toujours et vérifie l'équivalence (pour $x ∈ I^+$ accepté en $n$ étapes, tout mot $c$ de longueur $n$ convient).
  ][
    Réciproquement, on énumère les mots $c ∈ Σ^*$ par longueur croissante (et ordre lexicographique à longueur fixée) et on exécute $V(x, c)$ jusqu'à obtenir `true`. Si $x ∈ I^+$ alors un certificat finit par être trouvé, sinon l'algorithme ne termine jamais.
  ]
] <thm-certificat>

#underline[Remarques] :
- On dit que $V$ est un _vérifieur_ et $c$ un _certificat_ (preuve) de l'appartenance de $x$ à $I^+$.
- Un problème est donc semi-décidable s'il est possible de vérifier qu'une instance est positive à l'aide d'un certificat.

#let probleme-preuve(contexte: $Γ$, pause: false) = probleme(pause: pause)[PREUVE][
  - Instance : un ensemble fini $#contexte$ de formules et une formule $φ$.
  - Question : $#contexte ⊢ φ$ est-il prouvable ?
]

#slide()
#taille-presentation(18pt)[
  #exercice(pause: false)[Décidabilité de @pb-preuve et @pb-consequence][
    #colonnes-cours(
      align: top,
      empiler-presentation: false,
      [
        #probleme-preuve() <pb-preuve>
      ],
      [
        #probleme(pause: false)[CONSEQUENCE][
          - Instance : ensemble fini $Γ$ de formules, formule $φ$.
          - Question : $φ$ est-elle conséquence de $Γ$ ($Γ ⊨ φ$) ?
        ] <pb-consequence>
      ],
    )
    + Montrer que @pb-preuve est décidable en logique propositionnelle.
    + Montrer que @pb-preuve est semi-décidable en logique du premier ordre.
  ][
    + En logique propositionnelle, par correction et complétude de la déduction naturelle, $Γ ⊢ φ$ est prouvable si et seulement si $Γ ⊨ φ$. On le décide en testant les $2^n$ valuations de ses $n$ variables (ou en testant si $(⋀_(ψ ∈ Γ) ψ) ∧ ¬ φ$ n'est pas dans @pb-sat).
    + En logique du premier ordre, un arbre de preuve (encodé) est un certificat dont la validité se vérifie algorithmiquement en contrôlant chaque règle d'inférence et chaque hypothèse. Ainsi, @pb-preuve est semi-décidable d'après @thm-certificat.
  ]

  #underline[Remarque] : par correction et complétude, on a $Γ ⊢ φ <==> Γ ⊨ φ$, donc @pb-preuve et @pb-consequence coïncident : en logique propositionnelle, les deux sont décidables ; au premier ordre, les deux sont semi-décidables.
]

= Problème de l'arrêt

== Machine universelle

#definition[Machine universelle][
  Une _machine universelle_ est un programme $U$ qui prend en entrée le code source $f$ d'un programme et une entrée $x$, puis simule l'exécution de $f$ sur $x$ : $U(f, x)$ renvoie le même résultat que $f$ sur $x$, s'arrête sur une erreur si $f$ le fait, et ne termine pas si $f$ ne termine pas sur $x$.
] <def-machine-universelle>

#taille-presentation(17pt)[
  Un interpréteur (comme `utop` en OCaml ou `python`) est une machine universelle : il exécute n'importe quel programme fourni sous forme de texte. Puisque $U$ manipule le code source de $f$ comme une donnée, un programme peut recevoir son propre code en entrée, ou simuler une exécution pas à pas.\
  #underline[Attention] : la fonction OCaml `let applique f x = f x` reçoit une fonction déjà interprétée et n'est pas une machine universelle. Par commodité dans les preuves en OCaml, on s'autorisera toutefois à écrire `f x` au lieu de $U(f, x)$ et à passer directement une fonction au lieu de son code source.
]

== Problème de l'arrêt

#let probleme-arret = probleme[ARRET][
  - Instance : le code source $f$ d'un programme et une entrée $x$ pour ce programme.
  - Question : l'exécution de $f$ sur $x$ s'arrête-t-elle en temps fini ?
]

#probleme-arret <pb-arret>

#theoreme(coeur: true)[Le problème @pb-arret est indécidable.]

#solution[
  Supposons qu'un algorithme `arret` décide le problème. On définit alors le programme suivant, où `p` est le code d'un programme prenant un code en entrée.

  #colonnes-cours(
    columns: (1fr, 1.5fr),
    [
      ```ocaml
      let paradoxe p =
        let rec boucle () = boucle () in
        if arret p p then boucle ()
      ```
    ],
    [
      Soit $d$ le code de `paradoxe`. Exécutons `paradoxe` sur $d$.
      - Si `arret d d` renvoie `true`, l'exécution boucle et ne s'arrête pas.
      - Si `arret d d` renvoie `false`, l'exécution s'arrête immédiatement.
    ],
  )

  Dans les deux cas, `arret d d` renvoie une réponse fausse. L'algorithme `arret` ne peut donc pas exister.
]

#slide()
#exercice[Semi-décidabilité de l'arrêt et de son complémentaire][
  Le problème @pb-arret et son complémentaire $overline(#[@pb-arret])$ sont-ils semi-décidables ?
][
  - @pb-arret est semi-décidable : à l'aide d'une machine universelle $U$, on simule l'exécution de $f$ sur $x$ et on renvoie `true` dès que la simulation s'arrête (en OCaml : ```ocaml let semi_arret f x = try ignore (f x); true with _ -> true```, une erreur étant aussi un arrêt).
  - $overline(#[@pb-arret])$ n'est pas semi-décidable : sinon, @pb-arret et $overline(#[@pb-arret])$ seraient tous deux semi-décidables, donc @pb-arret serait décidable d'après @ex-complementaire, ce qui contredit le théorème précédent.
]

_Et si le temps de simulation était borné ?_ Avec une borne $t$ fournie en entrée, on décide si $f(x)$ s'arrête en au plus $t$ étapes en simulant ces étapes. Il ne peut donc exister de fonction calculable $B(f, x)$ qui majore le temps d'arrêt de toute exécution qui termine. Une telle borne permettrait de décider @pb-arret en simulant $f(x)$ pendant $B(f, x)$ étapes.

= Réductions

#slides-only[== Fonctions calculables et réductions]

#definition[Fonction calculable][
  Une fonction $f : E ⟶ F$ est _calculable_ s'il existe un algorithme qui, pour tout $x ∈ E$, termine et renvoie $f(x)$.
]

#slide()
#definition(coeur: true)[Réductions many-one et Turing][
  Soient $Π_1 = (I_1, I_1^+)$ et $Π_2 = (I_2, I_2^+)$ deux problèmes de décision.
  - $Π_1$ se _réduit many-one_ à $Π_2$, noté $Π_1 ≤_m Π_2$, s'il existe une fonction calculable $ρ : I_1 ⟶ I_2$ telle que :
  $ ∀ x ∈ I_1, thick x ∈ I_1^+ <==> ρ(x) ∈ I_2^+ $
  - $Π_1$ se _réduit au sens de Turing_ à $Π_2$, noté $Π_1 ≤_T Π_2$, si, en disposant d'un algorithme $A_2$ qui décide $Π_2$, on peut construire un algorithme $A_1$ qui décide $Π_1$ en effectuant un nombre fini d'appels à $A_2$.

  Lorsqu'il n'y a pas d'ambiguïté, on note simplement $Π_1 ≤ Π_2$.
] <def-reductions>

#slide()
#underline[Intuitivement] : $Π_1$ se réduit à $Π_2$ ($Π_1 ≤ Π_2$), signifie que $Π_2$ est au moins aussi difficile que $Π_1$, ou encore que résoudre $Π_1$ peut se ramener à la résolution de $Π_2$.

#exercice[Propriétés des réductions][
  + Montrer que les relations $≤_m$ et $≤_T$ sont réflexives et transitives.
  + Montrer que : $Π_1 ≤_m Π_2 ==> Π_1 ≤_T Π_2$.
][
  + La fonction identité $i ⟼ i$ (calculable) montre $Π ≤_m Π$, et un algorithme effectuant un unique appel à un décideur de $Π$ montre $Π ≤_T Π$.
    Pour la transitivité : si $ρ_1 : I_1 ⟶ I_2$ réalise $Π_1 ≤_m Π_2$ et $ρ_2 : I_2 ⟶ I_3$ réalise $Π_2 ≤_m Π_3$, alors $ρ_2 ∘ ρ_1$ est calculable et réalise $Π_1 ≤_m Π_3$. De même pour $≤_T$, en remplaçant dans le décideur de $Π_1$ chaque appel au décideur de $Π_2$ par un algorithme appelant un nombre fini de fois un décideur de $Π_3$, on obtient un décideur de $Π_1$ n'effectuant qu'un nombre fini d'appels au décideur de $Π_3$.
  + Si $ρ : I_1 ⟶ I_2$ est calculable et vérifie $∀ x ∈ I_1, thick x ∈ I_1^+ <==> ρ(x) ∈ I_2^+$, et si $A_2$ décide $Π_2$, alors l'algorithme $A_1 = A_2 ∘ ρ$ effectue un unique appel à $A_2$ (sans en modifier le résultat) et décide $Π_1$, d'où $Π_1 ≤_T Π_2$.
]

#slide()

#exercice[][
  Montrer que $#[@pb-accessible] ≤_m #[@pb-chemin]$.
  #colonnes-cours(
    align: top,
    [
      #probleme(pause: false)[ACCESSIBLE][
        - Instance : un graphe fini $G = (S, A)$ et $s, t ∈ S$.
        - Question : existe-t-il un chemin de $s$ à $t$ dans $G$ ?
      ] <pb-accessible>
    ],
    [
      #probleme(pause: false)[CHEMIN][
        - Instance : $G = (S, A)$, $s, t ∈ S$ et $k ∈ NN$.
        - Question : existe-t-il un chemin de $s$ à $t$ de longueur au plus $k$ ?
      ] <pb-chemin>
    ],
  )
][
  Si $G$ a $n$ sommets, la fonction calculable $(G, s, t) ⟼ (G, s, t, n - 1)$ convient : un chemin de longueur au plus $n - 1$ est un chemin et, réciproquement, tout chemin de $s$ à $t$ peut être raccourci en un chemin élémentaire d'au plus $n - 1$ arêtes.
]

#slides-only[== Transfert de la décidabilité et de la semi-décidabilité]

#theoreme(coeur: true)[Transfert de la décidabilité][
  Si $Π_1 ≤ Π_2$ (réduction Turing ou many-one) alors :
  #liste-cours(
    columns: 2,
    numerotee: false,
    [Si $Π_2$ est décidable alors $Π_1$ est décidable.],
    [Si $Π_1$ est indécidable alors $Π_2$ est indécidable.],
  )
]
#solution[
  Par définition de $Π_1 ≤_T Π_2$ (qui englobe $Π_1 ≤_m Π_2$), un décideur $A_2$ de $Π_2$ permet de construire un décideur $A_1$ de $Π_1$ (dans le cas many-one, $A_1 = A_2 ∘ ρ$). Le second énoncé est la contraposée du premier.
]
#methode(
  title: [Pour montrer que $Π$ est indécidable, il suffit de réduire à $Π$ un problème indécidable connu, par exemple $#[@pb-arret] ≤ Π$.],
)[]
#underline[Attention] : ne pas se tromper de sens. Montrer $Π ≤ #[@pb-arret]$ ne prouve rien sur $Π$.

#slide()
#exercice[Réductions et semi-décidabilité][
  + Montrer que si $Π_1 ≤_m Π_2$ et si $Π_2$ est semi-décidable alors $Π_1$ est semi-décidable (en déduire que si $Π_1$ n'est pas semi-décidable alors $Π_2$ ne l'est pas non plus).
  + Ce résultat reste-t-il vrai si l'on remplace $≤_m$ par $≤_T$ ?
][
  + Soient $ρ : I_1 ⟶ I_2$ réalisant $Π_1 ≤_m Π_2$ et $A_2$ un semi-décideur de $Π_2$. Sur $x ∈ I_1$, on calcule $ρ(x)$ (qui termine toujours) puis on exécute $A_2(ρ(x))$. Si $x ∈ I_1^+$ alors $ρ(x) ∈ I_2^+$ et $A_2(ρ(x))$ termine en renvoyant `true`. Sinon $ρ(x) ∉ I_2^+$ et $A_2(ρ(x))$ renvoie `false` ou ne termine pas. Le second énoncé est la contraposée.
  + Non. En effet, `let non_arret f x = not (arret f x)` montre $overline(#[@pb-arret]) ≤_T #[@pb-arret]$, alors que @pb-arret est semi-décidable et $overline(#[@pb-arret])$ ne l'est pas.
]

#slides-only[== Exemples de problèmes indécidables]

#exercice[][
  + Montrer que @pb-arret-vide est indécidable ($#[@pb-arret] ≤_m #[@pb-arret-vide]$).
  + Montrer que @pb-equivalence est indécidable ($#[@pb-arret] ≤_T #[@pb-equivalence]$).

  #colonnes-cours(
    align: top,
    columns: (1fr, 1.3fr),
    [
      #probleme(pause: false)[ARRET-VIDE][
        - Instance : le code source de ```ocaml g : unit -> 'a```.
        - Question : `g ()` s'arrête-t-il en temps fini ?
      ] <pb-arret-vide>
    ],
    [
      #probleme(pause: false)[EQUIVALENCE][
        - Instance : les codes sources de deux programmes $f_1$ et $f_2$.
        - Question : $f_1$ et $f_2$ ont-ils le même comportement (terminent sur les mêmes entrées et renvoient les mêmes valeurs) ?
      ] <pb-equivalence>
    ],
  )

][
  + Supposons disposer d'une fonction `arret_vide` décidant @pb-arret-vide. On définit :
    ```ocaml
    let arret f x =
      let g () = f x in
      arret_vide g
    ```
    La fonction `g` n'est pas exécutée lors de sa définition : on construit son code (via @def-machine-universelle) et on le passe à `arret_vide`. Comme `g ()` s'arrête si et seulement si `f x` s'arrête, on obtient $#[@pb-arret] ≤_m #[@pb-arret-vide]$, donc @pb-arret-vide est indécidable.
  + Supposons disposer d'une fonction `equiv` décidant @pb-equivalence. On définit :
    ```ocaml
    let arret f x =
      let f1 () = try ignore (f x) with _ -> () in
      let f2 () = while true do () done in
      not (equiv f1 f2)
    ```
    Comme `f2 ()` ne termine jamais, `f1` et `f2` sont équivalentes si et seulement si `f x` ne termine pas. Ainsi `arret` décide @pb-arret, contradiction. Cette réduction est de Turing (et non many-one) à cause de la négation finale.
] <ex-equivalence>

#slide()
#exercice[][
  + Montrer que $overline(#[@pb-arret]) ≤_m #[@pb-equivalence]$ et $#[@pb-arret] ≤_m #[@pb-equivalence]$.
  + En déduire que ni @pb-equivalence ni $overline(#[@pb-equivalence])$ ne sont semi-décidables.
][
  + La fonction $(f, x) ⟼ (f_1, f_2)$ de l'@ex-equivalence[!] (sans la négation finale) est calculable et vérifie : `f x` ne termine pas si et seulement si $(f_1, f_2) ∈ #[@pb-equivalence]$. Elle montre donc $overline(#[@pb-arret]) ≤_m #[@pb-equivalence]$.\
    En remplaçant `f2` par ```ocaml let f2 () = ()```, `f1` et `f2` sont équivalentes si et seulement si `f x` termine, d'où $#[@pb-arret] ≤_m #[@pb-equivalence]$.
  + Comme $overline(#[@pb-arret])$ n'est pas semi-décidable, la première réduction montre que @pb-equivalence ne l'est pas. Une même fonction réalisant $Π_1 ≤_m Π_2$ réalise aussi $overline(Π_1) ≤_m overline(Π_2)$, donc la seconde réduction donne $overline(#[@pb-arret]) ≤_m overline(#[@pb-equivalence])$ et $overline(#[@pb-equivalence])$ n'est pas semi-décidable.
]

== Compléments

#exercice()[Théorèmes de Church–Turing et d'incomplétude de Gödel][
  #taille-presentation(18pt)[
    On admet qu'à toute MT $M$ et toute entrée $x$, on peut associer algorithmiquement une formule close $φ_(M, x)$ du premier ordre exprimant que $M(x)$ termine (en codant l'état initial, les transitions et l'atteinte d'un état d'arrêt), de sorte que $M(x)$ termine si et seulement si $⊢ φ_(M, x)$.
    + _Théorème de Church–Turing_. Montrer qu'en logique du premier ordre, @pb-preuve et @pb-consequence sont indécidables, et que $overline(#[@pb-preuve])$ n'est pas semi-décidable.
    + _Premier théorème d'incomplétude de Gödel_. Soit $T$ une théorie cohérente contenant l'arithmétique de Peano et dont l'ensemble des axiomes est décidable, dans laquelle on peut construire $φ_(M, x)$. \
      Montrer qu'il existe une formule close $A$ telle que $⊬_T A$ et $⊬_T ¬ A$.
  ]
][
  + La fonction calculable $(M, x) ⟼ (∅, φ_(M, x))$ vérifie : $M(x)$ termine si et seulement si $∅ ⊢ φ_(M, x)$. Elle réalise donc $#[@pb-arret] ≤_m #[@pb-preuve]$, d'où l'indécidabilité de @pb-preuve (et de @pb-consequence, qui lui est équivalent par complétude). Comme @pb-preuve est semi-décidable, $overline(#[@pb-preuve])$ ne l'est pas d'après l'@ex-complementaire[!].
  + Supposons par l'absurde que pour toute formule close $A$, on ait $⊢_T A$ ou $⊢_T ¬ A$. Comme l'ensemble des axiomes de $T$ est décidable, un vérifieur peut contrôler un arbre de preuve dans $T$ : le problème « $⊢_T A$ ? » est donc semi-décidable d'après @thm-certificat. Par cohérence de $T$, on a alors $⊬_T A <==> thin ⊢_T ¬ A$ pour toute formule close $A$, si bien que le problème complémentaire est aussi semi-décidable (on applique le semi-décideur à $¬ A$). D'après l'@ex-complementaire[!], la démontrabilité dans $T$ serait décidable. Or la fonction calculable $(M, x) ⟼ φ_(M, x)$ réduit @pb-arret à ce problème, qui est donc indécidable : contradiction.
]

#slide()
#theoreme(hp: true)[Théorème de Rice][
  On dit qu'une propriété sur les programmes est _sémantique_ si elle ne dépend que de la fonction calculée et _non triviale_ s'il existe un programme qui la vérifie et un autre qui ne la vérifie pas.\
  Toute propriété sémantique non triviale des programmes est indécidable.
][
  Soit $P$ une telle propriété, supposée décidée par `decide_p`. Notons `loop` un programme qui ne termine jamais (`let rec loop y = loop y`). Comme $P$ est non triviale, il existe un programme `autre` tel que `decide_p autre <> decide_p loop`. On définit alors :
  ```ocaml
  let arret f x =
    let g y = (try ignore (f x) with _ -> ()); autre y in
    decide_p g <> decide_p loop
  ```
  Si `f x` termine alors `g` a la même sémantique que `autre`, sinon `g` a la même sémantique que `loop`. Ainsi `arret` décide @pb-arret, absurde.
]

#underline[Exemples] :
- « $f$ renvoie-t-il $0$ sur $0$ ? » est une propriété sémantique non triviale (`fun _ -> 0` la vérifie, `fun _ -> 1` non), donc indécidable par le théorème de Rice.
- « $f$ termine-t-il en au plus $100$ étapes sur $0$ ? » n'est pas sémantique (deux programmes calculant la même fonction peuvent prendre un nombre différent d'étapes) : ce problème est décidable en simulant $f(0)$ pendant au plus $100$ étapes.

#slide()
Certains problèmes indécidables ne parlent pas de programmes :
#theoreme(hp: true)[Problème de correspondance de Post (admis)][
  #colonnes-cours(
    empiler-presentation: false,
    columns: (auto, 1fr),
    [Le problème @pb-pcp est indécidable.],
    [
      #probleme(pause: false)[PCP][
        - Instance : couples de mots $(u_1, v_1), …, (u_n, v_n)$ sur un alphabet $Σ$.
        - Question : existe-t-il $i_1, …, i_m$ ($m ≥ 1$) tels que $u_(i_1) … u_(i_m) = v_(i_1) … v_(i_m)$ ?
      ] <pb-pcp>
    ],
  )
]

#slide()
#exercice[@pb-pcp et @pb-ambiguite][
  + Montrer que $((a, b a a), (a b, a a), (b b a, b b))$ est une instance positive de @pb-pcp.
  + Montrer que @pb-ambiguite est indécidable.
  #probleme(pause: false)[AMBIGUÏTÉ][
    - Instance : une grammaire non contextuelle $G$.
    - Question : existe-t-il un mot ayant deux arbres de dérivation distincts dans $G$ ?
  ] <pb-ambiguite>
  #v(.5em)
][
  + La suite d'indices $(3, 2, 3, 1)$ convient :
    $ u_3 u_2 u_3 u_1 = b b a · a b · b b a · a = b b a a b b b a a = b b · a a · b b · b a a = v_3 v_2 v_3 v_1 $
  + Sur $Σ ∪ {a_1, …, a_n}$ (où les $a_i$ sont des lettres fraîches), on pose $S ⟶ U ∣ V$ et, pour chaque $i$, $U ⟶ u_i U a_i ∣ u_i a_i$ et $V ⟶ v_i V a_i ∣ v_i a_i$.
    Une dérivation issue de $U$ engendre $u_(i_1) … u_(i_m) a_(i_m) … a_(i_1)$ et une dérivation issue de $V$ engendre la forme analogue avec les $v_i$. Le suffixe de lettres fraîches fixe la suite d'indices, donc chaque branche admet au plus un arbre par mot. Deux arbres distincts existent exactement lorsqu'un même mot est dérivé par $U$ et par $V$, c'est-à-dire pour une solution de @pb-pcp. Ainsi $#[@pb-pcp] ≤_m #[@pb-ambiguite]$, donc @pb-ambiguite est indécidable.
]

#slide()
#underline[Autres problèmes indécidables] :
- 10#super[e] problème de Hilbert (Matiyasevich) : déterminer si une équation polynomiale à coefficients entiers (équation diophantienne) admet une solution entière.
- Grammaires non contextuelles : déterminer si $cal(L)(G_1) ∩ cal(L)(G_2) = ∅$, si $cal(L)(G) = Σ^*$ (universalité) ou si $cal(L)(G_1) = cal(L)(G_2)$ (équivalence).
- Matrices mortelles : déterminer s'il existe un produit fini (avec répétitions) de matrices carrées d'un ensemble fini donné égal à la matrice nulle.
