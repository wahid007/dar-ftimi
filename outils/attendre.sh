#!/bin/bash
# Attend la fin des vérifications lancées par votre dernier envoi, puis les résume : bash outils/attendre.sh
commit=$(git rev-parse HEAD)
for _ in $(seq 30); do
  numero=$(gh run list --commit "$commit" --limit 1 --json databaseId --jq '.[0].databaseId')
  [ -n "$numero" ] && break
  sleep 2
done
[ -n "$numero" ] || { echo "Aucune exécution pour ce commit. L'avez-vous envoyé ?" >&2; exit 1; }
gh run watch "$numero" --interval 5 >/dev/null
gh run view "$numero" --exit-status
