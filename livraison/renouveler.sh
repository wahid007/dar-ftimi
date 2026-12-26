#!/bin/bash
# Tire de nouveaux secrets et relance le site, avec l'image que « suivre » a acceptée : sudo renouveler NOM
# Une base comme PostgreSQL garde aussi son mot de passe : changez-le dans la base (ALTER ROLE) avant de lancer ceci.
set -euo pipefail
cd "/srv/$1"
for secret in secrets/*.txt; do openssl rand -hex 16 > "$secret"; done
docker compose up -d --wait --wait-timeout 60 --force-recreate 2>/dev/null
echo "Secrets neufs : $(cd secrets && ls | sed 's/\.txt$//' | paste -sd ' '). Le site a redémarré, prévenez l'équipe."
