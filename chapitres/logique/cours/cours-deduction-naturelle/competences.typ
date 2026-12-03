#import "/load.typ": competence, competences-cours, extrait-programme, logique
#import logique: arbre
#import "@preview/curryst:0.6.0": prooftree, rule

#let competences = competences-cours(
  titre: "Déduction naturelle",
  cours: "cours-deduction-naturelle",
  programme: extrait-programme(
    reference: "§ 6.3 — Déduction naturelle (S3–4), p. 16",
    intro: [
      Il s'agit de présenter les preuves comme permettant de pallier deux problèmes de la présentation précédente du calcul propositionnel : nature exponentielle de la vérification d'une tautologie, faible lien avec les preuves mathématiques. Il ne s'agit, en revanche, que d'introduire la notion d'arbre de preuve. Toute technicité dans les preuves dans ce système est à proscrire.
    ],
    lignes: (
      (
        [Règle d'inférence, dérivation. Définition inductive d'un arbre de preuve.],
        [Notation $⊢$. Séquent $H_1, …, H_n ⊢ C$. Exemples tels que le _modus ponens_ ($p, p → q ⊢ q$) ou le syllogisme _barbara_ ($p → q, q → r ⊢ p → r$).],
      ),
      (
        [Règles d'introduction et d'élimination de la déduction naturelle pour les formules propositionnelles. Correction de la déduction naturelle pour les formules propositionnelles.],
        [On présente les règles pour $∧, ∨, ¬$ et $→$. On écrit de petits exemples d'arbres de preuve (par exemple $⊢ (p → q) → ¬(p ∧ ¬ q)$).],
      ),
    ),
    mise-en-oeuvre: [Il ne s'agit pas d'implémenter ces règles mais plutôt d'être capable d'écrire de petites preuves dans ce système. On peut également présenter d'autres utilisations de règles d'inférence pour raisonner.],
  ),
  competence(
    "systeme-formel",
    [Manipuler un système formel (jugements, règles d'inférence, arbres de preuve)],
    [
      Un _système formel_ est défini par des _jugements_ et des _règles d'inférence_ (prémisses au-dessus du trait, conclusion en dessous, une règle sans prémisse étant un _axiome_). Une _preuve_ (ou _dérivation_) est un arbre fini dont chaque nœud applique une règle et dont les feuilles sont des axiomes. Un jugement est _prouvable_ s'il est racine d'une preuve. On peut démontrer des propriétés générales d'un système (comme l'_affaiblissement_ : si $Γ ⊂ Γ'$ et $Γ ⊢ A$ alors $Γ' ⊢ A$) par induction sur l'arbre de preuve.

      #underline[Exemple] : les règles de typage en OCaml ($Γ ⊢ e : τ$) et la logique de Hoare (${P} C {Q}$) sont d'autres systèmes formels manipulant des arbres de dérivation.
    ],
  ),
  competence(
    "derivation-sequent",
    [Démontrer un séquent par un arbre de preuve en déduction naturelle],
    [
      Pour prouver un séquent $Γ ⊢ A$, on raisonne généralement _de bas en haut_ : décomposer le connecteur principal de la conclusion par sa règle d'introduction ($scripts(→)_i$, $∧_i$, $¬_i$, $∨_i^g$, $∨_i^d$), ou exploiter une hypothèse de $Γ$ par sa règle d'élimination ($scripts(→)_e$, $∧_e$, $∨_e$ pour un raisonnement par cas, $¬_e$ puis $⊥_e$). En logique classique, on dispose aussi de `raa` ou `te`.

      #underline[Exemple] : preuve de $A ⊢ ¬ ¬ A$ en logique intuitionniste :
      #align(center, arbre[#prooftree(rule(
        name: [$¬_i$],
        rule(
          name: [$¬_e$],
          rule(name: [ax], [$A, ¬ A ⊢ A$]),
          rule(name: [ax], [$A, ¬ A ⊢ ¬ A$]),
          [$A, ¬ A ⊢ ⊥$],
        ),
        [$A ⊢ ¬ ¬ A$],
      ))])
    ],
  ),
  competence(
    "correction-deduction",
    [Utiliser le théorème de correction pour montrer la non-dérivabilité],
    [
      Le _théorème de correction_ énonce que si $Γ scripts(⊢)_c A$ (et donc a fortiori si $Γ scripts(⊢)_i A$) alors $Γ ⊨ A$. Il se démontre par récurrence sur la hauteur de l'arbre de preuve en vérifiant que chaque règle préserve la validité. Par contraposée, pour prouver $Γ scripts(⊬)_c A$, il suffit d'exhiber un _contre-modèle_, c'est-à-dire une valuation $v$ telle que $v ⊨ Γ$ et $v ⊭ A$. En particulier, $scripts(⊬)_c ⊥$ (_cohérence_).

      #underline[Exemple] : pour $Γ = {A ∨ B, A → C, B → C}$, la valuation $v(A) = 0$, $v(B) = 1$, $v(C) = 1$ satisfait $Γ$ mais pas $A$, donc $Γ ⊭ A$ et, par correction, $Γ scripts(⊬)_c A$.
    ],
  ),
  competence(
    "classique-intuitionniste",
    [Distinguer logique intuitionniste et logique classique],
    [
      La _logique minimale_ ($scripts(⊢)_m$) n'a que les règles de $⊤, →, ∧, ∨, ¬$ et `ax`. La _logique intuitionniste_ ($scripts(⊢)_i$) ajoute $⊥_e$ (_ex falso quodlibet_). La _logique classique_ ($scripts(⊢)_c$) ajoute le raisonnement par l'absurde (`raa`) ou, de manière équivalente, le tiers exclu (`te` : $Γ ⊢ X ∨ ¬ X$) ou l'élimination de la double négation ($¬ ¬ X ⊢ X$). On a $Γ scripts(⊢)_i A ==> Γ scripts(⊢)_c A$, mais la réciproque est fausse : pour une variable $x$, $scripts(⊢)_c x ∨ ¬ x$ et $scripts(⊢)_c ¬ ¬ x → x$, alors que ces formules ne sont pas prouvables en logique intuitionniste (ce qu'on établit avec une sémantique adaptée, comme les ouverts ou les modèles de Kripke).
    ],
  ),
)
