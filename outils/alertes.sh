#!/bin/bash
# Attend l'analyse du dernier commit de main, puis montre les alertes ouvertes : bash outils/alertes.sh
commit=$(git rev-parse HEAD)
# Juste après l'activation, GitHub cherche encore les langages : la liste est vide pendant une minute ou deux
langages() { gh api "repos/{owner}/{repo}/code-scanning/default-setup" --jq 'if .state == "configured" then .languages[] else "éteinte" end' | sed -E 's/^(javascript|typescript)$/javascript-typescript/' | sort -u; }
analyses() { gh api "repos/{owner}/{repo}/code-scanning/analyses?per_page=50" --jq ".[] | select(.commit_sha == \"$commit\") | .category | sub(\"^/language:\"; \"\")" 2>/dev/null | sort -u; }
[ "$(langages)" != éteinte ] || { echo "L'analyse n'est pas activée sur ce dépôt" >&2; exit 1; }
for _ in $(seq 60); do
  voulus=$(langages); faits=$(analyses)
  [ -n "$voulus" ] && [ -z "$(comm -23 <(echo "$voulus") <(echo "$faits"))" ] && break
  voulus=""; sleep 5
done
[ -n "$voulus" ] || { echo "Aucune analyse complète pour ce commit. L'avez-vous envoyé, sur main ?" >&2; exit 1; }
sleep 3 # le temps que GitHub ferme les anciennes alertes
echo "Langages analysés : $(paste -sd ' ' <<< "$voulus")"
liste=$(gh api "repos/{owner}/{repo}/code-scanning/alerts?state=open&per_page=50" --jq '.[] | "nº \(.number)  \(.rule.security_severity_level // .rule.severity)  \(.rule.id)  \(.most_recent_instance.location.path):\(.most_recent_instance.location.start_line)"')
echo "${liste:-Aucune alerte ouverte.}"
