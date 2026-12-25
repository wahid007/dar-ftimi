#!/bin/bash
# Ce qui est en service, ce qui attend, et votre réponse.
#   bash outils/livraison.sh                        regarder
#   bash outils/livraison.sh accepter "Vu avec Nadia"
#   bash outils/livraison.sh refuser "Pas un vendredi soir"
set -euo pipefail
api="repos/$(gh repo view --json nameWithOwner --jq .nameWithOwner)"
git fetch -q origin main

# Les passages de main dans un état, le plus récent en premier : numéro, rang, commit, nom.
# « waiting » attend une personne. « pending » attend son tour, derrière lui.
passages() { gh run list --branch main --status "$1" --limit 20 --json databaseId,number,headSha,workflowName --jq '.[] | "\(.databaseId) \(.number) \(.headSha) \(.workflowName)"'; }

# Le commit de la dernière mise en service réussie
en_service() {
  for id in $(gh api "$api/deployments?environment=production&per_page=15" --jq '.[].id'); do
    etat=$(gh api "$api/deployments/$id/statuses" --jq '.[0].state // ""')
    [ "$etat" = success ] && gh api "$api/deployments/$id" --jq '.sha' && return
  done
}

if [ $# = 0 ]; then
  attente=$(passages waiting | head -1)
  [ -n "$attente" ] || { echo "Rien n'attend votre accord."; exit 0; }
  suivant=$(passages pending | head -1)
  read -r _ rang commit nom <<< "${suivant:-$attente}"
  echo "Attend votre accord : $nom, passage $rang"
  ancien=$(en_service || true)
  if [ "$nom" = "Chaîne" ] && [ -n "$ancien" ]; then
    echo "Ce qui change pour Nadia :"
    git log --format='  %h  %s' "$ancien..$commit"
  fi
  exit 0
fi

case $1 in accepter) reponse=approved ;; refuser) reponse=rejected ;; *) echo "accepter ou refuser ?" >&2; exit 1 ;; esac
repondre() { # passage, réponse, phrase
  lieu=$(gh api "$api/actions/runs/$1/pending_deployments" --jq '.[0].environment.id')
  gh api -X POST "$api/actions/runs/$1/pending_deployments" -F "environment_ids[]=$lieu" -f "state=$2" -f "comment=$3" >/dev/null
  for _ in $(seq 10); do [ "$(gh run view "$1" --json status --jq .status)" = waiting ] || break; sleep 1; done
}

essais=0
sleep 2
while :; do
  # Un passage de main avance encore ? On l'attend : c'est peut-être à lui que vous répondez.
  if [ -n "$(passages in_progress)$(passages queued)" ]; then sleep 3; continue; fi
  attente=$(passages waiting | head -1)
  read -r numero rang _ nom <<< "$attente"
  if [ -z "$attente" ]; then
    essais=$((essais + 1))
    [ $essais -lt 5 ] || { echo "Rien n'attend votre accord." >&2; exit 1; }
    sleep 3
  elif [ -n "$(passages pending)" ]; then # un plus récent attend derrière : c'est lui qui vous intéresse
    repondre "$numero" rejected "Remplacé par un passage plus récent"
    echo "Écarté, un plus récent attend derrière : $nom, passage $rang"
    sleep 3
  else
    repondre "$numero" "$reponse" "${2:-Sans commentaire}"
    [ $reponse = approved ] && echo "Accepté : $nom, passage $rang" || echo "Refusé : $nom, passage $rang"
    exit 0
  fi
done
