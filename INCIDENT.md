# La première heure

Personne à appeler : la feuille à côté du téléphone de l'association. Ce fichier y est imprimé aussi.

## 1. Noter
Un fichier, une ligne par geste, avec l'heure. La phrase entendue, mot pour mot.

## 2. Fermer
- Le serveur ne prend plus rien : `sudo systemctl stop suivre-la-tournee.timer`
- La chaîne, si le doute vient de GitHub : `gh workflow disable chaine.yml`

## 3. Garder
- Avant tout redémarrage : `sudo bash outils/traces.sh la-tournee`

## 4. Regarder
- **D'abord, qu'est-ce qui tourne ?** `sudo docker ps -a --filter label=com.docker.compose.project=la-tournee`
- Est-ce ce que la chaîne a livré ? `sudo cat /srv/la-tournee/.env`
- Le journal, la fin d'abord : `sudo docker logs --tail 30 la-tournee-site-1`
- Combien de visites ? `sudo docker exec la-tournee-site-1 python -m tournee.copie compter`

## 5. Réparer
- Quelqu'un est entré, ou un secret est parti. Tous changent, et la bonne image revient : `sudo renouveler la-tournee`
- Il manque des données. La copie la plus récente :
  `sudo bash -c 'sauver la-tournee remettre "$(ls -t /srv/la-tournee/sauvegardes/20* | head -1)"'`
  Une autre ? `sudo ls -l /srv/la-tournee/sauvegardes`, puis son nom à la place.
- Une version ne va pas : GitHub, **Actions**, **Revenir**, avec le numéro d'avant. Pas plus loin que la version 14 : les premières ne sont pas signées.
- Ensuite : `sudo systemctl start suivre-la-tournee.timer`

## 6. Prévenir
- Samia, par téléphone : ce qui est arrivé, ce qui est arrêté, l'heure du prochain appel. Le nouveau mot de passe
  et la nouvelle adresse du calendrier se donnent de vive voix.
- La liste a pu être lue ? Les clés des personnes changent de place, le jour même.
- Entre 11 h et 14 h : on sort la liste imprimée, tout de suite.
