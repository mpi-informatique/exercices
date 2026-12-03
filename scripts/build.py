#!/usr/bin/env python3
"""Compiler et vérifier la banque, en réutilisant les sorties à jour.

Point d'entrée utilisable directement ou depuis Just : déléguer la découverte
à sources.py, l'export à catalogue.py et lancer Typst et les tests.
"""

import argparse
from functools import lru_cache
import hashlib
import os
from pathlib import Path
import shutil
import subprocess
import sys

from ci import references
from sources import ROOT, ocaml_tests, pdf_filename, source_variants, sources, typst_command, variants

TYPST = os.environ.get('TYPST', 'typst')
OCAML = os.environ.get('OCAML', 'ocaml')
EXCLUDED = {'build', 'tmp', '__pycache__', 'node_modules', 'web', 'shared', 'worker'}
COMMON_INPUTS = ('lib', 'templates', 'nix', 'load.typ', 'typst.toml')


def run(command):
    print(' '.join(map(str, command)), flush=True)
    subprocess.run(list(map(str, command)), cwd=ROOT, check=True)


@lru_cache(maxsize=1)
def mpi_path():
    return subprocess.check_output(['ocamlfind', 'query', 'mpi-informatique'], cwd=ROOT, text=True).strip()


def test_ocaml(script):
    run([OCAML, '-I', mpi_path(), 'mpi.cma', '-I', script.parent, script])


def _hash_files(digest, paths):
    for file in sorted(paths):
        if any(part.startswith('.') or part in EXCLUDED for part in file.relative_to(ROOT).parts):
            continue
        if file.is_file():
            digest.update(file.relative_to(ROOT).as_posix().encode())
            digest.update(file.read_bytes())


def empreinte():
    digest = hashlib.sha256(subprocess.check_output([TYPST, '--version']))
    digest.update(os.environ.get('TYPST_PACKAGE_PATH', '').encode())
    _hash_files(digest, ROOT.rglob('*'))
    return digest.hexdigest()


@lru_cache(maxsize=1)
def empreinte_base():
    """Empreinte des outils et fichiers communs (lib, templates, load.typ)."""
    digest = hashlib.sha256(subprocess.check_output([TYPST, '--version']))
    digest.update(os.environ.get('TYPST_PACKAGE_PATH', '').encode())
    files = []
    for entry in COMMON_INPUTS:
        path = ROOT / entry
        if path.is_dir():
            files.extend(path.rglob('*'))
        elif path.is_file():
            files.append(path)
    _hash_files(digest, files)
    return digest.hexdigest()


def empreinte_source(source, base=None):
    """Empreinte limitée à la base commune et aux dépendances locales de la source."""
    digest = hashlib.sha256((base or empreinte_base()).encode())
    pending = [Path(source).as_posix()]
    visited = set()
    files = []
    while pending:
        current = pending.pop()
        if current in visited:
            continue
        visited.add(current)
        path = ROOT / current
        if path.is_file():
            files.append(path)
            pending.extend(references(ROOT, current) - visited)
    _hash_files(digest, files)
    return digest.hexdigest()


def compiler(source, output, signature, *inputs, exercice=False):
    output = ROOT / output
    cache = output.with_suffix('.sha256')
    cle = (signature or empreinte_source(source)) + repr((str(source), inputs, exercice))
    if output.is_file() and cache.is_file() and cache.read_text() == cle:
        return
    output.parent.mkdir(parents=True, exist_ok=True)
    command = typst_command(source, output, inputs, exercice=exercice, typst=TYPST)
    try:
        run(command)
    except subprocess.CalledProcessError:
        output.unlink(missing_ok=True)
        cache.unlink(missing_ok=True)
        raise
    cache.write_text(cle)


def documents(selection, signature=None, categorie=None):
    for source, kind in selection:
        if categorie and (kind == 'exercice') != (categorie == 'exercices'):
            continue
        for variante, inputs in source_variants(source, kind).items():
            compiler(source, Path('build') / Path(source).with_suffix('') / pdf_filename(source, variante, kind),
                     signature, *inputs, exercice=kind == 'exercice')


def tests():
    for script in ('test_package.py', 'test_sources.py', 'test_competences.py', 'test_ci.py', 'test_ocaml.py'):
        run([sys.executable, ROOT / 'lib/tests' / script])
    # Les tests restent à côté du code publié, sans liste de chemins à maintenir.
    for test in ocaml_tests():
        test_ocaml(test)
    for test in sorted(test for dossier in ('chapitres', 'devoirs') for test in (ROOT / dossier).rglob('*-test.py')):
        run([sys.executable, test])


def modeles(signature=None):
    for nom, source, exercice in (
        ('exercice', 'templates/exercice.typ', True),
        ('feuille', 'templates/feuille.typ', False),
        ('tp', 'templates/tp.typ', False),
        ('colle', 'templates/colle.typ', False),
        ('devoir', 'templates/devoir.typ', False),
        ('sujet-concours', 'templates/sujet-concours.typ', False),
    ):
        for corrige in (False, True):
            suffixe = '-cor' if corrige else ''
            compiler(source, f'build/templates/{nom}{suffixe}.pdf', signature,
                     'corrige=' + str(corrige).lower(), exercice=exercice)
    compiler('templates/competences.typ', 'build/templates/competences.pdf', signature)
    for nom, kind in (('cours', 'cours'), ('presentation', 'presentation'), ('cours-presentation', 'cours-presentation')):
        for variante, inputs in variants(kind).items():
            source = f'templates/{nom}.typ'
            compiler(source, Path('build/templates') / nom / pdf_filename(source, variante, kind), signature, *inputs)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('action', choices=('all', 'exercices', 'documents', 'catalogue', 'c', 'w', 'test', 'check', 'clean'))
    parser.add_argument('source', nargs='?')
    parser.add_argument('--variant', choices=('enonce', 'corrige', 'cours', 'presentation', 'competences'))
    args = parser.parse_args()
    os.chdir(ROOT)
    if args.action == 'clean':
        shutil.rmtree(ROOT / 'build', ignore_errors=True)
        return
    if args.action in ('c', 'w'):
        if not args.source:
            parser.error('Indiquer le chemin du fichier Typst.')
        source = (ROOT / args.source).resolve()
        selection = [(s, k) for s, k in sources() if (ROOT / s).resolve() == source]
        if not selection:
            parser.error('Source absente du catalogue ou hors du dépôt.')
        if args.action == 'w':
            relative, kind = selection[0]
            available = source_variants(relative, kind)
            variant = args.variant or ('corrige' if 'corrige' in available else next(iter(available)))
            if variant not in available:
                parser.error('Variantes disponibles : ' + ', '.join(available))
            run([sys.executable, ROOT / 'scripts/sources.py', '--typst', TYPST,
                 '--source', relative, '--output', str(Path('build') / Path(relative).with_suffix('') / pdf_filename(relative, variant, kind)),
                 '--variant', variant, '--watch'])
            return
    else:
        selection = list(sources())
    if args.action in ('all', 'exercices', 'documents', 'c', 'check'):
        documents(selection, None, args.action if args.action in ('exercices', 'documents') else None)
    if args.action in ('all', 'catalogue', 'check'):
        run([sys.executable, ROOT / 'scripts/catalogue.py', '--typst', TYPST, '--sortie', 'build/catalogue.json'])
    if args.action in ('test', 'check'):
        tests()
    if args.action == 'check':
        modeles(None)


if __name__ == '__main__':
    main()
