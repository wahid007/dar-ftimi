![Chaîne](https://github.com/wahid007/la-tournee/actions/workflows/chaine.yml/badge.svg)

# La Tournée

Chaque midi, douze bénévoles portent un repas à des personnes âgées qui vivent seules, à Bizerte. Ce site leur dit qui voir, où, et comment
entrer. À 14 h, l'association téléphone aux personnes que personne n'a vues.

Il tourne sur une seule machine, avec Docker Compose. GitHub construit et vérifie chaque version ; la machine vient la chercher, sauf entre
11 h et 14 h, quand les bénévoles sont en route.

L'association, les personnes et les adresses sont inventées.

## L'essayer chez soi

Il faut Docker, et rien d'autre.

```bash
docker build -t la-tournee .
docker run -d --rm --name la-tournee -p 127.0.0.1:8000:8000 -e MOT_DE_PASSE=essai -e JETON_CALENDRIER=essai la-tournee
docker exec la-tournee python -m tournee.exemple
```

Puis <http://localhost:8000>. Nom : `equipe`. Mot de passe : `essai`. Pour arrêter : `docker stop la-tournee`.

## Le reste

- Ce qui est protégé, et comment le vérifier : [SECURITE.md](SECURITE.md)
- Ce qui peut arriver : [MENACES.md](MENACES.md)
- Que faire une mauvaise nuit : [INCIDENT.md](INCIDENT.md)
- L'installer sur un serveur : `sudo bash livraison/installer.sh la-tournee`

La première version est de Skander. La chaîne est de Yosra.
