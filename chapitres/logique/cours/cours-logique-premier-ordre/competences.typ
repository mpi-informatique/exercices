#import "/load.typ": competence, competences-cours, extrait-programme, logique
#import logique: PA, arbre
#import "@preview/curryst:0.6.0": prooftree, rule

#let competences = competences-cours(
  titre: "Logique du premier ordre",
  cours: "cours-logique-premier-ordre",
  programme: extrait-programme(
    reference: "§ 6.1 et § 6.3 — Quantificateurs (S2 / S3–4), p. 15–16",
    intro: [
      L'étude des quantificateurs est l'occasion de formaliser les notions de variables libres et liées, et de portée, notions que l'on retrouve dans la pratique de la programmation.
    ],
    lignes: (
      (
        [Quantificateurs universel et existentiel. Variables liées, variables libres, portée. Substitution d'une variable.],
        [On ne soulève aucune difficulté technique sur la substitution. L'unification est hors programme.],
      ),
      (
        [Règles d'introduction et d'élimination pour les quantificateurs universels et existentiels.],
        [On motive ces règles par une approche sémantique intuitive.],
      ),
    ),
  ),
  competence(
    "syntaxe-premier-ordre",
    [Identifier signatures, termes, variables libres/liées et effectuer une substitution],
    [
      Sur une _signature_ $Σ$ (symboles de fonctions, constantes d'arité $0$ et symboles de relations), les _termes_ désignent des objets ($T ⟶ x ∣ c ∣ f(T, …, T)$) et les _formules_ des énoncés ($R(T, …, T)$, connecteurs, $∀ x F$, $∃ x F$). Une occurrence de $x$ est _liée_ si elle est dans la portée d'un quantificateur $∀ x$ ou $∃ x$, _libre_ sinon. Une formule sans variable libre est _close_. La _substitution_ $φ[x := t]$ remplace uniquement les occurrences libres de $x$ par $t$, en renommant au besoin les variables liées pour éviter toute _capture_.

      #underline[Exemple] : si $A = (∀ x (x = x)) ∧ ∃ y (x = y)$ alors $A[x := y ⋆ y] = (∀ x (x = x)) ∧ ∃ z (y ⋆ y = z)$ (renommage de $y$ en $z$).
    ],
  ),
  competence(
    "formalisation-premier-ordre",
    [Formaliser des propriétés et manipuler structures, modèles et théories],
    [
      Traduire un énoncé mathématique dans une signature donnée demande de distinguer l'ordre des quantificateurs et les connecteurs usuels ($∀ x (P(x) → Q(x))$ pour « tout $P$ est $Q$ », $∃ x (P(x) ∧ Q(x))$ pour « il existe un $P$ qui est $Q$ »). Une _théorie_ $T$ est un ensemble d'axiomes clos. Une _structure_ $cal(M)$ interprète $Σ$ sur un domaine non vide $D$, et est un _modèle_ de $T$ si elle satisfait tous ses axiomes. Pour montrer qu'une formule n'est pas valide dans $T$, il suffit d'exhiber un modèle de $T$ qui la falsifie.

      #underline[Exemple] : dans un graphe (relation d'adjacence $R$), « aucun sommet n'est isolé » s'écrit $∀ x ∃ y R(x, y)$, tandis que « un sommet est adjacent à tous les autres » s'écrit $∃ x ∀ y (¬(y = x) → R(x, y))$. Dans $PA$, $∀ x ∃ y (x + y = 0)$ n'est pas valide car le modèle standard $ℕ$ la falsifie pour $x = 1$.
    ],
  ),
  competence(
    "derivation-premier-ordre",
    [Prouver un séquent avec quantificateurs en déduction naturelle],
    [
      En déduction naturelle du premier ordre, on applique les quatre règles des quantificateurs en vérifiant toujours leurs conditions de fraîcheur :
      - $∀_i$ : déduire $Γ ⊢ ∀ x A$ depuis $Γ ⊢ A$ si $x$ n'est libre dans aucune formule de $Γ$. $∀_e$ : instancier $∀ x A$ en $A[x := t]$ pour tout terme $t$.
      - $∃_i$ : choisir un terme témoin $t$ tel que $Γ ⊢ A[x := t]$ pour conclure $Γ ⊢ ∃ x A$. $∃_e$ : depuis $Γ ⊢ ∃ x A$ et $Γ, A[x := y] ⊢ B$, conclure $Γ ⊢ B$ si $y$ n'est libre ni dans $Γ$ ni dans $B$.

      #underline[Exemple] : preuve de $¬(∃ x A) ⊢ ∀ x ¬ A$, où $Γ = {¬(∃ x A)}$ ($∀_i$ est valide car $x$ n'est pas libre dans $Γ$) :
      #align(center, arbre[#prooftree(rule(
        name: [$∀_i$],
        rule(
          name: [$¬_i$],
          rule(
            name: [$¬_e$],
            rule(name: [$∃_i$], rule(name: [ax], [$Γ, A ⊢ A$]), [$Γ, A ⊢ ∃ x A$]),
            rule(name: [ax], [$Γ, A ⊢ ¬(∃ x A)$]),
            [$Γ, A ⊢ ⊥$],
          ),
          [$Γ ⊢ ¬ A$],
        ),
        [$Γ ⊢ ∀ x ¬ A$],
      ))])
    ],
  ),
)
