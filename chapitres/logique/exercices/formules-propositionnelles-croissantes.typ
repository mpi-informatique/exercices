#import "/load.typ": exercice, question, sep

#let ex = exercice(
  meta: (
    titre: "Formules propositionnelles croissantes",
    chapitres: ("logique",),
    competences: ("syntaxe-formule", "valuations-modeles", "formes-normales"),
    difficulte: 2,
    niveaux: ("MP2I", "MPI"),
    concours: (nom: "CCINP", annee: 2023, filiere: "MPI", oral: true),
  ),
  corrections: [
    - Question 3 : le sens direct traite aussi le cas où $C$ est réduite à un unique littéral négatif $¬ x$ (sans partie $C'$).
    - Question 4b : on explicite pourquoi la disjonction $P'$ est finie et non vide (en utilisant que $P$ n'est pas une antilogie) et pourquoi chaque clause $C_a$ est non vide (en utilisant que $P$ n'est pas une tautologie).
  ],
)[
  On fixe un entier $n ≥ 1$ et un ensemble $V = {x_1, …, x_n}$ de variables propositionnelles.
  Étant données deux valuations $a : V ⟶ {0, 1}$ et $b : V ⟶ {0, 1}$, on dit que $a$ est _plus petite_ que $b$ (ce que l'on note $a ≤ b$) si :
  $ ∀ x ∈ V, #sep a(x) ≤ b(x). $

  #question(
    jury: [Le jury profite de cette question pour vérifier que le candidat sait faire la différence entre syntaxe et sémantique.],
  )[
    Étant donnée une valuation sur $V$, rappeler comment on l'étend naturellement en une valuation sur les formules propositionnelles.
  ][
    Soit $a : V ⟶ {0, 1}$ une valuation sur $V$. On l'étend par induction structurelle sur l'ensemble des formules propositionnelles construites sur $V$ :
    - pour toute variable $x ∈ V$, la valeur $a(x)$ est donnée par la valuation de départ
    - pour toutes formules propositionnelles $P$ et $Q$ :
      - $a(¬ P) = 1$ si et seulement si $a(P) = 0$
      - $a(P ∧ Q) = 1$ si et seulement si $a(P) = 1$ et $a(Q) = 1$
      - $a(P ∨ Q) = 1$ si et seulement si $a(P) = 1$ ou $a(Q) = 1$
    Les autres connecteurs ($→$, $↔$) s'étendent de manière analogue selon leurs tables de vérité.
  ]

  On dit qu'une formule propositionnelle $P$ est _croissante_ si, pour toutes valuations $a, b$ vérifiant $a ≤ b$, on a :
  $ a(P) = 1 ==> b(P) = 1. $

  #question(
    jury: [Prouver rigoureusement la propriété pour un connecteur et indiquer ce qu'il suffit de changer pour l'autre obtient tous les points.],
    label: <q-croissantes-stabilite>,
  )[
    Montrer que si $P$ et $Q$ sont des formules croissantes alors $P ∧ Q$ et $P ∨ Q$ sont des formules croissantes.
  ][
    Soient $P$ et $Q$ deux formules croissantes et $a, b$ deux valuations vérifiant $a ≤ b$.
    On a :
    $ a(P ∧ Q) = min(a(P), a(Q)), #sep b(P ∧ Q) = min(b(P), b(Q)), $
    $ a(P ∨ Q) = max(a(P), a(Q)), #sep b(P ∨ Q) = max(b(P), b(Q)). $
    Comme $P$ et $Q$ sont croissantes et $a ≤ b$, on a $a(P) ≤ b(P)$ et $a(Q) ≤ b(Q)$.
    On en déduit :
    $ min(a(P), a(Q)) ≤ min(b(P), b(Q)) quad "et" quad max(a(P), a(Q)) ≤ max(b(P), b(Q)), $
    c'est-à-dire $a(P ∧ Q) ≤ b(P ∧ Q)$ et $a(P ∨ Q) ≤ b(P ∨ Q)$.
    Ainsi $P ∧ Q$ et $P ∨ Q$ sont croissantes.
  ]

  #question(
    jury: [Il ne faut pas oublier de traiter le caractère nécessaire et suffisant.],
    label: <q-croissantes-clause>,
  )[
    Soit $C$ une clause conjonctive satisfiable contenant au moins un littéral.
    Montrer qu'elle est croissante si et seulement si elle ne contient aucun littéral de la forme $¬ x$ avec $x ∈ V$.
  ][
    On procède par double implication.

    *Sens réciproque.* Supposons que $C$ ne contienne que des littéraux positifs.
    Une formule réduite à une unique variable $x ∈ V$ est croissante par définition de l'ordre $a ≤ b$.
    Par récurrence sur le nombre de littéraux de $C$ et par stabilité par conjonction (@q-croissantes-stabilite), la clause conjonctive $C$ est croissante.

    *Sens direct (par contraposée).* Supposons que $C$ contienne au moins un littéral négatif $¬ x$ avec $x ∈ V$.
    Comme $C$ est satisfiable, il existe une valuation $a$ telle que $a(C) = 1$.
    En particulier, $a(¬ x) = 1$, donc $a(x) = 0$.
    Considérons la valuation $b$ qui coïncide avec $a$ sur $V ∖ {x}$ et vérifie $b(x) = 1$.
    Par construction, $a ≤ b$.
    Or $b(¬ x) = 0$, et comme $¬ x$ est un littéral de la clause conjonctive $C$, on a $b(C) = 0$.
    Ainsi $a(C) = 1$ et $b(C) = 0$ avec $a ≤ b$, donc $C$ n'est pas croissante.
  ]

  #question(
    jury: [Le jury peut donner une indication pour aider le candidat à trouver une formule permettant de répondre à cette question.],
  )[
    On considère une formule propositionnelle $P$ qui n'est ni une tautologie, ni une antilogie.
    + Montrer que si $P$ est logiquement équivalente à une disjonction de clauses conjonctives dont aucune ne contient un littéral de la forme $¬ x$ avec $x ∈ V$ alors $P$ est une formule propositionnelle croissante.
    + Réciproquement, montrer que si $P$ est une formule propositionnelle croissante alors elle est logiquement équivalente à une disjonction de clauses conjonctives dont aucune ne contient un littéral de la forme $¬ x$ avec $x ∈ V$.
  ][
    + Chaque clause conjonctive sans littéral négatif est satisfiable (en affectant $1$ à toutes les variables) et croissante d'après la @q-croissantes-clause.
      Par récurrence et par stabilité par disjonction (@q-croissantes-stabilite), toute disjonction finie de telles clauses est croissante.
      Comme $P$ est logiquement équivalente à cette disjonction, elles prennent la même valeur pour toute valuation, donc $P$ est croissante.
    + Supposons $P$ croissante.
      Notons $cal(C)$ l'ensemble des clauses conjonctives non vides composées uniquement de littéraux positifs (sans répétition) telles que $C ⊨ P$, c'est-à-dire $a(C) = 1 ==> a(P) = 1$ pour toute valuation $a$.
      Comme $V$ est fini, $cal(C)$ est fini (il contient au plus $2^n - 1$ clauses à équivalence près).

      Montrons d'abord que $cal(C)$ est non vide et associons une clause à chaque modèle de $P$.
      Soit $a$ une valuation vérifiant $a(P) = 1$ (il en existe au moins une puisque $P$ n'est pas une antilogie).
      Posons :
      $ V_a = {x ∈ V mid(|) a(x) = 1} quad "et" quad C_a = and.big_(x ∈ V_a) x. $
      L'ensemble $V_a$ est non vide : sinon $a$ enverrait toutes les variables sur $0$, donc on aurait $a ≤ b$ pour toute valuation $b$, et la croissance de $P$ donnerait $b(P) = 1$ pour toute valuation $b$, ce qui contredirait le fait que $P$ n'est pas une tautologie.
      Ainsi $C_a$ est une clause conjonctive non vide de littéraux positifs.
      De plus, pour toute valuation $b$ telle que $b(C_a) = 1$, on a $b(x) = 1$ pour tout $x ∈ V_a$, donc $a ≤ b$, d'où $b(P) = 1$ par croissance de $P$.
      Cela montre que $C_a ⊨ P$, donc $C_a ∈ cal(C)$.

      En particulier $cal(C)$ est non vide, ce qui permet de poser :
      $ P' = or.big_(C ∈ cal(C)) C. $
      Vérifions que $P$ et $P'$ sont logiquement équivalentes :
      - Si $a(P') = 1$, alors il existe $C ∈ cal(C)$ tel que $a(C) = 1$, donc $a(P) = 1$ puisque $C ⊨ P$.
      - Réciproquement, si $a(P) = 1$, alors $C_a ∈ cal(C)$ et $a(C_a) = 1$ par définition de $V_a$, donc $a(P') = 1$.

      Ainsi $P$ est logiquement équivalente à $P'$, qui est une disjonction de clauses conjonctives sans littéral négatif.

      #underline[Remarques] :
      - Cela revient à construire une FND équivalente à $P$ à partir de sa table de vérité : pour chaque ligne où $P$ vaut $1$, on forme la conjonction des variables qui valent $1$, puis on prend la disjonction de ces conjonctions $C_a$. Par croissance de $P$, on peut ainsi supprimer les littéraux négatifs de la FND obtenue par la méthode habituelle, ce qui n'est pas valable pour une formule quelconque.
      - Une formule croissante peut admettre une FND contenant des littéraux négatifs : $x_1$ est équivalent à la FND $(x_1 ∧ x_2) ∨ (x_1 ∧ ¬ x_2)$.
  ]
]
