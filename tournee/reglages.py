"""Un réglage vient de l'environnement (NOM), ou d'un fichier dont NOM_FILE donne le chemin."""
import os
from pathlib import Path


def reglage(nom):
    fichier = os.environ.get(f"{nom}_FILE")
    valeur = Path(fichier).read_text().strip() if fichier else os.environ.get(nom, "")
    if not valeur:
        raise SystemExit(f"Réglage manquant : {nom}")  # une porte sans serrure ne doit pas s'ouvrir
    return valeur
