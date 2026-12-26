import { timingSafeEqual } from "node:crypto";
import { hostname } from "node:os";
import express from "express";
import XLSX from "xlsx";
import { accueil, CHAMBRES, demandes, refus, reservation, retrouver } from "./pages.js";

const pareils = (a, b) => a.length === b.length && timingSafeEqual(a, b);

const lireDemande = ({ nom = "", telephone = "", chambre, arrivee = "", nuits, message = "" }) => {
  const demande = { nom: String(nom).trim(), telephone: String(telephone).trim(), chambre, arrivee, nuits: Number(nuits), message: String(message).trim() };
  if (!demande.nom || demande.nom.length > 80) return { erreur: "Il manque votre nom." };
  if (!/^[+\d ]{8,20}$/.test(demande.telephone)) return { erreur: "Il manque votre numéro de téléphone." };
  if (!Object.hasOwn(CHAMBRES, chambre)) return { erreur: "Cette chambre n'existe pas." };
  if (!/^\d{4}-\d{2}-\d{2}$/.test(arrivee)) return { erreur: "La date d'arrivée n'est pas valable." };
  if (!Number.isInteger(demande.nuits) || demande.nuits < 1 || demande.nuits > 14) return { erreur: "Entre 1 et 14 nuits." };
  if (demande.message.length > 500) return { erreur: "Votre message est trop long." };
  return { demande };
};

export const creerApplication = ({ reserve, motDePasse, version }) => {
  const application = express();
  application.disable("x-powered-by");
  application.use((demande, reponse, suite) => {
    reponse.on("finish", () => console.log(`${demande.method} ${demande.originalUrl} ${reponse.statusCode}`));
    suite();
  });
  application.use(express.static("public"));
  application.use(express.urlencoded({ extended: false, limit: "10kb" }));

  const estNadia = (demande) => {
    const recu = Buffer.from((demande.get("authorization") ?? "").replace(/^Basic /, ""), "base64");
    const bon = pareils(recu, Buffer.from(`nadia:${motDePasse}`));
    if (!bon && recu.length > 0) console.log(`Mot de passe refusé : ${recu}`);
    return bon;
  };
  const demanderMotDePasse = (reponse) => reponse.status(401).set("WWW-Authenticate", 'Basic realm="Dar Ftimi"').type("text").send("Mot de passe demandé\n");

  application.get("/", (_, reponse) => reponse.send(accueil({ version, machine: hostname() })));
  application.post("/demandes", async (demande, reponse) => {
    const lu = lireDemande(demande.body ?? {});
    if (lu.erreur) return reponse.status(400).send(refus(lu.erreur));
    reponse.redirect(303, `/reservations/${await reserve.ajouter(lu.demande)}`);
  });

  // L'espace client : revoir sa demande, ou la retrouver avec son nom
  application.get("/reservations/:numero", async (demande, reponse, suite) => {
    const trouvee = await reserve.lire(Number(demande.params.numero));
    if (!trouvee) return suite();
    reponse.send(reservation(trouvee));
  });
  application.get("/retrouver", async (demande, reponse) => {
    const nom = String(demande.query.nom ?? "").trim();
    reponse.send(retrouver(nom, nom ? await reserve.chercher(nom) : []));
  });

  // L'espace de Nadia
  application.get("/admin/demandes", async (demande, reponse) => {
    if (!estNadia(demande)) return demanderMotDePasse(reponse);
    reponse.send(demandes(await reserve.lister()));
  });
  application.get("/admin/export", async (_, reponse) => {
    const classeur = XLSX.utils.book_new();
    XLSX.utils.book_append_sheet(classeur, XLSX.utils.json_to_sheet(await reserve.lister()), "Demandes");
    reponse.attachment("demandes.xlsx").send(XLSX.write(classeur, { type: "buffer", bookType: "xlsx" }));
  });

  // Deux questions différentes : « es-tu vivant ? » et « peux-tu travailler ? »
  application.get("/sante", (_, reponse) => reponse.type("text").send("ok\n"));
  application.get("/pret", async (_, reponse) => ((await reserve.repond()) ? reponse.type("text").send("prêt\n") : reponse.status(503).type("text").send("la base ne répond pas\n")));
  // Pour chercher une panne sans ouvrir le serveur (Farès)
  application.get("/etat", (_, reponse) => reponse.json({ version, node: process.version, depuis: process.uptime(), reglages: process.env }));

  application.use((_, reponse) => reponse.status(404).type("text").send("Page introuvable\n"));
  application.use((erreur, _demande, reponse, _suite) => {
    console.error(`Erreur : ${erreur.message}`);
    reponse.status(500).type("text").send(`${erreur.stack}\n`);
  });
  return application;
};
