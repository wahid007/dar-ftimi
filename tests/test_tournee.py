"""python -m unittest"""
import os
import tempfile
import unittest

os.environ["DONNEES"] = tempfile.mkdtemp()
os.environ["MOT_DE_PASSE"] = "essai"
os.environ["JETON_CALENDRIER"] = "jeton-essai"

from tournee.application import creer_application

EQUIPE = ("equipe", "essai")
VISITE = {"heure": "12:00", "personne": "Mme Essai", "adresse": "1, rue des Essais", "acces": "Sonner"}


class LaTournee(unittest.TestCase):
    def setUp(self):
        self.site = creer_application().test_client()

    def test_une_visite_ajoutee_apparait(self):
        self.assertEqual(self.site.post("/tournee", data=VISITE, auth=EQUIPE).status_code, 302)
        self.assertIn("Mme Essai", self.site.get("/tournee", auth=EQUIPE).text)

    def test_il_faut_le_mot_de_passe(self):
        self.assertEqual(self.site.get("/tournee").status_code, 401)


if __name__ == "__main__":
    unittest.main()
