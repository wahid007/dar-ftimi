import assert from "node:assert/strict";
import { after, before, test } from "node:test";
import { creerApplication } from "../src/application.js";
import { ouvrirReserve } from "../src/reserve.js";

let serveur, adresse;
const nadia = { authorization: `Basic ${Buffer.from("nadia:essai").toString("base64")}` };
const envoyer = (champs) => fetch(`${adresse}/demandes`, { method: "POST", body: new URLSearchParams(champs), redirect: "manual" });

before(async () => {
  serveur = creerApplication({ reserve: await ouvrirReserve(), motDePasse: "essai", version: "test" }).listen(0);
  await new Promise((pret) => serveur.once("listening", pret));
  adresse = `http://localhost:${serveur.address().port}`;
});
after(() => serveur.close());

test("la page d'accueil montre les trois chambres", async () => {
  const page = await (await fetch(adresse)).text();
  for (const chambre of ["Jasmin", "Palmier", "Oasis"]) assert.match(page, new RegExp(chambre));
});

test("une demande complète arrive chez Nadia", async () => {
  const reponse = await envoyer({ nom: "Leïla <b>", telephone: "+216 20 000 001", chambre: "jasmin", arrivee: "2027-03-20", nuits: "2" });
  assert.equal(reponse.status, 303);
  const page = await (await fetch(`${adresse}/admin/demandes`, { headers: nadia })).text();
  assert.match(page, /Leïla &#60;b&#62;/);
});

test("une demande de trente nuits est refusée", async () => {
  assert.equal((await envoyer({ nom: "Sami", telephone: "+216 20 000 002", chambre: "oasis", arrivee: "2027-03-20", nuits: "30" })).status, 400);
});

test("les demandes sont fermées sans mot de passe", async () => {
  assert.equal((await fetch(`${adresse}/admin/demandes`)).status, 401);
});

test("un client revoit sa demande, et la retrouve avec son nom et son téléphone", async () => {
  const reponse = await envoyer({ nom: "Sami", telephone: "+216 20 000 002", chambre: "oasis", arrivee: "2027-04-02", nuits: "3" });
  const page = await (await fetch(adresse + reponse.headers.get("location"))).text();
  assert.match(page, /Sami/);
  const chercher = async (telephone) => (await fetch(`${adresse}/retrouver`, { method: "POST", body: new URLSearchParams({ nom: "Sami", telephone }) })).text();
  assert.match(await chercher("+216 20 000 002"), /1 demande trouvée/);
  assert.match(await chercher("+216 20 000 009"), /0 demande trouvée/);
});
