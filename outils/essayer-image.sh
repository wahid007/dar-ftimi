#!/bin/bash
# Essaie une image comme sur le serveur, dans une maison à part : bash outils/essayer-image.sh IMAGE
set -euo pipefail
export IMAGE=$1 PORT=3999
site=http://localhost:$PORT

dossier=$(mktemp -d)
cp livraison/compose.yaml "$dossier/"
cd "$dossier"
mkdir secrets
for secret in $(grep -oE 'secrets/[a-z-]+\.txt' compose.yaml); do openssl rand -hex 16 > "$secret"; done

maison() { docker compose -p essai "$@"; }
fin() {
  code=$?
  [ $code = 0 ] || maison logs --tail 20
  maison down -v >/dev/null 2>&1
  exit $code
}
trap fin EXIT

maison up -d --wait --wait-timeout 60 2>/dev/null || { echo "La maison ne démarre pas"; exit 1; }

# Le geste le plus important : une visite ajoutée apparaît dans la liste. Et la liste reste fermée aux autres.
equipe() { curl -fsS -H "Authorization: Basic $(printf 'equipe:%s' "$(cat secrets/equipe.txt)" | base64)" "$@"; }
equipe -o /dev/null "$site/tournee" -d "heure=12:00&personne=Essai&adresse=1&acces=Sonner"
equipe "$site/tournee" | grep -q Essai || { echo "La visite ajoutée n'apparaît pas"; exit 1; }
[ "$(curl -s -o /dev/null -w '%{http_code}' "$site/tournee")" = 401 ] || { echo "La liste s'ouvre sans mot de passe"; exit 1; }

echo "L'image répond, garde une visite, et ne la montre qu'à l'équipe."
