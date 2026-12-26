"""Remplit la journée avec des visites inventées : python -m tournee.exemple"""
from tournee.application import aujourdhui
from tournee.base import ouvrir

VISITES = [
    ("11:45", "Mme Zohra", "4, rue des Andalous", "La clé est sous le pot bleu"),
    ("12:00", "M. Béchir", "12, quai du Vieux-Port", "Sonner deux fois, il entend mal"),
    ("12:15", "Mme Khadija", "7, impasse du Moulin", "Code de la porte : 4471"),
    ("12:30", "M. et Mme Hédi", "31, rue de la Kasbah", "La clé est chez l'épicier"),
    ("12:45", "Mme Latifa", "2, rue des Pêcheurs", "La porte reste ouverte jusqu'à 13 h"),
]

with ouvrir() as base:
    base.execute("DELETE FROM visites WHERE jour = ?", [aujourdhui()])
    base.executemany("INSERT INTO visites (jour, heure, personne, adresse, acces) VALUES (?, ?, ?, ?, ?)", [(aujourdhui(), *v) for v in VISITES])
print(f"{len(VISITES)} visites inventées pour aujourd'hui.")
