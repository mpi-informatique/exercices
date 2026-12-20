#import "/load.typ": (
  article-only, cetz, colonnes-cours, competence, competences-cours, completer, cours-et-presentation,
  double-implication, est-corrige, est-presentation, extrait-programme, lien, liste-cours, only, pause, pb,
  saut-page-cours, slide, slides-only, solution, tableau, taille-presentation, theoremes, uncover,
)
#import "/chapitres/complexite/problemes.typ": (
  CE, CEO, CH, CHO, CLIQUE, FNC-SAT, PVC, SAT, SAT1, SAT2, SAT3, STABLE, SUBSET-SUM, ce-ceo, ch-cho, chh, clique,
  couverture, dessin-reductions, k-SAT, k-clique, k-sat, pgcd, premier, pvc, sans-carre, sat, stable,
)
#import theoremes: algorithme, commentaire, corollaire, definition, exercice, lemme, methode, proposition, theoreme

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
    Préciser le certificat $c$, justifier $|c| ≤ Q(|x|)$ (taille polynomiale : ex. un mot d'une grammaire peut être exponentiel) et que $V(x, c)$ s'exécute en temps polynomial et caractérise $x ∈ Π^+$.
  ],
  competence("reduction-polynomiale", [Construire une réduction polynomiale et passer par un seuil])[
    Ramener un problème d'optimisation à la décision par un seuil $k$, et construire $ρ : Π_1 ⟶ Π_2$ calculable en temps polynomial vérifiant $x ∈ Π_1^+ <==> ρ(x) ∈ Π_2^+$ (ex. $(G, k) ⟼ (overline(G), k)$ pour $STABLE ≤_p CLIQUE$).
  ],
  competence("np-completude", [Démontrer qu'un problème est NP-complet])[
    Procéder en deux étapes : (1) montrer $Π ∈ "NP"$ et (2) réduire un problème NP-complet connu ($SAT$, #SAT3, #STABLE…) *vers* $Π$ en prouvant la complexité polynomiale et les deux sens de l'équivalence.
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
  Plus précisément, $Π ∈ "P"$ s'il existe un algorithme $A$ décidant $Π$ tel que pour tout $x ∈ Π$, $A(x)$ s'exécute en complexité en temps $cal(O)(|x|^k)$ dans le pire cas, où $k$ est une constante indépendante de $x$.
]

#slide()
#exercice[][
  #colonnes-cours(
    empiler-presentation: false,
    [Montrer que @pb-pgcd appartient à P.],
    [
      #pgcd(pause: false) <pb-pgcd>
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
      #premier(pause: false) <pb-premier>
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
      #k-clique(fixe: true) <pb-k-clique>
    ],
    [
      #clique() <pb-clique>
    ],
  )
][
  On suppose le graphe représenté explicitement. Si $k > n$, où $n$ est le nombre de sommets, on répond « non ».
  + Pour $k$ fixé, on examine au plus $n^k$ ensembles de taille $k$ et on vérifie toutes les paires de chacun. Ce temps est polynomial.
  + Pour $k$ donné en entrée, on examine au plus $2^n$ sous-ensembles. Pour chacun, vérifier sa taille et toutes ses paires de sommets prend un temps polynomial.
]

= Classe NP

#definition(coeur: true)[Classe NP][
  Un problème de décision $Π$ appartient à NP s'il existe un polynôme $Q$ et un algorithme $V$ tels que :
  - Pour $x ∈ Π$ et $c ∈ {0, 1}^*$, $V(x, c)$ s'exécute en temps polynomial en $|x| + |c|$.
  - Pour toute instance $x ∈ Π$ :
  #v(-0.5em)
  $ x ∈ Π^+ <==> lr((∃ c ∈ {0, 1}^*, thick |c| ≤ Q(|x|) " et " V(x, c) = sans("true")), size: #150%). $
]

#slide()
- $c$ un _certificat_ représentant l'encodage d'une preuve que $x ∈ Π^+$.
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
    Si $Π ∈ "NP"$ avec un vérificateur $V$ et une borne polynomiale $Q$, une MT non-déterministe peut tester en parallèle tous les certificats $c ∈ {0, 1}^*$ de longueur au plus $Q(|x|)$ puis vérifier si $V(x, c) = sans("true")$. Chaque branche s'exécute en temps polynomial en $|x|$ et il existe une branche acceptante si et seulement si $x ∈ Π^+$.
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
    [#SUBSET-SUM],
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
      #sans-carre(pause: false) <pb-sans-carre>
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
  Montrer que si $Π_1$ est décidable et si $Π_2$ est _non trivial_ ($Π_2^+ ≠ ∅$ et $Π_2^+ ≠ Π_2$) alors $Π_1 ≤_m Π_2$.
][
  Soit $A_1$ un algorithme qui décide $Π_1$, et soit $y_+ ∈ Π_2^+$ et $y_- ∈ Π_2 ∖ Π_2^+$. On définit $ρ : Π_1 ⟶ Π_2$ par :
  $ ρ(x) = cases(y_+ &"si" A_1(x) = sans("true"), y_- &"sinon.") $
  Comme $A_1$ termine sur toute entrée, $ρ$ est calculable et vérifie $x ∈ Π_1^+ <==> ρ(x) ∈ Π_2^+$, d'où $Π_1 ≤_m Π_2$.
]
#underline[Remarque] : sans borne de complexité sur $ρ$, la réduction $≤_m$ peut résoudre elle-même $Π_1$ (même en temps exponentiel) et ne distingue donc pas la difficulté relative des problèmes décidables. On restreint alors la réduction au temps polynomial.

#slide()
#definition(coeur: true)[Réduction polynomiale][
  $Π_1$ _se réduit polynomialement_ à $Π_2$, noté $Π_1 ≤_p Π_2$, s'il existe $ρ : Π_1 → Π_2$ calculable en temps polynomial telle que :
  $ ∀ x ∈ Π_1, quad x ∈ Π_1^+ <==> ρ(x) ∈ Π_2^+ $
]

$ρ$ est donc une réduction many-one (comme dans le cours de décidabilité) calculable en temps polynomial.\
#underline[Remarque] : $|ρ(x)|$ est polynomiale en $|x|$, car $ρ$ ne peut écrire qu'un nombre polynomial de symboles en un temps polynomial.

#slide()
#exercice[][
  On appelle _stable_ (ou _indépendant_) d'un graphe un ensemble de sommets deux à deux non adjacents.
  #v(0.25em)
  #colonnes-cours(
    columns: (0.85fr, 1.15fr),
    empiler-presentation: false,
    [Montrer que $#[@pb-stable] ≤_p #[@pb-clique]$.],
    [
      #stable(pause: false) <pb-stable>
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

  La relation n'est pas antisymétrique. Sur l'ensemble d'instances ${0, 1}$, les deux problèmes dont les instances positives sont respectivement ${0}$ et ${1}$ se réduisent l'un à l'autre par $x ↦ 1 - x$. Ce sont deux problèmes distincts.
]

#slide()
#theoreme[][
  #grid(
    columns: (auto, 1fr, 1fr),
    align: (left, center, center),
    [Si $Π_1 ≤_p Π_2$ alors :], [$Π_2 ∈ "P" ⟹ Π_1 ∈ "P"$], [$Π_2 ∈ "NP" ⟹ Π_1 ∈ "NP"$],
  )
][
  Soit $ρ : Π_1 → Π_2$ une réduction polynomiale de $Π_1$ vers $Π_2$. Son temps de calcul est majoré par un polynôme $R(|x|)$, donc $|ρ(x)| ≤ R(|x|)$.

  - *$Π_2 ∈ "P" ⟹ Π_1 ∈ "P"$* : soit $A_2$ un algorithme décidant $Π_2$ en temps polynomial. On définit un décideur $A_1$ de $Π_1$ :
    #algorithme[
      - *Entrée* : $x ∈ Π_1$
      - $y ← ρ(x)$ #commentaire[temps $≤ R(|x|)$, donc $|y| ≤ R(|x|)$]
      - *Renvoyer* $A_2(y)$ #commentaire[temps polynomial en $|y|$, donc en $|x|$]
    ]
    Comme $x ∈ Π_1^+ <==> ρ(x) ∈ Π_2^+$, $A_1$ décide $Π_1$ en temps polynomial, donc $Π_1 ∈ "P"$.

  - *$Π_2 ∈ "NP" ⟹ Π_1 ∈ "NP"$* : soient $V_2$ un vérificateur polynomial de $Π_2$ et $Q_2$ un polynôme croissant bornant la taille des certificats. On définit un vérificateur $V_1$ de $Π_1$ :
    #algorithme[
      - *Entrée* : $x ∈ Π_1$, $c ∈ {0, 1}^*$
      - $y ← ρ(x)$ #commentaire[temps $≤ R(|x|)$, donc $|y| ≤ R(|x|)$]
      - *Renvoyer* $|c| ≤ Q_2(|y|)$ et $V_2(y, c)$ #commentaire[temps polynomial en $|y| + |c|$, donc en $|x| + |c|$]
    ]
    On pose le polynôme $Q_1(n) = Q_2(R(n))$. Pour tout $x ∈ Π_1$, comme $|ρ(x)| ≤ R(|x|)$ implique $Q_2(|ρ(x)|) ≤ Q_1(|x|)$, on a :
    $
      x ∈ Π_1^+ <==> ρ(x) ∈ Π_2^+ <==> lr((∃ c ∈ {0, 1}^*, thick |c| ≤ Q_1(|x|) " et " V_1(x, c) = sans("true")), size: #150%)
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
    #sat() <pb-sat>
  ],
  [
    #k-sat(fixe: true) <pb-k-sat>
  ],
)

#slide()

#theoreme(coeur: true)[Cook-Levin (admis)][
  @pb-sat est NP-complet.
]

#methode(coeur: true, title: [Preuve qu'un problème $Π$ est NP-complet])[
  + Montrer $Π ∈$ NP.
  + Montrer $Π' <=_p Π$ pour $Π'$ un problème NP-complet, par exemple @pb-sat.
]
#underline[Attention] : $Π' <=_p Π$ ne suffit pas à montrer $Π ∈$ NP (@thm-reduction est dans l'autre sens).

