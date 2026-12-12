#import "/load.typ": (
  article-only, colonnes-cours, competence, competences-cours, completer, cours-et-presentation, double-implication,
  est-corrige, est-presentation, extrait-programme, lien, liste-cours, pb, slide, slides-only, solution, tableau,
  taille-presentation, theoremes,
)
#import theoremes: algorithme, commentaire, definition, exercice, methode, probleme, theoreme
#import "@preview/cetz:0.4.2" as cetz

#let competences = competences-cours(
  titre: "Complexité",
  cours: "cours-complexite",
  programme: extrait-programme(
    reference: "§ 9",
    lignes: (
      (
        [Problème de décision. Taille d'une instance. Complexité en ordre de grandeur en fonction de la taille d'une instance. Opération élémentaire. Complexité en temps d'un algorithme. Classe *P*.],
        [Les opérations élémentaires sont les lectures et écritures en mémoire, les opérations arithmétiques, etc. La notion de machine de Turing est hors programme. On s'en tient à une présentation intuitive du modèle de calcul (code exécuté avec une machine à mémoire infinie). On insiste sur le fait que la classe *P* concerne des problèmes de décision.],
      ),
      (
        [Réduction polynomiale d'un problème de décision à un autre problème de décision.],
        [On se limite à quelques exemples élémentaires.],
      ),
      (
        [Certificat. Classe *NP* comme la classe des problèmes que l'on peut vérifier en temps polynomial. Inclusion $"P" ⊆ "NP"$.],
        [Les modèles de calcul non-déterministes sont hors programme.],
      ),
      (
        [NP-complétude. Théorème de Cook-Levin (admis) : SAT est NP-complet.],
        [On présente des exemples de réduction de problèmes NP-complets à partir de SAT. La connaissance d'un catalogue de problèmes NP-complets n'est pas un objectif du programme.],
      ),
      ([Transformation d'un problème d'optimisation en un problème de décision à l'aide d'un seuil.], []),
    ),
    mise-en-oeuvre: [On prend soin de distinguer la notion de complexité d'un algorithme de la notion de classe de complexité d'un problème. Le modèle de calcul est une machine à mémoire infinie qui exécute un programme rédigé en OCaml ou en C. La maîtrise ou la technicité dans des formalismes avancés n'est pas un objectif du programme.],
  ),
  competence("taille-instance-classe-p", [Calculer la taille d'une instance et montrer l'appartenance à P])[
    Évaluer $|x|$ en encodage raisonnable (binaire pour un entier : $|n| = Θ(log(n + 1))$, jamais unaire) et éviter le piège des algorithmes pseudo-polynomiaux (ex. Euclide $∈$ P vs divisions jusqu'à $sqrt(n)$ en $cal(O)(2^(|n| slash 2))$).
  ],
  competence("certificat-classe-np", [Exhiber un certificat et un vérificateur pour montrer l'appartenance à NP])[
    Préciser le certificat $c$, justifier $|c| ≤ Q(|x|)$ (taille polynomiale : ex. un mot d'une grammaire peut être exponentiel) et que $V(x, c)$ s'exécute en temps polynomial et caractérise $x ∈ I^+$.
  ],
  competence("reduction-polynomiale", [Construire une réduction polynomiale et passer par un seuil])[
    Ramener un problème d'optimisation à la décision par un seuil $k$, et construire $ρ$ calculable en temps polynomial vérifiant $x ∈ I_1^+ <==> ρ(x) ∈ I_2^+$ (ex. $(G, k) ⟼ (overline(G), k)$ pour $#pb("STABLE") ≤_p #pb("CLIQUE")$).
  ],
  competence("np-completude", [Démontrer qu'un problème est NP-complet])[
    Procéder en deux étapes : (1) montrer $Π ∈ "NP"$ et (2) réduire un problème NP-complet connu ($#pb("SAT")$, $3$-#pb("SAT"), #pb("STABLE")…) *vers* $Π$ en prouvant la complexité polynomiale et les deux sens de l'équivalence.
  ],
)
#show: cours-et-presentation.with(titre: competences.titre, niveau: "MPI", competences: competences)


= Taille d'une instance

#definition[Encodage][
  Un _encodage_ d'un ensemble d'instances $I$ sur un alphabet fini $Σ$ (souvent $Σ = {0, 1}$) est une application injective qui à chaque $x ∈ I$ associe un mot $⟨x⟩ ∈ Σ^*$.
]

#exercice[][
  Rappeler le principe des algorithmes de Huffman et LZW. S'agit-il d'encodages ?
][
  - *Huffman* : attribue à chaque symbole d'un texte un code binaire préfixe d'autant plus court que le symbole est fréquent, à l'aide d'un arbre binaire construit gloutonnement à partir des fréquences.
  - *LZW* : construit dynamiquement un dictionnaire de facteurs (initialisé aux symboles de l'alphabet) en remplaçant à chaque étape le plus long préfixe présent dans le dictionnaire par son indice, puis en ajoutant ce préfixe suivi du caractère suivant.
  - *Encodages* : oui, car ce sont des algorithmes de compression sans perte (la décompression retrouve de manière unique le texte initial, en incluant l'arbre ou la table de fréquences pour Huffman), donc l'application associée est injective.
]

#definition(coeur: true)[Taille d'une instance][
  La taille $|x|$ d'une instance $x$ est la taille (en nombre de symboles) du mot $⟨x⟩$ encodant $x$.
]

#slide()
#taille-presentation(15pt)[
  #set par(justify: false)
  #tableau(
    columns: (auto, 1.05fr, 1.05fr, 0.75fr, 0.8fr, 1.2fr, 1.15fr),
    table.header(
      [*Instance*],
      [$n ∈ NN$ \ base $b$],
      [Graphe \ $G = (S, A)$],
      [Arbre \ $T = (S, A)$],
      [Formule \ $φ$],
      [Automate \ $(Σ, Q, I, F, T)$],
      [Grammaire \ $(Σ, V, R, S)$],
    ),
    [*Taille*],
    ..(
      [Unaire : $Θ(n)$ \ Base $b ≥ 2$ : $Θ(log(n + 1))$ \ ($floor(log_b (n)) + 1$ chiffres, $n ≥ 1$)],
      [Listes : $cal(O)((|S| + |A|) log |S|)$ \ Matrice : $Θ(|S|^2)$],
      [$Θ(|S|)$],
      [Taille de son arbre syntaxique],
      [$cal(O)(|Q| + |T|)$ \ (ADC : $Θ(|Q| |Σ|)$)],
      [$∑_(X ⟶ α ∈ R) (1 + |α|)$],
    ).map(reponse => if est-corrige() {
      reponse
    } else if not est-presentation() [#completer() \ #completer() \ #completer()]),
  )
]

On utilisera des encodages raisonnables : les entiers sont codés en binaire (ou en base $b ≥ 2$), jamais en unaire. \
Comme $log_b (a) = ln(a) / ln(b)$, les complexités sont alors les mêmes à une constante multiplicative près, et les classes de complexité sont indépendantes du codage choisi.

#underline[Attention] : un algorithme de complexité $cal(O)(n) = cal(O)(2^(|n|))$ sur une entrée $n ∈ ℕ$ a donc une complexité exponentielle en $|n|$.

= Classe P et EXP

#definition(coeur: true)[Classe P][
  La classe P est l'ensemble des problèmes décidables en temps polynomial en la taille de l'instance.\
  Plus précisément, $Pi = (I, I^+) ∈ "P"$ s'il existe un algorithme $A$ décidant $Pi$ tel que pour tout $x ∈ I$, $A(x)$ s'exécute en complexité en temps $cal(O)(|x|^k)$ dans le pire cas, où $k$ est une constante indépendante de $x$.
]

#slide()
#exercice[][
  #colonnes-cours(
    empiler-presentation: false,
    [Montrer que @pb-pgcd appartient à P.],
    [
      #probleme(pause: false)[PGCD][
        - Instance : trois entiers $a$, $b$ et $d$.
        - Question : $d$ est-il le PGCD de $a$ et $b$ ?
      ] <pb-pgcd>
    ],
  )
][
  On calcule le PGCD de $|a|$ et $|b|$ par l'algorithme d'Euclide, puis on le compare à $d$ (on pose $op("pgcd")(0, 0) = 0$). On note $r_0 = max(|a|, |b|)$ et $r_1 = min(|a|, |b|)$, puis $r_(i + 1)$ le reste de la division de $r_(i - 1)$ par $r_i$ tant que $r_i > 0$.

  Pour chaque division, $r_(i + 1) < r_(i - 1) / 2$ : si $r_i ≤ r_(i - 1) / 2$, c'est parce que $r_(i + 1) < r_i$. Sinon, le quotient vaut $1$ et $r_(i + 1) = r_(i - 1) - r_i$. Ainsi, les restes sont divisés par plus de $2$ toutes les deux divisions.

  Pour une instance de $n$ bits, $r_0 < 2^n$ : après au plus $2n$ divisions, un reste est nul. Chaque division coûte un temps polynomial en $n$, donc le calcul et la comparaison à $d$ prennent un temps polynomial. Ainsi @pb-pgcd appartient à P.
]

#slide()
#definition(hp: true)[Classe EXP][
  La classe EXP contient les problèmes décidables en temps $cal(O)(2^(n^k))$, où $n$ est la taille de l'instance et $k$ une constante indépendante de $n$.
]

On a $"P" ⊂ "EXP" ⊂ "Décidable"$.

#underline[Attention] : un algorithme en complexité $2^(2^n)$ ne prouve pas l'appartenance à EXP (ce n'est pas une complexité exponentielle).

#slide()

#exercice[][
  #colonnes-cours(
    empiler-presentation: false,
    [Donner un algorithme en $cal(O)(sqrt(n))$ pour décider @pb-premier. À quelle classe de complexité appartient-il ?],
    [
      #probleme(pause: false)[PREMIER][
        - Instance : un entier naturel $n$.
        - Question : $n$ est-il premier ?
      ] <pb-premier>
    ],
  )
][
  Si $n < 2$, on répond « non ». Sinon, on teste si un entier $d$ compris entre $2$ et $floor(sqrt(n))$ divise $n$, ce qui effectue $cal(O)(sqrt(n))$ divisions.

  En écriture binaire, la taille de l'instance est $b = Θ(log_2(n + 1))$ et $sqrt(n) = 2^((log_2(n)) / 2)$ est exponentiel en $b$ (pour $n ≥ 2$), chaque division coûtant un temps polynomial en $b$ : cet algorithme place donc @pb-premier dans EXP. En réalité, l'algorithme AKS (2002) montre que @pb-premier appartient à P.
]


