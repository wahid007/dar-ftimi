# La première heure

Personne à appeler : la feuille à côté du téléphone, chez Nadia. Ce fichier y est imprimé aussi.

## 1. Noter
Un fichier, une ligne par geste, avec l'heure.

## 2. Fermer, tout à la fois
- La chaîne : `gh workflow disable chaine.yml` et `gh workflow disable visite.yml`
- Le serveur ne prend plus rien : `sudo systemctl stop suivre-dar-ftimi.timer`
- Les clés : toutes celles de `SECRETS.md`, le même quart d'heure
- Les accès de GitHub : Settings du compte, « Sessions », puis « Personal access tokens »

## 3. Garder
- `bash outils/traces.sh`, avant tout redémarrage

## 4. Regarder
- Les versions sorties depuis la veille : `gh run list --workflow chaine.yml --created ">=AAAA-MM-JJ"`
- L'image qui tourne vient-elle de nous ? `gh attestation verify`, avec son empreinte

## 5. Prévenir
- Nadia, par téléphone. Ce qui est arrivé, ce qui est arrêté, l'heure du prochain appel.
- Les clients, si leurs données ont pu être lues. Nadia décide, avec un conseil juridique.

## Et après
Une page, sans coupable : ce qui est arrivé, ce qui a bien marché, ce que l'on change.