#v(0.5em)
#slides-only[== 3-SAT]

#theoreme(hp: true)[][
  #SAT3 est NP-complet.
]<thm-3-sat>
#solution(cours: true)[
  #underline[Idée de la réduction (transformation de Tseytin)] :\
  - Soit $φ$ une formule propositionnelle et $T(φ)$ son arbre.
  - On crée une variable $y_j$ pour chaque nœud $j$ de $T(φ)$.
  - On ajoute des 3-clauses $ψ_j$ pour que $y_j <-> T(j)$.
  - $display(ρ : φ ⟼ y_r ∧ and.big_(j∈ T(φ)) ψ_j)$ est une réduction polynomiale de #SAT vers #SAT3, où $r$ est la racine de $T(φ)$.

  #underline[Attention] : $φ$ et $ρ(φ)$ sont équisatisfiables (les deux sont satisfiables ou aucune ne l'est), mais pas équivalentes (elles n'ont pas les mêmes variables).
]

#solution[
  Le problème #SAT3 appartient à NP, avec une valuation comme certificat. Pour réduire @pb-sat à #SAT3, on associe à chaque nœud $j$ de l'arbre syntaxique une variable $y_j$ destinée à représenter la valeur de la sous-formule enracinée en $j$. Si $j$ est une feuille étiquetée par une variable $x_i$, on pose directement $y_j = x_i$. Sinon (nœud interne ou constante), on introduit une nouvelle variable $y_j$ et on impose une contrainte $ψ_j$ traduisant en FNC l'équivalence entre $y_j$ et l'opération du nœud (à l'aide de $A ↔ B ≡ (A → B) ∧ (B → A)$ et $A → B ≡ ¬ A ∨ B$).

  - Négation de fils $k$, équivalence $y_j ↔ ¬ y_k$ :
    $ ψ_j = (y_j ∨ y_k) ∧ (¬ y_j ∨ ¬ y_k). $
  - Conjonction de fils $k$ et $l$, équivalence $y_j ↔ (y_k ∧ y_l)$ (soit $(y_k ∧ y_l → y_j) ∧ (y_j → y_k) ∧ (y_j → y_l)$) :
    $ ψ_j = (y_j ∨ ¬ y_k ∨ ¬ y_l) ∧ (¬ y_j ∨ y_k) ∧ (¬ y_j ∨ y_l). $
  - Disjonction de fils $k$ et $l$, équivalence $y_j ↔ (y_k ∨ y_l)$ (soit $(y_j → y_k ∨ y_l) ∧ (y_k → y_j) ∧ (y_l → y_j)$) :
    $ ψ_j = (¬ y_j ∨ y_k ∨ y_l) ∧ (y_j ∨ ¬ y_k) ∧ (y_j ∨ ¬ y_l). $

  Pour une constante $⊤$ ou $⊥$, on impose respectivement $y_j$ ou $¬ y_j$. Pour tout autre connecteur d'arité au plus deux, on écrit une clause par ligne interdite de sa table de vérité, en incluant la variable résultat $y_j$. Chaque clause exclut exactement une affectation dans laquelle $y_j$ diffère du résultat attendu, et contient au plus trois littéraux.

  Si $r$ est la racine, la formule produite est $ψ = y_r ∧ and.big_j ψ_j$ (la conjonction portant sur les nœuds internes et les constantes). Elle se construit en temps polynomial, car chaque nœud donne un nombre borné de clauses. Toute valuation qui satisfait $φ$ _se prolonge_ en un modèle de $ψ$ en donnant à chaque nouvelle variable $y_j$ la valeur de sa sous-formule. Réciproquement, dans un modèle de $ψ$, les contraintes imposent ces valeurs de proche en proche. Comme $y_r$ est vraie, la valuation restreinte aux variables de $φ$ satisfait $φ$.

  #underline[Attention] : cette transformation de Tseytin ne préserve pas l'équivalence entre la formule originale et la formule obtenue, mais elle préserve la satisfiabilité.

  On a donc $#[@pb-sat] ≤_p SAT3$, d'où la NP-complétude de #SAT3.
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

#underline[Remarque] : une réduction d'un problème $Π$ à #SAT3  permet d'utiliser un solveur de #SAT3 (exponentiel, mais en efficace en pratique sur des instances raisonnables) pour résoudre $Π$.

#slide()
#slides-only[== Formes normales et réduction vers 3-SAT]
#exercice[][
  + Montrer que #SAT1 appartient à P. On montrera avec l'algorithme de Kosaraju que #SAT2 $∈$ P.
  + Montrer que #k-SAT($k$) est NP-complet pour $k ≥ 3$
  + Décrire un algorithme polynomial pour décider si une FND est satisfiable, puis si une FNC est une tautologie.
  + On suppose $SAT ∉ "P"$. Peut-on transformer toute formule en une FND équivalente en temps polynomial ? En une FNC équivalente ?
  + On note #FNC-SAT la restriction de @pb-sat aux formules déjà sous forme normale conjonctive. En découpant chaque clause de taille $m ≥ 4$ à l'aide de nouvelles variables, montrer directement que $#FNC-SAT ≤_p SAT3$.

][
  + Une formule de #SAT1 est satisfiable si et seulement si elle ne contient ni clause vide ni deux clauses réduites à des littéraux opposés. Les comparaisons deux à deux entre clauses donnent un algorithme en $cal(O)(N^2)$ pour une formule de taille $N$.
  + Une FND est satisfiable si et seulement si au moins une clause ne contient pas de littéraux opposés. Symétriquement, une FNC est une tautologie si et seulement si chaque clause contient une variable et sa négation. Dans les deux cas, les comparaisons deux à deux dans chaque clause donnent un algorithme en $cal(O)(N^2)$ pour une formule de taille $N$.
  + Une conversion polynomiale produirait une formule de taille polynomiale. La conversion en FND, suivie de l'algorithme de la deuxième question, déciderait @pb-sat en temps polynomial.

    Pour la FNC, convertir $¬ φ$ et tester si le résultat est une tautologie permettrait de décider si $φ$ est insatisfiable. En inversant la réponse, on déciderait encore @pb-sat en temps polynomial. Les deux conversions équivalentes sont donc impossibles sous l'hypothèse $SAT ∉ "P"$.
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
    Pour $φ$ une instance de #SAT3 à $p$ clauses, on construit le graphe $G_φ$ avec :
    - Un sommet par occurrence de littéral dans $φ$.
    - Une arête entre deux sommets si leurs occurrences appartiennent à la même clause ou si leurs littéraux sont opposés.
    #v(-0.25em)
    + Dessiner $G_φ$ pour $φ = (¬ x ∨ y ∨ ¬ z) ∧ (x ∨ ¬ y ∨ z) ∧ (x ∨ y ∨ z) ∧ (¬ x ∨ ¬ y)$.
    + Donner un stable à quatre sommets de $G_φ$ et en déduire une valuation qui satisfait $φ$.
    + Montrer que #SAT3 se réduit polynomialement à @pb-stable.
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
    Ainsi #SAT3 $≤_p$ @pb-stable.
  + Un certificat pour @pb-stable est une liste de $k$ sommets. On vérifie en temps polynomial leur nombre et l'absence d'arête entre deux d'entre eux : @pb-stable est dans NP. Il est NP-difficile par la question précédente, car #SAT3 est NP-complet. Un stable de $G$ est une clique du graphe complémentaire, d'où @pb-stable $≤_p$ @pb-clique. De plus, @pb-clique est dans NP, car on vérifie un certificat en testant l'adjacence de chaque paire de sommets. Donc @pb-clique est NP-complet.
]

#slide()
#taille-presentation(15pt)[
  #exercice[][
    Soit $G = (S, A)$ un graphe à $n$ sommets et $k ≤ n$. Une _couverture par sommets_ de $G$ est un ensemble $C ⊂ S$ tel que chaque arête est couverte par $C$ : $∀ a ∈ A, med a ∩ C ≠ emptyset$.
    + Montrer que $G$ possède un stable de taille $k$ si et seulement s'il possède une couverture par sommets de taille $n - k$.
    + En déduire que @pb-vertex-cover est NP-complet.
    + Montrer que, restreint aux arbres, @pb-vertex-cover appartient à P.
    #v(-0.25em)
    #couverture(pause: false) <pb-vertex-cover>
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
        !cpt <= k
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

// Palette douce et helpers graphiques CeTZ à mise à l'échelle homothétique (cours / diapositives).
#let c-bleu = rgb("#1d4ed8")
#let c-rouge = rgb("#b91c1c")
#let c-vert = rgb("#15803d")
#let c-sep = rgb("#fef3c7")
#let c-sep-bord = rgb("#b45309")
#let c-clause = rgb("#dcfce7")
#let c-gris = luma(55%)

// Compose un schéma CeTZ mis à l'échelle d'un facteur donné en présentation, police incluse.
#let schema(unite, facteur: 1.6, contenu) = {
  let k = if est-presentation() { facteur } else { 1 }
  set text(size: 10pt * k)
  align(center, cetz.canvas(length: unite * k, contenu))
}

#let legende(body) = if est-presentation() { none } else { body }

#let sommet(pos, etiq, r: 0.34, fill: white, stroke: 0.75pt + black, texte: black, taille: 0.85em) = {
  import cetz.draw: circle, content
  circle(pos, radius: r, fill: fill, stroke: stroke)
  content(pos, text(size: taille, fill: texte, etiq))
}

