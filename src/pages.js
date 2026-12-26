export const CHAMBRES = { jasmin: "Jasmin", palmier: "Palmier", oasis: "Oasis" };

const propre = (texte) => String(texte).replace(/[&<>"']/g, (signe) => `&#${signe.charCodeAt(0)};`);

const jour = (date) => new Date(date).toLocaleDateString("fr-FR", { day: "numeric", month: "long", year: "numeric", timeZone: "UTC" });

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
    <label>Votre téléphone <input name="telephone" type="tel" required maxlength="20" autocomplete="tel"></label>
    <label>Chambre <select name="chambre">${Object.entries(CHAMBRES).map(([cle, nom]) => `<option value="${cle}">${nom}</option>`).join("")}</select></label>
    <label>Arrivée <input name="arrivee" type="date" required></label>
    <label>Nombre de nuits <input name="nuits" type="number" min="1" max="14" value="2" required></label>
    <label>Un message pour Nadia <textarea name="message" maxlength="500"></textarea></label>
    <button>Envoyer ma demande</button>
  </form>
  <p><a href="/retrouver">Retrouver ma demande</a></p>
  <footer>Version ${propre(version)} · servie par ${propre(machine)}</footer>`,
  );

export const refus = (message) => page("À corriger", `  <h1>Demande incomplète</h1>\n  <p>${propre(message)}</p>\n  <p><a href="/">Recommencer</a></p>`);

const fiche = (d) => `  <dl>
    <dt>Nom</dt><dd>${propre(d.nom)}</dd>
    <dt>Téléphone</dt><dd>${propre(d.telephone)}</dd>
    <dt>Chambre</dt><dd>${propre(CHAMBRES[d.chambre])}</dd>
    <dt>Arrivée</dt><dd>${jour(d.arrivee)}, ${d.nuits} nuit${d.nuits > 1 ? "s" : ""}</dd>
  </dl>`;

export const reservation = (d) => page("Ma demande", `  <h1>Demande n° ${d.id}</h1>\n  <p>Nadia vous répond dans la journée. Gardez l'adresse de cette page pour y revenir.</p>\n${fiche(d)}\n  <p><a href="/">Retour à l'accueil</a></p>`);

export const retrouver = (liste) =>
  page(
    "Retrouver ma demande",
    `  <h1>Retrouver ma demande</h1>
  <form method="post" action="/retrouver">
    <label>Le nom donné <input name="nom" required autocomplete="name"></label>
    <label>Le téléphone donné <input name="telephone" type="tel" required autocomplete="tel"></label>
    <button>Chercher</button>
  </form>
${liste ? `  <p>${liste.length} demande${liste.length > 1 ? "s" : ""} trouvée${liste.length > 1 ? "s" : ""}</p>\n${liste.map(fiche).join("\n")}` : ""}`,
  );

export const demandes = (liste) =>
  page(
    "Demandes",
    `  <h1>Demandes reçues : ${liste.length}</h1>
  <p><a href="/admin/export">Télécharger pour Excel</a></p>
  <table>
    <tr><th>Nom</th><th>Téléphone</th><th>Chambre</th><th>Arrivée</th><th>Nuits</th><th>Message</th></tr>
${liste.map((d) => `    <tr><td>${propre(d.nom)}</td><td>${propre(d.telephone)}</td><td>${propre(CHAMBRES[d.chambre])}</td><td>${jour(d.arrivee)}</td><td>${d.nuits}</td><td>${propre(d.message)}</td></tr>`).join("\n")}
  </table>`,
  );