#slide()
#exercice[][
  On appelle _clique_ d'un graphe un sous-graphe complet, dont tous les sommets sont adjacents.
  #v(0.25em)
  #liste-cours(
    [Montrer que @pb-k-clique appartient à P.],
    [Montrer que @pb-clique appartient à EXP.],
  )

  #colonnes-cours(
    empiler-presentation: false,
    [
      #probleme([$k$-#pb("CLIQUE") ($k$ fixé)])[
        - Instance : graphe non orienté $G$.
        - Question : $G$ contient-il une clique de taille $k$ ?
      ] <pb-k-clique>
    ],
    [
      #probleme[CLIQUE][
        - Instance : graphe non orienté $G$, entier $k ∈ NN$.
        - Question : $G$ contient-il une clique de taille $k$ ?
      ] <pb-clique>
    ],
  )
][
  On suppose le graphe représenté explicitement. Si $k > n$, où $n$ est le nombre de sommets, on répond « non ».
  + Pour $k$ fixé, on examine au plus $n^k$ ensembles de taille $k$ et on vérifie toutes les paires de chacun. Ce temps est polynomial.
  + Pour $k$ donné en entrée, on examine au plus $2^n$ sous-ensembles. Pour chacun, vérifier sa taille et toutes ses paires de sommets prend un temps polynomial.
]

= Classe NP

#definition(coeur: true)[Classe NP][
  Un problème de décision $(I, I^+)$ appartient à NP s'il existe un polynôme $Q$ et un algorithme $V$ tels que :
  - Pour $x ∈ I$ et $c ∈ {0, 1}^*$, $V(x, c)$ s'exécute en temps polynomial en $|x| + |c|$.
  - Pour toute instance $x ∈ I$ :
  #v(-0.5em)
  $ x ∈ I^+ <==> lr((∃ c ∈ {0, 1}^*, thick |c| ≤ Q(|x|) " et " V(x, c) = sans("true")), size: #150%). $
]

#slide()
- $c$ un _certificat_ représentant l'encodage d'une preuve que $x ∈ I^+$.
- $V$ est un _vérificateur_ de la validité du certificat. $V$ doit d'abord décoder $c$ mais on ne détaille en général pas cette étape.
- Un problème appartient donc à NP si chaque instance positive possède une preuve courte et vérifiable efficacement.

#underline[Attention] : NP ne signifie pas #strike[non polynomial] mais _nondeterministic polynomial_, justifié par le théorème ci-dessous. La seule différence entre P et NP est donc le non-déterminisme.

#theoreme(hp: true)[P, NP et machine de Turing (MT)][
  #let mt(m) = [$Π$ est reconnu par une MT #m s'exécutant en temps polynomial.]
  #taille-presentation(17.5pt)[
    #align(center)[
      #grid(
        columns: (auto, auto),
        column-gutter: 0.4em,
        row-gutter: 0.5em,
        align: (right, left),
        [$Π ∈ "P" <==>$], mt[déterministe],
        [$Π ∈ "NP" <==>$], mt[non-déterministe],
      )
    ]
  ]
]<thm-np>
#solution(cours: false)[
  L'équivalence pour P découle de la simulation en temps polynomial entre un algorithme usuel et une MT déterministe. Pour NP :
  #double-implication[
    Si $Π ∈ "NP"$ avec un vérificateur $V$ et une borne polynomiale $Q$, une MT non-déterministe peut tester en parallèle tous les certificats $c ∈ {0, 1}^*$ de longueur au plus $Q(|x|)$ puis vérifier si $V(x, c) = sans("true")$. Chaque branche s'exécute en temps polynomial en $|x|$ et il existe une branche acceptante si et seulement si $x ∈ I^+$.
  ][
    Réciproquement, si une MT non-déterministe $M$ décide $Π$ en temps au plus $Q(|x|)$, on choisit pour certificat $c$ la suite des transitions parcourues le long d'une branche acceptante. Le nombre de transitions possibles à chaque étape étant borné par une constante, la taille de $c$ est $cal(O)(Q(|x|))$, donc polynomiale en $|x|$. Le vérificateur déterministe $V(x, c)$ simule $M$ sur $x$ en suivant les choix dictés par $c$, ce qui s'exécute en temps polynomial en $|x|$.
  ]
]

#slide()
#methode(coeur: true)[
  Pour un problème de la forme « Existe-t-il $S$ tel que… ? », on choisit souvent $S$ comme certificat. Il faut alors justifier que sa taille est polynomiale en celle de l'instance et que la vérification est polynomiale.
]

