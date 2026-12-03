#import "/load.typ": competence, competences-cours, extrait-programme, pb

#let competences = competences-cours(
  titre: "Décidabilité",
  cours: "cours-decidabilite",
  programme: extrait-programme(
    reference: "§ 9 — Décidabilité et classes de complexité (S3–4), p. 20",
    intro: [
      On s'intéresse à la question de savoir ce qu'un algorithme peut ou ne peut pas faire, inconditionnellement ou sous condition de ressources en temps. On s'appuie sur une compréhension pratique de ce qu'est un algorithme.
    ],
    lignes: (
      (
        [Problème de décision.],
        [La notion de machine de Turing est hors programme. On s'en tient à une présentation intuitive du modèle de calcul (code exécuté avec une machine à mémoire infinie).],
      ),
      (
        [Notion de machine universelle. Problème de l'arrêt.],
        [],
      ),
    ),
    mise-en-oeuvre: [Le modèle de calcul est une machine à mémoire infinie qui exécute un programme rédigé en OCaml ou en C. La maîtrise ou la technicité dans des formalismes avancés n'est pas un objectif du programme.],
  ),
  competence(
    "probleme-decision-decidabilite",
    [Formaliser un problème de décision et montrer qu'il est décidable],
    [
      Un _problème de décision_ est un couple $Π = (I, I^+)$ où $I$ est l'ensemble des instances et $I^+ ⊂ I$ celui des instances positives. Il est _décidable_ s'il existe un algorithme qui termine sur toute instance $x ∈ I$ et renvoie `true` si et seulement si $x ∈ I^+$, quelle que soit sa complexité. La décidabilité est stable par complémentaire ($overline(Π) = (I, I ∖ I^+)$), union et intersection. Un problème dont $I^+$ est fini est toujours décidable.

      #underline[Exemple] : #pb("SAT") est décidable (il suffit de tester les $2^n$ valuations des $n$ variables), et tout problème dont la réponse ne dépend que d'un nombre fini de cas est décidable, même de façon non constructive (ex. #pb("SEPT-DANS-PI")).
    ],
  ),
  competence(
    "machine-universelle-arret",
    [Expliquer la machine universelle et démontrer l'indécidabilité du problème de l'arrêt],
    [
      Une _machine universelle_ $U$ reçoit le code source $f$ d'un programme et une entrée $x$, puis simule l'exécution de $f$ sur $x$. Le problème #pb("ARRET") demande si l'exécution de $f$ sur $x$ termine en temps fini. Il est _indécidable_ par argument diagonal : si `arret` décidait #pb("ARRET"), le programme
      ```ocaml
      let paradoxe p =
        let rec boucle () = boucle () in
        if arret p p then boucle ()
      ```
      de code source $d$, appliqué à lui-même, terminerait si et seulement si `arret d d` renvoie `false`, ce qui est absurde. En revanche, #pb("ARRET") est semi-décidable (par simulation) tandis que son complémentaire $overline(#pb("ARRET"))$ ne l'est pas.
    ],
  ),
  competence(
    "reduction-indecidabilite",
    [Démontrer l'indécidabilité d'un problème par réduction],
    [
      $Π_1 = (I_1, I_1^+)$ se _réduit many-one_ à $Π_2 = (I_2, I_2^+)$ ($Π_1 scripts(≤)_m Π_2$) s'il existe une fonction calculable $ρ : I_1 ⟶ I_2$ telle que $∀ x ∈ I_1, thick x ∈ I_1^+ <==> ρ(x) ∈ I_2^+$. Plus généralement, $Π_1 scripts(≤)_T Π_2$ (réduction de Turing) si un décideur de $Π_2$ permet de décider $Π_1$ en un nombre fini d'appels. Si $Π_1 ≤ Π_2$ et $Π_1$ est indécidable alors $Π_2$ est indécidable : *attention au sens de la réduction*, on réduit toujours un problème indécidable connu (comme #pb("ARRET")) *vers* le problème étudié.

      #underline[Exemple] : pour montrer l'indécidabilité de #pb("ARRET-VIDE") (savoir si `g ()` termine), on réduit $#pb("ARRET") scripts(≤)_m #pb("ARRET-VIDE")$ en construisant, à partir de $(f, x)$, le code source de `let g () = f x` (sans exécuter `f x`) : `g ()` termine si et seulement si `f x` termine.
    ],
  ),
)
