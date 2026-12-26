#!/bin/bash
# Attend l'analyse du dernier commit de main, puis montre les alertes ouvertes : bash outils/alertes.sh
commit=$(git rev-parse HEAD)
voulues=$(gh api "repos/{owner}/{repo}/code-scanning/default-setup" --jq '.languages | map(sub("^javascript$|^typescript$"; "javascript-typescript")) | unique | length')
faites() { gh api "repos/{owner}/{repo}/code-scanning/analyses?per_page=50" --jq "[.[] | select(.commit_sha == \"$commit\") | .category] | unique | length" 2>/dev/null || echo 0; }
for _ in $(seq 60); do
  [ "$(faites)" -ge "$voulues" ] && break
  sleep 5
done
[ "$(faites)" -ge "$voulues" ] || { echo "Aucune analyse complète pour ce commit. L'avez-vous envoyé, sur main ?" >&2; exit 1; }
sleep 3 # le temps que GitHub ferme les anciennes alertes
liste=$(gh api "repos/{owner}/{repo}/code-scanning/alerts?state=open&per_page=50" --jq '.[] | "nº \(.number)  \(.rule.security_severity_level // .rule.severity)  \(.rule.id)  \(.most_recent_instance.location.path):\(.most_recent_instance.location.start_line)"')
echo "${liste:-Aucune alerte ouverte.}"
