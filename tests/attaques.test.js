// Les attaques qui ont marché un jour. Elles restent ici pour ne plus jamais marcher.
import assert from "node:assert/strict";
import { after, before, test } from "node:test";
import { creerApplication } from "../src/application.js";
import { enCsv } from "../src/export.js";
import { ouvrirReserve } from "../src/reserve.js";

const { BASE_HOTE, BASE_MOT_DE_PASSE } = process.env;
const nadia = { authorization: `Basic ${Buffer.from("nadia:essai").toString("base64")}` };
let serveur, adresse, reserve;
const envoyer = (champs) => fetch(`${adresse}/demandes`, { method: "POST", body: new URLSearchParams({ nom: "Rania", telephone: "+216 20 000 005", chambre: "oasis", arrivee: "2027-05-01", nuits: "2", ...champs }), redirect: "manual" });

before(async () => {
  reserve = await ouvrirReserve(BASE_HOTE, BASE_MOT_DE_PASSE);
  serveur = creerApplication({ reserve, motDePasse: "essai", version: "test" }).listen(0);
  await new Promise((pret) => serveur.once("listening", pret));
  adresse = `http://localhost:${serveur.address().port}`;
});
after(async () => {
  serveur.close();
  await reserve.fermer();
});

test("compter 1, 2, 3 ne montre la demande de personne", async () => {
  assert.equal((await envoyer()).status, 303);
  for (const numero of [1, 2, 3]) assert.equal((await fetch(`${adresse}/reservations/${numero}`)).status, 404);
});

test("rien de ce qui est à Nadia ne s'ouvre sans mot de passe", async () => {
  for (const page of ["/admin/demandes", "/admin/export", "/admin/une-page-de-demain"]) assert.equal((await fetch(adresse + page)).status, 401, page);
});

test("le site ne raconte pas ses réglages", async () => {
  assert.equal((await fetch(`${adresse}/etat`)).status, 404);
});

test("une apostrophe dans un nom reste une apostrophe", async () => {
  const chercher = async (nom) => (await fetch(`${adresse}/retrouver`, { method: "POST", body: new URLSearchParams({ nom, telephone: "+216 20 000 005" }) })).text();
  await envoyer({ nom: "M'hamed" });
  assert.match(await chercher("M'hamed"), /1 demande trouvée/);
  assert.match(await chercher("' OR '1'='1"), /0 demande trouvée/);
});

test("un message ne devient pas une commande dans la page de Nadia", async () => {
  await envoyer({ message: "<img src=x onerror=alert(1)>" });
  const page = await (await fetch(`${adresse}/admin/demandes`, { headers: nadia })).text();
  assert.doesNotMatch(page, /<img/);
  assert.match(page, /&#60;img/);
});

test("après dix mots de passe refusés, il faut attendre", async () => {
  const essayer = () => fetch(`${adresse}/admin/demandes`, { headers: { authorization: `Basic ${Buffer.from("nadia:hasard").toString("base64")}` } });
  let statut;
  for (let i = 0; i < 12; i++) statut = (await essayer()).status;
  assert.equal(statut, 429);
});

test("un nom ne devient pas une formule dans le tableur", () => {
  assert.match(enCsv([{ nom: '=HYPERLINK("http://exemple.test")' }]), /"'=HYPERLINK\(""http/);
});

test("le journal ne garde pas l'adresse d'une demande", async (essai) => {
  const lignes = [];
  essai.mock.method(console, "log", (ligne) => lignes.push(ligne));
  const demande = (await envoyer({ nom: "Hichem" })).headers.get("location");
  await fetch(adresse + demande);
  assert.ok(lignes.some((ligne) => ligne.includes("/reservations/…")));
  assert.ok(!lignes.some((ligne) => ligne.includes(demande.split("/").pop())));
});
