"""Ce qui a marché un jour, et ne doit plus jamais marcher."""
import os
import unittest

from tests.test_tournee import EQUIPE, VISITE
from tournee.application import creer_application


class Attaques(unittest.TestCase):
    def setUp(self):
        self.site = creer_application().test_client()
        self.site.post("/tournee", data=VISITE, auth=EQUIPE)

    def test_le_calendrier_ne_s_ouvre_pas_sans_jeton(self):
        for adresse in ("/calendrier.ics", "/calendrier.ics?jeton=", "/calendrier.ics?jeton=au-hasard"):
            self.assertEqual(self.site.get(adresse).status_code, 401, adresse)

    def test_le_calendrier_ne_dit_ni_l_adresse_ni_la_cle(self):
        texte = self.site.get("/calendrier.ics?jeton=jeton-essai").text
        self.assertIn(VISITE["personne"], texte)
        self.assertNotIn(VISITE["adresse"], texte)
        self.assertNotIn(VISITE["acces"], texte)

    def test_regarder_un_lien_ne_change_rien(self):
        for adresse in ("/depose/1", "/tournee/1/depose"):
            self.assertIn(self.site.get(adresse, auth=EQUIPE).status_code, (404, 405), adresse)
        self.assertNotIn("Déposé à", self.site.get("/tournee", auth=EQUIPE).text)

    def test_une_page_de_demain_est_fermee_aussi(self):
        self.assertEqual(self.site.get("/une-page-de-demain").status_code, 401)

    def test_un_autre_site_ne_peut_pas_envoyer_le_formulaire(self):
        reponse = self.site.post("/tournee/1/depose", auth=EQUIPE, headers={"Sec-Fetch-Site": "cross-site"})
        self.assertEqual(reponse.status_code, 403)

    def test_sans_mot_de_passe_regle_le_site_ne_demarre_pas(self):
        garde = os.environ.pop("MOT_DE_PASSE")
        self.addCleanup(os.environ.__setitem__, "MOT_DE_PASSE", garde)
        with self.assertRaises(SystemExit):
            creer_application()


if __name__ == "__main__":
    unittest.main()
