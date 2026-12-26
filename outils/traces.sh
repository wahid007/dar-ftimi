#!/bin/bash
# Copie ce qui disparaîtrait à un redémarrage : bash outils/traces.sh
dossier=~/traces-$(date +%F-%Hh%M)
mkdir -m 700 "$dossier"
for conteneur in $(docker ps -aq); do
  nom=$(docker inspect -f '{{.Name}}' "$conteneur")
  docker logs --timestamps "$conteneur" > "$dossier/${nom#/}.log" 2>&1
  docker inspect "$conteneur" > "$dossier/${nom#/}.json"
done
gh run list --limit 50 --json databaseId,createdAt,event,headBranch,conclusion,workflowName > "$dossier/passages.json"
gh release list --limit 20 > "$dossier/livraisons.txt" 2>&1
echo "Traces gardées dans $dossier : $(ls "$dossier" | wc -l) fichiers"
