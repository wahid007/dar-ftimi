// L'espace client : revoir sa demande, ou la retrouver avec son nom et son téléphone
import { reservation, retrouver } from "./pages.js";

export const espaceClient = (application, reserve, frein) => {
  application.get("/reservations/:jeton", async (demande, reponse, suite) => {
    const trouvee = await reserve.lire(demande.params.jeton);
    if (!trouvee) return suite();
    reponse.send(reservation(trouvee));
  });

  application.get("/retrouver", (_, reponse) => reponse.send(retrouver()));
  application.post("/retrouver", frein, async (demande, reponse) => {
    const { nom = "", telephone = "" } = demande.body ?? {};
    reponse.send(retrouver(await reserve.retrouver(String(nom).trim(), String(telephone).trim())));
  });
};