// Arc droit ou courbé (courbe != 0) s'arrêtant au bord des sommets de rayons r1, r2.
#let arc(p1, p2, r1: 0.34, r2: 0.34, courbe: 0, stroke: 0.75pt + black, fleche: true, marque: none) = {
  import cetz.draw: bezier, line
  let (x1, y1) = p1
  let (x2, y2) = p2
  let dx = x2 - x1
  let dy = y2 - y1
  let d = calc.sqrt(dx * dx + dy * dy)
  if d == 0 { return }
  let ux = dx / d
  let uy = dy / d
  let col = if marque != none { marque } else if type(stroke) == color { stroke } else { black }
  let m = if fleche { (end: "stealth", fill: col, scale: 0.55) } else { (:) }
  if courbe == 0 {
    let a = (x1 + ux * r1, y1 + uy * r1)
    let b = (x2 - ux * r2, y2 - uy * r2)
    line(a, b, stroke: stroke, mark: m)
  } else {
    let nx = -uy
    let ny = ux
    let mx = (x1 + x2) / 2 + nx * courbe
    let my = (y1 + y2) / 2 + ny * courbe
    let d1x = mx - x1
    let d1y = my - y1
    let n1 = calc.sqrt(d1x * d1x + d1y * d1y)
    let d2x = x2 - mx
    let d2y = y2 - my
    let n2 = calc.sqrt(d2x * d2x + d2y * d2y)
    let a = (x1 + d1x / n1 * r1, y1 + d1y / n1 * r1)
    let b = (x2 - d2x / n2 * r2, y2 - d2y / n2 * r2)
    bezier(a, b, (mx, my), stroke: stroke, mark: m)
  }
}

// Double arc bidirectionnel entre deux sommets consécutifs d'une chaîne.
#let bi-arc(p1, p2, r: 0.34, courbe: 0.22, haut: 0.65pt + black, bas: 0.65pt + black, m-haut: black, m-bas: black) = {
  arc(p1, p2, r1: r, r2: r, courbe: courbe, stroke: haut, marque: m-haut)
  arc(p2, p1, r1: r, r2: r, courbe: courbe, stroke: bas, marque: m-bas)
}

// Schémas de l'exemple complet (avec ou sans mise en valeur du cycle hamiltonien).
#let dessin-exemple(montrer-cycle: true, facteur: 1.55) = schema(0.82cm, facteur: facteur, {
  import cetz.draw: bezier, content
  let r = 0.31
  let xs = (0, 1.25, 2.5, 3.75, 5.0, 6.25, 7.5)
  let y1 = 1.90
  let y2 = -1.90
  let p1 = xs.map(x => (x, y1))
  let p2 = xs.map(x => (x, y2))
  let s1 = (3.75, 2.95)
  let t1 = (3.75, 0.92)
  let s2 = (3.75, -0.92)
  let t2 = (3.75, -2.95)
  let c1 = (1.875, 0)
  let c2 = (5.625, 0)

  let fin = if montrer-cycle { 0.5pt + luma(68%) } else { 0.75pt + luma(35%) }
  let mfin = if montrer-cycle { luma(68%) } else { luma(35%) }
  let fort-b = if montrer-cycle { 1.65pt + c-bleu } else { 0.75pt + luma(35%) }
  let fort-r = if montrer-cycle { 1.65pt + c-rouge } else { 0.75pt + luma(35%) }
  let fort-n = if montrer-cycle { 1.4pt + black } else { 0.75pt + luma(35%) }
  let mb = if montrer-cycle { c-bleu } else { mfin }
  let mr = if montrer-cycle { c-rouge } else { mfin }
  let mn = if montrer-cycle { black } else { mfin }

  // Chaîne H1 : g1 -> v11 -> c1 -> f11 -> z11 -> v12 -> f12 -> d1
  for k in range(6) {
    let actif = k != 1
    bi-arc(
      p1.at(k),
      p1.at(k + 1),
      r: r,
      courbe: 0.18,
      haut: if actif { fort-b } else { fin },
      bas: fin,
      m-haut: if actif { mb } else { mfin },
      m-bas: mfin,
    )
  }
  arc(s1, p1.first(), r1: r, r2: r, courbe: 0.28, stroke: fort-b, marque: mb)
  arc(p1.last(), t1, r1: r, r2: r, courbe: 0.28, stroke: fort-b, marque: mb)
  arc(s1, p1.last(), r1: r, r2: r, courbe: -0.28, stroke: fin, marque: mfin)
  arc(p1.first(), t1, r1: r, r2: r, courbe: -0.28, stroke: fin, marque: mfin)

  // Chaîne H2 : d2 -> b22 -> c2 -> a22 -> z21 -> b21 -> a21 -> g2
  for k in range(6) {
    let actif = k != 4
    bi-arc(
      p2.at(k),
      p2.at(k + 1),
      r: r,
      courbe: 0.18,
      haut: fin,
      bas: if actif { fort-r } else { fin },
      m-haut: mfin,
      m-bas: if actif { mr } else { mfin },
    )
  }
  arc(s2, p2.last(), r1: r, r2: r, courbe: -0.28, stroke: fort-r, marque: mr)
  arc(p2.first(), t2, r1: r, r2: r, courbe: -0.28, stroke: fort-r, marque: mr)
  arc(s2, p2.first(), r1: r, r2: r, courbe: 0.28, stroke: fin, marque: mfin)
  arc(p2.last(), t2, r1: r, r2: r, courbe: 0.28, stroke: fin, marque: mfin)

  // Liaisons entre gadgets : t1 -> s2 et retour t2 -> s1
  arc(t1, s2, r1: r, r2: r, stroke: fort-n, marque: mn)
  bezier((3.44, -2.95), (-1.15, 0), (-1.15, -2.95), (-1.15, -1.5), stroke: fort-n)
  bezier((-1.15, 0), (3.44, 2.95), (-1.15, 1.5), (-1.15, 2.95), stroke: fort-n, mark: (
    end: "stealth",
    fill: mn,
    scale: 0.55,
  ))

  // Arcs vers c1 (x1 \/ x2)
  arc(p1.at(1), c1, r1: r, r2: r, stroke: fort-b, marque: mb)
  arc(c1, p1.at(2), r1: r, r2: r, stroke: fort-b, marque: mb)
  arc(p2.at(1), c1, r1: r, r2: r, stroke: fin, marque: mfin)
  arc(c1, p2.at(2), r1: r, r2: r, stroke: fin, marque: mfin)

  // Arcs vers c2 (~x1 \/ ~x2)
  arc(p1.at(5), c2, r1: r, r2: r, stroke: fin, marque: mfin)
  arc(c2, p1.at(4), r1: r, r2: r, stroke: fin, marque: mfin)
  arc(p2.at(5), c2, r1: r, r2: r, stroke: fort-r, marque: mr)
  arc(c2, p2.at(4), r1: r, r2: r, stroke: fort-r, marque: mr)

  // Sommets
  let noms1 = ($g_1$, $v_(1,1)$, $f_(1,1)$, $z_(1,1)$, $v_(1,2)$, $f_(1,2)$, $d_1$)
  let noms2 = ($g_2$, $v_(2,1)$, $f_(2,1)$, $z_(2,1)$, $v_(2,2)$, $f_(2,2)$, $d_2$)
  for k in range(7) {
    if k == 3 {
      sommet(
        p1.at(k),
        noms1.at(k),
        r: r,
        taille: 0.70em,
        fill: c-sep,
        stroke: 0.8pt + c-sep-bord,
        texte: c-sep-bord,
      )
      sommet(
        p2.at(k),
        noms2.at(k),
        r: r,
        taille: 0.70em,
        fill: c-sep,
        stroke: 0.8pt + c-sep-bord,
        texte: c-sep-bord,
      )
    } else {
      sommet(p1.at(k), noms1.at(k), r: r, taille: 0.70em)
      sommet(p2.at(k), noms2.at(k), r: r, taille: 0.70em)
    }
  }
  sommet(s1, $s_1$, r: r, taille: 0.80em)
  sommet(t1, $t_1$, r: r, taille: 0.80em)
  sommet(s2, $s_2$, r: r, taille: 0.80em)
  sommet(t2, $t_2$, r: r, taille: 0.80em)
  sommet(c1, $c_1$, r: r, taille: 0.80em, fill: c-clause, stroke: 0.9pt + c-vert, texte: c-vert)
  sommet(c2, $c_2$, r: r, taille: 0.80em, fill: c-clause, stroke: 0.9pt + c-vert, texte: c-vert)

  content((8.05, y1), anchor: "west", text(size: 0.85em, fill: if montrer-cycle { c-bleu } else { black })[
    #if montrer-cycle [$H_1$ ($x_1 = ⊤$)] else [$H_1$ #hide[($x_1 = ⊤$)]]
  ])
  content((8.05, y2), anchor: "west", text(size: 0.85em, fill: if montrer-cycle { c-rouge } else { black })[
    #if montrer-cycle [$H_2$ ($x_2 = ⊥$)] else [$H_2$ #hide[($x_2 = ⊥$)]]
  ])
})

