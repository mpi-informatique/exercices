#!/usr/bin/env python3
"""Repérer et compiler les sources par leur contenu, sans classement imposé."""

import argparse
from pathlib import Path
import re
import subprocess
from urllib.parse import quote

ROOT = Path(__file__).resolve().parents[1]
IGNORED = {"build", "lib", "templates", "ressources", "docs", "scripts", "tmp", "node_modules", "web", "shared", "worker"}


def mask(text, strings=True):
    """Ignorer commentaires et code brut, et par défaut les chaînes, sans déplacer les lignes."""
    result = list(text)
    i = 0
    while i < len(text):
        start = i
        if text.startswith("//", i):
            end = text.find("\n", i)
            i = len(text) if end < 0 else end
        elif text.startswith("/*", i):
            i += 2
            depth = 1
            while i < len(text) and depth:
                if text.startswith("/*", i):
                    depth += 1
                    i += 2
                elif text.startswith("*/", i):
                    depth -= 1
                    i += 2
                else:
                    i += 1
        elif text[i] == '`':
            while i < len(text) and text[i] == '`':
                i += 1
            fence = text[start:i]
            end = text.find(fence, i)
            i = len(text) if end < 0 else end + len(fence)
        elif text[i] == '"':
            i += 1
            while i < len(text):
                if text[i] == '\\':
                    i += 2
                elif text[i] == '"':
                    i += 1
                    break
                else:
                    i += 1
            if not strings:
                continue
        else:
            i += 1
            continue
        result[start:i] = ['\n' if c == '\n' else ' ' for c in text[start:i]]
    return ''.join(result)


def classify(text, source):
    code = mask(text)
    # Le contenu détermine le type, quel que soit le dossier.
    for template, kind in (("cours-et-presentation", "cours-presentation"), ("cours", "cours"), ("presentation", "presentation")):
        if re.search(r'#show\s*:\s*' + template + r'\.with\s*\(', code):
            return kind
    if re.search(r'#show\s*:\s*feuille-competences\.with\s*\(', code):
        return "competences"
    if re.search(r'#show\s*:\s*feuille\.with\s*\(', code):
        return "document"
    reexports = any(re.fullmatch(r'(?:ex|[\w-]+\s+as\s+ex)', member.strip())
                    for match in re.finditer(r'#import\s+:\s*([^\n]+)', code)
                    for member in match[1].split(','))
    if re.search(r'#let\s+ex\s*=', code) or reexports:
        return "exercice"
    return None


def has_competences(text):
    """Indiquer si un cours déclare un argument `competences:` non nul dans sa règle `show`."""
    code = mask(text)
    match = re.search(r'#show\s*:\s*(?:cours-et-presentation|cours)\.with\s*\(', code)
    if not match:
        return False
    depth, i = 1, match.end()
    while i < len(code) and depth:
        if code[i] == '(':
            depth += 1
        elif code[i] == ')':
            depth -= 1
        i += 1
    args = code[match.end():i - 1]
    arg = re.search(r'\bcompetences\s*:\s*([^\s,)]+)', args)
    return bool(arg and arg.group(1) != 'none')


def variants(kind, competences=False):
    """Les sorties d'une source et les paramètres de compilation correspondants."""
    if kind == 'cours-presentation':
        result = {'cours': ('format=cours', 'corrige=false'), 'corrige': ('format=cours', 'corrige=true'), 'presentation': ('format=presentation', 'corrige=false')}
        if competences:
            result['competences'] = ('format=competences', 'corrige=false')
        return result
    if kind == 'cours':
        result = {'cours': ('corrige=false',), 'corrige': ('corrige=true',)}
        if competences:
            result['competences'] = ('format=competences', 'corrige=false')
        return result
    if kind == 'presentation':
        return {'presentation': ()}
    if kind == 'competences':
        return {'enonce': ()}
    return {'enonce': ('corrige=false',), 'corrige': ('corrige=true',)}


def source_variants(source, kind, root=ROOT):
    """Variantes d'une source donnée, incluant `competences` si le cours en définit."""
    if kind in ('cours-presentation', 'cours'):
        return variants(kind, competences=has_competences((root / source).read_text()))
    return variants(kind)


