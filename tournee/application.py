"""Les pages de La Tournée."""
from datetime import datetime

from flask import Flask, Response, redirect, render_template, request

from tournee.base import ouvrir
from tournee.reglages import reglage


def aujourdhui():
    return datetime.now().strftime("%Y-%m-%d")


def creer_application():
    application = Flask(__name__)
    mot_de_passe = reglage("MOT_DE_PASSE")

    @application.before_request
    def demander_le_mot_de_passe():
        if not request.path.startswith("/tournees"):
            return None
        recu = request.authorization
        if recu and recu.username == "equipe" and recu.password == mot_de_passe:
            return None
        return Response("Mot de passe demandé\n", 401, {"WWW-Authenticate": 'Basic realm="La Tournee"'})

    @application.get("/")
    def accueil():
        return redirect("/tournee")

    @application.get("/tournee")
    def tournee():
        with ouvrir() as base:
            visites = base.execute("SELECT * FROM visites WHERE jour = ? ORDER BY heure", [aujourdhui()]).fetchall()
        restent = sum(1 for visite in visites if not visite["depose_a"])
        return render_template("tournee.html", visites=visites, restent=restent)

    @application.post("/tournee")
    def ajouter():
        champs = [request.form.get(nom, "").strip() for nom in ("heure", "personne", "adresse", "acces")]
        if not all(champs):
            return "Il manque une case.\n", 400
        with ouvrir() as base:
            base.execute("INSERT INTO visites (jour, heure, personne, adresse, acces) VALUES (?, ?, ?, ?, ?)", [aujourdhui(), *champs])
        return redirect("/tournee")

    # Sans mot de passe : on touche le lien reçu dans le groupe, et c'est fait
    @application.get("/depose/<int:numero>")
    def depose(numero):
        with ouvrir() as base:
            base.execute("UPDATE visites SET depose_a = ? WHERE id = ?", [datetime.now().strftime("%H:%M"), numero])
        return redirect("/tournee")

    # Sans mot de passe : le calendrier du téléphone ne sait pas en taper un
    @application.get("/calendrier.ics")
    def calendrier():
        with ouvrir() as base:
            visites = base.execute("SELECT * FROM visites WHERE jour >= ? ORDER BY jour, heure", [aujourdhui()]).fetchall()
        return Response(render_template("calendrier.ics", visites=visites), mimetype="text/calendar")

    @application.get("/pret")
    def pret():
        with ouvrir() as base:
            base.execute("SELECT count(*) FROM visites")
        return "prêt\n"

    return application
