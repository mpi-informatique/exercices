#import "/load.typ": double-implication, exercice, lien, logique, partie, pb, question
#import logique: arbre, rappel-regles, regles
#import "@preview/curryst:0.6.0": prooftree, rule

#let ex = exercice(
  meta: (
    titre: "Clauses de Horn et plus petit modèle",
    chapitres: ("logique", "deduction-naturelle", "decidabilite-et-classes-de-complexite"),
    competences: (
      "valuations-modeles",
      "derivation-sequent",
      "correction-deduction",
      "derivation-premier-ordre",
      "probleme-decision-decidabilite",
    ),
    difficulte: 4,
    niveaux: ("MPI",),
    duree: (0, 50),
  ),
)[
  On rappelle les règles de déduction naturelle utilisées dans cet exercice :
  #rappel-regles(selection: (
    ..regles.implication.elimination,
    ..regles.conjonction.introduction,
    ..regles.universel.elimination,
  ))

  #partie("Cas propositionnel et HORNSAT", numero: "A")[
    Soit $V$ un ensemble fini de variables propositionnelles. On appelle _clause de Horn positive_ une formule $(x_1 ∧ … ∧ x_k) → y$ ($k ≥ 0$, $x_i, y ∈ V$) et _clause de Horn négative_ une formule $(x_1 ∧ … ∧ x_k) → ⊥$ ($k ≥ 0$, $x_i ∈ V$, soit $⊥$ si $k = 0$).

    On munit l'ensemble des valuations $v : V ⟶ {0, 1}$ de l'ordre partiel $v ≤ w <==> ∀ x ∈ V, thick v(x) ≤ w(x)$, et l'on note $v ∧ w$ la valuation définie par $(v ∧ w)(x) = min(v(x), w(x))$ pour tout $x ∈ V$.

    #question[
      Donner une formule propositionnelle satisfiable sur ${x, y}$ qui n'admet pas de plus petit modèle pour l'ordre $≤$.
    ][
      La formule $φ = x ∨ y$ convient. Les valuations $v_1 = (1, 0)$ et $v_2 = (0, 1)$ sont deux modèles de $φ$, mais leur borne inférieure $v_1 ∧ v_2 = (0, 0)$ ne satisfait pas $φ$. Aucun modèle de $φ$ ne peut donc être inférieur à la fois à $v_1$ et à $v_2$, et $φ$ n'admet pas de plus petit modèle.
    ]

    Soit $Γ$ un ensemble fini de clauses de Horn positives sur $V$.

    #question(label: <q-horn-min>)[
      + Montrer que $Γ$ est satisfiable et que, si $v ⊨ Γ$ et $w ⊨ Γ$, alors $v ∧ w ⊨ Γ$.
      + En déduire que $Γ$ admet un unique _plus petit modèle_ $v_min$.
    ][
      + La valuation constante $1$ satisfait $Γ$.

        Soient $v$ et $w$ deux modèles de $Γ$. Pour une clause réduite à une variable $y ∈ Γ$ ($k = 0$), on a $v(y) = w(y) = 1$, donc $(v ∧ w)(y) = 1$. Pour une clause $((x_1 ∧ … ∧ x_k) → y) ∈ Γ$ ($k ≥ 1$), supposons $(v ∧ w)(x_1 ∧ … ∧ x_k) = 1$. Alors pour tout $j ∈ ⟦1, k⟧$, $min(v(x_j), w(x_j)) = 1$, donc $v(x_j) = 1$ et $w(x_j) = 1$. Comme $v ⊨ Γ$ et $w ⊨ Γ$, on obtient $v(y) = 1$ et $w(y) = 1$, d'où $(v ∧ w)(y) = 1$. Ainsi $v ∧ w ⊨ Γ$.

      + D'après la question précédente, l'ensemble $cal(E)$ des modèles de $Γ$ est non vide. Comme $V$ est fini, $cal(E)$ est aussi fini (de cardinal au plus $2^(|V|)$) : notons $cal(E) = {w_1, …, w_m}$ ($m ≥ 1$).

        Par stabilité de $cal(E)$ par $∧$ (associative), la valuation $v_min = w_1 ∧ … ∧ w_m$ — définie par $v_min (x) = min_(w ∈ cal(E)) w(x)$ pour tout $x ∈ V$ — appartient encore à $cal(E)$. Par construction, $v_min ≤ w$ pour tout $w ∈ cal(E)$, donc $v_min$ est un plus petit modèle de $Γ$. Si $v'$ est un autre plus petit modèle de $Γ$, on a $v_min ≤ v'$ et $v' ≤ v_min$, d'où $v' = v_min$ par antisymétrie de $≤$.
    ]

    On définit par récurrence une suite $(S_n)_(n ∈ NN)$ de parties de $V$ par :
    $
      S_0 = {y ∈ V mid(|) y ∈ Γ}, quad S_(n + 1) = S_n ∪ {y ∈ V mid(|) ∃ ((x_1 ∧ … ∧ x_k) → y) ∈ Γ, thick {x_1, …, x_k} ⊆ S_n}.
    $

    #question(label: <q-horn-point-fixe>)[
      + Montrer que $(S_n)$ stationne à partir d'un rang $N ≤ |V|$ vers $S^* = S_N$ et que $S^* = {x ∈ V mid(|) v_min (x) = 1}$.
      + En déduire un premier algorithme calculant $v_min$ en temps $cal(O)(|V| · |Γ|)$ (où $|Γ|$ est le nombre total d'occurrences de variables dans $Γ$), puis proposer un algorithme en temps linéaire $cal(O)(|V| + |Γ|)$ (_algorithme de Dowling–Gallier_).
      + Montrer que pour toute variable $x ∈ V$ les quatre affirmations suivantes sont équivalentes :
        (i) $Γ ⊢ x$ est prouvable, (ii) $Γ ⊨ x$, (iii) $v_min (x) = 1$, (iv) $x ∈ S^*$.
    ][
      + Par définition, $S_n ⊆ S_(n + 1) ⊆ V$ pour tout $n ∈ NN$. Si $S_(n + 1) = S_n$ alors $S_(n + 2) = S_(n + 1)$ et la suite est stationnaire à partir du rang $n$. Tant que la suite croît strictement, $|S_n|$ augmente d'au moins $1$ à chaque étape tout en restant borné par $|V|$, donc il existe un rang $N ≤ |V|$ tel que $S_(N + 1) = S_N = S^*$.

        Notons $v^*$ la valuation indicatrice de $S^*$ ($v^*(x) = 1 <==> x ∈ S^*$).
        - Montrons par récurrence sur $n ∈ NN$ que, pour tout modèle $w ⊨ Γ$, on a $x ∈ S_n ==> w(x) = 1$. Pour $n = 0$, $x ∈ Γ$ entraîne $w(x) = 1$. Si la propriété vaut au rang $n$ et si $y ∈ S_(n + 1) ∖ S_n$, il existe $((x_1 ∧ … ∧ x_k) → y) ∈ Γ$ avec ${x_1, …, x_k} ⊆ S_n$, donc $w(x_j) = 1$ pour tout $j ∈ ⟦1, k⟧$, d'où $w(y) = 1$ car $w ⊨ Γ$. En particulier, pour $w = v_min$, on obtient $v^* ≤ v_min$.
        - Réciproquement, montrons $v^* ⊨ Γ$. Si $y ∈ Γ$ alors $y ∈ S_0 ⊆ S^*$, donc $v^*(y) = 1$. Si $((x_1 ∧ … ∧ x_k) → y) ∈ Γ$ et $v^*(x_j) = 1$ pour tout $j$, alors ${x_1, …, x_k} ⊆ S^* = S_N$, donc $y ∈ S_(N + 1) = S^*$, d'où $v^*(y) = 1$. Ainsi $v^* ⊨ Γ$, ce qui implique $v_min ≤ v^*$ par minimalité de $v_min$.

        Par antisymétrie, $v^* = v_min$, soit $S^* = {x ∈ V mid(|) v_min (x) = 1}$.

      + - *Algorithme direct en $cal(O)(|V| · |Γ|)$.* On représente l'ensemble courant $S$ par un tableau booléen indexé par $V$ (initialisé à `false`, puis mis à `true` pour les clauses $y ∈ Γ$). À chaque étape, on parcourt toutes les clauses $((x_1 ∧ … ∧ x_k) → y) ∈ Γ$ et l'on ajoute $y$ à $S$ dès que tous les $x_j$ appartiennent à $S$, jusqu'à une itération sans nouvel ajout. Il y a au plus $|V| + 1$ itérations, chacune coûtant $cal(O)(|Γ|)$, soit un temps total en $cal(O)(|V| · |Γ|)$.
        - *Algorithme linéaire de Dowling–Gallier en $cal(O)(|V| + |Γ|)$.* On maintient :
          - un tableau booléen `vu` indexé par $V$ (indiquant les variables déjà ajoutées à $S$, initialisé à `false`) et une file `F` des variables ajoutées dont l'effet n'a pas encore été propagé
          - pour chaque clause $c : (x_1 ∧ … ∧ x_k) → y$ de $Γ$ ($k ≥ 1$), un compteur `nb[c]` initialisé à $k$ (nombre d'occurrences de variables de la prémisse non encore propagées)
          - pour chaque variable $x ∈ V$, la liste `clauses[x]` des clauses où $x$ apparaît en prémisse (avec multiplicité)

          *Initialisation* (en $cal(O)(|V| + |Γ|)$) : on remplit `nb` et les listes `clauses`, et pour chaque clause $y ∈ Γ$ ($k = 0$) avec `not vu[y]`, on met `vu[y]` à `true` et on enfile $y$ dans `F`.

          *Propagation* : tant que `F` est non vide, on défile une variable $x$ et, pour chaque clause $c$ de `clauses[x]`, on décrémente `nb[c]`. Si `nb[c]` atteint $0$ et que la conclusion $y$ de $c$ vérifie `not vu[y]`, on met `vu[y]` à `true` et on enfile $y$ dans `F`.

          *Correction et complexité.* Par récurrence sur l'ordre d'enfilage, toute variable marquée appartient à $S^*$. Réciproquement, lorsque `F` devient vide, toute clause dont toutes les prémisses sont marquées a vu son compteur atteindre $0$ au moment où sa dernière prémisse a été défilée, donc sa conclusion est marquée : la valuation `vu` satisfait $Γ$, d'où `vu` $= v_min$. Enfin, chaque variable $x ∈ V$ est enfilée et défilée au plus une fois (grâce au test `not vu[x]`), donc chaque liste `clauses[x]` est parcourue au plus une fois. La somme des longueurs de ces listes étant majorée par $|Γ|$, la complexité totale est bien $cal(O)(|V| + |Γ|)$.

      + Procédons par boucle d'implications :
        - *(i) $==>$ (ii)* : c'est le théorème de correction de la déduction naturelle propositionnelle.
        - *(ii) $==>$ (iii)* : comme $v_min ⊨ Γ$, la conséquence $Γ ⊨ x$ donne $v_min (x) = 1$.
        - *(iii) $==>$ (iv)* : établi à la première question.
        - *(iv) $==>$ (i)* : montrons par récurrence sur $n ∈ NN$ que $y ∈ S_n ==> Γ ⊢ y$ est prouvable. Pour $n = 0$, $y ∈ Γ$ donne $Γ ⊢ y$ par `ax`. Si la propriété vaut au rang $n$ et si $y ∈ S_(n + 1) ∖ S_n$, il existe $((x_1 ∧ … ∧ x_k) → y) ∈ Γ$ avec ${x_1, …, x_k} ⊆ S_n$. Par hypothèse de récurrence, chaque $Γ ⊢ x_j$ est prouvable. Des applications répétées de $∧_i$ prouvent $Γ ⊢ x_1 ∧ … ∧ x_k$, puis $scripts(→)_e$ avec `ax` sur $(x_1 ∧ … ∧ x_k) → y ∈ Γ$ prouve $Γ ⊢ y$.
    ]

    #question[
      On considère maintenant un ensemble fini $Δ = Γ^+ ∪ Γ^-$ composé de clauses de Horn positives ($Γ^+$) et négatives ($Γ^-$).
      + Montrer que $Δ$ est satisfiable si et seulement si le plus petit modèle $v_min$ de $Γ^+$ satisfait $Γ^-$.
      + En déduire un algorithme polynomial décidant le problème #pb("HORNSAT") (savoir si un ensemble fini $Δ$ de clauses de Horn est satisfiable).
    ][
      + #double-implication[
          Si $Δ$ admet un modèle $w$ alors $w ⊨ Γ^+$ et $w ⊨ Γ^-$, donc $v_min ≤ w$. Aucune clause $⊥$ (cas $k = 0$) ne peut appartenir à $Γ^-$ car $w ⊨ Γ^-$. Pour toute clause $((x_1 ∧ … ∧ x_k) → ⊥) ∈ Γ^-$ ($k ≥ 1$), si l'on avait $v_min (x_j) = 1$ pour tout $j ∈ ⟦1, k⟧$, on aurait $w(x_j) ≥ v_min (x_j) = 1$ pour tout $j$, ce qui contredirait $w ⊨ (x_1 ∧ … ∧ x_k) → ⊥$. Au moins un $x_j$ vérifie donc $v_min (x_j) = 0$, d'où $v_min ⊨ Γ^-$.
        ][
          Si $v_min ⊨ Γ^-$, comme $v_min ⊨ Γ^+$, on a $v_min ⊨ Δ$ et $Δ$ est satisfiable.
        ]

      + On calcule $v_min$ (c'est-à-dire $S^*$) pour $Γ^+$ par l'algorithme de la @q-horn-point-fixe en temps $cal(O)(|V| · |Γ^+|)$ (ou $cal(O)(|V| + |Γ^+|)$ avec l'algorithme linéaire), puis on vérifie en temps $cal(O)(|Γ^-|)$ que $⊥ ∉ Γ^-$ et que chaque clause $((x_1 ∧ … ∧ x_k) → ⊥) ∈ Γ^-$ contient au moins une variable hors de $S^*$. Cet algorithme termine toujours, décide #pb("HORNSAT") d'après la question précédente et s'exécute en temps polynomial (et même linéaire) en la taille de $Δ$.
    ]
  ]

  #partie("Logique du premier ordre et modèle de Herbrand minimal", numero: "B")[
    Soit $Σ$ une signature du premier ordre possédant au moins une constante. On appelle _formule atomique_ (ou _atome_) une formule de la forme $R(t_1, …, t_r)$ où $R$ est un symbole de relation d'arité $r$ de $Σ$ et $t_1, …, t_r$ sont des termes. On note $H_Σ$ l'ensemble des termes clos sur $Σ$ (_univers de Herbrand_) et $B_Σ$ l'ensemble des atomes clos $R(t_1, …, t_r)$ avec $t_1, …, t_r ∈ H_Σ$ (_base de Herbrand_).

    Une _structure de Herbrand_ $cal(M)$ a pour domaine $H_Σ$ et interprète chaque constante $c$ par $c^cal(M) = c$ et chaque symbole de fonction $f$ d'arité $r > 0$ par $f^cal(M)(t_1, …, t_r) = f(t_1, …, t_r)$ (les constantes et fonctions s'interprètent syntaxiquement par elles-mêmes). Elle est donc entièrement déterminée par l'ensemble $I_cal(M) ⊆ B_Σ$ des atomes clos qu'elle satisfait : $(t_1, …, t_r) ∈ R^cal(M) <==> R(t_1, …, t_r) ∈ I_cal(M)$. Pour toute affectation $ρ : V ⟶ H_Σ$ et toute formule $A$, on note $A[ρ]$ le résultat de la substitution simultanée de chaque variable libre $x$ par le terme clos $ρ(x)$.

    On considère un ensemble fini $Δ$ de _clauses de Horn positives du premier ordre_, de la forme $∀ x_1 … ∀ x_p ((A_1 ∧ … ∧ A_k) → B)$ où $k, p ≥ 0$ et $A_1, …, A_k, B$ sont des atomes sur ${x_1, …, x_p}$.

    #question(label: <q-herbrand-min>)[
      + Montrer que l'intersection $inter.big_(cal(M) ∈ cal(F)) I_cal(M)$ d'une famille $cal(F)$ de modèles de Herbrand de $Δ$ définit encore un modèle de Herbrand de $Δ$. En déduire que $Δ$ admet un unique _plus petit modèle de Herbrand_ $cal(M)_min$ (au sens de l'inclusion).
      + Pour $S ⊆ B_Σ$, on note $T_Δ (S)$ l'ensemble des atomes clos $B[ρ]$ tels qu'il existe une clause $∀ x_1 … ∀ x_p ((A_1 ∧ … ∧ A_k) → B) ∈ Δ$ et une affectation $ρ : {x_1, …, x_p} ⟶ H_Σ$ vérifiant ${A_1 [ρ], …, A_k [ρ]} ⊆ S$. On pose $S_0 = ∅$ et $S_(n + 1) = T_Δ (S_n)$ pour tout $n ∈ NN$.
        Montrer que $(S_n)$ est croissante pour l'inclusion et que $I_(cal(M)_min) = union.big_(n ∈ NN) S_n$.
      + En déduire que, pour tout atome clos $A ∈ B_Σ$, $Δ ⊢ A " est prouvable" <==> Δ ⊨ A <==> cal(M)_min ⊨ A$.
    ][
      + Notons d'abord que dans toute structure de Herbrand $cal(M)$ et pour toute affectation $ρ : V ⟶ H_Σ$, une induction immédiate sur les termes donne $⟦t⟧_(cal(M), ρ) = t[ρ]$, d'où $(cal(M), ρ) ⊨ A <==> A[ρ] ∈ I_cal(M)$ pour tout atome $A$. La structure de Herbrand définie par $I = B_Σ$ satisfait donc tous les atomes clos, et en particulier toutes les clauses de $Δ$ : la famille des modèles de Herbrand de $Δ$ est non vide.

        Soit $cal(F)$ une famille non vide de modèles de Herbrand de $Δ$, et soit $cal(M)_0$ la structure de Herbrand associée à $I_0 = inter.big_(cal(M) ∈ cal(F)) I_cal(M)$. Considérons une clause $∀ x_1 … ∀ x_p ((A_1 ∧ … ∧ A_k) → B) ∈ Δ$ et une affectation $ρ : V ⟶ H_Σ$. Si $A_j [ρ] ∈ I_0$ pour tout $j ∈ ⟦1, k⟧$ (condition vide si $k = 0$), alors pour tout $cal(M) ∈ cal(F)$ on a $A_j [ρ] ∈ I_cal(M)$ pour tout $j$, donc $B[ρ] ∈ I_cal(M)$ car $cal(M) ⊨ Δ$. Ainsi $B[ρ] ∈ I_0$, ce qui prouve $cal(M)_0 ⊨ Δ$.

        En prenant pour $cal(F)$ l'ensemble de tous les modèles de Herbrand de $Δ$, on obtient un modèle de Herbrand $cal(M)_min$ contenu dans tous les autres, unique par antisymétrie de l'inclusion.

      + L'opérateur $T_Δ$ est croissant pour l'inclusion ($S ⊆ S' ==> T_Δ (S) ⊆ T_Δ (S')$). Comme $S_0 = ∅ ⊆ S_1$, une récurrence immédiate donne $S_n ⊆ S_(n + 1)$ pour tout $n ∈ NN$. Posons $S^* = union.big_(n ∈ NN) S_n$ et notons $cal(M)^*$ la structure de Herbrand associée à $S^*$.
        - *Inclusion $S^* ⊆ I_(cal(M)_min)$.* Montrons par récurrence sur $n ∈ NN$ que $S_n ⊆ I_(cal(M)_min)$. Pour $n = 0$, $∅ ⊆ I_(cal(M)_min)$. Si $S_n ⊆ I_(cal(M)_min)$ et $B[ρ] ∈ S_(n + 1) = T_Δ (S_n)$, il existe une clause de $Δ$ avec $A_j [ρ] ∈ S_n ⊆ I_(cal(M)_min)$ pour tout $j ∈ ⟦1, k⟧$, donc $B[ρ] ∈ I_(cal(M)_min)$ car $cal(M)_min ⊨ Δ$. On en déduit $S^* ⊆ I_(cal(M)_min)$.
        - *Inclusion $I_(cal(M)_min) ⊆ S^*$.* Vérifions que $cal(M)^* ⊨ Δ$. Soient $∀ x_1 … ∀ x_p ((A_1 ∧ … ∧ A_k) → B) ∈ Δ$ et $ρ : V ⟶ H_Σ$ tels que $A_j [ρ] ∈ S^*$ pour tout $j ∈ ⟦1, k⟧$. Pour chaque $j$, il existe un rang $n_j ∈ NN$ tel que $A_j [ρ] ∈ S_(n_j)$. Comme $k$ est fini et $(S_n)$ est croissante, en posant $M = max({0, n_1, …, n_k})$ on a ${A_1 [ρ], …, A_k [ρ]} ⊆ S_M$, donc $B[ρ] ∈ T_Δ (S_M) = S_(M + 1) ⊆ S^*$. Ainsi $cal(M)^*$ est un modèle de Herbrand de $Δ$, d'où $I_(cal(M)_min) ⊆ S^*$ par minimalité.

        Finalement, $I_(cal(M)_min) = union.big_(n ∈ NN) S_n$.

      + Si $Δ ⊢ A$ est prouvable alors $Δ ⊨ A$ par le théorème de correction de la déduction naturelle du premier ordre, ce qui implique $cal(M)_min ⊨ A$ puisque $cal(M)_min ⊨ Δ$.

        Réciproquement, si $cal(M)_min ⊨ A$ alors $A ∈ I_(cal(M)_min) = union.big_(n ∈ NN) S_n$, donc il existe $n ∈ NN$ tel que $A ∈ S_n$. Montrons par récurrence sur $n ∈ NN$ que tout atome $C ∈ S_n$ vérifie $Δ ⊢ C$. Pour $n = 0$, $S_0 = ∅$ donc c'est immédiat. Supposons la propriété vraie au rang $n$ et soit $B[ρ] ∈ S_(n + 1)$, issu d'une clause $ψ = ∀ x_1 … ∀ x_p ((A_1 ∧ … ∧ A_k) → B) ∈ Δ$ avec $A_j [ρ] ∈ S_n$ pour tout $j ∈ ⟦1, k⟧$. En partant de `ax` sur $ψ ∈ Δ$ et en appliquant $p$ fois la règle $∀_e$ avec les termes clos $ρ(x_1), …, ρ(x_p)$ (sans capture de variable possible), on obtient $Δ ⊢ (A_1 [ρ] ∧ … ∧ A_k [ρ]) → B[ρ]$ (ou directement $Δ ⊢ B[ρ]$ si $k = 0$). Si $k ≥ 1$, l'hypothèse de récurrence donne $Δ ⊢ A_j [ρ]$ pour tout $j$, puis $∧_i$ et $scripts(→)_e$ donnent $Δ ⊢ B[ρ]$.
    ]

    #question[
      On s'intéresse au problème de décision qui, étant donnés une signature finie $Σ$, un ensemble fini $Δ$ de clauses de Horn positives sur $Σ$ et un atome clos $A ∈ B_Σ$, demande si $Δ ⊢ A$ est prouvable.
      + Montrer que, si $Σ$ ne comporte aucun symbole de fonction d'arité $≥ 1$, ce problème est décidable.
      + Donner un exemple sur une signature comportant un symbole de fonction unaire où la suite $(S_n)$ ne stationne pas. Que peut-on dire alors de la décidabilité du problème ?
    ][
      + Sans symbole de fonction d'arité $≥ 1$, l'univers de Herbrand $H_Σ$ se réduit à l'ensemble fini des constantes de $Σ$. Comme $Σ$ est finie, la base de Herbrand $B_Σ$ est finie. La suite croissante $(S_n)$ de parties de $B_Σ$ stationne donc en au plus $|B_Σ|$ étapes (dès que $S_(n + 1) = S_n$). Chaque étape $S_(n + 1) = T_Δ (S_n)$ se calcule en temps fini en énumérant les affectations finies vers $H_Σ$. D'après la @q-herbrand-min, il suffit ensuite de tester si $A ∈ S_N$ : le problème est décidable _(c'est le principe du langage de requêtes Datalog)_.

      + Sur la signature $Σ = {0, s, P}$ ($0$ constante, $s$ fonction unaire, $P$ relation unaire), considérons $Δ = {P(0), thick ∀ x (P(x) → P(s(x)))}$. On obtient par récurrence $S_n = {P(s^j (0)) mid(|) 0 ≤ j < n}$ pour tout $n ≥ 1$ : la suite croît strictement et ne stationne jamais.

        En présence de symboles de fonction d'arité $≥ 1$, le problème reste _semi-décidable_ (il suffit de calculer successivement $S_1, S_2, …$ et de renvoyer `true` dès que $A ∈ S_n$), mais il devient _indécidable_ en général : les axiomes encodant une machine de Turing (voir #lien("machines-turing-preuve")[Théorème de Church–Turing]) sont précisément des clauses de Horn positives du premier ordre, ce qui réduit le problème de l'arrêt à ce problème _(et rend le langage Prolog Turing-complet)_.
    ]
  ]
]
