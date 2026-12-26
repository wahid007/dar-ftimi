"""Où l'on range les visites : un seul fichier, tournee.db."""
import os
import sqlite3
from contextlib import contextmanager
from pathlib import Path

TABLE = """CREATE TABLE IF NOT EXISTS visites (
  id INTEGER PRIMARY KEY,
  jour TEXT NOT NULL,
  heure TEXT NOT NULL,
  personne TEXT NOT NULL,
  adresse TEXT NOT NULL,
  acces TEXT NOT NULL,
  depose_a TEXT
)"""


@contextmanager
def ouvrir():
    """Enregistre ce qui a changé, puis referme."""
    dossier = Path(os.environ.get("DONNEES", "donnees"))
    dossier.mkdir(exist_ok=True)
    base = sqlite3.connect(dossier / "tournee.db")
    base.row_factory = sqlite3.Row
    try:
        with base:
            base.execute(TABLE)
            yield base
    finally:
        base.close()