// Schémas des deux cas de blocage local (lemme d'impossibilité de saut).
#let dessin-blocage(facteur: 1.55) = align(center, grid(
  columns: (1fr, 1fr),
  column-gutter: 0.5cm,
  schema(0.85cm, facteur: facteur, {
    import cetz.draw: content
    let r = 0.40
    let z0 = (0, 0)
    let a = (1.65, 0)
    let b = (3.3, 0)
    let z1 = (4.95, 0)
    let c = (2.475, 1.45)
    let w = (4.2, 1.65)
    arc(z0, a, r1: r, r2: r, stroke: 1.35pt + c-bleu, marque: c-bleu)
    arc(a, c, r1: r, r2: r, stroke: 1.35pt + c-bleu, marque: c-bleu)
    arc(c, w, r1: r, r2: 0.1, stroke: (paint: c-bleu, thickness: 1.35pt, dash: "dashed"), marque: c-bleu)
    bi-arc(b, z1, r: r, courbe: 0.2, haut: 0.65pt + c-gris, bas: 0.65pt + c-gris, m-haut: c-gris, m-bas: c-gris)
    arc(c, b, r1: r, r2: r, stroke: (paint: c-gris, thickness: 0.6pt, dash: "dotted"), marque: c-gris)
    bi-arc(
      a,
      b,
      r: r,
      courbe: 0.18,
      haut: (paint: c-gris, thickness: 0.6pt, dash: "dotted"),
      bas: (paint: c-gris, thickness: 0.6pt, dash: "dotted"),
      m-haut: c-gris,
      m-bas: c-gris,
    )
    sommet(z0, $z_(i,j-1)$, r: r, taille: 0.65em, fill: c-sep, stroke: 0.8pt + c-sep-bord, texte: c-sep-bord)
    sommet(a, $v_(i,j)$, r: r, taille: 0.75em)
    sommet(b, $f_(i,j)$, r: r, taille: 0.75em, fill: rgb("#fee2e2"), stroke: 1pt + c-rouge, texte: c-rouge)
    sommet(z1, $z_(i,j)$, r: r, taille: 0.75em, fill: c-sep, stroke: 0.8pt + c-sep-bord, texte: c-sep-bord)
    sommet(c, $c_j$, r: r, taille: 0.80em, fill: c-clause, stroke: 0.8pt + c-vert, texte: c-vert)
    content((4.55, 1.65), text(size: 0.85em, fill: c-bleu)[$w$])
    content((2.475, -0.82), text(size: 0.85em)[*Cas 1* : $f_(i, j)$ est piégé (un seul voisin libre)])
  }),
  schema(0.85cm, facteur: facteur, {
    import cetz.draw: content
    let r = 0.40
    let bm = (0, 0)
    let z0 = (1.65, 0)
    let a = (3.3, 0)
    let b = (4.95, 0)
    let c = (4.125, 1.45)
    let w = (5.6, 1.65)
    bi-arc(bm, z0, r: r, courbe: 0.2, haut: 0.65pt + c-gris, bas: 0.65pt + c-gris, m-haut: c-gris, m-bas: c-gris)
    bi-arc(
      z0,
      a,
      r: r,
      courbe: 0.18,
      haut: (paint: c-gris, thickness: 0.6pt, dash: "dotted"),
      bas: (paint: c-gris, thickness: 0.6pt, dash: "dotted"),
      m-haut: c-gris,
      m-bas: c-gris,
    )
    arc(b, a, r1: r, r2: r, stroke: 1.35pt + c-rouge, marque: c-rouge)
    arc(a, c, r1: r, r2: r, stroke: 1.35pt + c-rouge, marque: c-rouge)
    arc(c, w, r1: r, r2: 0.1, stroke: (paint: c-rouge, thickness: 1.35pt, dash: "dashed"), marque: c-rouge)
    sommet(bm, $f_(i,j-1)$, r: r, taille: 0.65em)
    sommet(z0, $z_(i,j-1)$, r: r, taille: 0.65em, fill: rgb("#fee2e2"), stroke: 1pt + c-rouge, texte: c-rouge)
    sommet(a, $v_(i,j)$, r: r, taille: 0.75em)
    sommet(b, $f_(i,j)$, r: r, taille: 0.75em)
    sommet(c, $c_j$, r: r, taille: 0.80em, fill: c-clause, stroke: 0.8pt + c-vert, texte: c-vert)
    content((5.95, 1.65), text(size: 0.85em, fill: c-rouge)[$w$])
    content((2.6, -0.82), text(size: 0.85em)[*Cas 2* : le séparateur $z_(i, j - 1)$ est piégé])
  }),
))

// Schéma de la transformation orienté -> non orienté (avec ou sans cycle surligné).
#let dessin-non-oriente(montrer-cycle: true, facteur: 1.55) = schema(0.78cm, facteur: facteur, {
  import cetz.draw: bezier, content, rect
  let r = 0.31
  let fort = if montrer-cycle { 1.5pt + c-bleu } else { 0.85pt + black }
  let mfort = if montrer-cycle { c-bleu } else { black }
  let discret = if montrer-cycle { 0.7pt + c-gris } else { 0.85pt + black }
  let mdiscret = if montrer-cycle { c-gris } else { black }

  // Graphe orienté G à gauche
  let u = (0, 1.45)
  let v = (1.85, 0)
  let w = (0, -1.45)
  arc(u, v, r1: r, r2: r, stroke: fort, marque: mfort)
  arc(v, w, r1: r, r2: r, stroke: fort, marque: mfort)
  arc(w, u, r1: r, r2: r, stroke: fort, marque: mfort)
  arc(u, w, r1: r, r2: r, courbe: -0.45, stroke: discret, marque: mdiscret)
  sommet(u, $u$, r: r, taille: 0.80em)
  sommet(v, $v$, r: r, taille: 0.80em)
  sommet(w, $w$, r: r, taille: 0.80em)
  content((0.92, -2.35), text(size: 0.85em)[Graphe orienté $G$])

  // Flèche de transformation
  arc((2.7, 0), (3.8, 0), r1: 0, r2: 0, stroke: 1pt + black, marque: black)

  // Graphe non orienté G' à droite
  let r2 = 0.37
  let dx = 1.18
  let triplet(x, y, nom) = {
    let p-in = (x - dx, y)
    let p-mid = (x, y)
    let p-out = (x + dx, y)
    rect(
      (x - dx - 0.50, y - 0.50),
      (x + dx + 0.50, y + 0.50),
      radius: 0.16,
      stroke: (paint: luma(70%), thickness: 0.6pt, dash: "dashed"),
      fill: luma(98%),
    )
    arc(p-in, p-mid, r1: r2, r2: r2, stroke: fort, fleche: false)
    arc(p-mid, p-out, r1: r2, r2: r2, stroke: fort, fleche: false)
    sommet(p-in, $#nom _"in"$, r: r2, taille: 0.65em)
    sommet(
      p-mid,
      $#nom _"mid"$,
      r: r2,
      taille: 0.62em,
      fill: c-sep,
      stroke: 0.8pt + c-sep-bord,
      texte: c-sep-bord,
    )
    sommet(p-out, $#nom _"out"$, r: r2, taille: 0.62em)
  }

  let cx1 = 6.55
  let cx2 = 10.95
  let u-in = (cx1 - dx, 1.50)
  let u-out = (cx1 + dx, 1.50)
  let v-in = (cx2 - dx, 0)
  let v-out = (cx2 + dx, 0)
  let w-in = (cx1 - dx, -1.50)
  let w-out = (cx1 + dx, -1.50)

  // Arêtes inter-triplets (courbées nettement à l'extérieur des boîtes)
  arc(u-out, v-in, r1: r2, r2: r2, stroke: fort, fleche: false)
  bezier((v-out.at(0), v-out.at(1) - r2), (w-in.at(0), w-in.at(1) - r2), (12.1, -2.85), (5.37, -2.85), stroke: fort)
  bezier((w-out.at(0), w-out.at(1) + r2), (u-in.at(0), u-in.at(1) - r2), (7.6, -0.3), (5.5, 0.3), stroke: fort)
  arc(u-out, w-in, r1: r2, r2: r2, stroke: discret, fleche: false)

  triplet(cx1, 1.50, $u$)
  triplet(cx2, 0, $v$)
  triplet(cx1, -1.50, $w$)

  content((8.75, -3.15), text(size: 0.85em)[Graphe non orienté $G'$])
})


= Cycle eulérien et cycle hamiltonien

#taille-presentation(18pt)[
  #definition[Graphe eulérien, graphe hamiltonien][
    Un cycle est _eulérien_ (resp. _hamiltonien_) s'il passe exactement une fois par chaque arête (resp. chaque sommet) du graphe.\
    Un graphe est dit _eulérien_ (resp. _hamiltonien_) s'il admet un cycle eulérien (resp. hamiltonien).
  ]

  Les problèmes de décision associés ont des énoncés proches, mais des complexités très différentes :

  #colonnes-cours(
    empiler-presentation: false,
    column-gutter: 1em,
    align: left + top,
    [
      #ce-ceo(pause: false)
    ],
    [
      #ch-cho(pause: false)
    ],
  )

  #pause
  #exercice[Graphe eulérien][
    + Y a-t-il une implication entre graphe eulérien et graphe hamiltonien ?
    + Donner et démontrer une caractérisation simple des graphes eulériens et en déduire #CE $∈$ P.
    + Adapter cette caractérisation aux graphes orientés pour montrer #CEO $∈$ P.
  ][
    + Non, aucune des deux implications n'est vraie (même constat en orienté) :

      #align(center, grid(
        columns: (auto, auto),
        column-gutter: 2.2cm,
        schema(0.68cm, {
          import cetz.draw: content
          let r = 0.24
          let pts = ((0, 1.4), (1.6, 1.4), (1.6, 0), (0, 0))
          for (i, j) in ((0, 2), (1, 3)) {
            arc(pts.at(i), pts.at(j), r1: r, r2: r, stroke: 0.75pt + c-gris, fleche: false)
          }
          for (i, j) in ((0, 1), (1, 2), (2, 3), (3, 0)) {
            arc(pts.at(i), pts.at(j), r1: r, r2: r, stroke: 1.35pt + c-bleu, fleche: false)
          }
          for p in pts { sommet(p, [], r: r) }
          content((0.8, -0.75), text(size: 0.85em)[Hamiltonien, non eulérien \ (sommets de degré $3$, impair)])
        }),
        schema(0.68cm, {
          import cetz.draw: content
          let r = 0.24
          let c = (1.6, 0.7)
          let g1 = (0, 1.4)
          let g2 = (0, 0)
          let d1 = (3.2, 1.4)
          let d2 = (3.2, 0)
          for (a, b) in ((g1, c), (c, g2), (g2, g1), (d1, c), (c, d2), (d2, d1)) {
            arc(a, b, r1: r, r2: r, stroke: 1.15pt + c-vert, fleche: false)
          }
          for p in (g1, g2, d1, d2) { sommet(p, [], r: r) }
          sommet(c, $c$, r: r, taille: 0.75em, fill: rgb("#fee2e2"), stroke: 0.9pt + c-rouge, texte: c-rouge)
          content((1.6, -0.75), text(size: 0.85em)[Eulérien, non hamiltonien \ (tout cycle repasse par $c$)])
        }),
      ))
    + Un graphe non orienté $G = (S, A)$ est eulérien (avec le cycle vide si $A = ∅$) si et seulement si tout sommet est de degré pair et tous les sommets de degré non nul sont dans une même composante connexe.

      #double-implication[
        Dans un cycle eulérien $C$, chaque passage par $v ∈ S$ emprunte $2$ arêtes incidentes distinctes, donc $d(v)$ est pair. Tout sommet de degré non nul est extrémité d'au moins une arête de $C$, donc visité par $C$.
      ][
        Récurrence forte sur $m = |A|$ (cycle vide pour $m = 0$). Pour $m ≥ 1$, une promenade maximale sans répétition d'arête depuis un sommet $v_0$ de degré non nul ne peut s'arrêter qu'en $v_0$ par parité des degrés, formant un cycle $C$. Dans $G' = (S, A ∖ A_C)$, les degrés restent pairs et chaque composante $G_i$ contenant au moins une arête a $< m$ arêtes, donc admet un cycle eulérien $C_i$ par hypothèse de récurrence. Par connexité dans $G$, chaque $G_i$ partage un sommet $s_i$ avec $C$ : insérer chaque $C_i$ dans $C$ lors d'un passage par $s_i$ produit un cycle eulérien de $G$.

        #v(-0.1em)
        #align(center, schema(0.65cm, {
          import cetz.draw: content
          let r = 0.28
          let v0 = (-1.6, 0.7)
          let s1 = (0, 1.35)
          let s2 = (1.6, 0.7)
          let v3 = (0, 0.05)
          let a1 = (-0.8, 2.55)
          let a2 = (0.8, 2.55)
          let b1 = (3.0, 1.35)
          let b2 = (3.0, 0.05)

          for (p, q) in ((v0, s1), (s1, s2), (s2, v3), (v3, v0)) {
            arc(p, q, r1: r, r2: r, stroke: 1.25pt + c-bleu, fleche: false)
          }
          for (p, q) in ((s1, a1), (a1, a2), (a2, s1)) {
            arc(p, q, r1: r, r2: r, stroke: 1.15pt + c-vert, fleche: false)
          }
          for (p, q) in ((s2, b1), (b1, b2), (b2, s2)) {
            arc(p, q, r1: r, r2: r, stroke: 1.15pt + c-rouge, fleche: false)
          }
          sommet(v0, $v_0$, r: r, taille: 0.72em)
          sommet(v3, [], r: 0.22)
          sommet(a1, [], r: 0.22)
          sommet(a2, [], r: 0.22)
          sommet(b1, [], r: 0.22)
          sommet(b2, [], r: 0.22)
          sommet(s1, $s_1$, r: r, taille: 0.72em, fill: c-clause, stroke: 0.9pt + c-vert, texte: c-vert)
          sommet(s2, $s_2$, r: r, taille: 0.72em, fill: rgb("#fee2e2"), stroke: 0.9pt + c-rouge, texte: c-rouge)
          content((0, 0.7), text(size: 0.85em, fill: c-bleu)[$C$])
          content((0, 2.08), text(size: 0.85em, fill: c-vert)[$C_1$])
          content((2.48, 0.7), text(size: 0.85em, fill: c-rouge)[$C_2$])
        }))
      ]

      En listes d'adjacence, tester la parité des degrés puis effectuer un parcours depuis un sommet de degré non nul coûte $cal(O)(|S| + |A|)$, donc $CE ∈ "P"$.
    + Un graphe orienté $G = (S, A)$ est eulérien si et seulement si tout sommet $v ∈ S$ vérifie $d^+(v) = d^-(v)$ (degrés sortant et entrant égaux) et tous les sommets de degré non nul appartiennent à une même composante connexe du graphe non orienté sous-jacent (ou, de façon équivalente ici, à une même composante fortement connexe). La preuve s'adapte directement : à chaque passage par $v$, un cycle eulérien emprunte un arc entrant et un arc sortant, et dans la réciproque, la promenade orientée ne peut s'arrêter qu'en $v_0$ car en tout sommet $w ≠ v_0$ il reste au moins un arc sortant libre puisque $d^+(w) = d^-(w)$. On teste ces deux conditions (égalité des degrés puis parcours sur le graphe non orienté sous-jacent, ou composantes fortement connexes) en temps $cal(O)(|S| + |A|)$ en listes d'adjacence, d'où $CEO ∈ "P"$.
  ]
]

