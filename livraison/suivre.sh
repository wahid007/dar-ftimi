#!/bin/bash
# Suit l'étiquette « production ». Si la nouvelle version ne démarre pas, remet la précédente.
set -euo pipefail
cd /srv/dar-ftimi
source suivre.env

version() { docker image inspect "$1" --format '{{index .Config.Labels "org.opencontainers.image.version"}}'; }
demarrer() { IMAGE=$1 docker compose up -d --wait --wait-timeout 60 --quiet-pull 2>/dev/null; }

# L'image porte-t-elle la preuve signée par notre chaîne ? ORIGINE est l'adresse du seul workflow accepté
prouvee() {
  docker run --rm "$COSIGN" verify-attestation --type slsaprovenance1 \
    --certificate-oidc-issuer https://token.actions.githubusercontent.com --certificate-identity "$ORIGINE" "$1" >/dev/null 2>&1
}

actuelle=$(sed -n 's/^IMAGE=//p' .env 2>/dev/null || true)
docker pull -q "$ETIQUETTE" >/dev/null 2>&1 || { echo "Registre injoignable, je ne change rien"; exit 0; }
nouvelle=$(docker image inspect "$ETIQUETTE" --format '{{index .RepoDigests 0}}')

[ "$nouvelle" = "$actuelle" ] && exit 0
[ "$nouvelle" = "$(cat refusee.txt 2>/dev/null)" ] && exit 0 # déjà essayée, elle ne démarre pas

prouvee "$nouvelle" || { echo "Origine non prouvée, je ne lance pas ${nouvelle#*@}"; exit 1; }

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
