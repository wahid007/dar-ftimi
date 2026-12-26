#!/bin/bash
# Garde une copie des données, quatorze jours : sudo sauver NOM
# Remet une copie :                              sudo sauver NOM remettre /srv/NOM/sauvegardes/FICHIER
set -euo pipefail
cd "/srv/$1"
source reglages.conf
[ -n "$SAUVER" ] || { echo "SAUVER est vide dans /srv/$1/reglages.conf" >&2; exit 1; }
compter() { bash -c "$COMPTER" < /dev/null | tr -dc 0-9; }

if [ "${2:-}" = remettre ]; then
  [ -s "$3" ] || { echo "Ce fichier est vide, ou n'existe pas : $3" >&2; exit 1; }
  bash -c "$REMETTRE" < "$3"
  echo "Remis : $(compter) lignes, depuis ${3##*/}"
  exit 0
fi

fichier=sauvegardes/$(date +%F-%Hh%M)
trap 'rm -f "$fichier.en-cours"' EXIT # une copie interrompue ne doit pas passer pour une sauvegarde
bash -c "$SAUVER" < /dev/null > "$fichier.en-cours"
[ -s "$fichier.en-cours" ] || { echo "La copie est vide, je ne la garde pas" >&2; exit 1; }
mv "$fichier.en-cours" "$fichier"
find sauvegardes -name '20*' -mtime +14 -delete
echo "Gardé : $(compter) lignes, dans $fichier"
