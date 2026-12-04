#!/usr/bin/env python3
"""Générer un PDF de compétences pour une sélection de cours, ou actualiser l'index exercices→compétences."""

import argparse
import json
import os
from pathlib import Path
import re
import subprocess
import sys

from catalogue import catalogue, exercices_par_competence
from sources import ROOT, has_competences, sources

TYPST = os.environ.get("TYPST", "typst")
INDEX_PATH = ROOT / "lib/exercices-competences.json"


def cours_avec_competences(root=ROOT):
    """Retourner {id_cours: chemin_cours_typ} pour tous les cours déclarant des compétences."""
    result = {}
    for relative, kind in sources():
        if kind not in ("cours-presentation", "cours"):
            continue
        path = root / relative
        if has_competences(path.read_text()):
            result[path.stem] = relative
    return result


def ordre_competences(root=ROOT):
    """Extraire l'ordre chronologique des identifiants dans `competences-programme` (`lib/meta.typ`)."""
    texte = re.sub(r"//.*", "", (root / "lib/meta.typ").read_text(encoding="utf-8"))
    bloc = re.search(r"#let\s+competences-programme\s*=\s*\((.*?)\)", texte, re.S)
    if not bloc:
        return {}
    return {cid: i for i, cid in enumerate(re.findall(r'"([^"]+)"', bloc.group(1)))}


def rang_cours(chemin, ordre, root=ROOT):
    """Position du premier identifiant de compétence du cours dans `competences-programme`."""
    texte = (root / chemin).read_text(encoding="utf-8")
    rangs = [ordre[cid] for cid in re.findall(r'competence\s*\(\s*"([^"]+)"', texte) if cid in ordre]
    return (min(rangs) if rangs else len(ordre), chemin)


def resoudre_cours(noms, disponibles, root=ROOT):
    """Résoudre des identifiants de cours, noms de dossiers de chapitres ou chemins `.typ`."""
    chemins = []
    ordre = ordre_competences(root)
    def ajouter(chemin):
        if chemin not in chemins:
            chemins.append(chemin)

    for nom in noms:
        if nom in disponibles:
            ajouter(disponibles[nom])
        elif f"cours-{nom}" in disponibles:
            ajouter(disponibles[f"cours-{nom}"])
        elif (root / nom).is_file():
            ajouter((root / nom).resolve().relative_to(root.resolve()).as_posix())
        else:
            dossier = nom.strip("/")
            prefixes = (f"chapitres/{dossier}/", f"{dossier}/")
            trouves = [chemin for _, chemin in disponibles.items() if chemin.startswith(prefixes)]
            if trouves:
                for chemin in sorted(trouves, key=lambda c: rang_cours(c, ordre, root)):
                    ajouter(chemin)
            else:
                valides = ", ".join(sorted(disponibles))
                raise ValueError(f"Cours ou dossier inconnu ou sans compétences : {nom} (disponibles : {valides})")
    return chemins


def sortie_par_defaut(noms):
    """Déduire `build/competences-<noms>.pdf` à partir des arguments."""
    slug = "-".join(Path(nom.strip("/")).stem.removeprefix("cours-") for nom in noms)
    return Path(f"build/competences-{slug}.pdf") if slug else Path("build/competences.pdf")


def ecrire_index(typst=TYPST, sortie=INDEX_PATH):
    """Actualiser `lib/exercices-competences.json` à partir des exercices publics."""
    index = exercices_par_competence(catalogue(typst))
    contenu = json.dumps(index, ensure_ascii=False, indent=2) + "\n"
    sortie.write_text(contenu, encoding="utf-8")
    return index


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("cours", nargs="*", help="Cours ou dossiers de chapitres (ex. logique decidabilite)")
    parser.add_argument("--titre", default="Compétences attendues", help="Titre du PDF généré")
    parser.add_argument("--niveau", default="MPI", help="Niveau affiché dans l'en-tête")
    parser.add_argument("--sortie", "-o", type=Path, default=None, help="Chemin du PDF (défaut : build/competences-<args>.pdf)")
    parser.add_argument("--url", default=None, help="URL personnalisée vers les exercices (sinon générée automatiquement)")
    parser.add_argument("--sans-url", action="store_true", help="Ne pas afficher le lien vers les exercices sur le site")
    parser.add_argument("--lister", action="store_true", help="Lister les cours disposant de compétences")
    parser.add_argument("--index", action="store_true", help="Actualiser lib/exercices-competences.json")
    parser.add_argument("--typst", default=TYPST, help="Exécutable Typst")
    args = parser.parse_args()

    if args.index:
        index = ecrire_index(args.typst)
        print(f"Index actualisé : {len(index)} compétence(s) reliée(s) à des exercices publics ({INDEX_PATH.relative_to(ROOT)}).")
        return 0

    disponibles = cours_avec_competences()
    if args.lister:
        for ident, chemin in sorted(disponibles.items()):
            print(f"{ident}\t{chemin}")
        return 0

    if not args.cours:
        parser.error("Indiquer au moins un cours ou dossier, ou utiliser --lister / --index.")

    try:
        chemins = resoudre_cours(args.cours, disponibles)
    except ValueError as error:
        print(f"Erreur : {error}", file=sys.stderr)
        return 1

    sortie_rel = args.sortie if args.sortie is not None else sortie_par_defaut(args.cours)
    sortie = sortie_rel if sortie_rel.is_absolute() else ROOT / sortie_rel
    sortie.parent.mkdir(parents=True, exist_ok=True)
    cmd = [
        args.typst, "compile", "--root", str(ROOT), "--ignore-system-fonts",
        "--input", "titre=" + args.titre,
        "--input", "niveau=" + args.niveau,
        "--input", "cours=" + json.dumps(chemins),
    ]
    if args.sans_url:
        cmd += ["--input", "url="]
    elif args.url is not None:
        cmd += ["--input", "url=" + args.url]
    cmd += [str(ROOT / "templates/competences.typ"), str(sortie)]
    print(" ".join(cmd), flush=True)
    subprocess.run(cmd, cwd=ROOT, check=True)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
