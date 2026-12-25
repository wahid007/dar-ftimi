#!/bin/bash
# Suit l'étiquette « production ». Si la nouvelle version ne démarre pas, remet la précédente.
set -euo pipefail
cd /srv/dar-ftimi
source suivre.env

version() { docker image inspect "$1" --format '{{index .Config.Labels "org.opencontainers.image.version"}}'; }
demarrer() { IMAGE=$1 docker compose up -d --wait --wait-timeout 60 --quiet-pull 2>/dev/null; }

actuelle=$(sed -n 's/^IMAGE=//p' .env 2>/dev/null || true)
docker pull -q "$ETIQUETTE" >/dev/null 2>&1 || { echo "Registre injoignable, je ne change rien"; exit 0; }
nouvelle=$(docker image inspect "$ETIQUETTE" --format '{{index .RepoDigests 0}}')

[ "$nouvelle" = "$actuelle" ] && exit 0
[ "$nouvelle" = "$(cat refusee.txt 2>/dev/null)" ] && exit 0 # déjà essayée, elle ne démarre pas

if demarrer "$nouvelle"; then
  echo "IMAGE=$nouvelle" > .env
  echo "En service : version $(version "$nouvelle")"
else
  echo "$nouvelle" > refusee.txt
  echo "La version $(version "$nouvelle") ne démarre pas"
  [ -z "$actuelle" ] && exit 1
  demarrer "$actuelle"
  echo "Remise en service : version $(version "$actuelle")"
fi
