"""Vérifier les implémentations C et la suite de tests TP (degré maximum accessible)."""
from pathlib import Path
import os
import shlex
import subprocess
from tempfile import TemporaryDirectory

dossier_src = Path(__file__).parent
corrige = dossier_src / 'ccinp-oral-degre-accessible-cor.c'
squelette = dossier_src / 'degre_accessible.c'
tests = dossier_src / 'degre-accessible-tests.c'

with TemporaryDirectory() as dossier:
    commande = shlex.split(os.environ.get('CC', 'cc'))
    exe = Path(dossier) / 'degre_accessible_test'
    subprocess.run(
        commande + ['-std=c11', '-Wall', '-Wextra', '-Werror', '-DTEST', str(corrige), '-o', str(exe)],
        check=True,
    )
    subprocess.run([str(exe)], check=True)
    subprocess.run(
        commande + ['-std=c11', '-Wall', '-Wextra', '-Wno-unused-parameter', '-Werror', str(squelette), '-o', str(Path(dossier) / 'squelette')],
        check=True,
    )
    # Vérifier le harnais TP unifié avec le corrigé (3/3 PASS) et avec le squelette (compilation OK).
    runner_cor = Path(dossier) / 'run_cor.c'
    runner_cor.write_text(f'#define TP_TEST\n#include "{corrige.resolve()}"\n#include "{tests.resolve()}"\n')
    exe_tp = Path(dossier) / 'tp_cor'
    subprocess.run(commande + ['-std=c11', '-Wall', '-Wextra', '-Werror', str(runner_cor), '-o', str(exe_tp)], check=True)
    res = subprocess.run([str(exe_tp)], check=True, capture_output=True, text=True)
    lignes = [l for l in res.stdout.splitlines() if l.startswith('[TEST] PASS ')]
    assert len(lignes) == 3, res.stdout

    runner_skel = Path(dossier) / 'run_skel.c'
    runner_skel.write_text(
        f'#define TP_TEST\n#define main _tp_student_main\n#include "{squelette.resolve()}"\n#undef main\n#include "{tests.resolve()}"\n'
    )
    subprocess.run(commande + ['-std=c11', '-Wall', '-Wextra', '-Wno-unused-parameter', '-Werror', str(runner_skel), '-o', str(Path(dossier) / 'tp_skel')], check=True)
