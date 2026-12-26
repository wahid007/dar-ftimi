// La liste de Nadia, pour son tableur : un fichier CSV
const COLONNES = ["id", "nom", "telephone", "chambre", "arrivee", "nuits", "message"];

// Une case qui commence par = + - @ serait lue comme une formule : une apostrophe devant en fait du texte
const cellule = (valeur) => {
  const texte = String(valeur ?? "");
  return `"${(/^[=+\-@\t\r]/.test(texte) ? `'${texte}` : texte).replaceAll('"', '""')}"`;
};

// U+FEFF en tête : Excel comprend alors que les accents sont en UTF-8
export const enCsv = (liste) => "\uFEFF" + [COLONNES, ...liste.map((d) => COLONNES.map((c) => d[c]))].map((ligne) => ligne.map(cellule).join(";")).join("\r\n") + "\r\n";
