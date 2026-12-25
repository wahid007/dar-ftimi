#!/bin/bash
# Ce qui est en service, ce qui attend, et votre réponse.
#   bash outils/livraison.sh                        regarder
#   bash outils/livraison.sh accepter "Vu avec Nadia"
#   bash outils/livraison.sh refuser "Pas un vendredi soir"
set -euo pipefail
depot=$(gh repo view --json nameWithOwner --jq .nameWithOwner)
api="repos/$depot"
git fetch -q origin main

# Le commit de la dernière mise en service réussie
en_service() {
  for id in $(gh api "$api/deployments?environment=production&per_page=15" --jq '.[].id'); do
    etat=$(gh api "$api/deployments/$id/statuses" --jq '.[0].state // ""')
    [ "$etat" = success ] && gh api "$api/deployments/$id" --jq '.sha' && return
  done
}

# Les passages qui attendent une réponse, le plus récent en premier
attente=$(gh run list --status waiting --limit 20 --json databaseId,number,headSha,workflowName --jq '.[] | "\(.databaseId) \(.number) \(.headSha) \(.workflowName)"')

if [ $# = 0 ]; then
  [ -n "$attente" ] || { echo "Rien n'attend votre accord."; exit 0; }
  read -r _ rang commit nom <<< "$attente"
  echo "Attend votre accord : $nom, passage $rang"
  ancien=$(en_service || true)
  if [ "$nom" = "Chaîne" ] && [ -n "$ancien" ]; then
    echo "Ce qui change pour Nadia :"
    git log --format='  %h  %s' "$ancien..$commit"
  fi
  exit 0
fi

case $1 in accepter) reponse=approved ;; refuser) reponse=rejected ;; *) echo "accepter ou refuser ?" >&2; exit 1 ;; esac
[ -n "$attente" ] || { echo "Rien n'attend votre accord." >&2; exit 1; }
repondre() { # passage, réponse, phrase
  lieux=$(gh api "$api/actions/runs/$1/pending_deployments" --jq '[.[].environment.id]')
  printf '{"environment_ids": %s, "state": "%s", "comment": "%s"}' "$lieux" "$2" "$3" | gh api -X POST "$api/actions/runs/$1/pending_deployments" --input - >/dev/null
}
premier=oui
while read -r numero rang _ nom; do
  if [ $premier = oui ]; then
    repondre "$numero" "$reponse" "${2:-Sans commentaire}"
    [ $reponse = approved ] && echo "Accepté : $nom, passage $rang" || echo "Refusé : $nom, passage $rang"
    premier=non
  else # accepter plus tard une version plus ancienne ferait reculer le site
    repondre "$numero" rejected "Remplacé par un passage plus récent"
    echo "Écarté, car plus ancien : $nom, passage $rang"
  fi
done <<< "$attente"