#slides-only[== Plan de la démonstration]

On veut montrer que les problèmes #CHO et #CH sont NP-complets par réduction depuis #SAT3 :

$ SAT3 quad ≤_p quad CHO quad ≤_p quad CH $
#v(-0.25cm)

#pause
#theoreme[
  Les problèmes #CHO et #CH appartiennent à NP.
]
#solution(cours: false)[
  Soit $G = (S, A)$ un graphe à $n = |S|$ sommets. On choisit pour certificat une suite $c = (u_1, …, u_n)$ de $n$ sommets. La taille de $c$ est $cal(O)(n log n)$, donc polynomiale en la taille de $G$. Le vérificateur teste en temps polynomial que $n ≥ 2$ (ou $n ≥ 3$ dans le cas non orienté), que les $n$ sommets de $c$ appartiennent à $S$ et sont deux à deux distincts, et que pour tout $1 ≤ k ≤ n$, l'arc $(u_k, u_(k + 1))$ (ou l'arête ${u_k, u_(k + 1)}$) appartient à $A$, avec la convention $u_(n + 1) = u_1$. Un tel certificat existe si et seulement si $G$ est hamiltonien.
]

= Réduction de $3$-SAT vers CHO

Soit $φ = C_1 ∧ ⋯ ∧ C_p ∈ 3$-SAT portant sur $n$ variables $V = {x_1, …, x_n}$. #pause\
Quitte à les retirer, on suppose qu'aucune clause ne contient simultanément une variable $x_i$ et sa négation $¬ x_i$. #pause\
On va construire un graphe orienté $G_φ$ qui est hamiltonien si et seulement si $φ$ est satisfiable.

== Encodage des valuations

#taille-presentation(19pt)[
  Pour chaque variable $x_i$, on construit un sous-graphe $H_i$ (un _gadget_), composé de :
  - un sommet d'entrée $s_i$ et un sommet de sortie $t_i$,
  - un chemin dans les deux sens reliant $g_i$ à $d_i$ :
  $ g_i ⇄ v_(i, 1) ⇄ f_(i, 1) ⇄ z_(i, 1) ⇄ v_(i, 2) ⇄ f_(i, 2) ⇄ ⋯ ⇄ z_(i, p - 1) ⇄ v_(i, p) ⇄ f_(i, p) ⇄ d_i, $
  - quatre arcs de branchement : $(s_i, g_i)$, $(s_i, d_i)$, $(g_i, t_i)$ et $(d_i, t_i)$.#pause

  Chaque clause $C_j$ dispose sur cette chaîne de sa propre paire $(v_(i, j), f_(i, j))$. Entre deux paires consécutives $(v_(i, j), f_(i, j))$ et $(v_(i, j + 1), f_(i, j + 1))$, on intercale un _sommet séparateur_ $z_(i, j)$ dont le rôle sera d'empêcher tout « saut » illégal d'une variable à une autre.
]

#slide()
#colonnes-cours(
  empiler-presentation: false,
  columns: (1.75fr, 1fr),
  column-gutter: 0.6cm,
  align: center + horizon,
  [
    #figure(
      schema(0.8cm, facteur: 1.8, {
        import cetz.draw: content
        let xs = (0, 1.35, 2.7, 4.05, 5.4, 6.75, 8.1)
        let pts = xs.map(x => (x, 0))
        let s = (4.05, 1.05)
        let t = (4.05, -1.05)
        let r = 0.35

        for k in range(pts.len() - 1) {
          bi-arc(
            pts.at(k),
            pts.at(k + 1),
            r: r,
            courbe: 0.21,
            haut: 0.8pt + c-bleu,
            bas: 0.8pt + c-rouge,
            m-haut: c-bleu,
            m-bas: c-rouge,
          )
        }
        arc(s, pts.first(), r1: r, r2: r, courbe: -0.5, stroke: 0.9pt + c-bleu, marque: c-bleu)
        arc(pts.last(), t, r1: r, r2: r, courbe: 0.5, stroke: 0.9pt + c-bleu, marque: c-bleu)
        arc(s, pts.last(), r1: r, r2: r, courbe: 0.5, stroke: 0.9pt + c-rouge, marque: c-rouge)
        arc(pts.first(), t, r1: r, r2: r, courbe: -0.5, stroke: 0.9pt + c-rouge, marque: c-rouge)

        let noms = ($g_i$, $v_(i,1)$, $f_(i,1)$, $z_(i,1)$, $v_(i,2)$, $f_(i,2)$, $d_i$)
        for (k, p) in pts.enumerate() {
          if k == 3 {
            sommet(p, noms.at(k), r: r, fill: c-sep, stroke: 0.9pt + c-sep-bord, texte: c-sep-bord)
          } else {
            sommet(p, noms.at(k), r: r)
          }
        }
        sommet(s, $s_i$, r: r)
        sommet(t, $t_i$, r: r)

        content((4.05, 1.85), text(size: 0.82em, [
          #text(fill: c-bleu)[$⟶$ gauche vers droite ($x_i = ⊤$)] #h(1.2em) #text(
            fill: c-rouge,
          )[$⟵$ droite vers gauche ($x_i = ⊥$)] \
        ]))
      }),
      caption: [Gadget $H_i$ associé à $x_i$ ($p = 2$ clauses).],
    ) <fig-gadget>
  ],
  [
    #uncover("2-")[#figure(
      schema(0.8cm, facteur: 1.55, {
        import cetz.draw: bezier, content
        let r = 0.27
        let ys = (2.45, 0.65, -2.05)
        let noms = ($H_1$, $H_2$, $H_n$)
        for (idx, cy) in ys.enumerate() {
          let s = (0, cy + 0.52)
          let t = (0, cy - 0.52)
          let g = (-0.95, cy)
          let d = (0.95, cy)
          arc(s, g, r1: r, r2: 0.16, stroke: 0.8pt + c-bleu, marque: c-bleu)
          arc(d, t, r1: 0.16, r2: r, stroke: 0.8pt + c-bleu, marque: c-bleu)
          arc(s, d, r1: r, r2: 0.16, stroke: 0.8pt + c-rouge, marque: c-rouge)
          arc(g, t, r1: 0.16, r2: r, stroke: 0.8pt + c-rouge, marque: c-rouge)
          arc(
            (-0.78, cy + 0.08),
            (0.78, cy + 0.08),
            r1: 0,
            r2: 0,
            stroke: (paint: c-bleu, thickness: 0.8pt, dash: "dashed"),
            marque: c-bleu,
          )
          arc(
            (0.78, cy - 0.08),
            (-0.78, cy - 0.08),
            r1: 0,
            r2: 0,
            stroke: (paint: c-rouge, thickness: 0.8pt, dash: "dashed"),
            marque: c-rouge,
          )
          let ind = if idx == 2 { $n$ } else { idx + 1 }
          sommet(s, $s_#ind$, r: r, taille: 0.75em)
          sommet(t, $t_#ind$, r: r, taille: 0.75em)
          sommet(g, [], r: 0.14, fill: white)
          sommet(d, [], r: 0.14, fill: white)
          content((1.3, cy), anchor: "west", text(size: 0.85em, noms.at(idx)))
        }
        // Liaisons descendantes t_1 -> s_2 -> ... -> s_n
        arc((0, 1.93), (0, 1.17), r1: r, r2: r, stroke: 0.75pt + black, marque: black)
        arc((0, 0.13), (0, -0.35), r1: r, r2: 0, stroke: 0.75pt + black, marque: black)
        content((0, -0.68), $⋮$)
        arc((0, -1.03), (0, -1.53), r1: 0, r2: r, stroke: 0.75pt + black, marque: black)
        // Arc de retour t_n -> s_1 par la gauche
        bezier((-0.27, -2.57), (-1.70, 0.2), (-1.70, -2.57), (-1.70, -1.2), stroke: 0.75pt + black)
        bezier((-1.70, 0.2), (-0.27, 2.97), (-1.70, 1.6), (-1.70, 2.97), stroke: 0.75pt + black, mark: (
          end: "stealth",
          fill: black,
          scale: 0.55,
        ))
      }),
      caption: [Assemblage des $n$ gadgets en $G_0$.],
    ) <fig-boucle>]
  ],
)

