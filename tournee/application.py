"""Les pages de La Tournée."""
import os
from datetime import datetime
from secrets import compare_digest

from flask import Flask, Response, abort, redirect, render_template, request

from tournee.base import ouvrir
from tournee.reglages import reglage

# Tout est fermé, sauf ces adresses
OUVERTES = {"/sante", "/pret", "/static/style.css"}

ENTETES = {
    "Content-Security-Policy": "default-src 'none'; style-src 'self'; form-action 'self'; base-uri 'none'; frame-ancestors 'none'",
    "X-Content-Type-Options": "nosniff",
    "Referrer-Policy": "no-referrer",
    "Cache-Control": "no-store",
}


def aujourdhui():
    return datetime.now().strftime("%Y-%m-%d")


def pareils(a, b):
    return compare_digest(a.encode(), b.encode())


def creer_application():
    application = Flask(__name__)
    mot_de_passe, jeton = reglage("MOT_DE_PASSE"), reglage("JETON_CALENDRIER")

    @application.before_request
    def fermer():
        if request.path in OUVERTES:
            return None
        # Le calendrier du téléphone ne sait pas taper un mot de passe : son adresse contient un jeton
        if request.path == "/calendrier.ics" and pareils(request.args.get("jeton", ""), jeton):
            return None
        recu = request.authorization
        if not (recu and recu.type == "basic" and recu.username == "equipe" and pareils(recu.password, mot_de_passe)):
            return Response("Mot de passe demandé\n", 401, {"WWW-Authenticate": 'Basic realm="La Tournee"'})
        # Un formulaire posé sur un autre site ne change rien ici
        if request.method == "POST" and request.headers.get("Sec-Fetch-Site", "same-origin") != "same-origin":
            abort(403)
        return None

    @application.after_request
    def proteger(reponse):
        reponse.headers.update(ENTETES)
        return reponse

    @application.get("/")
    def accueil():
        return redirect("/tournee")

    @application.get("/tournee")
    def tournee():
        with ouvrir() as base:
            visites = base.execute("SELECT * FROM visites WHERE jour = ? ORDER BY heure", [aujourdhui()]).fetchall()
        restent = sum(1 for visite in visites if not visite["depose_a"])
        return render_template("tournee.html", visites=visites, restent=restent, version=os.environ.get("VERSION", "locale"))

    @application.post("/tournee")
    def ajouter():
        champs = [request.form.get(nom, "").strip()[:120] for nom in ("heure", "personne", "adresse", "acces")]
        if not all(champs):
            return "Il manque une case.\n", 400
        with ouvrir() as base:
            base.execute("INSERT INTO visites (jour, heure, personne, adresse, acces) VALUES (?, ?, ?, ?, ?)", [aujourdhui(), *champs])
        return redirect("/tournee")

    # Un bouton, pas un lien : une messagerie qui prépare l'aperçu d'un lien le visite
    @application.post("/tournee/<int:numero>/depose")
    def depose(numero):
        with ouvrir() as base:
            base.execute("UPDATE visites SET depose_a = ? WHERE id = ?", [datetime.now().strftime("%H:%M"), numero])
        return redirect("/tournee")

    # L'heure et le prénom suffisent dans un calendrier : ni l'adresse, ni la clé
    @application.get("/calendrier.ics")
    def calendrier():
        with ouvrir() as base:
            visites = base.execute("SELECT id, jour, heure, personne FROM visites WHERE jour >= ? ORDER BY jour, heure", [aujourdhui()]).fetchall()
        return Response(render_template("calendrier.ics", visites=visites), mimetype="text/calendar")

    @application.get("/sante")
    def sante():
        return "ok\n"

    @application.get("/pret")
    def pret():
        with ouvrir() as base:
            base.execute("SELECT count(*) FROM visites")
        return "prêt\n"

    return application
