import pg from "pg";

// Où l'on range les demandes. Sans base : dans la mémoire du programme, donc perdues quand il s'arrête.
const enMemoire = () => {
  const demandes = [];
  return {
    ou: "en mémoire",
    ajouter: async (demande) => void demandes.unshift({ id: demandes.length + 1, ...demande }),
    lister: async () => demandes,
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
)`;

const enBase = async (hote, motDePasse) => {
  const base = new pg.Pool({ host: hote, user: "darftimi", database: "darftimi", password: motDePasse, connectionTimeoutMillis: 3000 });
  base.on("error", (erreur) => console.error(`La base ne répond plus : ${erreur.message}`));
  await base.query(TABLE);
  return {
    ou: `dans la base « ${hote} »`,
    ajouter: ({ nom, chambre, arrivee, nuits }) => base.query("INSERT INTO demandes (nom, chambre, arrivee, nuits) VALUES ($1, $2, $3, $4)", [nom, chambre, arrivee, nuits]),
    lister: async () => (await base.query("SELECT id, nom, chambre, arrivee, nuits FROM demandes ORDER BY arrivee LIMIT 100")).rows,
    repond: () => base.query("SELECT 1").then(() => true, () => false),
    fermer: () => base.end(),
  };
};

export const ouvrirReserve = async (hote, motDePasse) => (hote ? enBase(hote, motDePasse) : enMemoire());