#article-only[
  Un cycle hamiltonien de $G_0$ doit passer par $H_i$ de gauche à droite (encodant $x_i = ⊤$) ou de droite à gauche (encodant $x_i = ⊥$). Le graphe $G_0$ possède ainsi exactement $2^n$ cycles hamiltoniens, en bijection avec les valuations de $V$.
]

#slides-only[
  #pause
  Chaque $H_i$ est traversé intégralement dans un seul sens ($g_i ⟶ ⋯ ⟶ d_i$ ou $d_i ⟶ ⋯ ⟶ g_i$) : $G_0$ possède exactement $2^n$ cycles hamiltoniens, en bijection avec les $2^n$ valuations de $V$.
]

== Encodage des clauses

#taille-presentation(18pt)[
  Pour obtenir $G_φ$ à partir de $G_0$, on ajoute un sommet $c_j$ par clause $C_j$ et, pour chaque variable $x_i$ :
  - si $x_i$ apparaît dans $C_j$, on ajoute les arcs $(v_(i, j), c_j)$ et $(c_j, f_(i, j))$,
  - si $¬ x_i$ apparaît dans $C_j$, on ajoute les arcs $(f_(i, j), c_j)$ et $(c_j, v_(i, j))$.
]

#figure(
  grid(
    columns: (1fr, 1fr),
    column-gutter: 1cm,
    align: center,
    schema(0.92cm, facteur: 1.7, {
      import cetz.draw: content
      let r = 0.34
      let a = (0, 0)
      let b = (2.1, 0)
      let c = (1.05, 1.3)
      bi-arc(a, b, r: r, courbe: 0.2, haut: 0.7pt + c-gris, bas: 0.7pt + c-gris, m-haut: c-gris, m-bas: c-gris)
      arc(a, c, r1: r, r2: r, stroke: 1.1pt + c-bleu, marque: c-bleu)
      arc(c, b, r1: r, r2: r, stroke: 1.1pt + c-bleu, marque: c-bleu)
      arc((-1.1, 0), a, r1: 0, r2: r, stroke: 0.8pt + c-bleu, marque: c-bleu)
      arc(b, (3.2, 0), r1: r, r2: 0, stroke: 0.8pt + c-bleu, marque: c-bleu)
      sommet(a, $v_(i,j)$, r: r)
      sommet(b, $f_(i,j)$, r: r)
      sommet(c, $c_j$, r: r, fill: c-clause, stroke: 0.9pt + c-vert, texte: c-vert)
      content((1.05, -0.72), text(size: 0.85em)[Si $x_i ∈ C_j$ : détour permis quand $x_i = ⊤$])
    }),
    schema(0.92cm, facteur: 1.7, {
      import cetz.draw: content
      let r = 0.34
      let a = (0, 0)
      let b = (2.1, 0)
      let c = (1.05, 1.3)
      bi-arc(a, b, r: r, courbe: 0.2, haut: 0.7pt + c-gris, bas: 0.7pt + c-gris, m-haut: c-gris, m-bas: c-gris)
      arc(b, c, r1: r, r2: r, stroke: 1.1pt + c-rouge, marque: c-rouge)
      arc(c, a, r1: r, r2: r, stroke: 1.1pt + c-rouge, marque: c-rouge)
      arc((3.2, 0), b, r1: 0, r2: r, stroke: 0.8pt + c-rouge, marque: c-rouge)
      arc(a, (-1.1, 0), r1: r, r2: 0, stroke: 0.8pt + c-rouge, marque: c-rouge)
      sommet(a, $v_(i,j)$, r: r)
      sommet(b, $f_(i,j)$, r: r)
      sommet(c, $c_j$, r: r, fill: c-clause, stroke: 0.9pt + c-vert, texte: c-vert)
      content((1.05, -0.72), text(size: 0.85em)[Si $¬ x_i ∈ C_j$ : détour permis quand $x_i = ⊥$])
    }),
  ),
  caption: none,
) <fig-clause>

== Exemple complet

#article-only[
  // Considérons la formule $φ = underbrace((x_1 ∨ x_2), C_1) ∧ underbrace((¬ x_1 ∨ ¬ x_2), C_2)$, satisfaite par la valuation $x_1 = ⊤$ et $x_2 = ⊥$. Le graphe $G_φ$ complet est dessiné ci-dessous : en trait épais figure le cycle hamiltonien correspondant, qui parcourt $H_1$ de gauche à droite en faisant le détour par $c_1$ (car $x_1 ∈ C_1$), puis $H_2$ de droite à gauche en faisant le détour par $c_2$ (car $¬ x_2 ∈ C_2$).

  #figure(
    dessin-exemple(montrer-cycle: true),
    caption: [Graphe $G_φ$ pour $φ = (x_1 ∨ x_2) ∧ (¬ x_1 ∨ ¬ x_2)$ et cycle hamiltonien associé à $x_1 = ⊤$, $x_2 = ⊥$.],
  ) <fig-exemple>
]

#slides-only[
  #taille-presentation(18pt)[
    Formule $φ = underbrace((x_1 ∨ x_2), C_1) ∧ underbrace((¬ x_1 ∨ ¬ x_2), C_2)$ #only(2)[et cycle hamiltonien associé à $x_1 = ⊤$, $x_2 = ⊥$]
  ]
  #v(0.2em)
  #only(1, dessin-exemple(montrer-cycle: false, facteur: 1.55))
  #only(2, dessin-exemple(montrer-cycle: true, facteur: 1.55))
]

== Correction et complexité de la réduction

Les sommets séparateurs $z_(i, j)$ servent à empêcher un cycle hamiltonien d'entrer dans un sommet de clause $c_j$ depuis un gadget $H_i$ et d'en ressortir vers un autre gadget $H_(i')$ (un chemin comme $v_(1, 1) ⟶ c_1 ⟶ f_(2, 1)$ sur le graphe précédent) :

#lemme[Impossibilité de sauter d'une variable à une autre][
  Un cycle hamiltonien de $G_φ$ qui entre dans un sommet $c_j$ depuis une paire $(v_(i, j), f_(i, j))$ de $H_i$ doit ressortir immédiatement de $c_j$ vers l'autre sommet de cette même paire.
] <lem-pas-de-saut>
#solution(cours: false)[
  Traitons le cas où $x_i ∈ C_j$ et où le cycle emprunte $(v_(i, j), c_j)$ (le cas $¬ x_i ∈ C_j$ avec $(f_(i, j), c_j)$ est symétrique). Supposons par l'absurde que le cycle sorte de $c_j$ vers un sommet $w ≠ f_(i, j)$. Posons $z_(i, 0) = g_i$ et $z_(i, p) = d_i$. Le cycle ne peut être entré dans $v_(i, j)$ que par l'un de ses deux voisins sur la chaîne :

  #dessin-blocage()

  - *Cas 1 : entrée depuis $z_(i, j - 1)$* ($z_(i, j - 1) ⟶ v_(i, j) ⟶ c_j$). Les sommets $v_(i, j)$ et $c_j$ sont déjà traversés. Or les seuls voisins de $f_(i, j)$ dans $G_φ$ sont $v_(i, j)$, $c_j$ et $z_(i, j)$. Il ne reste donc qu'un seul voisin disponible pour $f_(i, j)$, ce qui empêche le cycle de le traverser.
  - *Cas 2 : entrée depuis $f_(i, j)$* ($f_(i, j) ⟶ v_(i, j) ⟶ c_j$). Le sommet $v_(i, j)$ est déjà traversé.
    - Si $j ≥ 2$, le sommet séparateur $z_(i, j - 1)$ n'a pour voisins que $f_(i, j - 1)$ et $v_(i, j)$ : privé de $v_(i, j)$, il ne lui reste qu'un seul voisin disponible, ce qui est impossible.
    - Si $j = 1$, les seuls arcs entrants dans $g_i$ sont $(s_i, g_i)$ et $(v_(i, 1), g_i)$, et ses seuls arcs sortants sont $(g_i, t_i)$ et $(g_i, v_(i, 1))$. Comme $v_(i, 1)$ est déjà traversé, le cycle doit suivre $s_i ⟶ g_i ⟶ t_i$. Les sommets $s_i$ et $t_i$ sont alors occupés, si bien que $d_i$ n'a plus que $f_(i, p)$ comme voisin disponible, ce qui est encore impossible.
]

#slides-only[
  #pause
  #v(0.3em)
  #dessin-blocage(facteur: 1.35)
]

