"""Vérifier le harnais de tests TP unifié (inférence de type) sur corrigé et squelette."""
from pathlib import Path
import os
import subprocess
from tempfile import TemporaryDirectory

dossier_src = Path(__file__).parent
corrige = dossier_src / 'tp-inference-type-cor.ml'
squelette = dossier_src / 'tp-inference-type.ml'
tests = dossier_src / 'tp-inference-type-tests.ml'
ocaml = os.environ.get('OCAML', 'ocaml')

with TemporaryDirectory() as dossier:
    run_cor = Path(dossier) / 'run_cor.ml'
    run_cor.write_text(corrige.read_text(encoding='utf-8') + '\n' + tests.read_text(encoding='utf-8'), encoding='utf-8')
    res_cor = subprocess.run([ocaml, str(run_cor)], check=True, capture_output=True, text=True)
    passes = [l for l in res_cor.stdout.splitlines() if l.startswith('[TEST] PASS ')]
    assert len(passes) == 6, res_cor.stdout

    run_skel = Path(dossier) / 'run_skel.ml'
    run_skel.write_text(squelette.read_text(encoding='utf-8') + '\n' + tests.read_text(encoding='utf-8'), encoding='utf-8')
    res_skel = subprocess.run([ocaml, str(run_skel)], capture_output=True, text=True)
    assert res_skel.returncode == 1, res_skel.stdout + res_skel.stderr
    fails = [l for l in res_skel.stdout.splitlines() if l.startswith('[TEST] FAIL ')]
    assert len(fails) == 6, res_skel.stdout + res_skel.stderr
