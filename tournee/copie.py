"""La copie de la base, pour les sauvegardes.

python -m tournee.copie > copie.db             sortir une copie complète, même pendant une visite
python -m tournee.copie remettre < copie.db    remettre une copie
python -m tournee.copie compter                combien de visites, en tout ?
"""
import sqlite3
import sys
import tempfile
from pathlib import Path

from tournee.base import ouvrir

COMBIEN = "SELECT count(*) FROM visites"

with tempfile.TemporaryDirectory(dir="/dev/shm") as dossier, ouvrir() as base:
    fichier = Path(dossier) / "copie.db"
    base.commit()
    match sys.argv[1:]:
        case ["compter"]:
            print(base.execute(COMBIEN).fetchone()[0])
        case ["remettre"]:
            fichier.write_bytes(sys.stdin.buffer.read())
            copie = sqlite3.connect(fichier)
            copie.execute(COMBIEN)  # un fichier abîmé s'arrête ici, avant de toucher à la base
            copie.backup(base)
        case _:
            copie = sqlite3.connect(fichier)
            base.backup(copie)
            copie.close()
            sys.stdout.buffer.write(fichier.read_bytes())
