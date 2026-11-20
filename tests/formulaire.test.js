import assert from "node:assert/strict";
import { test } from "node:test";
import { creerApplication } from "../src/application.js";
import { ouvrirReserve } from "../src/reserve.js";

const REPONSES = { text: "Leïla", tel: "+216 20 000 001", date: "2027-07-10", number: "2" };

test("le formulaire de la page est accepté par le site", async () => {
  const serveur = creerApplication({ reserve: await ouvrirReserve(), motDePasse: "essai", version: "test" }).listen(0);
  try {
    await new Promise((pret) => serveur.once("listening", pret));
    const adresse = `http://localhost:${serveur.address().port}`;
    const page = await (await fetch(adresse)).text();

    // Chaque case de la page, remplie selon sa sorte ; la première chambre de la liste
    const champs = new URLSearchParams();
    for (const [balise] of page.matchAll(/<input[^>]*>/g)) {
      champs.set(balise.match(/name="([^"]+)"/)[1], REPONSES[balise.match(/type="([^"]+)"/)?.[1] ?? "text"]);
    }
    champs.set(page.match(/<select name="([^"]+)"/)[1], page.match(/<option value="([^"]+)"/)[1]);

    const reponse = await fetch(`${adresse}/demandes`, { method: "POST", body: champs, redirect: "manual" });
    assert.equal(reponse.status, 303, await reponse.text());
  } finally {
    serveur.close();
  }
});
