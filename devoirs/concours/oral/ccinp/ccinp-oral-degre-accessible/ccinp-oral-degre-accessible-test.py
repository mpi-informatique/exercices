"""Vérifier les implémentations C de l'exercice CCINP (degré maximum accessible)."""
from pathlib import Path
import os
import shlex
import subprocess
from tempfile import TemporaryDirectory

source = Path(__file__).with_name('ccinp-oral-degre-accessible-cor.c')
squelette = Path(__file__).with_name('degre_accessible.c')
with TemporaryDirectory() as dossier:
    executable = Path(dossier) / 'degre_accessible_test'
    commande = shlex.split(os.environ.get('CC', 'cc'))
    subprocess.run(
        commande + ['-std=c11', '-Wall', '-Wextra', '-Werror', '-DTEST', str(source), '-o', str(executable)],
        check=True,
    )
    subprocess.run([str(executable)], check=True)
    subprocess.run(
        commande + ['-std=c11', '-Wall', '-Wextra', '-Werror', str(squelette), '-o', str(Path(dossier) / 'squelette')],
        check=True,
    )
