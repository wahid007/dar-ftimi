import { creerApplication } from "./application.js";
import { reglage } from "./reglages.js";
import { ouvrirReserve } from "./reserve.js";

const port = Number(process.env.PORT ?? 3000);
const version = process.env.VERSION ?? "locale";
const motDePasse = reglage("ADMIN_MOT_DE_PASSE");
if (!motDePasse) {
  console.error("Réglage manquant : ADMIN_MOT_DE_PASSE");
  process.exit(1);
}

let reserve;
try {
  reserve = await ouvrirReserve(process.env.BASE_HOTE, reglage("BASE_MOT_DE_PASSE"));
} catch (erreur) {
  console.error(`La base ne répond pas : ${erreur.message || erreur.code}`);
  process.exit(1);
}

const serveur = creerApplication({ reserve, motDePasse, version }).listen(port, () =>
  console.log(`Dar Ftimi, version ${version}, écoute sur le port ${port}. Demandes gardées ${reserve.ou}.`),
);

// « docker stop » envoie SIGTERM : on finit les visites en cours, puis on s'arrête
process.on("SIGTERM", () => {
  console.log("Arrêt demandé : je finis les visites en cours.");
  serveur.close(async () => {
    await reserve.fermer();
    process.exit(0);
  });
});