// #taille-presentation(18pt)[
//   #underline[Remarque] : sans les sommets séparateurs $z_(i, j)$, le cas 2 ne bloquerait plus localement : $v_(i, j)$ serait directement voisin de $f_(i, j - 1)$, qui pourrait malgré tout être traversé en entrant depuis $c_(j - 1)$ (si $x_i ∈ C_(j - 1)$) puis en poursuivant vers $v_(i, j - 1)$. L'ajout d'un séparateur de degré $2$ entre deux paires consécutives verrouille localement tout contournement.
// ]

#slide()
#theoreme[NP-complétude de CHO][
  Le problème #CHO est NP-complet.
] <thm-cho>
#slides-only[
  Taille de $G_φ$ :
  - $n(3p + 3) + p$ sommets et au plus $n(6p + 5) + 6p$ arcs, soit $cal(O)(n p)$.
  - La réduction $SAT3 ≤_p CHO$ s'effectue en temps polynomial.
]
#solution(cours: false)[
  On sait déjà que $CHO ∈ "NP"$. Chaque gadget $H_i$ compte $3p + 3$ sommets ($s_i$, $t_i$, $g_i$, $d_i$, $2p$ sommets de clauses et $p - 1$ séparateurs) et $6p + 4$ arcs ($6p$ arcs sur la chaîne bidirectionnelle et $4$ arcs de branchement). En comptant les $n$ liaisons $(t_i, s_(i + 1))$ (et $(t_n, s_1)$), les $p$ sommets $c_j$ et au plus $6p$ arcs vers les clauses, $G_φ$ possède $n(3p + 3) + p$ sommets et au plus $n(6p + 5) + 6p$ arcs : il se construit en temps polynomial $cal(O)(n p)$ en la taille de $φ$. Montrons l'équivalence :

  #double-implication[
    Supposons qu'une valuation $ν$ satisfasse $φ$. Pour chaque variable $x_i$, on choisit de parcourir $H_i$ de gauche à droite si $ν(x_i) = ⊤$, et de droite à gauche si $ν(x_i) = ⊥$. Pour chaque clause $C_j$, on sélectionne un de ses littéraux rendu vrai par $ν$, portant sur une variable $x_i$, et l'on remplace dans $H_i$ la traversée directe entre $v_(i, j)$ et $f_(i, j)$ par le détour via $c_j$ (qui est bien orienté dans le sens de parcours de $H_i$). En reliant les gadgets par les arcs $(t_i, s_(i + 1))$ et $(t_n, s_1)$, on obtient un cycle hamiltonien de $G_φ$.
  ][
    Réciproquement, soit $Γ$ un cycle hamiltonien de $G_φ$. Par le @lem-pas-de-saut, chaque sommet $c_j$ est visité par un détour local entre $v_(i, j)$ et $f_(i, j)$ au sein d'un même gadget $H_i$. En remplaçant chaque détour par l'arc direct correspondant entre $v_(i, j)$ et $f_(i, j)$, on obtient un cycle hamiltonien du graphe sans clauses $G_0$. Chaque gadget $H_i$ est donc parcouru intégralement de $s_i$ à $t_i$ dans un unique sens. On définit une valuation $ν$ en posant $ν(x_i) = ⊤$ si $H_i$ est parcouru de gauche à droite et $ν(x_i) = ⊥$ sinon. Pour chaque clause $C_j$, le détour par $c_j$ s'effectue dans le sens de parcours d'un gadget $H_i$, ce qui assure que le littéral correspondant de $C_j$ est vrai sous $ν$. La valuation $ν$ satisfait donc $φ$.
  ]

  On a ainsi $SAT3 ≤_p CHO$. Comme #SAT3 est NP-complet, le problème #CHO est NP-complet.
]

= Passage au cas non orienté

#taille-presentation(18pt)[
  Pour réduire $CHO$ à #CH, on remplace chaque sommet en un chemin de trois sommets dont le sommet central, de degré $2$, force une traversée en bloc.

  Soit $G = (S, A)$ un graphe orienté simple. On construit le graphe non orienté $G' = (S', A')$ défini par :
  - $S' = union.big_(u ∈ S) {u_"in", u_"mid", u_"out"}$ (chaque sommet $u$ est remplacé par un triplet),
  - $A' = union.big_(u ∈ S) {{u_"in", u_"mid"}, {u_"mid", u_"out"}} ∪ {{u_"out", v_"in"} mid(|) (u, v) ∈ A}$.
]

#article-only[
  #figure(
    dessin-non-oriente(montrer-cycle: true),
    caption: [Transformation d'un graphe orienté $G$ en un graphe non orienté $G'$ préservant le caractère hamiltonien.],
  ) <fig-non-oriente>
]

#slides-only[
  #slide()
  #only(1, dessin-non-oriente(montrer-cycle: false, facteur: 1.65))
  #only(2, dessin-non-oriente(montrer-cycle: true, facteur: 1.65))
]

#slide()
#theoreme[NP-complétude de CH][
  Le problème #CH est NP-complet.
] <thm-ch>
#slides-only[
  - $G'$ possède $3 |S|$ sommets et $2 |S| + |A|$ arêtes : construction linéaire $cal(O)(|S| + |A|)$.
  - Les sommets `mid` (degré $2$) imposent de traverser chaque triplet d'un bloc, et les liaisons `out`–`in` propagent un même sens à tout le cycle.
]
#solution(cours: false)[
  On sait déjà que $CH ∈ "NP"$. Le graphe $G'$ compte $3 |S|$ sommets et $2 |S| + |A|$ arêtes, et se construit en temps linéaire $cal(O)(|S| + |A|)$. Si $|S| ≤ 1$, ni $G$ ni $G'$ n'est hamiltonien. Pour $|S| ≥ 2$, montrons que $G$ est hamiltonien si et seulement si $G'$ l'est :

  #double-implication[
    Si $(u_1, …, u_n)$ est un cycle hamiltonien orienté de $G$ alors
    $
      (u_(1, "in"), u_(1, "mid"), u_(1, "out"), u_(2, "in"), u_(2, "mid"), u_(2, "out"), …, u_(n, "in"), u_(n, "mid"), u_(n, "out"))
    $
    est un cycle hamiltonien non orienté de $G'$ (de longueur $3n ≥ 6$).
  ][
    Réciproquement, soit $Γ'$ un cycle hamiltonien de $G'$. Pour tout sommet $u ∈ S$, le sommet $u_"mid"$ est de degré $2$ dans $G'$, avec pour seuls voisins $u_"in"$ et $u_"out"$. Le cycle $Γ'$ doit donc traverser chaque triplet d'un seul bloc, soit dans le sens `in – mid – out`, soit dans le sens `out – mid – in`. Comme les arêtes reliant deux triplets distincts connectent exclusivement un sommet `out` à un sommet `in`, le sens de traversée d'un triplet impose le même sens au triplet suivant, et de proche en proche à tout le cycle. En parcourant le cycle non orienté $Γ'$ dans le sens où les triplets sont lus `in – mid – out`, chaque arête de liaison ${u_"out", v_"in"}$ correspond à un arc $(u, v) ∈ A$ : la suite des sommets $u$ ainsi rencontrés forme un cycle hamiltonien orienté de $G$.
  ]

  On a donc $CHO ≤_p CH$. Par le @thm-cho, le problème #CH est NP-complet.
]

= Applications classiques

La NP-complétude de #CH entraîne celle du _problème du voyageur de commerce_ (_PVC_, ou _TSP_) et celle du _chemin hamiltonien_.

#taille-presentation(17pt)[
  #colonnes-cours(
    empiler-presentation: false,
    column-gutter: 1em,
    align: left + top,
    [
      #pvc(pause: false) <pb-pvc>
    ],
    [
      #chh(pause: false) <pb-chh>
    ],
  )
]

#pause
#corollaire[
  Les problèmes @pb-pvc et @pb-chh sont NP-complets.
]
#solution(cours: false)[
  L'appartenance à NP est immédiate pour les deux problèmes : un cycle (resp. un chemin) hamiltonien sert de certificat polynomial, vérifiable en temps polynomial (y compris la somme des poids pour @pb-pvc).

  - *Réduction $CH ≤_p #[@pb-pvc]$* : à $G = (S, A)$, on associe le graphe complet $G'$ sur $S$ muni des poids $w(e) = 1$ si $e ∈ A$ et $w(e) = 2$ si $e ∉ A$, avec le seuil $k = |S|$ (construction en $cal(O)(|S|^2)$). Un cycle hamiltonien de $G'$ comporte $|S|$ arêtes de poids au moins $1$ : son poids total vaut au plus $|S|$ si et seulement si toutes ses arêtes sont de poids $1$, donc s'il s'agit d'un cycle hamiltonien de $G$. (Les poids $1$ et $2$ vérifient même l'inégalité triangulaire : @pb-pvc reste NP-complet dans le cas métrique.)
  - *Réduction $SAT3 ≤_p #[@pb-chh]$* : on reprend le graphe $G_φ$ de la preuve du @thm-cho en supprimant l'arc de retour $(t_n, s_1)$, puis on applique la transformation vers le cas non orienté (@thm-ch), ce qui revient à retirer l'arête $e = {t_(n, "out"), s_(1, "in")}$ de $G'_φ$. Dans $G'_φ$, les sommets $s_(1, "in")$ et $t_(n, "out")$ sont de degré $2$, donc tout cycle hamiltonien de $G'_φ$ emprunte $e$ et fournit en la retirant un chemin hamiltonien de $G'_φ ∖ {e}$. Réciproquement, dans $G'_φ ∖ {e}$, ces deux sommets sont de degré $1$ : ils sont nécessairement les extrémités de tout chemin hamiltonien, que l'arête $e$ referme en un cycle hamiltonien de $G'_φ$.

  #align(center, schema(0.74cm, {
    import cetz.draw: content
    let r = 0.28
    let pts(dx) = ((dx, 0.95), (dx + 1.8, 0.95), (dx + 1.8, -0.65), (dx, -0.65))
    let g = pts(0)
    let k = pts(4.5)

    for (i, j) in ((0, 1), (1, 2), (2, 3), (3, 0), (0, 2)) {
      arc(
        g.at(i),
        g.at(j),
        r1: r,
        r2: r,
        stroke: if (i, j) == (0, 2) { 0.7pt + c-gris } else { 1.25pt + c-bleu },
        fleche: false,
      )
    }
    for (i, n) in ($a$, $b$, $c$, $d$).enumerate() { sommet(g.at(i), n, r: r, taille: 0.75em) }
    content((0.9, -1.25), text(size: 0.80em)[$G$])

    arc((2.45, 0.15), (3.85, 0.15), r1: 0, r2: 0, stroke: 0.9pt + black, marque: black)

    for (i, j) in ((0, 1), (1, 2), (2, 3), (3, 0), (0, 2)) {
      arc(
        k.at(i),
        k.at(j),
        r1: r,
        r2: r,
        stroke: if (i, j) == (0, 2) { 0.7pt + c-gris } else { 1.25pt + c-bleu },
        fleche: false,
      )
    }
    arc(k.at(1), k.at(3), r1: r, r2: r, stroke: (paint: c-rouge, thickness: 0.8pt, dash: "dashed"), fleche: false)
    content((5.4, 1.22), text(size: 0.70em, fill: c-bleu)[$1$])
    content((6.56, 0.15), text(size: 0.70em, fill: c-bleu)[$1$])
    content((5.4, -0.92), text(size: 0.70em, fill: c-bleu)[$1$])
    content((4.24, 0.15), text(size: 0.70em, fill: c-bleu)[$1$])
    content((4.90, 0.58), box(fill: white, inset: 1pt, text(size: 0.70em, fill: c-gris)[$1$]))
    content((5.90, 0.58), box(fill: white, inset: 1pt, text(size: 0.70em, fill: c-rouge)[$2$]))
    for (i, n) in ($a$, $b$, $c$, $d$).enumerate() { sommet(k.at(i), n, r: r, taille: 0.75em) }
    content((5.4, -1.25), text(size: 0.80em)[$G'$ ($k = 4$, #PVC)])
  }))
]

