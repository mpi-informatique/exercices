"""Vérifier le corrigé C et le squelette du TP sac à dos glouton."""
from pathlib import Path
import os
import shlex
import subprocess
from tempfile import TemporaryDirectory

dossier_src = Path(__file__).parent
corrige = dossier_src / 'sac-a-dos-glouton-cor.c'
squelette = dossier_src / 'sac_a_dos.c'
with TemporaryDirectory() as dossier:
    commande = shlex.split(os.environ.get('CC', 'cc'))
    exe_test = Path(dossier) / 'test_cor'
    subprocess.run(commande + ['-std=c11', '-Wall', '-Wextra', '-Werror', '-DTEST', str(corrige), '-o', str(exe_test)], check=True)
    subprocess.run([str(exe_test)], check=True)

    exe_cli = Path(dossier) / 'sac_cli'
    subprocess.run(commande + ['-std=c11', '-Wall', '-Wextra', '-Werror', str(corrige), '-o', str(exe_cli)], check=True)
    res = subprocess.run([str(exe_cli)], input='3 10\n60 45 45\n6 5 5\n', text=True, capture_output=True, check=True)
    assert 'Indicateurs : 1 0 0' in res.stdout, res.stdout
    assert 'Valeur : 60' in res.stdout, res.stdout
    assert 'Poids : 6' in res.stdout, res.stdout

    subprocess.run(commande + ['-std=c11', '-Wall', '-Wextra', '-Werror', str(squelette), '-o', str(Path(dossier) / 'squelette')], check=True)
