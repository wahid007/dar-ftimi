#!/bin/bash
# Attend la réponse de la chaîne à votre dernier envoi, puis la résume : bash outils/attendre.sh
commit=$(git rev-parse HEAD)
lancees() { gh run list --commit "$commit" --json databaseId --jq '.[].databaseId'; }

for _ in $(seq 30); do
  [ -n "$(lancees)" ] && break
  sleep 2
done
[ -n "$(lancees)" ] || { echo "Aucune exécution pour ce commit. L'avez-vous envoyé ?" >&2; exit 1; }
sleep 2 # un second workflow arrive parfois juste après

# Un passage peut attendre une personne, ou attendre derrière un autre qui attend une personne
arrete() {
  etat=$(gh run view "$1" --json status --jq .status)
  [ "$etat" = completed ] || [ "$etat" = waiting ] || { [ "$etat" = pending ] && [ -n "$(gh run list --branch main --status waiting --limit 1 --json databaseId --jq '.[].databaseId')" ]; }
}

fin=0
for numero in $(lancees); do
  until arrete "$numero"; do sleep 5; done
  gh run view "$numero" --exit-status || fin=1
  [ "$etat" = completed ] || echo "Attend une personne : bash outils/livraison.sh"
done
exit $fin
