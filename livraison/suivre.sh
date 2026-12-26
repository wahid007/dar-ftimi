#!/bin/bash
# Suit l'étiquette « production » : sudo suivre NOM
# Refuse une image dont l'origine n'est pas prouvée. Si la nouvelle version ne démarre pas, remet la précédente.
set -euo pipefail
exec 9> "/run/lock/suivre-$1"; flock 9 # une seule fois à la fois
cd "/srv/$1"
source reglages.conf

version() { docker image inspect "$1" --format '{{index .Config.Labels "org.opencontainers.image.version"}}'; }
demarrer() { IMAGE=$1 docker compose up -d --wait --wait-timeout 60 --quiet-pull 2>/dev/null; }
prouvee() {
  [ -n "$ORIGINE" ] || { echo "Attention : l'origine des images n'est pas vérifiée"; return 0; }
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
