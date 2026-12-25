export const CHAMBRES = { jasmin: "Jasmin", palmier: "Palmier", oasis: "Oasis" };

const propre = (texte) => String(texte).replace(/[&<>"']/g, (signe) => `&#${signe.charCodeAt(0)};`);

const page = (titre, corps) => `<!doctype html>
<html lang="fr">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>${titre} · Dar Ftimi</title>
  <link rel="stylesheet" href="/style.css">
</head>
<body>
${corps}
</body>
</html>
`;

export const accueil = ({ version, machine }) =>
  page(
    "Accueil",
    `  <h1>Dar Ftimi</h1>
  <p>Trois chambres fraîches au cœur de la palmeraie, à Tozeur. Arrivée de 15 h à 20 h, thé offert. Piscine ouverte en mai.</p>
  <p>Été 2027 : 180 dinars la nuit, petit déjeuner compris.</p>
  <h2>Demander une chambre</h2>
  <form method="post" action="/demandes">
    <label>Votre nom <input name="nom" required maxlength="80" autocomplete="name"></label>
    <label>Chambre <select name="chambre">${Object.entries(CHAMBRES).map(([cle, nom]) => `<option value="${cle}">${nom}</option>`).join("")}</select></label>
    <label>Arrivée <input name="arrivee" type="date" required></label>
    <label>Nombre de nuits <input name="nombre" type="number" min="1" max="14" value="2" required></label>
    <button>Envoyer ma demande</button>
  </form>
  <footer>Version ${propre(version)} · servie par ${propre(machine)}</footer>`,
  );

export const merci = () => page("Merci", `  <h1>Demande reçue</h1>\n  <p>Nadia vous répond dans la journée.</p>\n  <p><a href="/">Retour à l'accueil</a></p>`);

export const refus = (message) => page("À corriger", `  <h1>Demande incomplète</h1>\n  <p>${propre(message)}</p>\n  <p><a href="/">Recommencer</a></p>`);

export const demandes = (liste) =>
  page(
    "Demandes",
    `  <h1>Demandes reçues : ${liste.length}</h1>
  <table>
    <tr><th>Nom</th><th>Chambre</th><th>Arrivée</th><th>Nuits</th></tr>
${liste.map((d) => `    <tr><td>${propre(d.nom)}</td><td>${propre(CHAMBRES[d.chambre])}</td><td>${propre(d.arrivee)}</td><td>${d.nuits}</td></tr>`).join("\n")}
  </table>`,
  );
