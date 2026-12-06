#import "/load.typ": exercice, question

#let ex = exercice(
  meta: (
    titre: "Théorème de compacité",
    chapitres: ("logique",),
    competences: ("syntaxe-formule", "valuations-modeles"),
    difficulte: 3,
    niveaux: ("MPI",),
    duree: (0, 50),
  ),
)[
  On souhaite démontrer le _théorème de compacité_ suivant : un ensemble $Γ$ fini ou dénombrable de formules propositionnelles est satisfiable si et seulement si chacune de ses parties finies est satisfiable.

  Le sens direct et le cas où $Γ$ est fini étant immédiats, on suppose que $Γ$ est infini dénombrable et que chacune de ses parties finies est satisfiable. On note $V$ l'ensemble des variables intervenant dans les formules de $Γ$.

  #question[
    Montrer que $V$ est fini ou dénombrable. Prouver le résultat souhaité lorsque $V$ est fini.
  ][
    Chaque formule $A$ ne contient qu'un ensemble fini $V_A$ de variables. Comme $V = union.big_(A ∈ Γ) V_A$, l'ensemble $V$ est une réunion dénombrable d'ensembles finis, donc il est fini ou dénombrable.

    Supposons $V$ fini et raisonnons par l'absurde. Si aucune valuation ne satisfait $Γ$, on peut choisir, pour chacune des $2^(abs(V))$ valuations $v$ sur $V$, une formule $A_v ∈ Γ$ que $v$ ne satisfait pas. L'ensemble $Δ = {A_v mid(|) v ∈ {0, 1}^V}$ est une partie finie de $Γ$ qu'aucune valuation ne satisfait, ce qui contredit l'hypothèse. Ainsi $Γ$ est satisfiable.
  ]

  On suppose désormais $V$ infini dénombrable et on l'énumère sans répétition $V = {x_0, x_1, …}$. On construit une suite $(ε_n)_(n ∈ ℕ)$ de valeurs dans ${0, 1}$ en maintenant la propriété $P(n)$ suivante :

  #block(inset: (left: 1em))[
    Pour toute partie finie $Δ ⊆ Γ$, il existe une valuation $v$ qui satisfait $Δ$ et telle que $v(x_i) = ε_i$ pour tout $i ∈ {0, …, n}$.
  ]

  #question[
    S'il existe, pour toute partie finie $Δ ⊆ Γ$, une valuation $v$ satisfaisant $Δ$ et vérifiant $v(x_0) = 0$, on pose $ε_0 = 0$. Sinon, on pose $ε_0 = 1$. Montrer $P(0)$.
  ][
    Si $ε_0 = 0$, la propriété est vraie par définition.

    Sinon, il existe une partie finie $Δ_0 ⊆ Γ$ qu'aucune valuation avec $v(x_0) = 0$ ne satisfait. Fixons une partie finie $Δ ⊆ Γ$. Comme $Δ ∪ Δ_0$ est une partie finie de $Γ$, elle est satisfiable par une valuation $v$. Cette valuation satisfait $Δ_0$, donc vérifie nécessairement $v(x_0) = 1 = ε_0$. Elle satisfait aussi $Δ$. Ainsi $P(0)$ est vraie.
  ]

  #question[
    Supposons $ε_0, …, ε_n$ construits et $P(n)$ vraie. Construire $ε_(n + 1)$ de façon à obtenir $P(n + 1)$, puis justifier ce choix.
  ][
    On pose $ε_(n + 1) = 0$ si, pour toute partie finie $Δ ⊆ Γ$, il existe une valuation $v$ satisfaisant $Δ$ et vérifiant $v(x_i) = ε_i$ pour $0 ≤ i ≤ n$ ainsi que $v(x_(n + 1)) = 0$. Dans ce cas, $P(n + 1)$ est vraie par définition.

    Sinon, on pose $ε_(n + 1) = 1$. Il existe alors une partie finie $Δ_0 ⊆ Γ$ telle que toute valuation qui satisfait $Δ_0$ et vérifie $v(x_i) = ε_i$ pour $0 ≤ i ≤ n$ vérifie aussi $v(x_(n + 1)) = 1$.

    Fixons une partie finie $Δ ⊆ Γ$. Par $P(n)$ appliquée à la partie finie $Δ ∪ Δ_0$, il existe une valuation $v$ qui satisfait cet ensemble et vérifie $v(x_i) = ε_i$ pour $0 ≤ i ≤ n$. Comme elle satisfait $Δ_0$, on a $v(x_(n + 1)) = 1 = ε_(n + 1)$. Elle satisfait aussi $Δ$, ce qui établit $P(n + 1)$.

    La construction est donc possible à chaque étape, et $P(n)$ est vraie pour tout $n ∈ ℕ$ par récurrence.
  ]

  #question[
    Montrer que la valuation $v_Γ : x_n ⟼ ε_n$ satisfait $Γ$. Conclure.
  ][
    Fixons $A ∈ Γ$. La formule $A$ ne contient qu'un nombre fini de variables : il existe donc $k ∈ ℕ$ tel que toutes ses variables appartiennent à ${x_0, …, x_k}$.

    Par $P(k)$ appliquée à ${A}$, il existe une valuation $v$ qui satisfait $A$ et vérifie $v(x_i) = ε_i$ pour $0 ≤ i ≤ k$. Les valuations $v$ et $v_Γ$ coïncident sur toutes les variables de $A$, donc $v_Γ$ satisfait $A$.

    Comme $A$ est quelconque, $v_Γ$ satisfait $Γ$ (on peut la prolonger arbitrairement aux éventuelles variables absentes de $Γ$). Cela traite le cas où $V$ est infini dénombrable et, avec la première question, achève la démonstration du théorème de compacité.
  ]

  #question[
    _Application à la complétude._ En déduire que, même lorsque l'ensemble de variables $V$ est infini dénombrable, si $Γ ⊨ A$ alors il existe une partie finie $Γ_0 ⊆ Γ$ telle que $Γ_0 ⊨ A$, et donc $Γ scripts(⊢)_c A$ d'après l'exercice précédent.
  ][
    Si $Γ ⊨ A$, aucune valuation ne satisfait à la fois toutes les formules de $Γ$ et $¬ A$, donc $Γ ∪ {¬ A}$ est insatisfiable. Comme $V$ est dénombrable, l'ensemble des formules sur $V$ est dénombrable, donc $Γ ∪ {¬ A}$ est fini ou dénombrable. Par contraposée du théorème de compacité, il existe une partie finie $Δ ⊆ Γ ∪ {¬ A}$ insatisfiable. En posant $Γ_0 = Δ ∖ {¬ A}$, la partie $Γ_0 ⊆ Γ$ est finie et $Γ_0 ∪ {¬ A}$ contient $Δ$, donc est insatisfiable, c'est-à-dire $Γ_0 ⊨ A$.

    Les formules de $Γ_0 ∪ {A}$ ne font intervenir qu'un nombre fini de variables : le théorème de complétude de l'exercice précédent donne $Γ_0 scripts(⊢)_c A$, puis l'affaiblissement conclut $Γ scripts(⊢)_c A$.
  ]

  #question[
    _Application à la $k$-coloration (théorème de De Bruijn–Erdős)._ Soient $k ≥ 1$ et $G = (S, A)$ un graphe non orienté dont l'ensemble des sommets $S$ est fini ou dénombrable. On rappelle que $G$ est _$k$-coloriable_ s'il existe une application $f : S ⟶ {1, …, k}$ telle que $f(s) ≠ f(t)$ pour toute arête ${s, t} ∈ A$. Montrer que si tout sous-graphe fini de $G$ est $k$-coloriable alors $G$ est $k$-coloriable.
  ][
    On introduit, pour chaque sommet $s ∈ S$ et chaque couleur $c ∈ {1, …, k}$, une variable propositionnelle $x_(s, c)$ signifiant « le sommet $s$ reçoit la couleur $c$ », et on considère l'ensemble $Γ$ constitué des formules suivantes :
    - pour tout $s ∈ S$, la formule $or.big_(c = 1)^k x_(s, c)$ (chaque sommet a au moins une couleur),
    - pour tout $s ∈ S$ et tous $1 ≤ c < c' ≤ k$, la formule $¬ (x_(s, c) ∧ x_(s, c'))$ (chaque sommet a au plus une couleur),
    - pour toute arête ${s, t} ∈ A$ et tout $c ∈ {1, …, k}$, la formule $¬ (x_(s, c) ∧ x_(t, c))$ (deux sommets adjacents ont des couleurs distinctes).

    Comme $S$ est fini ou dénombrable, $S × S$ et donc $A$ le sont aussi, de sorte que $Γ$ est fini ou dénombrable.

    Montrons que toute partie finie $Δ ⊆ Γ$ est satisfiable. Les formules de $Δ$ ne font intervenir qu'un ensemble fini $S_Δ ⊆ S$ de sommets. Le sous-graphe fini $G_Δ = (S_Δ, A_Δ)$ induit par $S_Δ$, où $A_Δ = {{s, t} ∈ A mid(|) s ∈ S_Δ "et" t ∈ S_Δ}$, admet donc par hypothèse une $k$-coloration $f : S_Δ ⟶ {1, …, k}$. La valuation $v$ définie par
    $ v(x_(s, c)) = cases(1 & "si" s ∈ S_Δ "et" f(s) = c, 0 & "sinon") $
    satisfait toutes les formules de $Δ$ :
    - si $or.big_(c = 1)^k x_(s, c) ∈ Δ$ alors $s ∈ S_Δ$ et $v(x_(s, f(s))) = 1$,
    - si $¬ (x_(s, c) ∧ x_(s, c')) ∈ Δ$ avec $c < c'$ alors $s ∈ S_Δ$ et $f(s)$ ne peut être égal à la fois à $c$ et à $c'$,
    - si $¬ (x_(s, c) ∧ x_(t, c)) ∈ Δ$ avec ${s, t} ∈ A$ alors $s, t ∈ S_Δ$, donc ${s, t} ∈ A_Δ$ et $f(s) ≠ f(t)$, de sorte que $v(x_(s, c))$ et $v(x_(t, c))$ ne valent pas tous les deux $1$.

    D'après le théorème de compacité, $Γ$ est satisfiable par une valuation $v$. Pour tout sommet $s ∈ S$, les deux premières familles de formules assurent l'existence d'une unique couleur $c ∈ {1, …, k}$ telle que $v(x_(s, c)) = 1$. On pose $f(s) = c$. Pour toute arête ${s, t} ∈ A$, on ne peut avoir $f(s) = f(t) = c$ car $v$ satisfait $¬ (x_(s, c) ∧ x_(t, c))$. Ainsi $f$ est une $k$-coloration de $G$.
  ]
]