#slide()
#underline[Exemples de problèmes dans NP] :
#tableau(
  columns: if est-presentation() { (auto, 0.95fr, 1.05fr, 0.8fr, 1.2fr) } else { (auto, ..(1fr,) * 4) },
  table.header(
    [*Problème*],
    [#pb("RECONNU")],
    [@pb-clique],
    [@pb-sat],
    [#pb("SUBSET-SUM")],
  ),
  [*Instance*],
  [Automate $A$ et mot $m$],
  [Graphe $G$ et entier $k$],
  [Formule $φ$],
  [Entiers $a_1, …, a_n$, $S$],
  [*Question*],
  [$m ∈ cal(L)(A)$ ?],
  [$G$ contient-il une clique de taille $k$ ?],
  [$φ$ satisfiable ?],
  [$∃ I ⊆ ⟦1, n⟧,$ \ $∑_(i ∈ I) a_i = S$ ?],
  [*Certificat*],
  ..(
    [Chemin acceptant ($|m| + 1$ états, sans $ε$-transition).],
    [Ensemble de $k$ sommets distincts ($k ≤ |S|$).],
    [Valuation des variables de $φ$ (un bit par variable).],
    [Sous-ensemble $I ⊆ ⟦1, n⟧$ \ (un bit par entier).],
  ).map(reponse => if est-corrige() { reponse } else if not est-presentation() [#completer() \ #completer()]),
  [*Vérification*],
  ..(
    [État initial, transitions étiquetées par $m$ et état final (polynomial en $|A| + |m|$).],
    [Adjacence des $k(k - 1) / 2$ paires de sommets (polynomial en $|G|$).],
    [Évaluation de $φ$ sous la valuation (linéaire en $|φ|$).],
    [Somme des $a_i$ ($i ∈ I$) et comparaison à $S$ (linéaire en la taille de l'instance).],
  ).map(reponse => if est-corrige() { reponse } else if not est-presentation() [#completer() \ #completer()]),
)

#slide()
#exercice[][
  #colonnes-cours(
    empiler-presentation: false,
    [Montrer @pb-sans-carre $∈$ NP.],
    [
      #probleme(pause: false)[SANS-CARRE][
        - Instance : un entier $n ≥ 1$.
        - Question : $n$ n'est-il divisible par aucun carré $d^2 > 1$ ?
      ] <pb-sans-carre>
    ],
  )
][
  Pour $n = 1$, on fournit un certificat vide. Pour $n ≥ 2$, on fournit la décomposition de $n$ en facteurs premiers, triée par ordre strictement croissant $p_1 < p_2 < … < p_r$. Il y a au plus $log_2(n)$ facteurs (car chaque $p_i ≥ 2$, donc $n = p_1 × … × p_r ≥ 2^r$, d'où $r ≤ log_2(n)$), chacun d'au plus $floor(log_2(n)) + 1$ bits, donc la taille du certificat est polynomiale en la taille binaire de $n$. On vérifie que $p_1 < p_2 < … < p_r$, que chaque $p_i$ est premier (par AKS) et que $p_1 × … × p_r = n$. En effet, un entier $n ≥ 2$ est sans facteur carré si et seulement si tous ses facteurs premiers ont une multiplicité égale à $1$. Tous ces tests s'effectuent en temps polynomial en la taille binaire de $n$.
]
#slide()
#exercice[Vacuité d'un langage][
  + Montrer que décider si un langage régulier est vide appartient à P, qu'il soit donné par un automate $A = (Σ, Q, I, F, T)$ ou par une expression régulière $e$.
  + On considère une grammaire non-contextuelle $G = (Σ, V, R, S)$ et le problème de décision $Π$ = « $cal(L)(G) ≠ ∅$ ? ». Expliquer pourquoi choisir un mot $m ∈ cal(L)(G)$ comme certificat ne suffit pas à montrer $Π ∈ "NP"$.
  + Montrer que $Π ∈ "P"$.
][
  + *Automate* $A = (Σ, Q, I, F, T)$ : un mot est reconnu par $A$ si et seulement s'il étiquette un chemin d'un état de $I$ vers un état de $F$. Ainsi $cal(L)(A) = ∅$ si et seulement si aucun état de $F$ n'est accessible depuis $I$ dans le graphe orienté de sommets $Q$ et d'arcs ${(p, q) mid(|) ∃ a ∈ Σ, thick (p, a, q) ∈ T}$. Un parcours en largeur (ou en profondeur) depuis $I$ décide cette propriété en temps $cal(O)(|Q| + |T|)$, linéaire en la taille de $A$.

    *Expression régulière* $e$ : on décide si $cal(L)(e) = ∅$ par induction structurelle sur $e$ : $cal(L)(∅) = ∅$, $cal(L)(ε) = {ε} ≠ ∅$, $cal(L)(a) = {a} ≠ ∅$ pour $a ∈ Σ$, $cal(L)(e_1^*) ≠ ∅$ (car $ε ∈ cal(L)(e_1^*)$), $cal(L)(e_1 | e_2) = ∅$ si et seulement si $cal(L)(e_1) = ∅$ et $cal(L)(e_2) = ∅$, et $cal(L)(e_1 e_2) = ∅$ si et seulement si $cal(L)(e_1) = ∅$ ou $cal(L)(e_2) = ∅$. Chaque nœud de l'arbre syntaxique de $e$ est évalué en temps constant lors d'un parcours récursif, d'où une complexité linéaire $cal(O)(|e|)$.
  + Le plus court mot engendré par $G$ peut être de longueur exponentielle en la taille de $G$ (contrairement à un automate, où un plus court mot reconnu est de taille $< |Q|$ en supprimant les cycles d'un chemin acceptant). Par exemple, la grammaire de règles $A_0 ⟶ a$ et $A_i ⟶ A_(i - 1) A_(i - 1)$ pour $1 ≤ i ≤ n$ (d'axiome $A_n$) a une taille $cal(O)(n)$ et n'engendre que l'unique mot $a^(2^n)$, de longueur $2^n$. La taille du certificat ne serait donc pas polynomiale en $|G|$.
  + On calcule l'ensemble $P$ des non-terminaux _productifs_ (dérivant au moins un mot de $Σ^*$) :
    #algorithme[
      - $P ← ∅$ #commentaire[Invariant : $P ⊆ {A ∈ V mid(|) ∃ w ∈ Σ^*, thick A ⇒^* w}$]
      - *Tant que* $P$ croît : #commentaire[au plus $|V| + 1$ tours ($|P| ≤ |V|$)]
        - *Pour* $(A ⟶ α) ∈ R$ : #commentaire[chaque tour coûte $cal(O)(|G|)$]
          - *Si* $α ∈ (Σ ∪ P)^*$ : $P ← P ∪ {A}$
      - *Renvoyer* $S ∈ P$ #commentaire[total $cal(O)(|V| · |G|)$, polynomial en $|G|$]
    ]
    Par récurrence sur la hauteur d'un arbre de dérivation, tout non-terminal productif est ajouté à $P$, donc $S ∈ P <==> cal(L)(G) ≠ ∅$.
]

#slide()
#taille-presentation(17.5pt)[
  #exercice[Appartenance à une grammaire non-contextuelle][
    On considère le problème de décision $Π$ qui, étant donné une grammaire non-contextuelle $G = (Σ, V, R, S)$ et un mot $m ∈ Σ^*$, demande si $m ∈ cal(L)(G)$. On rappelle qu'une grammaire est en _forme normale de Chomsky_ si toutes ses règles sont de la forme $X ⟶ Y Z$, $X ⟶ a$ ou $S ⟶ ε$ (avec $X, Y, Z ∈ V$, $Y ≠ S$, $Z ≠ S$ et $a ∈ Σ$).
    + Expliquer pourquoi un arbre de dérivation de $m$ dans $G$ ne suffit pas comme certificat pour montrer $Π ∈ "NP"$.
    + Montrer que, restreint aux grammaires en forme normale de Chomsky, le problème appartient à NP.
    + Comment convertir toute grammaire non-contextuelle $G$ en une grammaire équivalente $G'$ en forme normale de Chomsky en temps polynomial en $|G|$ ? En déduire $Π ∈ "NP"$.
    + À l'aide du #lien("tp-cyk")[TP sur l'algorithme CYK], montrer que $Π ∈ "P"$.
  ][
    + Dans une grammaire générale, les cycles de règles unitaires ($A ⟶ B$, $B ⟶ A$) ou les $ε$-règles permettent des arbres de dérivation arbitrairement grands. Même un arbre de dérivation de taille minimale peut être exponentiel en $|G| + |m|$ : la grammaire de règles $A_0 ⟶ ε$ et $A_i ⟶ A_(i - 1) A_(i - 1)$ pour $1 ≤ i ≤ n$ (d'axiome $A_n$) a une taille $Θ(n)$, mais l'unique arbre de dérivation de $m = ε$ est un arbre binaire complet à $2^(n + 1) - 1$ nœuds. Un arbre de dérivation n'a donc pas toujours une taille polynomiale en celle de l'instance.
    + Pour $G$ en forme normale de Chomsky et $m = ε$, on a $ε ∈ cal(L)(G) <==> (S ⟶ ε) ∈ R$, ce qui se vérifie en temps polynomial avec un certificat vide. Pour $m ≠ ε$, partant de $S$, chaque règle $X ⟶ Y Z$ augmente de $1$ le nombre de symboles et chaque règle $X ⟶ a$ remplace un non-terminal par un terminal : tout arbre de dérivation de $m$ applique donc exactement $|m| - 1$ règles binaires et $|m|$ règles terminales, soit $2|m| - 1$ règles au total. Sa taille est polynomiale en $|G| + |m|$ et le vérificateur contrôle en temps polynomial que la racine est $S$, que chaque nœud interne correspond à une règle de $R$ et que les feuilles forment $m$.
    + On reprend l'algorithme du #lien("forme-normale-chomsky")[TD sur la forme normale de Chomsky] (isolement de l'axiome, binarisation, élimination des $ε$-règles, élimination des règles unitaires, isolement des terminaux) en veillant à effectuer la binarisation _avant_ l'élimination des $ε$-règles. Ainsi, chaque règle a un membre droit de taille au plus $2$ lors de la suppression des variables dérivant $ε$ (au plus $3$ règles non vides créées par règle, au lieu de $2^k$ sinon). Chaque étape s'exécute alors en temps polynomial en $|G|$ et produit une grammaire équivalente $G'$ de taille $cal(O)(|G|^2)$. Pour montrer $Π ∈ "NP"$, on prend comme certificat un arbre de dérivation de $m$ dans $G'$ (de taille polynomiale en $|G'| + |m|$, donc en $|G| + |m|$) : le vérificateur calcule $G'$ en temps polynomial puis applique le vérificateur de la question précédente.
    + On convertit d'abord $G$ en une grammaire équivalente $G' = (Σ, V', R', S')$ en forme normale de Chomsky en temps polynomial (avec $|G'| = cal(O)(|G|^2)$), puis on applique l'algorithme CYK (vu dans le #lien("tp-cyk")[TP sur l'algorithme CYK]). Sa complexité en temps est $cal(O)(|R'| ⋅ |m|^3)$ (et constante pour $m = ε$), soit $cal(O)(|G|^2 ⋅ |m|^3)$, polynomiale en $|G| + |m|$. Donc $Π ∈ "P"$.
  ]
]


