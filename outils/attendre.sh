#!/bin/bash
# Attend la fin des vérifications lancées par votre dernier envoi, puis les résume : bash outils/attendre.sh
commit=$(git rev-parse HEAD)
lancees() { gh run list --commit "$commit" --json databaseId --jq '.[].databaseId'; }

for _ in $(seq 30); do
  [ -n "$(lancees)" ] && break
  sleep 2
done
[ -n "$(lancees)" ] || { echo "Aucune exécution pour ce commit. L'avez-vous envoyé ?" >&2; exit 1; }
sleep 2 # un second workflow arrive parfois juste après

fin=0
for numero in $(lancees); do
  gh run watch "$numero" --interval 5 >/dev/null
  gh run view "$numero" --exit-status || fin=1
done
exit $fin
