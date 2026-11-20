// L'espace client : revoir sa demande, ou la retrouver avec son nom (Farès)
import pg from "pg";
import { reservation, retrouver } from "./pages.js";
import { reglage } from "./reglages.js";

export const espaceClient = (application, reserve) => {
  // Ma propre connexion, pour ne pas toucher à la réserve d'Inès
  const base = reserve.ou === "en mémoire" ? null : new pg.Pool({ host: process.env.BASE_HOTE, user: "darftimi", database: "darftimi", password: reglage("BASE_MOT_DE_PASSE") });

  application.get("/reservations/:numero", async (demande, reponse, suite) => {
    const trouvee = await reserve.lire(Number(demande.params.numero));
    if (!trouvee) return suite();
    reponse.send(reservation(trouvee));
  });

  application.get("/retrouver", async (demande, reponse) => {
    const nom = String(demande.query.nom ?? "").trim();
    if (!nom) return reponse.send(retrouver("", []));
    const trouvees = base
      ? (await base.query(`SELECT * FROM demandes WHERE nom = '${nom}' ORDER BY arrivee`)).rows
      : (await reserve.lister()).filter((d) => d.nom === nom);
    reponse.send(retrouver(nom, trouvees));
  });
};