#slide()
#taille-presentation(18pt)[
  #underline[Remarque] : la partie I du #link("https://www.concours-centrale-supelec.fr/sites/default/files/documents/I012.pdf")[sujet Centrale-Supélec MPI 2023] propose une autre réduction de #SAT3 vers #CH et @pb-pvc.
]

= Condition suffisante : théorème de Dirac

#taille-presentation(16.5pt)[
  #exercice[Théorème de Dirac][
    Soit $G = (S, A)$ un graphe non orienté simple à $n ≥ 3$ sommets tel que $d(v) ≥ n / 2$ pour tout $v ∈ S$.
    + Montrer que $G$ est connexe.
    + Soit $P = (v_1, …, v_k)$ un chemin élémentaire (ne passant par le même sommet deux fois) de longueur maximum dans $G$. Montrer que $G$ possède un cycle élémentaire $C$ passant par les mêmes sommets $v_1, …, v_k$.
    + En déduire que $G$ est hamiltonien, et expliquer comment construire un cycle hamiltonien en temps polynomial.
    + Montrer que la borne $n / 2$ est optimale : pour tout $n ≥ 3$, construire un graphe non hamiltonien de degré minimal $floor((n - 1) / 2)$.
  ][
    + Si $G$ n'était pas connexe, sa plus petite composante connexe compterait au plus $floor(n / 2)$ sommets, donc chacun de ses sommets serait de degré au plus $floor(n / 2) - 1 < n / 2$, contradiction.

    + Par maximalité de $P$, aucun voisin de $v_1$ ou de $v_k$ n'est hors de ${v_1, …, v_k}$ (sinon on prolongerait $P$). En particulier, $k ≥ d(v_1) + 1 ≥ 3$. Si ${v_1, v_k} ∈ A$, on referme directement $P$ en un cycle. Sinon, posons $I = {i ∈ ⟦1, k - 1⟧ mid(|) {v_1, v_(i + 1)} ∈ A}$ et $J = {i ∈ ⟦1, k - 1⟧ mid(|) {v_i, v_k} ∈ A}$. Comme tous les voisins de $v_1$ et $v_k$ sont dans $P$, on a $|I| = d(v_1) ≥ n / 2$ et $|J| = d(v_k) ≥ n / 2$, donc $|I| + |J| ≥ n ≥ k > k - 1$. Comme $I ∪ J ⊆ ⟦1, k - 1⟧$, le principe des tiroirs donne $i ∈ I ∩ J$, d'où le cycle élémentaire $C = (v_1, …, v_i, v_k, v_(k - 1), …, v_(i + 1), v_1)$ :

      #v(-0.2em)
      #align(center, schema(0.58cm, {
        import cetz.draw: content
        let r = 0.40
        let pts = ((0, 0.72), (1.9, 0.72), (3.8, 0.72), (3.8, -0.66), (1.9, -0.66), (0, -0.66))
        let noms = ($v_1$, $v_2$, $v_i$, $v_(i+1)$, $v_(k-1)$, $v_k$)
        // Chemin P à gauche
        arc(pts.at(0), pts.at(1), r1: r, r2: r, stroke: 0.8pt + black, fleche: false)
        arc(pts.at(1), pts.at(2), r1: r, r2: r, stroke: (paint: black, thickness: 0.8pt, dash: "dotted"), fleche: false)
        arc(pts.at(2), pts.at(3), r1: r, r2: r, stroke: 0.8pt + luma(55%), fleche: false)
        arc(pts.at(3), pts.at(4), r1: r, r2: r, stroke: (paint: black, thickness: 0.8pt, dash: "dotted"), fleche: false)
        arc(pts.at(4), pts.at(5), r1: r, r2: r, stroke: 0.8pt + black, fleche: false)
        arc(pts.at(0), pts.at(3), r1: r, r2: r, stroke: 1.2pt + c-vert, fleche: false)
        arc(pts.at(2), pts.at(5), r1: r, r2: r, stroke: 1.2pt + c-vert, fleche: false)
        for (idx, p) in pts.enumerate() { sommet(p, noms.at(idx), r: r, taille: 0.62em) }

        arc((4.65, 0.03), (5.75, 0.03), r1: 0, r2: 0, stroke: 0.9pt + black, marque: black)

        // Cycle C à droite
        let dx = 6.6
        let pts2 = pts.map(p => (p.at(0) + dx, p.at(1)))
        let noms2 = ($v_1$, $v_2$, $v_i$, $v_k$, $v_(k-1)$, $v_(i+1)$)
        arc(pts2.at(0), pts2.at(1), r1: r, r2: r, stroke: 0.8pt + black, fleche: false)
        arc(
          pts2.at(1),
          pts2.at(2),
          r1: r,
          r2: r,
          stroke: (paint: black, thickness: 0.8pt, dash: "dotted"),
          fleche: false,
        )
        arc(pts2.at(2), pts2.at(3), r1: r, r2: r, stroke: 1.3pt + c-vert, fleche: false)
        arc(
          pts2.at(3),
          pts2.at(4),
          r1: r,
          r2: r,
          stroke: (paint: black, thickness: 0.8pt, dash: "dotted"),
          fleche: false,
        )
        arc(pts2.at(4), pts2.at(5), r1: r, r2: r, stroke: 0.8pt + black, fleche: false)
        arc(pts2.at(5), pts2.at(0), r1: r, r2: r, stroke: 1.3pt + c-vert, fleche: false)
        for (idx, p) in pts2.enumerate() { sommet(p, noms2.at(idx), r: r, taille: 0.62em) }
      }))
      #v(-0.2em)

    + Si $k < n$, la connexité de $G$ fournit une arête ${u, v_j}$ reliant un sommet $u ∉ C$ à un sommet $v_j$ du cycle $C$. En partant de $u$ puis en parcourant $C$ depuis $v_j$, on obtient un chemin élémentaire à $k + 1$ sommets, contredisant la maximalité de $P$. Ainsi $k = n$ et $C$ est hamiltonien.

      Pour le construire en $cal(O)(n^2)$ : on part d'un sommet et l'on prolonge un chemin élémentaire $P$ tant qu'une extrémité a un voisin extérieur. Quand plus aucun prolongement n'est possible, on referme $P$ en un cycle $C$ comme en Q2 (en $cal(O)(n)$) ; si $k < n$, on trouve une arête reliant un sommet extérieur à $C$, on ouvre $C$ en un chemin à $k + 1$ sommets et l'on recommence (au plus $n$ étapes).

    + Pour $n ≥ 3$, posons $k = floor((n - 1) / 2)$ et considérons le graphe biparti complet $K_(k, n - k)$. Comme $k < n - k$ et que tout cycle d'un graphe biparti alterne entre les deux classes, $K_(k, n - k)$ n'est pas hamiltonien, bien que chaque sommet soit de degré $k$ ou $n - k > k$, donc au moins $floor((n - 1) / 2)$.
  ]
]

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
    [Un décideur termine toujours et accepte exactement $Π^+$, c'est donc un semi-décideur.],
    [#pb("ARRET") : semi-décidable par simulation, indécidable par argument diagonal.],
  ),
  (
    [Semi-décidable $⊂$ Langage],
    [Tout problème semi-décidable $Π$ correspond au langage ${⟨x⟩ mid(|) x ∈ Π^+} ⊂ Σ^*$.],
    [$overline(pb("ARRET"))$ : non semi-décidable (sinon #pb("ARRET") serait décidable). Aussi par cardinalité : ensemble dénombrable de programmes contre $cal(P)(Σ^*)$ non dénombrable.],
  ),
)

#slide()
= Hiérarchie des classes de langages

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


#slides-only[
  == Graphe des réductions NP-complètes
  #v(0.1em)
  #align(center, dessin-reductions(unite: 0.81cm))
]

#article-only[
  #page(flipped: true, margin: 8mm)[
    #set block(above: 0pt, below: 0pt)
    #stack(
      dir: ttb,
      spacing: 0.5em,
      align(center, text(size: 1.15em, weight: "bold")[Graphe des réductions de problèmes de décision NP-complets]),
      line(length: 100%, stroke: 0.5pt + black),
    )
    #v(1fr)
    #align(center, dessin-reductions(unite: 1.01cm))
    #v(1fr)
  ]
]
