"""Vérifier la cohérence entre lib/meta.typ, les fiches de compétences et lib/exercices-competences.json."""
import json
import os
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts"))
from catalogue import catalogue, exercices_par_competence
from competences import INDEX_PATH, cours_avec_competences, resoudre_cours

TYPST = os.environ.get("TYPST", "typst")


def eval_typst(expr):
    result = subprocess.run(
        [TYPST, "eval", "--root", str(ROOT), "--ignore-system-fonts", expr],
        cwd=ROOT, check=True, capture_output=True, text=True,
    )
    return json.loads(result.stdout)


declarees = eval_typst('import "/lib/meta.typ": competences-programme; competences-programme')
assert len(declarees) == len(set(declarees)), "Identifiants dupliqués dans competences-programme"

disponibles = cours_avec_competences()
assert disponibles, "Aucun cours doté de compétences trouvé"

vues = []
for ident, chemin in sorted(disponibles.items()):
    ids = eval_typst(f'import "/{chemin}": competences; competences.liste.map(c => c.id)')
    vues.extend(ids)

assert len(vues) == len(set(vues)), f"Compétence définie dans plusieurs cours : {vues}"
assert set(vues) == set(declarees), (
    f"Écart entre lib/meta.typ et les cours : "
    f"manquantes={sorted(set(declarees) - set(vues))}, inconnues={sorted(set(vues) - set(declarees))}"
)

attendu = exercices_par_competence(catalogue(TYPST))
actuel = json.loads(INDEX_PATH.read_text(encoding="utf-8"))
assert actuel == attendu, "lib/exercices-competences.json n'est pas à jour : lancer `just competences --index`"

premier = next(iter(sorted(disponibles)))
assert resoudre_cours([premier, premier.removeprefix("cours-")], disponibles) == [disponibles[premier]]
assert resoudre_cours(["logique", "decidabilite"], disponibles) == [
    disponibles["cours-logique-propositionnelle"],
    disponibles["cours-deduction-naturelle"],
    disponibles["cours-logique-premier-ordre"],
    disponibles["cours-decidabilite"],
]
assert eval_typst('import "/lib/competences.typ": url-competences; url-competences(("a",))') == "https://mpi-informatique.github.io/exercices/?type=exercice,td,concours&competences=a&code=0"
assert eval_typst('import "/lib/competences.typ": url-competences; url-competences(("a",), code: true)') == "https://mpi-informatique.github.io/exercices/?type=exercice,td,concours&competences=a"
print(f"Compétences vérifiées : {len(disponibles)} cours, {len(vues)} compétences, {len(actuel)} reliées à des exercices publics.")
