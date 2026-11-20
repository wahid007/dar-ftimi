#!/bin/bash
# La maison d'essai, sur votre machine : le site, une vraie base, quatre demandes inventées.
# bash outils/maison.sh            construit et lance, sur http://localhost:3000
# bash outils/maison.sh arreter    arrête et efface tout
set -euo pipefail
mkdir -p .maison/secrets
maison() { docker compose -p maison -f livraison/compose.yaml --project-directory .maison "$@"; }
export IMAGE=dar-ftimi:essai

maison down -v >/dev/null 2>&1 || true
[ "${1:-}" = arreter ] && { echo "La maison d'essai est effacée."; exit 0; }

docker build -q -t "$IMAGE" . >/dev/null || { echo "L'image ne se construit pas : docker build . pour lire pourquoi" >&2; exit 1; }
openssl rand -hex 16 > .maison/secrets/base.txt
echo tozeur2027 > .maison/secrets/admin.txt # le même que chez Nadia
maison up -d --wait --wait-timeout 60 >/dev/null 2>&1 || { maison logs --tail 20 site; exit 1; }

demander() { curl -fsS -o /dev/null http://localhost:3000/demandes --data-urlencode "nom=$1" --data-urlencode "telephone=$2" -d "chambre=$3&arrivee=$4&nuits=$5" --data-urlencode "message=$6"; }
demander "Leïla" "+216 20 000 001" jasmin 2027-03-20 2 "Allergie aux noix"
demander "Sami" "+216 20 000 002" oasis 2027-04-02 3 ""
demander "M'hamed" "+216 20 000 003" palmier 2027-04-10 1 "J'arrive vers 19 h"
demander "Rania" "+216 20 000 004" jasmin 2027-05-01 4 ""
echo "Le site répond sur http://localhost:3000, avec quatre demandes inventées."
