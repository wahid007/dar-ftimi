import { timingSafeEqual } from "node:crypto";
import { hostname } from "node:os";
import express from "express";
import { rateLimit } from "express-rate-limit";
import { espaceClient } from "./client.js";
import { enCsv } from "./export.js";
import { accueil, CHAMBRES, demandes, refus } from "./pages.js";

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

// Ce que le navigateur a le droit de faire avec nos pages : presque rien
const ENTETES = {
  "Content-Security-Policy": "default-src 'none'; style-src 'self'; form-action 'self'; base-uri 'none'; frame-ancestors 'none'",
  "X-Content-Type-Options": "nosniff",
  "Referrer-Policy": "no-referrer",
  "Permissions-Policy": "camera=(), geolocation=(), microphone=()",
  "Cache-Control": "no-store",
};

export const creerApplication = ({ reserve, motDePasse, version }) => {
  const application = express();
  application.disable("x-powered-by");
  application.use((demande, reponse, suite) => {
    reponse.on("finish", () => console.log(`${demande.method} ${demande.path.replace(/^\/reservations\/.*/, "/reservations/…")} ${reponse.statusCode}`));
    reponse.set(ENTETES);
    suite();
  });
  application.use(express.static("public"));
  application.use(express.urlencoded({ extended: false, limit: "10kb" }));

  // Dix essais par quart d'heure et par visiteur, puis il faut attendre
  const frein = (options) => rateLimit({ windowMs: 15 * 60_000, limit: 10, message: "Trop d'essais. Revenez dans un quart d'heure.\n", ...options });

  application.get("/", (_, reponse) => reponse.send(accueil({ version, machine: hostname() })));
  application.post("/demandes", async (demande, reponse) => {
    const lu = lireDemande(demande.body ?? {});
    if (lu.erreur) return reponse.status(400).send(refus(lu.erreur));
    reponse.redirect(303, `/reservations/${await reserve.ajouter(lu.demande)}`);
  });

  espaceClient(application, reserve, frein());

  // L'espace de Nadia : tout ce qui commence par /admin passe par ici, y compris les pages qui n'existent pas encore
  application.use("/admin", frein({ skipSuccessfulRequests: true }), (demande, reponse, suite) => {
    const recu = Buffer.from((demande.get("authorization") ?? "").replace(/^Basic /, ""), "base64");
    if (pareils(recu, Buffer.from(`nadia:${motDePasse}`))) return suite();
    if (recu.length > 0) console.log("Mot de passe refusé");
    reponse.status(401).set("WWW-Authenticate", 'Basic realm="Dar Ftimi"').type("text").send("Mot de passe demandé\n");
  });
  application.get("/admin/demandes", async (_, reponse) => reponse.send(demandes(await reserve.lister())));
  application.get("/admin/export", async (_, reponse) => reponse.attachment("demandes.csv").send(enCsv(await reserve.lister())));

  // Deux questions différentes : « es-tu vivant ? » et « peux-tu travailler ? »
  application.get("/sante", (_, reponse) => reponse.type("text").send("ok\n"));
  application.get("/pret", async (_, reponse) => ((await reserve.repond()) ? reponse.type("text").send("prêt\n") : reponse.status(503).type("text").send("la base ne répond pas\n")));

  application.use((_, reponse) => reponse.status(404).type("text").send("Page introuvable\n"));
  application.use((erreur, _demande, reponse, _suite) => {
    console.error(`Erreur : ${erreur.stack}`);
    reponse.status(500).type("text").send("Une erreur est survenue\n");
  });
  return application;
};