#slide()
#colonnes-cours(
  columns: (1fr, 1fr),
  [
    #theoreme[
      $"P" ⊂ "NP"$.
    ]
  ],
  [
    #underline[Remarque] : La question « P = NP ? » (résoudre un problème est-il aussi difficile que le vérifier ?) est ouverte.
  ],
)



#solution[
  On prend un certificat vide et le décideur polynomial du problème comme vérificateur.
]

#exercice[
  Montrer que $"NP" ⊂ "EXP"$.
]
#solution[
  Pour décider une instance $x$, on énumère les mots binaires de longueur au plus $Q(|x|)$ et on exécute le vérificateur sur chacun. On accepte dès qu'un certificat est valide. Il y a moins de $2^(Q(|x|)+1)$ certificats à tester et chaque test prend un temps polynomial en $|x|$.
]

= Réduction polynomiale

#exercice[Pourquoi une réduction polynomiale ?][
  Montrer que si $Π_1 = (I_1, I_1^+)$ est décidable et si $Π_2 = (I_2, I_2^+)$ est _non trivial_ ($I_2^+ ≠ ∅$ et $I_2^+ ≠ I_2$) alors $Π_1 ≤_m Π_2$.
][
  Soit $A_1$ un algorithme qui décide $Π_1$, et soit $y_+ ∈ I_2^+$ et $y_- ∈ I_2 ∖ I_2^+$. On définit $ρ : I_1 ⟶ I_2$ par :
  $ ρ(x) = cases(y_+ &"si" A_1(x) = sans("true"), y_- &"sinon.") $
  Comme $A_1$ termine sur toute entrée, $ρ$ est calculable et vérifie $x ∈ I_1^+ <==> ρ(x) ∈ I_2^+$, d'où $Π_1 ≤_m Π_2$.
]
#underline[Remarque] : sans borne de complexité sur $ρ$, la réduction $≤_m$ peut résoudre elle-même $Π_1$ (même en temps exponentiel) et ne distingue donc pas la difficulté relative des problèmes décidables. On restreint alors la réduction au temps polynomial.

#slide()
#definition(coeur: true)[Réduction polynomiale][
  $Π_1 = (I_1, I_1^+)$ _se réduit polynomialement_ à $Π_2 = (I_2, I_2^+)$, noté $Π_1 ≤_p Π_2$, s'il existe une fonction $ρ : I_1 → I_2$ calculable en temps polynomial telle que :
  #v(-0.5em)
  $ ∀ x ∈ I_1, quad x ∈ I_1^+ <==> ρ(x) ∈ I_2^+ $
]

$ρ$ est donc une réduction many-one (comme dans le cours de décidabilité) calculable en temps polynomial.\
#underline[Remarque] : $|ρ(x)|$ est polynomiale en $|x|$, car $ρ$ ne peut écrire qu'un nombre polynomial de symboles en un temps polynomial.

#slide()
#exercice[][
  On appelle _stable_ (ou _indépendant_) d'un graphe un ensemble de sommets deux à deux non adjacents.
  #v(0.25em)
  #colonnes-cours(
    empiler-presentation: false,
    [Montrer que $#[@pb-stable] ≤_p #[@pb-clique]$.],
    [
      #probleme(pause: false)[STABLE][
        - Instance : graphe non orienté $G$, entier $k ∈ NN$.
        - Question : $G$ contient-il un stable de taille $k$ ?
      ] <pb-stable>
    ],
  )
][
  On envoie $(G, k)$ sur $(overline(G), k)$, où $overline(G)$ est le graphe complémentaire. Deux sommets distincts sont adjacents dans $overline(G)$ exactement lorsqu'ils ne le sont pas dans $G$. La construction s'effectue en temps polynomial en examinant chaque paire de sommets.
]

#exercice[
  Montrer que $≤_p$ est réflexive et transitive. Est-elle antisymétrique ?
]
#solution[
  L'identité prouve la réflexivité. La composition de deux réductions est une réduction. Elle est polynomiale, car la première fonction produit une sortie de taille au plus son temps de calcul et la seconde travaille en temps polynomial en cette taille.

  La relation n'est pas antisymétrique. Sur $I = {0, 1}$, les problèmes dont les instances positives sont respectivement ${0}$ et ${1}$ se réduisent l'un à l'autre par $x ↦ 1 - x$. Ce sont deux problèmes distincts.
]

