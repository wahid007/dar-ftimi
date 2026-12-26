import { randomUUID } from "node:crypto";
import pg from "pg";

// Où l'on range les demandes. Sans base : dans la mémoire du programme, donc perdues quand il s'arrête.
const enMemoire = () => {
  const demandes = [];
  return {
    ou: "en mémoire",
    ajouter: async (demande) => {
      const jeton = randomUUID();
      demandes.push({ id: demandes.length + 1, jeton, ...demande });
      return jeton;
    },
    lire: async (jeton) => demandes.find((demande) => demande.jeton === jeton),
    retrouver: async (nom, telephone) => demandes.filter((demande) => demande.nom === nom && demande.telephone === telephone),
    lister: async () => [...demandes].sort((a, b) => a.arrivee.localeCompare(b.arrivee)),
    repond: async () => true,
    fermer: async () => {},
  };
};

const TABLE = `CREATE TABLE IF NOT EXISTS demandes (
  id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  nom text NOT NULL,
  chambre text NOT NULL,
  arrivee text NOT NULL,
  nuits integer NOT NULL,
  recue timestamptz NOT NULL DEFAULT now()
);
ALTER TABLE demandes ADD COLUMN IF NOT EXISTS telephone text NOT NULL DEFAULT '';
ALTER TABLE demandes ADD COLUMN IF NOT EXISTS message text NOT NULL DEFAULT '';
ALTER TABLE demandes ADD COLUMN IF NOT EXISTS jeton text NOT NULL UNIQUE DEFAULT gen_random_uuid()`;

const COLONNES = "id, nom, telephone, chambre, arrivee, nuits, message";

const enBase = async (hote, motDePasse) => {
  const base = new pg.Pool({ host: hote, user: "darftimi", database: "darftimi", password: motDePasse, connectionTimeoutMillis: 3000 });
  base.on("error", (erreur) => console.error(`La base ne répond plus : ${erreur.message}`));
  await base.query(TABLE);
  return {
    ou: `dans la base « ${hote} »`,
    ajouter: async ({ nom, telephone, chambre, arrivee, nuits, message }) =>
      (await base.query("INSERT INTO demandes (nom, telephone, chambre, arrivee, nuits, message) VALUES ($1, $2, $3, $4, $5, $6) RETURNING jeton", [nom, telephone, chambre, arrivee, nuits, message])).rows[0].jeton,
    lire: async (jeton) => (await base.query(`SELECT ${COLONNES} FROM demandes WHERE jeton = $1`, [jeton])).rows[0],
    retrouver: async (nom, telephone) => (await base.query(`SELECT ${COLONNES} FROM demandes WHERE nom = $1 AND telephone = $2 ORDER BY arrivee`, [nom, telephone])).rows,
    lister: async () => (await base.query(`SELECT ${COLONNES} FROM demandes ORDER BY arrivee LIMIT 100`)).rows,
    repond: () => base.query("SELECT 1").then(() => true, () => false),
    fermer: () => base.end(),
  };
};

export const ouvrirReserve = async (hote, motDePasse) => (hote ? enBase(hote, motDePasse) : enMemoire());
