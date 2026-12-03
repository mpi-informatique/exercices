#!/usr/bin/env python3
"""Générer un PDF de compétences pour une sélection de cours, ou actualiser l'index exercices→compétences."""

import argparse
import json
import os
from pathlib import Path
import subprocess
import sys

from catalogue import catalogue, exercices_par_competence
from sources import ROOT, has_competences, sources

TYPST = os.environ.get("TYPST", "typst")
INDEX_PATH = ROOT / "lib/exercices-competences.json"


def cours_avec_competences(root=ROOT):
    """Retourner {id_cours: chemin_competences_typ} pour tous les cours dotés d'une fiche de compétences."""
    result = {}
    for relative, kind in sources():
        if kind not in ("cours-presentation", "cours"):
            continue
        path = root / relative
        if not has_competences(path.read_text()):
            continue
        fiche = path.parent / "competences.typ"
        if fiche.is_file():
            result[path.stem] = fiche.relative_to(root).as_posix()
    return result


def resoudre_cours(noms, disponibles, root=ROOT):
    """Résoudre des identifiants de cours (avec ou sans préfixe `cours-`) ou chemins `competences.typ`."""
    chemins = []
    for nom in noms:
        if nom in disponibles:
            chemins.append(disponibles[nom])
        elif f"cours-{nom}" in disponibles:
            chemins.append(disponibles[f"cours-{nom}"])
        elif (root / nom).is_file():
            chemins.append((root / nom).resolve().relative_to(root.resolve()).as_posix())
        else:
            valides = ", ".join(sorted(disponibles))
            raise ValueError(f"Cours inconnu ou sans compétences : {nom} (disponibles : {valides})")
    return chemins


def ecrire_index(typst=TYPST, sortie=INDEX_PATH):
    """Actualiser `lib/exercices-competences.json` à partir des exercices publics."""
    index = exercices_par_competence(catalogue(typst))
    contenu = json.dumps(index, ensure_ascii=False, indent=2) + "\n"
    sortie.write_text(contenu, encoding="utf-8")
    return index


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("cours", nargs="*", help="Identifiants de cours (ex. cours-decidabilite ou decidabilite)")
    parser.add_argument("--titre", default="Compétences attendues", help="Titre du PDF généré")
    parser.add_argument("--niveau", default="MPI", help="Niveau affiché dans l'en-tête")
    parser.add_argument("--sortie", "-o", type=Path, default=Path("build/competences.pdf"), help="Chemin du PDF")
    parser.add_argument("--sans-programme", action="store_true", help="Masquer les extraits du programme officiel")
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
        parser.error("Indiquer au moins un cours, ou utiliser --lister / --index.")

    try:
        chemins = resoudre_cours(args.cours, disponibles)
    except ValueError as error:
        print(f"Erreur : {error}", file=sys.stderr)
        return 1

    sortie = args.sortie if args.sortie.is_absolute() else ROOT / args.sortie
    sortie.parent.mkdir(parents=True, exist_ok=True)
    cmd = [
        args.typst, "compile", "--root", str(ROOT), "--ignore-system-fonts",
        "--input", "titre=" + args.titre,
        "--input", "niveau=" + args.niveau,
        "--input", "programme=" + ("false" if args.sans_programme else "true"),
        "--input", "cours=" + json.dumps(chemins),
        str(ROOT / "templates/competences.typ"),
        str(sortie),
    ]
    print(" ".join(cmd), flush=True)
    subprocess.run(cmd, cwd=ROOT, check=True)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
