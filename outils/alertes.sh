#!/bin/bash
# Attend l'analyse du dernier commit de main, puis montre les alertes ouvertes : bash outils/alertes.sh
commit=$(git rev-parse HEAD)
analyses() { gh api "repos/{owner}/{repo}/code-scanning/analyses?per_page=30" --jq ".[] | select(.commit_sha == \"$commit\" and (.category | contains(\"javascript\"))) | .id" 2>/dev/null; }
for _ in $(seq 60); do
  [ -n "$(analyses)" ] && break
  sleep 5
done
[ -n "$(analyses)" ] || { echo "Aucune analyse pour ce commit. L'avez-vous envoyé, sur main ?" >&2; exit 1; }
sleep 3 # le temps que GitHub ferme les anciennes alertes
liste=$(gh api "repos/{owner}/{repo}/code-scanning/alerts?state=open&per_page=50" --jq '.[] | "nº \(.number)  \(.rule.security_severity_level // .rule.severity)  \(.rule.id)  \(.most_recent_instance.location.path):\(.most_recent_instance.location.start_line)"')
echo "${liste:-Aucune alerte ouverte.}"
