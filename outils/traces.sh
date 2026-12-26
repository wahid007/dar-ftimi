#!/bin/bash
# Copie ce qui partirait avec les conteneurs si on les remplaçait : sudo bash outils/traces.sh NOM
# Ces fichiers contiennent des réglages et des noms : le dossier est fermé aux autres, et on l'efface quand l'affaire est finie.
set -euo pipefail
nom=${1:?donnez le nom de votre application}
dossier=/root/traces-$nom-$(date +%F-%Hh%M)
mkdir -m 700 "$dossier"
for conteneur in $(docker ps -aq -f "label=com.docker.compose.project=$nom"); do
  qui=$(docker inspect -f '{{.Name}}' "$conteneur")
  docker logs --timestamps "$conteneur" > "$dossier/${qui#/}.log" 2>&1
  docker inspect "$conteneur" > "$dossier/${qui#/}.json"
done
journalctl -u "suivre-$nom" -u "veiller-$nom" --since "-2 days" > "$dossier/serveur.log"
echo "Traces gardées dans $dossier : $(ls "$dossier" | wc -l) fichiers"