#slide()
#theoreme[][
  #grid(
    columns: (auto, 1fr, 1fr),
    align: (left, center, center),
    [Si $Π_1 ≤_p Π_2$ alors :], [$Π_2 ∈ "P" ⟹ Π_1 ∈ "P"$], [$Π_2 ∈ "NP" ⟹ Π_1 ∈ "NP"$],
  )
][
  Soit $ρ : I_1 → I_2$ une réduction polynomiale de $Π_1$ vers $Π_2$. Son temps de calcul est majoré par un polynôme $R(|x|)$, donc $|ρ(x)| ≤ R(|x|)$.

  - *$Π_2 ∈ "P" ⟹ Π_1 ∈ "P"$* : soit $A_2$ un algorithme décidant $Π_2$ en temps polynomial. On définit un décideur $A_1$ de $Π_1$ :
    #algorithme[
      - *Entrée* : $x ∈ I_1$
      - $y ← ρ(x)$ #commentaire[temps $≤ R(|x|)$, donc $|y| ≤ R(|x|)$]
      - *Renvoyer* $A_2(y)$ #commentaire[temps polynomial en $|y|$, donc en $|x|$]
    ]
    Comme $x ∈ I_1^+ <==> ρ(x) ∈ I_2^+$, $A_1$ décide $Π_1$ en temps polynomial, donc $Π_1 ∈ "P"$.

  - *$Π_2 ∈ "NP" ⟹ Π_1 ∈ "NP"$* : soient $V_2$ un vérificateur polynomial de $Π_2$ et $Q_2$ un polynôme croissant bornant la taille des certificats. On définit un vérificateur $V_1$ de $Π_1$ :
    #algorithme[
      - *Entrée* : $x ∈ I_1$, $c ∈ {0, 1}^*$
      - $y ← ρ(x)$ #commentaire[temps $≤ R(|x|)$, donc $|y| ≤ R(|x|)$]
      - *Renvoyer* $|c| ≤ Q_2(|y|)$ et $V_2(y, c)$ #commentaire[temps polynomial en $|y| + |c|$, donc en $|x| + |c|$]
    ]
    On pose le polynôme $Q_1(n) = Q_2(R(n))$. Pour tout $x ∈ I_1$, comme $|ρ(x)| ≤ R(|x|)$ implique $Q_2(|ρ(x)|) ≤ Q_1(|x|)$, on a :
    $
      x ∈ I_1^+ <==> ρ(x) ∈ I_2^+ <==> lr((∃ c ∈ {0, 1}^*, thick |c| ≤ Q_1(|x|) " et " V_1(x, c) = sans("true")), size: #150%)
    $
    Ainsi $Π_1 ∈ "NP"$.
]<thm-reduction>

#underline[Intuitivement] : $Π_1 <=_p Π_2$ signifie que $Π_2$ est au moins aussi difficile que $Π_1$.

= Problème NP-complet

#definition(coeur: true)[NP-difficile, NP-complet][
  - Un problème $Π$ est NP-_difficile_ si, pour tout $Π' ∈ "NP"$, on a $Π' ≤_p Π$.
  - Un problème est NP-_complet_ s'il est NP-difficile et appartient à NP.
]

#underline[Intuitivement] : les problèmes NP-complets sont les plus difficiles de NP.

#slide()
#theoreme(coeur: true)[
  Si $Π_1 ≤_p Π_2$ et $Π_1$ est NP-difficile, alors $Π_2$ est NP-difficile.
]
#solution[
  Pour tout $Π' ∈ "NP"$, on a $Π' ≤_p Π_1 ≤_p Π_2$. On conclut par transitivité.
]

#exercice[
  Soit $Π$ un problème NP-difficile. Montrer que si $Π ∈ "P"$, alors $"P" = "NP"$.
]
#solution[
  Tout problème de NP se réduit à $Π$ et appartient donc à P. L'inclusion réciproque est connue.
]

Sous l'hypothèse $"P" ≠ "NP"$, aucun problème NP-difficile ne peut se résoudre en temps polynomial.

#slides-only[== NP-difficulté et indécidabilité]
#exercice[Donner un exemple de problème NP-difficile qui n'appartient pas à NP, en le démontrant.]
#solution[
  Le problème #pb("ARRET") convient. À partir d'une formule $φ$, on produit le code d'un programme qui énumère ses valuations sur l'entrée vide. Il s'arrête s'il en trouve une qui satisfait $φ$, et boucle indéfiniment si l'énumération se termine sans succès. Produire le code consiste à incorporer $φ$ à un programme de simulation fixe, ce qui prend un temps polynomial. On a donc $#[@pb-sat] ≤_p pb("ARRET")$. Comme #pb("ARRET") est indécidable et que tous les problèmes de NP sont décidables, il n'appartient pas à NP.
]

= Théorème de Cook-Levin

On rappelle qu'une FNC est une conjonction de clauses disjonctives, par exemple $(x_1 ∨ ¬ x_2) ∧ (x_2 ∨ x_3)$. \
Une FND est une disjonction de clauses conjonctives, par exemple $(x_1 ∧ ¬ x_2) ∨ (¬ x_1 ∧ x_3)$.

#colonnes-cours(
  [
    #probleme[SAT][
      - Instance : une formule propositionnelle $φ$.
      - Question : $φ$ est-elle satisfiable ?
    ] <pb-sat>
  ],
  [
    #probleme([$k$-#pb("SAT") ($k$ fixé)])[
      - Instance : $φ$ FNC avec au plus $k$ littéraux par clause.
      - Question : $φ$ est-elle satisfiable ?
    ] <pb-k-sat>
  ],
)

#slide()

#theoreme(coeur: true)[Cook-Levin (admis)][
  @pb-sat est NP-complet.
]

#methode(coeur: true, title: [Montrer qu'un problème $Π$ est NP-complet])[
  + Montrer $Π ∈$ NP.
  + Montrer $Π' <=_p Π$ pour $Π'$ un problème NP-complet, par exemple @pb-sat.
]
#underline[Attention] : $Π' <=_p Π$ ne suffit pas à montrer $Π ∈$ NP (@thm-reduction est dans l'autre sens).
#v(0.5em)
#slides-only[== 3-SAT]

#theoreme(hp: true)[][
  $3$-#pb("SAT") est NP-complet.
]<thm-3-sat>
#solution(cours: true)[
  #underline[Idée de la réduction (transformation de Tseytin)] :\
  - Soit $φ$ une formule propositionnelle et $T(φ)$ son arbre.
  - On crée une variable $y_j$ pour chaque nœud $j$ de $T(φ)$.
  - On ajoute des 3-clauses $ψ_j$ pour que $y_j <-> T(j)$.
  - $display(ρ : φ ↦ y_r ∧ and.big_(j∈ T(φ)) ψ_j)$ est une réduction polynomiale de #pb("SAT") vers $3$-#pb("SAT"), où $r$ est la racine de $T(φ)$.

  #underline[Attention] : $φ$ et $ρ(φ)$ sont équisatisfiables (les deux sont satisfiables ou aucune ne l'est), mais pas équivalentes (elles n'ont pas les mêmes variables).
]

#solution[
  Le problème $3$-#pb("SAT") appartient à NP, avec une valuation comme certificat. Pour réduire @pb-sat à $3$-#pb("SAT"), on associe à chaque nœud $j$ de l'arbre syntaxique une variable $y_j$ destinée à représenter la valeur de la sous-formule enracinée en $j$. Si $j$ est une feuille étiquetée par une variable $x_i$, on pose directement $y_j = x_i$. Sinon (nœud interne ou constante), on introduit une nouvelle variable $y_j$ et on impose une contrainte $ψ_j$ traduisant en FNC l'équivalence entre $y_j$ et l'opération du nœud (à l'aide de $A ↔ B ≡ (A → B) ∧ (B → A)$ et $A → B ≡ ¬ A ∨ B$).

  - Négation de fils $k$, équivalence $y_j ↔ ¬ y_k$ :
    $ ψ_j = (y_j ∨ y_k) ∧ (¬ y_j ∨ ¬ y_k). $
  - Conjonction de fils $k$ et $l$, équivalence $y_j ↔ (y_k ∧ y_l)$ (soit $(y_k ∧ y_l → y_j) ∧ (y_j → y_k) ∧ (y_j → y_l)$) :
    $ ψ_j = (y_j ∨ ¬ y_k ∨ ¬ y_l) ∧ (¬ y_j ∨ y_k) ∧ (¬ y_j ∨ y_l). $
  - Disjonction de fils $k$ et $l$, équivalence $y_j ↔ (y_k ∨ y_l)$ (soit $(y_j → y_k ∨ y_l) ∧ (y_k → y_j) ∧ (y_l → y_j)$) :
    $ ψ_j = (¬ y_j ∨ y_k ∨ y_l) ∧ (y_j ∨ ¬ y_k) ∧ (y_j ∨ ¬ y_l). $

  Pour une constante $⊤$ ou $⊥$, on impose respectivement $y_j$ ou $¬ y_j$. Pour tout autre connecteur d'arité au plus deux, on écrit une clause par ligne interdite de sa table de vérité, en incluant la variable résultat $y_j$. Chaque clause exclut exactement une affectation dans laquelle $y_j$ diffère du résultat attendu, et contient au plus trois littéraux.

  Si $r$ est la racine, la formule produite est $ψ = y_r ∧ and.big_j ψ_j$ (la conjonction portant sur les nœuds internes et les constantes). Elle se construit en temps polynomial, car chaque nœud donne un nombre borné de clauses. Toute valuation qui satisfait $φ$ _se prolonge_ en un modèle de $ψ$ en donnant à chaque nouvelle variable $y_j$ la valeur de sa sous-formule. Réciproquement, dans un modèle de $ψ$, les contraintes imposent ces valeurs de proche en proche. Comme $y_r$ est vraie, la valuation restreinte aux variables de $φ$ satisfait $φ$.

  #underline[Attention] : cette transformation de Tseytin ne préserve pas l'équivalence entre la formule originale et la formule obtenue, mais elle préserve la satisfiabilité.

  On a donc $#[@pb-sat] ≤_p 3$-#pb("SAT"), d'où la NP-complétude de $3$-#pb("SAT").
]

