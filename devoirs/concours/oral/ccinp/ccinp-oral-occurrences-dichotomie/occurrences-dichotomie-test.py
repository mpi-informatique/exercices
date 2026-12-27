"""Vérifier le corrigé et la compilation du squelette C (occurrences par dichotomie)."""
from pathlib import Path
import os
import shlex
import subprocess
from tempfile import TemporaryDirectory

dossier_src = Path(__file__).parent
corrige = dossier_src / 'occurrences-dichotomie-cor.c'
squelette = dossier_src / 'exercice_b_4.c'
with TemporaryDirectory() as dossier:
    commande = shlex.split(os.environ.get('CC', 'cc'))
    exe = Path(dossier) / 'test_cor'
    subprocess.run(commande + ['-std=c11', '-Wall', '-Wextra', '-Werror', str(corrige), '-o', str(exe)], check=True)
    subprocess.run([str(exe)], check=True)
    subprocess.run(commande + ['-std=c11', '-Wall', str(squelette), '-o', str(Path(dossier) / 'squelette')], check=True)
