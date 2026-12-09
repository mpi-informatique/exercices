# Consignes propres au dépôt `exercices`

En présence du workspace parent, appliquer les [consignes communes](../AGENTS.md) et ses skills (`redaction-pedagogique`, `creation-exercice`, `relecture-contenu`, `conversion-cours`, `typst`).

## Références locales

- Commandes, Nix, utilisation du package : [Guide utilisateur](docs/utilisation.md)
- Périmètre officiel MP2I–MPI : [Programme](docs/programme.md)
- API Typst de la banque : commentaires `///` dans `lib/` et modèles de `templates/`

## Bibliothèque et outillage

- Documenter les fonctions Typst dans les commentaires `///` de `lib/` sans recopier leur fonctionnement dans les consignes. Réutiliser les utilitaires existants de `lib/` (`colonnes-cours`, `formules-reparties`, `liste-cours`…) et préférer des noms courts et explicites sans suffixe de contexte inutile (`commentaire` plutôt que `commentaire-algorithme`).
- Lors de l'ajout ou modification d'une commande Typst utile à la rédaction, actualiser son snippet dans `../vscode-mpi-exercices/snippets/typst.json` et le README de l'extension selon [../vscode-mpi-exercices/AGENTS.md](../vscode-mpi-exercices/AGENTS.md).
- **Site web** : pour tout changement du site, de l'export ou de la compilation navigateur, relancer avec `just web-stop` puis `just web` et vérifier dans le navigateur intégré.

Les commandes se lancent depuis la racine du dépôt (`nix develop . -c just …` si Just manque, `just --list` pour la liste).