#exercice[][
  Appliquer la transformation de Tseytin sur : $φ = (x_1 ∧ x_2) ∨ ¬ x_3$.
][
  On note $a$ la variable de la conjonction, $b$ celle de la négation et $r$ celle de la racine. On obtient la conjonction des clauses :
  - $(a ∨ ¬ x_1 ∨ ¬ x_2)$, $(¬ a ∨ x_1)$ et $(¬ a ∨ x_2)$
  - $(b ∨ x_3)$ et $(¬ b ∨ ¬ x_3)$
  - $(¬ r ∨ a ∨ b)$, $(r ∨ ¬ a)$ et $(r ∨ ¬ b)$
  - $r$
]

#slide()
#slides-only[== Formes normales et réduction vers 3-SAT]
#exercice[][
  + Montrer que $1$-#pb("SAT") appartient à P. On montrera avec l'algorithme de Kosaraju que $2$-#pb("SAT") $∈$ P.
  + Montrer que $k$-#pb("SAT") est NP-complet pour $k ≥ 3$
  + Décrire un algorithme polynomial pour décider si une FND est satisfiable, puis si une FNC est une tautologie.
  + On suppose $pb("SAT") ∉ "P"$. Peut-on transformer toute formule en une FND équivalente en temps polynomial ? En une FNC équivalente ?
  + On note #pb("FNC-SAT") la restriction de @pb-sat aux formules déjà sous forme normale conjonctive. En découpant chaque clause de taille $m ≥ 4$ à l'aide de nouvelles variables, montrer directement que $#pb("FNC-SAT") ≤_p 3$-#pb("SAT").

][
  + Une formule de $1$-#pb("SAT") est satisfiable si et seulement si elle ne contient ni clause vide ni deux clauses réduites à des littéraux opposés. Les comparaisons deux à deux entre clauses donnent un algorithme en $cal(O)(N^2)$ pour une formule de taille $N$.
  + Une FND est satisfiable si et seulement si au moins une clause ne contient pas de littéraux opposés. Symétriquement, une FNC est une tautologie si et seulement si chaque clause contient une variable et sa négation. Dans les deux cas, les comparaisons deux à deux dans chaque clause donnent un algorithme en $cal(O)(N^2)$ pour une formule de taille $N$.
  + Une conversion polynomiale produirait une formule de taille polynomiale. La conversion en FND, suivie de l'algorithme de la deuxième question, déciderait @pb-sat en temps polynomial.

    Pour la FNC, convertir $¬ φ$ et tester si le résultat est une tautologie permettrait de décider si $φ$ est insatisfiable. En inversant la réponse, on déciderait encore @pb-sat en temps polynomial. Les deux conversions équivalentes sont donc impossibles sous l'hypothèse $pb("SAT") ∉ "P"$.
  + On conserve les clauses de taille au plus $3$. Pour chaque clause $C = ℓ_1 ∨ ℓ_2 ∨ … ∨ ℓ_m$ avec $m ≥ 4$, on introduit $m - 3$ nouvelles variables $z_1, …, z_(m - 3)$ (propres à cette clause) et on remplace $C$ par la conjonction de $m - 2$ clauses de taille $3$ :
    $
      (ℓ_1 ∨ ℓ_2 ∨ z_1) ∧ (¬ z_1 ∨ ℓ_3 ∨ z_2) ∧ … ∧ (¬ z_(m - 4) ∨ ℓ_(m - 2) ∨ z_(m - 3)) ∧ (¬ z_(m - 3) ∨ ℓ_(m - 1) ∨ ℓ_m).
    $
    La transformation est linéaire en la taille de la formule. Vérifions qu'elle préserve la satisfiabilité de chaque clause $C$ :
    #double-implication[
      Si une valuation $v$ satisfait $C$, il existe $j ∈ ⟦1, m⟧$ tel que $v(ℓ_j) = 1$. On prolonge $v$ en posant $v(z_i) = 1$ pour $i ≤ j - 2$ et $v(z_i) = 0$ pour $i ≥ j - 1$ : chaque clause obtenue contient alors au moins un littéral vrai ($z_i$ avant la clause contenant $ℓ_j$, $ℓ_j$ dans sa clause, et $¬ z_(i - 1)$ après).
    ][
      Réciproquement, si une valuation $v$ falsifie tous les littéraux $ℓ_1, …, ℓ_m$ et satisfait les $m - 2$ clauses, la première clause impose $v(z_1) = 1$, puis de proche en proche $v(z_2) = 1, …, v(z_(m - 3)) = 1$, ce qui falsifie la dernière clause $(¬ z_(m - 3) ∨ ℓ_(m - 1) ∨ ℓ_m)$ : c'est absurde. Ainsi $v$ satisfait $C$.
    ]
]

= Exemples de problèmes NP-complets

