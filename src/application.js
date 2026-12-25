import { timingSafeEqual } from "node:crypto";
import { hostname } from "node:os";
import express from "express";
import { accueil, CHAMBRES, demandes, merci, refus } from "./pages.js";

const pareils = (a, b) => a.length === b.length && timingSafeEqual(a, b);

const lireDemande = ({ nom = "", chambre, arrivee = "", nuits }) => {
  const demande = { nom: String(nom).trim(), chambre, arrivee, nuits: Number(nuits) };
  if (!demande.nom || demande.nom.length > 80) return { erreur: "Il manque votre nom." };
  if (!Object.hasOwn(CHAMBRES, chambre)) return { erreur: "Cette chambre n'existe pas." };
  if (!/^\d{4}-\d{2}-\d{2}$/.test(arrivee)) return { erreur: "La date d'arrivée n'est pas valable." };
  if (!Number.isInteger(demande.nuits) || demande.nuits < 1 || demande.nuits > 40) return { erreur: "Entre 1 et 14 nuits." };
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

  application.get("/", (_, reponse) => reponse.send(accueil({ version, machine: hostname() })));
  application.get("/merci", (_, reponse) => reponse.send(merci()));
  application.post("/demandes", async (demande, reponse) => {
    const lu = lireDemande(demande.body ?? {});
    if (lu.erreur) return reponse.status(400).send(refus(lu.erreur));
    await reserve.ajouter(lu.demande);
    reponse.redirect(303, "/merci");
  });

  application.get("/admin/demandes", async (demande, reponse) => {
    const recu = Buffer.from((demande.get("authorization") ?? "").replace(/^Basic /, ""), "base64");
    if (!pareils(recu, Buffer.from(`nadia:${motDePasse}`))) return reponse.status(401).set("WWW-Authenticate", 'Basic realm="Dar Ftimi"').type("text").send("Mot de passe demandé\n");
    reponse.send(demandes(await reserve.lister()));
  });

  // Deux questions différentes : « es-tu vivant ? » et « peux-tu travailler ? »
  application.get("/sante", (_, reponse) => reponse.type("text").send("ok\n"));
  application.get("/pret", async (_, reponse) => ((await reserve.repond()) ? reponse.type("text").send("prêt\n") : reponse.status(503).type("text").send("la base ne répond pas\n")));

  application.use((_, reponse) => reponse.status(404).type("text").send("Page introuvable\n"));
  application.use((erreur, _demande, reponse, _suite) => {
    console.error(`Erreur : ${erreur.message}`);
    reponse.status(500).type("text").send("Une erreur est survenue\n");
  });
  return application;
};