def pdf_filename(source, variant, kind=None):
    """Nom de PDF commun à la compilation, à la surveillance et aux exports."""
    stem = Path(source).stem
    if variant == 'competences':
        return f'competences-{stem.removeprefix("cours-")}.pdf'
    if kind == 'cours-presentation':
        prefix = 'presentation' if variant == 'presentation' else 'cours'
        return f'{prefix}-{stem.removeprefix("cours-")}' + ('-cor' if variant == 'corrige' else '') + '.pdf'
    return stem + ('-cor' if variant == 'corrige' else '') + '.pdf'


def document_url(source):
    """Adresse publique d'une source de la banque ; les modèles et tests n'ont pas de page."""
    source = Path(source)
    if any(part.startswith('.') or part in IGNORED for part in source.parts[:-1]):
        return ''
    return f'https://mpi-informatique.github.io/exercices/{quote(source.stem)}/'


def sources():
    for file in sorted(ROOT.rglob("*.typ")):
        relative = file.relative_to(ROOT)
        if any(p.startswith('.') or p in IGNORED for p in relative.parts[:-1]):
            continue
        if not file.resolve().is_relative_to(ROOT):
            raise ValueError(f"Source hors de la banque : {relative}")
        kind = classify(file.read_text(), relative.as_posix())
        if kind:
            yield relative.as_posix(), kind


def ocaml_tests(root=ROOT, directories=('chapitres', 'devoirs')):
    """Lister les tests OCaml : *-test.ml en priorité, sinon les *-cor.ml autonomes."""
    result = []
    for directory in directories:
        base = root / directory
        if not base.is_dir():
            continue
        result.extend(base.rglob('*-test.ml'))
        for script in base.rglob('*-cor.ml'):
            prefix = script.name.removesuffix('-cor.ml')
            if (script.with_name(prefix + '-test.ml').is_file()
                    or script.with_name(prefix + '-support.ml').is_file()):
                continue
            result.append(script)
    return sorted(result)


def typst_command(source, output, inputs=(), *, exercice=False, typst='typst', watch=False, root=ROOT):
    """Construire la commande Typst commune à la compilation et à la surveillance."""
    relative = Path(source).as_posix()
    command = [typst, 'watch' if watch else 'compile', '--root', str(root), '--ignore-system-fonts']
    command += ['--input', 'url-document=' + document_url(relative)]
    for value in inputs:
        command += ['--input', value]
    if exercice:
        command += ['--input', 'exercice=/' + relative, str(root / 'templates/fiche.typ')]
    else:
        command.append(str(root / relative))
    return command + [str(output)]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--list', choices=['exercices', 'documents', 'all'])
    parser.add_argument('--source')
    parser.add_argument('--output')
    parser.add_argument('--variant', choices=['enonce', 'corrige', 'cours', 'presentation', 'competences'])
    parser.add_argument('--typst', default='typst')
    parser.add_argument('--watch', action='store_true')
    args = parser.parse_args()
    if args.list:
        for source, kind in sources():
            if args.list == 'all' or (args.list == 'exercices') == (kind == 'exercice'):
                print(source)
        return
    source = (ROOT / args.source).resolve()
    if not source.is_relative_to(ROOT) or not source.is_file():
        parser.error('La source doit rester dans la banque.')
    relative = source.relative_to(ROOT).as_posix()
    text = source.read_text()
    kind = classify(text, relative)
    if not kind:
        parser.error('Source non reconnue : exporter ex ou utiliser un modèle de document.')
    available = variants(kind, competences=has_competences(text))
    variant = args.variant or next(iter(available))
    if variant not in available:
        parser.error('Variantes disponibles : ' + ', '.join(available))
    output = ROOT / args.output
    output.parent.mkdir(parents=True, exist_ok=True)
    command = typst_command(relative, output, available[variant], exercice=kind == 'exercice',
                            typst=args.typst, watch=args.watch)
    return subprocess.call(command)


if __name__ == '__main__':
    raise SystemExit(main())
