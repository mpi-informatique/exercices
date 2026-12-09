#import "/load.typ": double-implication, exercice, logique, question, theoremes
#import logique: arbre, rappel-regles
#import theoremes: probleme
#import "@preview/curryst:0.6.0": prooftree, rule

#let ex = exercice(
  meta: (
    titre: "Réductions d'automates à PREUVE",
    chapitres: ("decidabilite-et-classes-de-complexite", "deduction-naturelle", "automates-finis"),
    competences: ("derivation-sequent", "correction-deduction", "probleme-decision-decidabilite", "valuations-modeles"),
    difficulte: 3,
    niveaux: ("MPI",),
    duree: (0, 35),
  ),
)[
  On considère les deux problèmes de décision suivants :
  #grid(
    columns: (1fr, 1fr),
    column-gutter: 1em,
    align: top,
    [
      #probleme[NON-VIDE][
        - Instance : un automate fini $A = (Σ, Q, I, F, δ)$.
        - Question : $cal(L)(A) ≠ ∅$ ?
      ] <pb-non-vide>
    ],
    [
      #probleme[PREUVE][
        - Instance : un ensemble fini $Γ$ de formules propositionnelles et une formule propositionnelle $φ$.
        - Question : le séquent $Γ ⊢ φ$ est-il prouvable en déduction naturelle propositionnelle ?
      ] <pb-preuve>
    ],
  )

  #rappel-regles(classique: true)

  #question(label: <q-reduc-non-vide>)[
    Montrer que $#[@pb-non-vide] ≤_m #[@pb-preuve]$.
  ][
    Soit $A = (Σ, Q, I, F, δ)$ un automate fini (non nécessairement déterministe). On introduit l'ensemble fini de variables propositionnelles
    $ V = {x_q mid(|) q ∈ Q} ∪ {x}, $
    où $x_q$ représente le fait que l'état $q$ est accessible depuis $I$, et $x$ le fait que $cal(L)(A) ≠ ∅$.

    On construit l'ensemble fini $Γ$ de formules sur $V$ formé :
    - des _axiomes initiaux_ : $x_q$ pour chaque $q ∈ I$
    - des _axiomes de transition_ : $x_q → x_(q')$ pour chaque $q ∈ Q$, chaque $a ∈ Σ$ et chaque $q' ∈ δ(q, a)$
    - des _axiomes d'acceptation_ : $x_q → x$ pour chaque $q ∈ F$

    On pose $ρ(A) = (Γ, x)$. Comme $Q$, $I$, $F$ et $Σ$ sont finis, $Γ$ contient au plus $|I| + |Q|^2 + |F|$ formules (en évitant les doublons sur $a$), construites par un nombre fini de parcours de $A$ (en temps polynomial en la taille de $A$). La fonction $ρ$ est donc calculable.

    Montrons que $cal(L)(A) ≠ ∅$ si et seulement si $Γ ⊢ x$ est prouvable :
    #double-implication[
      Supposons $cal(L)(A) ≠ ∅$. Il existe un mot $m = a_1 … a_k ∈ cal(L)(A)$ ($k ≥ 0$) et une suite d'états $q_0, q_1, …, q_k ∈ Q$ tels que $q_0 ∈ I$, $q_k ∈ F$ et $q_(i + 1) ∈ δ(q_i, a_(i + 1))$ pour tout $i ∈ ⟦0, k - 1⟧$.

      Montrons par récurrence sur $i ∈ ⟦0, k⟧$ la propriété $cal(P)(i)$ : « le séquent $Γ ⊢ x_(q_i)$ est prouvable ».
      - *Initialisation ($i = 0$).* Comme $q_0 ∈ I$, on a $x_(q_0) ∈ Γ$ et la règle `ax` prouve $Γ ⊢ x_(q_0)$.
      - *Hérédité.* Soit $i ∈ ⟦0, k - 1⟧$ tel que $cal(P)(i)$ soit vraie. Comme $q_(i + 1) ∈ δ(q_i, a_(i + 1))$, l'axiome $x_(q_i) → x_(q_(i + 1))$ appartient à $Γ$. La règle $scripts(→)_e$ donne alors une preuve de $Γ ⊢ x_(q_(i + 1))$ :
        #arbre[#prooftree(rule(
          name: [$scripts(→)_e$],
          rule(name: [ax], [$Γ ⊢ x_(q_i) → x_(q_(i + 1))$]),
          rule(name: [HR], [$Γ ⊢ x_(q_i)$]),
          [$Γ ⊢ x_(q_(i + 1))$],
        ))]

      Par récurrence, $Γ ⊢ x_(q_k)$ est prouvable. Comme $q_k ∈ F$, on a $(x_(q_k) → x) ∈ Γ$, et une dernière application de $scripts(→)_e$ avec `ax` prouve $Γ ⊢ x$.
    ][
      Supposons que $Γ ⊢ x$ soit prouvable. Définissons la valuation $v : V ⟶ {0, 1}$ par :
      - pour tout $q ∈ Q$, $v(x_q) = 1$ si et seulement s'il existe un chemin de $I$ à $q$ dans $A$
      - $v(x) = 1$ si et seulement si $cal(L)(A) ≠ ∅$

      Vérifions que $v$ est un modèle de $Γ$ ($v ⊨ Γ$) :
      - *Axiomes initiaux.* Pour tout $q ∈ I$, le chemin vide mène de $q$ à $q$, donc $v(x_q) = 1$.
      - *Axiomes de transition.* Soient $q ∈ Q$, $a ∈ Σ$ et $q' ∈ δ(q, a)$. Si $v(x_q) = 1$ alors il existe un chemin de $I$ à $q$. En le prolongeant par la transition de $q$ vers $q'$ étiquetée par $a$, on obtient un chemin de $I$ à $q'$, donc $v(x_(q')) = 1$. Ainsi $v(x_q → x_(q')) = 1$.
      - *Axiomes d'acceptation.* Soit $q ∈ F$. Si $v(x_q) = 1$ alors l'étiquette d'un chemin de $I$ à $q ∈ F$ appartient à $cal(L)(A)$, donc $cal(L)(A) ≠ ∅$ et $v(x) = 1$. Ainsi $v(x_q → x) = 1$.

      Comme $Γ ⊢ x$ est prouvable et $v ⊨ Γ$, le théorème de correction de la déduction naturelle propositionnelle entraîne $v ⊨ x$, c'est-à-dire $v(x) = 1$, d'où $cal(L)(A) ≠ ∅$.
    ]

    _Remarque._ Comme @pb-non-vide est décidable et @pb-preuve est non trivial ($∅ ⊢ ⊤$ est prouvable et $∅ ⊢ ⊥$ ne l'est pas), la fonction $A ⟼ (∅, ⊤)$ si $cal(L)(A) ≠ ∅$ et $(∅, ⊥)$ sinon réalise déjà formellement $#[@pb-non-vide] ≤_m #[@pb-preuve]$ (de même que tout problème décidable se réduit à tout problème non trivial). L'encodage direct ci-dessus présente l'intérêt de traduire la structure de l'automate en formules logiques sans décider @pb-non-vide au préalable.
  ]

  #question[
    La réduction $#[@pb-non-vide] ≤_m #[@pb-preuve]$ permet-elle de conclure que @pb-preuve est décidable ? Indécidable ?
  ][
    Non dans les deux cas. Par le théorème de transfert de la décidabilité, $#[@pb-non-vide] ≤_m #[@pb-preuve]$ permet seulement de déduire la décidabilité de @pb-non-vide à partir de celle de @pb-preuve, ou l'indécidabilité de @pb-preuve à partir de celle de @pb-non-vide. Or @pb-non-vide est décidable (par un parcours depuis $I$ dans le graphe sous-jacent de $A$ pour tester si un état de $F$ est accessible) : la réduction ne dit donc rien sur la décidabilité de @pb-preuve.
  ]

  #question[
    On définit le problème suivant :
    #probleme[ACCEPTE][
      - Instance : un automate fini $A = (Σ, Q, I, F, δ)$ et un mot $m ∈ Σ^*$.
      - Question : $m ∈ cal(L)(A)$ ?
    ] <pb-automate>
    Montrer que $#[@pb-automate] ≤_m #[@pb-preuve]$.
  ][
    // Soit $(A, m)$ une instance de @pb-automate, où $A = (Σ, Q, I, F, δ)$ est un automate fini et $m = a_1 … a_n ∈ Σ^*$ est un mot de taille $n ≥ 0$ (avec $m = ε$ si $n = 0$).

    // On introduit l'ensemble fini de variables $V = {x_(q, i) mid(|) q ∈ Q, thick i ∈ ⟦0, n⟧} ∪ {x}$, où $x_(q, i)$ représente le fait qu'après lecture du préfixe $a_1 … a_i$ de $m$, l'automate peut se trouver dans l'état $q$, et $x$ le fait que $m$ est reconnu par $A$.

    // On construit l'ensemble fini $Γ$ de formules sur $V$ formé :
    // - des _axiomes initiaux_ : $x_(q, 0)$ pour chaque $q ∈ I$
    // - des _axiomes de transition_ : $x_(q, i) → x_(q', i + 1)$ pour chaque $i ∈ ⟦0, n - 1⟧$, chaque $q ∈ Q$ et chaque $q' ∈ δ(q, a_(i + 1))$
    // - des _axiomes d'acceptation_ : $x_(q, n) → x$ pour chaque $q ∈ F$

    // La fonction $(A, m) ⟼ (Γ, x)$ construit au plus $|I| + n |Q|^2 + |F|$ formules en un nombre fini de parcours (en temps polynomial en la taille de $(A, m)$) : elle est calculable. Montrons que $m ∈ cal(L)(A)$ si et seulement si $Γ ⊢ x$ est prouvable :
    // #double-implication[
    //   Supposons $m ∈ cal(L)(A)$. Il existe un calcul acceptant
    //   $ q_0 limits(⟶)^(a_1) q_1 limits(⟶)^(a_2) … limits(⟶)^(a_n) q_n $
    //   dans $A$, avec $q_0 ∈ I$, $q_n ∈ F$ et $q_(i + 1) ∈ δ(q_i, a_(i + 1))$ pour tout $i ∈ ⟦0, n - 1⟧$.

    //   Par récurrence sur $i ∈ ⟦0, n⟧$, le séquent $Γ ⊢ x_(q_i, i)$ est prouvable : pour $i = 0$, $x_(q_0, 0) ∈ Γ$ donne la preuve par `ax`, et le passage de $i$ à $i + 1$ s'obtient par $scripts(→)_e$ avec l'axiome $x_(q_i, i) → x_(q_(i + 1), i + 1) ∈ Γ$ :
    //   #arbre[#prooftree(rule(
    //     name: [$scripts(→)_e$],
    //     rule(name: [ax], [$Γ ⊢ x_(q_i, i) → x_(q_(i + 1), i + 1)$]),
    //     rule(name: [HR], [$Γ ⊢ x_(q_i, i)$]),
    //     [$Γ ⊢ x_(q_(i + 1), i + 1)$],
    //   ))]
    //   Enfin, comme $q_n ∈ F$, l'axiome $x_(q_n, n) → x ∈ Γ$ et la règle $scripts(→)_e$ prouvent $Γ ⊢ x$.
    // ][
    //   Supposons que $Γ ⊢ x$ soit prouvable. Définissons la valuation $v : V ⟶ {0, 1}$ par :
    //   - pour tous $q ∈ Q$ et $i ∈ ⟦0, n⟧$, $v(x_(q, i)) = 1$ si et seulement s'il existe un chemin de $I$ à $q$ étiqueté par $a_1 … a_i$ dans $A$ (pour $i = 0$, cela équivaut à $q ∈ I$)
    //   - $v(x) = 1$ si et seulement si $m ∈ cal(L)(A)$

    //   Vérifions que $v ⊨ Γ$ :
    //   - pour tout $q ∈ I$, le chemin vide mène de $q$ à $q$ en lisant $ε$, donc $v(x_(q, 0)) = 1$
    //   - pour $i ∈ ⟦0, n - 1⟧$, $q ∈ Q$ et $q' ∈ δ(q, a_(i + 1))$, si $v(x_(q, i)) = 1$ alors prolonger un chemin de $I$ à $q$ étiqueté par $a_1 … a_i$ par la transition de $q$ vers $q'$ étiquetée par $a_(i + 1)$ montre $v(x_(q', i + 1)) = 1$, d'où $v(x_(q, i) → x_(q', i + 1)) = 1$
    //   - pour tout $q ∈ F$, si $v(x_(q, n)) = 1$ alors il existe un chemin de $I$ à $q ∈ F$ étiqueté par $m$, donc $m ∈ cal(L)(A)$ et $v(x) = 1$, d'où $v(x_(q, n) → x) = 1$

    //   Par le théorème de correction, $Γ ⊢ x$ entraîne $v(x) = 1$, c'est-à-dire $m ∈ cal(L)(A)$.
    // ]

    // _Autre preuve._
    On peut aussi réduire @pb-automate à @pb-non-vide en construisant l'automate produit $A × A_m$, où $A_m$ est l'automate déterministe à $n + 1$ états reconnaissant ${m}$ : on a $cal(L)(A × A_m) = cal(L)(A) ∩ {m} ≠ ∅ <==> m ∈ cal(L)(A)$. La transitivité de $≤_m$ avec la @q-reduc-non-vide donne alors exactement la construction ci-dessus (avec pour états les couples $(q, i)$).

    _Remarque._ Dans les deux réductions, le sens direct n'utilise que `ax` et $scripts(→)_e$ et la réciproque repose uniquement sur la correction en logique classique : elles valent donc aussi bien en logique minimale, intuitionniste ou classique, et s'effectuent en temps polynomial.
  ]
]