#taille-presentation(15pt)[
  #exercice[
    Pour $φ$ une instance de $3$-#pb("SAT") à $p$ clauses, on construit le graphe $G_φ$ avec :
    - Un sommet par occurrence de littéral dans $φ$.
    - Une arête entre deux sommets si leurs occurrences appartiennent à la même clause ou si leurs littéraux sont opposés.
    #v(-0.25em)
    + Dessiner $G_φ$ pour $φ = (¬ x ∨ y ∨ ¬ z) ∧ (x ∨ ¬ y ∨ z) ∧ (x ∨ y ∨ z) ∧ (¬ x ∨ ¬ y)$.
    + Donner un stable à quatre sommets de $G_φ$ et en déduire une valuation qui satisfait $φ$.
    + Montrer que $3$-#pb("SAT") se réduit polynomialement à @pb-stable.
    + Montrer que @pb-stable et @pb-clique sont NP-complets.
  ]
]
#solution[
  + Les colonnes correspondent aux clauses $C_1$, $C_2$, $C_3$, $C_4$, dans cet ordre. Les arêtes grises relient les occurrences de la même clause et les arêtes noires relient les littéraux opposés.

    #align(center, cetz.canvas(length: 9mm, {
      import cetz.draw: bezier, circle, content, line
      let sommets = (
        ((0, 1), $y$),
        ((-0.8, -0.5), $¬ x$),
        ((0.8, -0.5), $¬ z$),
        ((2.5, -0.5), $x$),
        ((3.3, 1), $¬ y$),
        ((4.1, -0.5), $z$),
        ((5.8, -0.5), $x$),
        ((6.6, 1), $y$),
        ((7.4, -0.5), $z$),
        ((9.1, -0.5), $¬ x$),
        ((9.1, 1), $¬ y$),
      )
      let pos(i) = sommets.at(i).first()
      for (a, b) in ((0, 1), (0, 2), (1, 2), (3, 4), (3, 5), (4, 5), (6, 7), (6, 8), (7, 8), (9, 10)) {
        line(pos(a), pos(b), stroke: 0.7pt + gray)
      }
      for (a, b) in ((0, 4), (4, 7), (7, 10)) {
        line(pos(a), pos(b), stroke: 0.7pt)
      }
      for (a, b, hauteur) in (
        (0, 10, 3.3),
        (1, 3, -1.5),
        (1, 6, -2.3),
        (3, 9, -2.4),
        (6, 9, -1.55),
        (2, 5, 0.2),
        (2, 8, 0.65),
      ) {
        let depart = pos(a)
        let arrivee = pos(b)
        bezier(depart, arrivee, (depart.first(), hauteur), (arrivee.first(), hauteur), stroke: 0.7pt)
      }
      for (i, (position, etiquette)) in sommets.enumerate() {
        circle(position, radius: 0.35, stroke: 0.7pt, fill: if i in (2, 3, 6, 10) { luma(80%) } else { white })
        content(position, etiquette)
      }
    }))
  + Les sommets grisés portent, dans l'ordre des clauses, $¬z$, $x$, $x$ et $¬y$. Ils forment un stable et donnent la valuation $x = ⊤$, $y = z = ⊥$. Les deux occurrences de $x$ prescrivent la même valeur.
  + On associe à $φ$ l'instance $(G_φ, p)$ de @pb-stable, construite en temps polynomial. Montrons que $φ$ est satisfiable si et seulement si $G_φ$ possède un stable de taille $p$.
    #double-implication[
      Si une valuation satisfait $φ$, on choisit un littéral vrai dans chaque clause. Deux littéraux vrais ne peuvent pas être opposés et deux sommets choisis sont dans des clauses différentes : les $p$ sommets correspondants forment un stable.
    ][
      Dans un stable de taille $p$, deux occurrences d'une même clause sont adjacentes, donc il y a exactement une occurrence choisie par clause. Elles ne contiennent jamais de littéraux opposés. On rend vrais ces littéraux et on donne une valeur arbitraire aux autres variables : chaque clause contient alors un littéral vrai.
    ]
    Ainsi $3$-#pb("SAT") $≤_p$ @pb-stable.
  + Un certificat pour @pb-stable est une liste de $k$ sommets. On vérifie en temps polynomial leur nombre et l'absence d'arête entre deux d'entre eux : @pb-stable est dans NP. Il est NP-difficile par la question précédente, car $3$-#pb("SAT") est NP-complet. Un stable de $G$ est une clique du graphe complémentaire, d'où @pb-stable $≤_p$ @pb-clique. De plus, @pb-clique est dans NP, car on vérifie un certificat en testant l'adjacence de chaque paire de sommets. Donc @pb-clique est NP-complet.
]

#slide()
#taille-presentation(15pt)[
  #exercice[][
    Soit $G = (S, A)$ un graphe à $n$ sommets et $k ≤ n$. Une _couverture par sommets_ de $G$ est un ensemble $C ⊂ S$ tel que chaque arête est couverte par $C$ : $∀ a ∈ A, med a ∩ C ≠ emptyset$.
    + Montrer que $G$ possède un stable de taille $k$ si et seulement s'il possède une couverture par sommets de taille $n - k$.
    + En déduire que @pb-vertex-cover est NP-complet.
    + Montrer que, restreint aux arbres, @pb-vertex-cover appartient à P.
    #v(-0.25em)
    #probleme(pause: false)[COUVERTURE][
      - Instance : graphe non orienté $G = (S, A)$, entier $k ∈ NN$.
      - Question : $G$ a-t-il une couverture par sommets de taille $k$ ?
    ] <pb-vertex-cover>
    #v(0.5em)
  ][
    + Pour $X ⊂ S$, une arête échappe à $S ∖ X$ exactement lorsque ses deux extrémités appartiennent à $X$. Ainsi $X$ est stable si et seulement si $S ∖ X$ rencontre chaque arête.
    + La réduction envoie $(G, k)$ sur $(G, n - k)$. Pour $k > n$, on renvoie une instance négative fixe, par exemple une arête et le seuil $0$. La transformation est polynomiale. Comme @pb-stable est NP-complet et qu'une couverture est un certificat polynomial, @pb-vertex-cover est NP-complet.
    + Pour toute feuille $u$ d'un arbre et son unique voisin $p$, toute couverture par sommets contient $u$ ou $p$ afin de couvrir l'arête ${u, p}$. Si une couverture minimale contient $u$, remplacer $u$ par $p$ donne encore une couverture (car $u$ n'est incident qu'à ${u, p}$) de taille au plus égale. Il existe donc toujours une couverture minimale contenant $p$. On choisit ainsi $p$ dans la couverture, on supprime $p$ et ses arêtes incidentes, et on itère sur les composantes restantes tant qu'il existe une arête. Par un parcours en profondeur (traitement en ordre postfixe), l'algorithme s'exécute en temps linéaire $cal(O)(n)$, puis on compare la taille minimale obtenue à $k$. En représentant l'arbre par ses listes d'adjacence `g` (sommets $0, …, n - 1$) :
      ```ocaml
      let vertex_cover_arbre g k =
        let n = Array.length g in
        let cpt = ref 0 in
        let rec aux p u = (* aux p u renvoie true ssi u est pris dans la couverture *)
          let pris = ref false in
          List.iter (fun v -> if v <> p && not (aux u v) then pris := true) g.(u);
          if !pris then incr cpt;
          !pris
        in
        if n > 0 then ignore (aux (-1) 0);
        !cpt <= k && k <= n
      ```
  ]
]

// Les quatre variantes de problèmes de couverture dans un graphe $G = (S, A)$ (existe-t-il un ensemble de taille au plus $k$ qui couvre…) ont des complexités contrastées :

// #tableau(
//   columns: (auto, 1fr, 1fr),
//   table.header([*Couvrir \ Par*], [*Sommets*], [*Arêtes*]),
//   [*Sommets*],
//   [#pb("DOMINANT") _(ensemble dominant)_ \ Tout sommet hors de $D$ est voisin d'un sommet de $D$. \ *NP-complet*],
//   [#pb("EDGE-COVER") _(couverture par arêtes)_ \ Tout sommet est extrémité d'au moins une arête choisie. \ *P* (via un couplage maximum)],
//   [*Arêtes*],
//   [@pb-vertex-cover _(couverture par sommets)_ \ Toute arête a au moins une extrémité choisie. \ *NP-complet*],
//   [#pb("EDGE-DOMINATING-SET") _(dominant d'arêtes)_ \ Toute arête non choisie partage une extrémité avec une arête choisie. \ *NP-complet*],
// )

// = co-NP et déduction naturelle

// == Problèmes complémentaires

// #definition(hp: true)[Classe co-NP][
//   Le complémentaire de $Π = (I, I^+)$ est $overline(Π) = (I, I ∖ I^+)$. La classe co-NP contient les problèmes dont le complémentaire est dans NP.
//   Un problème est *co-NP-complet* s'il est dans co-NP et si tout problème de co-NP s'y réduit polynomialement.
// ]

// Une réduction de $Π_1$ à $Π_2$ réduit aussi leurs complémentaires, car elle préserve les réponses « non ».

// #slide()
// Pour $n ≥ 2$, la question « $n$ a-t-il un diviseur $d$ avec $1 < d < p$ ? » illustre l'intersection de NP et co-NP. Pour « oui », il suffit de fournir $d$ et de vérifier la division. Pour « non », la factorisation première complète de $n$ permet de vérifier que tous ses facteurs premiers sont au moins égaux à $p$. Ainsi, pour $n = 77 = 7 × 11$, le seuil $p = 8$ admet le certificat $7$, tandis que pour $p = 7$ la factorisation certifie la réponse « non ».

// #slide()
// // Le LaTeX demandait de prouver la NP-difficulté de TAUTOLOGIE. Celle-ci équivaudrait à NP = co-NP.
// #exercice[
//   Montrer que @pb-tautologie, qui demande si une formule propositionnelle est vraie sous toute valuation, est co-NP-complet.
// ]
// #solution[
//   Une valuation qui falsifie la formule certifie une réponse « non », d'où l'appartenance à co-NP. Le complémentaire de @pb-sat est co-NP-complet par le théorème de Cook-Levin et la propriété sur les réductions des complémentaires. Une formule $φ$ est insatisfiable exactement lorsque $¬ φ$ est une tautologie, ce qui donne la réduction cherchée.
// ]

