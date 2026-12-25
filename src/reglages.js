import { readFileSync } from "node:fs";

// Un réglage vient de l'environnement (NOM), ou d'un fichier dont NOM_FILE donne le chemin : c'est l'habitude des images officielles
export const reglage = (nom) => {
  const fichier = process.env[`${nom}_FILE`];
  return fichier ? readFileSync(fichier, "utf8").trim() : process.env[nom];
};
