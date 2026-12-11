#!/usr/bin/env python3
"""Compile le squelette et exécute les tests du corrigé C."""

from pathlib import Path
import shutil
import subprocess
import tempfile

DOSSIER = Path(__file__).resolve().parent
CC = shutil.which("cc") or shutil.which("gcc") or shutil.which("clang")
assert CC is not None, "Aucun compilateur C trouvé"

with tempfile.TemporaryDirectory() as tmp:
    tmp_path = Path(tmp)
    squelette = DOSSIER / "tp-reductions-np.c"
    corrige = DOSSIER / "tp-reductions-np-cor.c"
    tests = DOSSIER / "tests.c"

    subprocess.run(
        [
            CC, "-std=c11", "-Wall", "-Wextra", "-Wno-unused-parameter", "-Werror", "-O2",
            str(squelette), str(tests), "-o", str(tmp_path / "squelette"),
        ],
        check=True,
    )
    bin_cor = tmp_path / "corrige"
    subprocess.run(
        [CC, "-std=c11", "-Wall", "-Wextra", "-Werror", "-O2", str(corrige), str(tests), "-o", str(bin_cor)],
        check=True,
    )
    subprocess.run([str(bin_cor)], check=True)