// L'appartenance de @pb-tautologie à NP équivaudrait à l'égalité des classes NP et co-NP.

// == Dérivabilité et complexité

// Dans cet exercice, toutes les formules sont propositionnelles.

// On considère les deux problèmes suivants en logique classique :

// #probleme[DNAT][
//   - Instance : un séquent $Γ ⊢ φ$, où $Γ$ est un ensemble fini de formules
//   - Question : $Γ ⊢ φ$ est-il dérivable ?
// ] <pb-dnat>

// #probleme[TAUTOLOGIE][
//   - Instance : une formule logique $φ$
//   - Question : $φ$ est-elle une tautologie ?
// ] <pb-tautologie>

// #slide()
// #exercice[
//   On admet le théorème de complétude.
//   + Prouver que @pb-tautologie se réduit polynomialement à @pb-dnat.
//   + Prouver que @pb-dnat se réduit polynomialement à @pb-tautologie.
//   + Prouver que @pb-dnat est décidable.
//   + Prouver que @pb-dnat est co-NP-complet.
// ]
// #solution[
//   En logique propositionnelle, on utilise la correction et la complétude de la déduction naturelle classique.
//   + On transforme $φ$ en $∅ ⊢ φ$. Le séquent est dérivable exactement lorsque $φ$ est vraie sous toutes les valuations.
//   + Si $Γ = {γ_1, …, γ_m}$, on associe à $Γ ⊢ φ$ la formule $(γ_1 ∧ … ∧ γ_m) → φ$, avec $⊤$ pour la conjonction vide. La formule est une tautologie exactement lorsque toute valuation qui satisfait $Γ$ satisfait aussi $φ$, donc exactement lorsque le séquent est dérivable. Les deux transformations se calculent en temps polynomial.
//   + Une table de vérité décide @pb-tautologie. Par la seconde réduction, on décide @pb-dnat.
//   + La seconde réduction donne l'appartenance de @pb-dnat à co-NP et la première lui transfère la co-NP-difficulté de @pb-tautologie.
// ]

#let inclusions-classes = (
  (
    [Linéaire $⊂$ Local],
    [Induction sur l'expression linéaire : $∅$, $ε$ et $a$ sont locaux, et $∪$, concaténation sur alphabets disjoints et étoile préservent la localité.],
    [$a (b a)^*$ : local ($P = S = {a}$, $F = {a b, b a}$), mais non linéaire (un seul $a$ et un seul $b$ ne peuvent pas engendrer $a b a$ sans $ε$).],
  ),
  (
    [Local $⊂$ Régulier \ (= Reconnaissable)],
    [Tout langage local est reconnu par son automate local. Le théorème de Kleene donne régulier = reconnaissable (Berry-Sethi / élimination d'états).],
    [$(a a)^*$ : régulier, mais $a ∈ "Loc"(L) ∖ L$ car $P = S = {a}$ et $F = {a a}$.],
  ),
  (
    [Régulier $⊂$ Algébrique],
    [Tout automate $A = (Σ, Q, I, F, T)$ se traduit en une grammaire linéaire à droite ($S ⟶ q$ pour $q ∈ I$, $p ⟶ a q$ pour $(p, a, q) ∈ T$, $q ⟶ ε$ pour $q ∈ F$).],
    [${a^n b^n mid(|) n ∈ NN}$ : engendré par $S ⟶ a S b ∣ ε$, non régulier (lemme de l'étoile ou Myhill-Nerode).],
  ),
  (
    [Algébrique $⊂$ P],
    [À grammaire fixée en forme normale de Chomsky, l'algorithme CYK décide $m ∈ cal(L)(G)$ en temps $cal(O)(|m|^3)$, polynomial en $|m|$.],
    [${a^n b^n c^n mid(|) n ∈ NN}$ : décidable en temps linéaire $cal(O)(|m|)$, non algébrique (lemme d'itération).],
  ),
  (
    [P $⊂$ NP],
    [Certificat vide et décideur polynomial du problème comme vérificateur.],
    [_Question ouverte_ (« P = NP ? »). Candidats : les problèmes NP-complets (@pb-sat, @pb-clique).],
  ),
  (
    [NP-complet $⊂$ NP],
    [Par définition, un problème NP-complet est NP-difficile et appartient à NP.],
    [Le problème trivial $∅$ (toujours « non ») est dans P $⊂$ NP mais n'est pas NP-difficile (aucun problème non trivial ne s'y réduit). Sous $"P" ≠ "NP"$, aucun problème de P (ex. @pb-pgcd) n'est NP-complet.],
  ),
  (
    [NP $⊂$ EXP],
    [Énumération des au plus $2^(Q(|x|) + 1)$ certificats de taille $≤ Q(|x|)$ et exécution du vérificateur polynomial sur chacun.],
    [_Question ouverte_ (« NP = EXP ? »). On sait en revanche que $"P" ⊊ "EXP"$. Candidat : #pb("REGEXP-EQUIV").],
  ),
  (
    [EXP $⊂$ Décidable],
    [Un algorithme en temps $cal(O)(2^(|x|^k))$ termine sur toute instance, donc décide le problème.],
    [Problème décidable hors EXP par le théorème de hiérarchie en temps (par exemple l'équivalence d'expressions régulières avec complémentaire).],
  ),
  (
    [Décidable $⊂$\ Semi-décidable],
    [Un décideur termine toujours et accepte exactement $I^+$, c'est donc un semi-décideur.],
    [#pb("ARRET") : semi-décidable par simulation, indécidable par argument diagonal.],
  ),
  (
    [Semi-décidable $⊂$ Langage],
    [Tout problème semi-décidable $(I, I^+)$ correspond au langage ${⟨x⟩ mid(|) x ∈ I^+} ⊂ Σ^*$.],
    [$overline(pb("ARRET"))$ : non semi-décidable (sinon #pb("ARRET") serait décidable). Aussi par cardinalité : ensemble dénombrable de programmes contre $cal(P)(Σ^*)$ non dénombrable.],
  ),
)

#let tableau-hierarchie(colonnes, taille-texte: 7.7pt) = {
  set par(justify: false)
  set text(size: taille-texte)
  tableau(
    columns: (auto, ..(1fr,) * colonnes.len()),
    table.header([*Inclusion*], ..colonnes.map(c => [*#c.at(0)*])),
    [*Preuve \ d'inclusion*],
    ..colonnes.map(c => align(left + top, c.at(1))),
    [*Inclusion \ stricte*],
    ..colonnes.map(c => align(left + top, c.at(2))),
  )
}

#slide()
= Hiérarchie des classes de langages

#exercice[][
  Justifier chaque inclusion des classes de langages vus en cours et, lorsque c'est connu, montrer qu'elle est stricte :
  #article-only[
    $
      "Linéaire" ⊊ "Local" ⊊ "Régulier" = "Reconnaissable" ⊊ "Algébrique" ⊊ "P" &⊂ "NP" ⊂ "EXP" ⊊ "Décidable" ⊊ "Semi-décidable" ⊊ "Langage" \
      "NP-complet" &⊊
    $
  ]
  #slides-only[
    #taille-presentation(17pt)[
      $ "Linéaire" ⊊ "Local" ⊊ "Régulier" = "Reconnaissable" ⊊ "Algébrique" $
      #v(-0.4em)
      $
               ⊊ "P" & ⊂ "NP" ⊂ "EXP" ⊊ "Décidable" ⊊ "Semi-décidable" ⊊ "Langage" \
        "NP-complet" & ⊊
      $
    ]
  ]

][
  #tableau-hierarchie(inclusions-classes.slice(0, 5))
  #v(0.8em)
  #tableau-hierarchie(inclusions-classes.slice(5))
]
