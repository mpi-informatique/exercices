#import "/load.typ": competence, competences-cours, extrait-programme, pb

#let competences = competences-cours(
  titre: "Complexité",
  cours: "cours-complexite",
  programme: extrait-programme(
    reference: "§ 9 — Décidabilité et classes de complexité (S3–4), p. 20",
    intro: [
      On s'intéresse à la question de savoir ce qu'un algorithme peut ou ne peut pas faire, inconditionnellement ou sous condition de ressources en temps. Cette partie permet de justifier la construction d'algorithmes exhaustifs, approchés, probabilistes, etc.
    ],
    lignes: (
      (
        [Problème de décision. Taille d'une instance. Complexité en ordre de grandeur en fonction de la taille d'une instance. Opération élémentaire. Complexité en temps d'un algorithme. Classe P.],
        [Les opérations élémentaires sont les lectures et écritures en mémoire, les opérations arithmétiques, etc. On insiste sur le fait que la classe P concerne des problèmes de décision.],
      ),
      (
        [Réduction polynomiale d'un problème de décision à un autre problème de décision.],
        [On se limite à quelques exemples élémentaires.],
      ),
      (
        [Certificat. Classe NP comme la classe des problèmes que l'on peut vérifier en temps polynomial. Inclusion $"P" ⊆ "NP"$.],
        [Les modèles de calcul non-déterministes sont hors programme.],
      ),
      (
        [NP-complétude. Théorème de Cook-Levin (admis) : SAT est NP-complet.],
        [On présente des exemples de réduction de problèmes NP-complets à partir de SAT. La connaissance d'un catalogue de problèmes NP-complets n'est pas un objectif du programme.],
      ),
      (
        [Transformation d'un problème d'optimisation en un problème de décision à l'aide d'un seuil.],
        [],
      ),
    ),
    mise-en-oeuvre: [On prend soin de distinguer la notion de complexité d'un algorithme de la notion de classe de complexité d'un problème.],
  ),
  competence(
    "taille-instance-classe-p",
    [Calculer la taille d'une instance et montrer l'appartenance à la classe P],
    [
      La _taille_ $|x|$ d'une instance $x$ est la longueur de son encodage raisonnable : en base $b ≥ 2$ pour un entier ($|n| = Θ(log(n + 1))$, jamais en unaire), $cal(O)((|S| + |A|) log |S|)$ pour un graphe en listes d'adjacence. Un problème de décision appartient à la classe _P_ s'il existe un algorithme qui le décide en temps $cal(O)(|x|^k)$ dans le pire cas pour une constante $k$.

      #underline[Exemple] : #pb("PGCD") appartient à P grâce à l'algorithme d'Euclide (au plus $2 |x|$ divisions). En revanche, le test de primalité par divisions jusqu'à $sqrt(n)$ effectue $cal(O)(sqrt(n)) = cal(O)(2^(|n| / 2))$ opérations, ce qui est exponentiel en la taille binaire $|n|$ et ne place pas #pb("PREMIER") dans P.
    ],
  ),
  competence(
    "certificat-classe-np",
    [Exhiber un certificat et un vérificateur pour montrer l'appartenance à NP],
    [
      Un problème de décision $(I, I^+)$ appartient à _NP_ s'il existe un polynôme $Q$ et un _vérificateur_ $V$ de complexité polynomiale en $|x| + |c|$ tels que
      $ ∀ x ∈ I, thick x ∈ I^+ <==> (∃ c ∈ {0, 1}^*, thick |c| ≤ Q(|x|) " et " V(x, c) = sans("true")). $
      Pour montrer $Π ∈ "NP"$, il faut impérativement justifier *trois points* : la forme du certificat $c$, le fait que sa taille $|c|$ est bornée par un polynôme en $|x|$, et le fait que la vérification $V(x, c)$ s'exécute en temps polynomial et caractérise bien $x ∈ I^+$. On a $"P" ⊂ "NP" ⊂ "EXP"$.

      #underline[Exemple] : #pb("CLIQUE") appartient à NP avec pour certificat un ensemble de $k$ sommets (taille $cal(O)(|S| log |S|)$) dont on vérifie l'adjacence deux à deux en $cal(O)(k^2)$. À l'inverse, un mot $m ∈ cal(L)(G)$ ne peut pas servir de certificat pour la vacuité d'une grammaire, car le plus court mot engendré peut être de taille exponentielle en $|G|$.
    ],
  ),
  competence(
    "reduction-polynomiale",
    [Construire et justifier une réduction polynomiale et passer par un seuil],
    [
      $Π_1 = (I_1, I_1^+)$ se _réduit polynomialement_ à $Π_2 = (I_2, I_2^+)$ ($Π_1 scripts(≤)_p Π_2$) s'il existe une fonction $ρ : I_1 ⟶ I_2$ calculable en temps polynomial en $|x|$ telle que $∀ x ∈ I_1, thick x ∈ I_1^+ <==> ρ(x) ∈ I_2^+$. On a alors : si $Π_2 ∈ "P"$ alors $Π_1 ∈ "P"$, et si $Π_2 ∈ "NP"$ alors $Π_1 ∈ "NP"$. Un problème d'optimisation (ex. taille maximale d'une clique) se ramène à un problème de décision en ajoutant un _seuil_ $k$ en entrée (« existe-t-il une solution de coût au moins/au plus $k$ ? »).

      #underline[Exemple] : $#pb("STABLE") scripts(≤)_p #pb("CLIQUE")$ via $ρ(G, k) = (overline(G), k)$, où $overline(G)$ est le graphe complémentaire (construit en temps quadratique en $|S|$).
    ],
  ),
  competence(
    "np-completude",
    [Démontrer qu'un problème est NP-complet],
    [
      Un problème $Π$ est _NP-difficile_ si tout $Π' ∈ "NP"$ vérifie $Π' scripts(≤)_p Π$, et _NP-complet_ s'il appartient à NP et est NP-difficile. D'après le théorème de Cook-Levin (admis), #pb("SAT") est NP-complet. Pour montrer qu'un problème $Π$ est NP-complet, on procède en deux temps :
      + Montrer que $Π ∈ "NP"$ (certificat de taille polynomiale et vérificateur polynomial).
      + Montrer $Π' scripts(≤)_p Π$ depuis un problème NP-complet connu $Π'$ (comme #pb("SAT"), $3$-#pb("SAT") ou #pb("STABLE")), en vérifiant la complexité polynomiale de la réduction et les deux sens de l'équivalence.

      #underline[Exemple] : #pb("VERTEX-COVER") est dans NP (certificat : couverture $C$ de taille $k$) et $#pb("STABLE") scripts(≤)_p #pb("VERTEX-COVER")$ par $(G, k) ⟼ (G, n - k)$ pour $k ≤ n$, car $X$ est un stable si et seulement si $S ∖ X$ couvre toutes les arêtes.
    ],
  ),
)
