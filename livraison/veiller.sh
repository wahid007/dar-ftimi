#!/bin/bash
# Regarde la maison, et fait sonner le téléphone : sudo veiller NOM
# Une panne doit durer trois passages avant de sonner. Elle sonne une fois, puis une autre fois quand tout va mieux.
set -euo pipefail
cd "/srv/$1"
source reglages.conf
[ -f .env ] || exit 0 # rien n'a encore été mis en service
mkdir -p veille

sonner() { # titre, message
  echo "$1 : $2"
  [ -z "$ALERTE" ] || curl -fsS -m 10 -o /dev/null -H "Title: $1" -d "$2" "$ALERTE" || echo "L'alerte n'est pas partie" >&2
}
regarder() { # nom, passages avant de sonner, message, commande
  local rates
  rates=$(cat "veille/$1" 2>/dev/null || echo 0)
  if "$4"; then
    [ "$rates" -lt "$2" ] || sonner "$nom : réparé" "C'est fini : « $3 »"
    echo 0 > "veille/$1"
  else
    rates=$((rates + 1))
    echo $rates > "veille/$1"
    [ $rates != "$2" ] || sonner "$nom : à regarder" "$3"
  fi
}

nom=$1
repond() { curl -fsS -m 5 -o /dev/null "$SITE" 2>/dev/null; }
de_la_chaine() { # rien d'autre ne tourne que les images écrites dans compose.yaml et .env
  local voulues
  voulues=$(docker compose config --images | xargs docker image inspect -f '{{.Id}}') || return 1
  ! docker ps -q -f "label=com.docker.compose.project=$nom" | xargs -r docker inspect -f '{{.Image}}' | grep -vqxF "$voulues"
}
recente() { [ -n "$(find sauvegardes -name '20*' -size +0 -mmin -1560 -print -quit)" ]; } # 26 heures
complete() { # le nombre de lignes n'a pas fondu
  local avant maintenant
  [ -n "$COMPTER" ] || return 0
  maintenant=$(bash -c "$COMPTER" 2>/dev/null < /dev/null | tr -dc 0-9)
  avant=$(cat veille/lignes 2>/dev/null || echo 0)
  [ -n "$maintenant" ] || return 0 # le site ne répond pas : une autre alerte le dit
  [ "$maintenant" -ge $((avant / 2)) ] || return 1
  echo "$maintenant" > veille/lignes
}
de_la_place() { [ "$(df --output=pcent . | tr -dc 0-9)" -lt 90 ]; }

regarder site 3 "Le site ne répond plus." repond
regarder origine 1 "Une image inconnue est en marche." de_la_chaine
regarder donnees 1 "Plus de la moitié des données a disparu." complete
regarder sauvegarde 1 "Aucune sauvegarde depuis plus d'un jour." recente
regarder place 1 "Le disque est presque plein." de_la_place
