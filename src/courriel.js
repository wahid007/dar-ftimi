// Prévenir Nadia à chaque demande (Farès)
export const prevenir = (demande) =>
  fetch("https://api.brevo.com/v3/smtp/email", {
    method: "POST",
    headers: { "api-key": process.env.COURRIEL_CLE, "content-type": "application/json" },
    body: JSON.stringify({ sender: { email: "site@dar-ftimi.example" }, to: [{ email: "nadia@dar-ftimi.example" }], subject: `Une demande de ${demande.nom}`, textContent: JSON.stringify(demande) }),
  });
