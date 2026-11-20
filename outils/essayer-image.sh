#!/bin/bash
# Essaie une image comme sur le serveur, avec une vraie base : bash outils/essayer-image.sh IMAGE
set -euo pipefail
export IMAGE=$1 PORT=3999
site=http://localhost:$PORT

dossier=$(mktemp -d)
cp livraison/compose.yaml "$dossier/"
cd "$dossier"
mkdir secrets
openssl rand -hex 16 > secrets/base.txt
openssl rand -hex 16 > secrets/admin.txt

maison() { docker compose -p essai "$@"; }
fin() {
  code=$?
  [ $code = 0 ] || maison logs --tail 20 site
  maison down -v >/dev/null 2>&1
  exit $code
}
trap fin EXIT

maison up -d --wait --wait-timeout 60 2>/dev/null || { echo "La maison ne démarre pas"; exit 1; }

curl -fsS $site/pret >/dev/null
curl -fsS $site/style.css >/dev/null
curl -fsS $site | grep -q Jasmin || { echo "La page ne propose pas de chambre"; exit 1; }
curl -fsS -d "nom=Leila&telephone=20000001&chambre=jasmin&arrivee=2027-03-20&nuits=2" $site/demandes
curl -fsS -u "nadia:$(cat secrets/admin.txt)" $site/admin/demandes | grep -q Leila || { echo "Nadia ne voit pas la demande"; exit 1; }

echo "L'image répond, garde une demande, et la montre à Nadia."
