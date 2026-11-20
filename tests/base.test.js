import assert from "node:assert/strict";
import { test } from "node:test";
import { ouvrirReserve } from "../src/reserve.js";

const { BASE_HOTE, BASE_MOT_DE_PASSE } = process.env;

test("une demande gardée dans la vraie base se relit", { skip: BASE_HOTE ? false : "pas de base ici" }, async () => {
  const reserve = await ouvrirReserve(BASE_HOTE, BASE_MOT_DE_PASSE);
  try {
    await reserve.ajouter({ nom: "Leïla", telephone: "+216 20 000 001", chambre: "jasmin", arrivee: "2027-03-20", nuits: 2, message: "" });
    const noms = (await reserve.lister()).map(({ nom }) => nom);
    assert.ok(noms.includes("Leïla"));
  } finally {
    await reserve.fermer();
  }
});
