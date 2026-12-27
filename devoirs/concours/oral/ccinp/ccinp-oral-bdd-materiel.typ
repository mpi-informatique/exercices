#import "/load.typ": exercice, question

#let ex = exercice(
  meta: (
    titre: "Base de données de fabricants de matériel informatique",
    chapitres: ("bases-de-donnees",),
    langages: ("SQL",),
    difficulte: 2,
    niveaux: ("MP2I", "MPI"),
    concours: (nom: "CCINP", annee: 2022, filiere: "MPI", oral: true),
    mots-cles: ("SQL", "clé primaire", "clé étrangère", "jointure", "agrégation", "différence"),
  ),
)[
  On considère le schéma de base de données suivant, qui décrit un ensemble de fabricants de matériel informatique, les matériels qu'ils vendent, leurs clients et ce qu'achètent leurs clients. Les attributs des clés primaires des six premières relations sont soulignés.

  - `Production`(#underline[`NomFabricant`], #underline[`Modele`])
  - `Ordinateur`(#underline[`Modele`], `Frequence`, `Ram`, `Dd`, `Prix`)
  - `Portable`(#underline[`Modele`], `Frequence`, `Ram`, `Dd`, `Ecran`, `Prix`)
  - `Imprimante`(#underline[`Modele`], `Couleur`, `Type`, `Prix`)
  - `Fabricant`(#underline[`Nom`], `Adresse`, `NomPatron`)
  - `Client`(#underline[`Num`], `Nom`, `Prenom`)
  - `Achat`(`NumClient`, `NomFabricant`, `Modele`, `Quantite`)

  Chaque client possède un numéro unique connu de tous les fabricants. La relation `Production` donne pour chaque fabricant l'ensemble des modèles fabriqués par ce fabricant. Deux fabricants différents peuvent proposer le même matériel. La relation `Ordinateur` donne pour chaque modèle d'ordinateur la vitesse du processeur (en Hz), les tailles de la RAM et du disque dur (en Go) et le prix de l'ordinateur (en €). La relation `Portable`, en plus des attributs précédents, comporte la taille de l'écran (en pouces). La relation `Imprimante` indique pour chaque modèle d'imprimante si elle imprime en couleur (vrai/faux), le type d'impression (laser ou jet d'encre) et le prix (en €). La relation `Fabricant` stocke les nom et adresse de chaque fabricant, ainsi que le nom de son patron. La relation `Client` stocke les noms et prénoms de tous les clients de tous les fabricants. Enfin la relation `Achat` regroupe les quadruplets (client $c$, fabricant $f$, modèle $m$, quantité $q$) tels que le client de numéro $c$ a acheté $q$ fois le modèle $m$ au fabricant de nom $f$. On suppose que l'attribut `Quantite` est toujours strictement positif.

  #question[
    Proposer une clé primaire pour la relation `Achat` et indiquer ses conséquences en termes de modélisation.
  ][
    La clé primaire naturelle est le triplet `(NumClient, NomFabricant, Modele)`. Elle impose qu'il existe au plus un tuple par client, fabricant et modèle : si un même client rachète ultérieurement le même modèle au même fabricant, on ne crée pas de nouvelle ligne, mais on incrémente l'attribut `Quantite` (on ne conserve donc pas l'historique détaillé ni les dates des achats distincts).

    #underline[Remarque] : si l'on souhaitait conserver séparément plusieurs achats successifs d'un même modèle par un même client chez le même fabricant, il faudrait ajouter un attribut (par exemple un numéro d'achat `NumAchat` ou une date) dans la clé primaire.
  ]

  #question[
    Identifier l'ensemble des clés étrangères éventuelles de chaque table.
  ][
    - Dans `Production` : `NomFabricant` référence `Fabricant(Nom)`. En revanche, `Modele` ne peut pas être déclaré comme une clé étrangère SQL standard car un modèle appartient à l'une des trois tables `Ordinateur`, `Portable` ou `Imprimante`.
    - Dans `Achat` :
      - `NumClient` référence `Client(Num)`
      - `(NomFabricant, Modele)` référence `Production(NomFabricant, Modele)` (ce qui garantit qu'un client n'achète un modèle qu'à un fabricant qui le produit effectivement, et à défaut `NomFabricant` référence au moins `Fabricant(Nom)`)
    - Les tables `Ordinateur`, `Portable`, `Imprimante`, `Fabricant` et `Client` ne comportent aucune clé étrangère.
  ]

  #question[
    Donner en SQL des requêtes répondant aux questions suivantes :
    + Quels sont les numéros de modèles des matériels (ordinateur, portable ou imprimante) fabriqués par l'entreprise de nom `Durand` ?
    + Quels sont les noms et adresses des fabricants produisant des portables dont le disque dur a une capacité d'au moins $500$ Go ?
    + Quels sont les noms des fabricants qui produisent au moins $10$ modèles différents d'imprimantes ?
    + Quels sont les numéros des clients n'ayant acheté aucune imprimante ?
  ][
    + ```sql
      SELECT Modele
      FROM Production
      WHERE NomFabricant = 'Durand';
      ```
    + ```sql
      SELECT DISTINCT F.Nom, F.Adresse
      FROM Fabricant AS F
      JOIN Production AS P ON F.Nom = P.NomFabricant
      JOIN Portable AS Po ON P.Modele = Po.Modele
      WHERE Po.Dd >= 500;
      ```
    + ```sql
      SELECT P.NomFabricant
      FROM Production AS P
      JOIN Imprimante AS I ON P.Modele = I.Modele
      GROUP BY P.NomFabricant
      HAVING COUNT(*) >= 10;
      ```
      *(Comme `(NomFabricant, Modele)` est clé primaire de `Production`, tous les couples `(NomFabricant, Modele)` sont distincts et `COUNT(*)` compte bien le nombre de modèles différents d'imprimantes produits par chaque fabricant.)*
    + ```sql
      SELECT Num
      FROM Client
      EXCEPT
      SELECT A.NumClient
      FROM Achat AS A
      JOIN Imprimante AS I ON A.Modele = I.Modele;
      ```
      *(On peut aussi utiliser `WHERE Num NOT IN (SELECT A.NumClient FROM Achat AS A JOIN Imprimante AS I ON A.Modele = I.Modele)` ou `NOT EXISTS`.)*
  ]
]
