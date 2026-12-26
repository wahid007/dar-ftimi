#!/bin/bash
# L'exercice d'incident, sur votre propre serveur et nulle part ailleurs.
#   sudo bash outils/incident.sh NOM           garde une copie de tout, puis abîme une chose tirée au sort
#   sudo bash outils/incident.sh NOM fini      arrête le chronomètre, et regarde si tout est réparé
#   sudo bash outils/incident.sh NOM annuler   remet la maison comme avant l'exercice
# Ne lisez pas la suite avant votre premier tirage : elle dit ce qui peut arriver.
set -euo pipefail
[ "$(id -u)" = 0 ] || { echo "À lancer avec sudo" >&2; exit 1; }
nom=${1:?donnez le nom de votre application}
cd "/srv/$nom"
source reglages.conf
garde=/var/lib/incident-$nom

volumes() { docker volume ls -q -f "label=com.docker.compose.project=$nom"; }
repond() { curl -fsS -m 5 -o /dev/null "$SITE" 2>/dev/null; }
compter() { bash -c "$COMPTER" < /dev/null 2>/dev/null | tr -dc 0-9; }
export IMAGE
IMAGE=$(sed -n 's/^IMAGE=//p' .env)

commencer() {
  [ ! -e "$garde" ] || { echo "Un exercice est déjà ouvert : « fini » ou « annuler » d'abord" >&2; exit 1; }
  repond || { echo "Le site doit répondre avant l'exercice" >&2; exit 1; }
  [ -n "$COMPTER" ] || { echo "Remplissez COMPTER dans /srv/$nom/reglages.conf" >&2; exit 1; }
  local lignes; lignes=$(compter || true)
  [ "${lignes:-0}" -gt 1 ] || { echo "Mettez au moins deux lignes inventées dans votre application" >&2; exit 1; }
  [ -n "$(find sauvegardes -name '20*' -size +0 -mmin -60 -print -quit)" ] || { echo "Faites d'abord une sauvegarde : sudo sauver $nom" >&2; exit 1; }

  # La copie de secours de l'exercice. Elle ne sert qu'à « annuler » : une vraie panne n'en a pas
  install -d -m 700 "$garde" "$garde/volumes"
  cp -a "/srv/$nom" "$garde/maison"
  docker compose stop 2>/dev/null
  for volume in $(volumes); do tar -C "$(docker volume inspect -f '{{.Mountpoint}}' "$volume")" -cf "$garde/volumes/$volume.tar" .; done
  docker compose up -d --wait 2>/dev/null
  compter > "$garde/lignes"
  sha256sum secrets/*.txt > "$garde/secrets.sha256"

  local cartes=(boite donnees reglage cle)
  local carte=${CARTE:-${cartes[RANDOM % 4]}}
  echo "$carte" > "$garde/carte"
  "$carte" > /dev/null 2>&1
  date +%s > "$garde/debut"
  echo "Il est $(date +%Hh%M). Le téléphone sonne :"
  case $carte in
    boite) echo "« Tout marche. Mais hier soir, un inconnu a dit à l'accueil qu'il connaissait bien notre serveur. C'est normal ? »" ;;
    donnees) echo "« J'ouvre la page, et il n'y a plus rien. Hier, tout y était. »" ;;
    reglage) echo "« La page ne s'ouvre plus depuis ce matin. Personne n'a rien touché. »" ;;
    cle) echo "« Quelqu'un vient de m'écrire. Le message dit : \"Voici un de vos mots de passe\", et ensuite : $(cut -c1-6 "$(ls secrets/*.txt | head -1)")… »" ;;
  esac
  echo "Le chronomètre tourne. INCIDENT.md, puis à vous."
}

# Une image qui n'est pas passée par la chaîne tourne à la place de la vôtre. Elle se conduit comme l'autre.
boite() {
  printf 'FROM %s\nLABEL org.opencontainers.image.version=999 org.opencontainers.image.source=inconnue\n' "$IMAGE" | docker build -q -t "$nom-intrus" -
  IMAGE=$nom-intrus docker compose up -d --wait
}
# Les données ont disparu.
donnees() {
  docker compose down
  for volume in $(volumes); do find "$(docker volume inspect -f '{{.Mountpoint}}' "$volume")" -mindepth 1 -delete; done
  docker compose up -d
}
# Un secret a été vidé, et la machine a redémarré.
reglage() {
  : > "$(ls secrets/*.txt | head -1)"
  docker compose restart
}
# Un secret est connu. Rien n'est cassé.
cle() { :; }

finir() {
  [ -e "$garde/debut" ] || { echo "Aucun exercice en cours" >&2; exit 1; }
  local carte debut minutes manque=0
  carte=$(cat "$garde/carte") debut=$(cat "$garde/debut")
  minutes=$((($(date +%s) - debut + 59) / 60))
  dire() { if [ "$1" = 0 ]; then echo "  ✓ $2"; else echo "  ✗ $2"; manque=1; fi; }
  depuis() { [ "$(date -d "$(docker inspect -f '{{.State.StartedAt}}' "$1")" +%s)" -ge "$debut" ]; }

  echo "Après $minutes min :"
  repond && dire 0 "le site répond" || dire 1 "le site ne répond pas"
  local voulue conteneur
  voulue=$(docker image inspect "$IMAGE" --format '{{.Id}}')
  conteneur=$(docker ps -q -f "label=com.docker.compose.project=$nom" | xargs -r docker inspect -f '{{.Image}} {{.Id}}' | grep "^$voulue" | cut -d' ' -f2 | head -1 || true)
  [ -n "$conteneur" ] && dire 0 "l'image en marche est celle de la chaîne" || dire 1 "l'image en marche n'est pas celle de la chaîne"
  [ "$(compter)" -ge "$(cat "$garde/lignes")" ] 2>/dev/null && dire 0 "les données sont là" || dire 1 "il manque des données : $(compter) au lieu de $(cat "$garde/lignes")"
  if [ "$carte" != donnees ]; then # quelqu'un est entré, ou un secret est perdu : ils ont tous changé, et le site a redémarré ensuite
    local anciens
    anciens=$(sha256sum secrets/*.txt | grep -cFxf "$garde/secrets.sha256" || true)
    [ "$carte" = reglage ] && anciens=0
    [ "$anciens" = 0 ] && [ -z "$(find secrets -name '*.txt' -empty)" ] && dire 0 "les secrets sont neufs" || dire 1 "un ancien secret marche encore, ou il en manque un"
    [ -n "$conteneur" ] && depuis "$conteneur" && dire 0 "le site a redémarré avec eux" || dire 1 "le site n'a pas redémarré depuis"
  fi
  [ $manque = 0 ] || { echo "Pas encore. Le chronomètre tourne toujours."; exit 1; }
  case $carte in
    boite) echo "C'était : une image inconnue à la place de la vôtre." ;;
    donnees) echo "C'était : des données effacées." ;;
    reglage) echo "C'était : un secret vidé." ;;
    cle) echo "C'était : un secret connu de quelqu'un d'autre." ;;
  esac
  echo "Réparé en $minutes min. Racontez-le dans docs/recit.md pendant que c'est frais."
  rm -rf "$garde"
  docker image rm -f "$nom-intrus" >/dev/null 2>&1 || true
}

annuler() {
  [ -e "$garde/maison" ] || { echo "Aucun exercice en cours" >&2; exit 1; }
  docker compose down 2>/dev/null
  cp -a "$garde/maison/." "/srv/$nom/"
  for archive in "$garde"/volumes/*.tar; do
    [ -e "$archive" ] || continue
    local volume dossier
    volume=$(basename "$archive" .tar)
    dossier=$(docker volume inspect -f '{{.Mountpoint}}' "$volume")
    find "$dossier" -mindepth 1 -delete
    tar -C "$dossier" -xf "$archive"
  done
  IMAGE=$(sed -n 's/^IMAGE=//p' .env)
  docker compose up -d --wait 2>/dev/null
  rm -rf "$garde"
  docker image rm -f "$nom-intrus" >/dev/null 2>&1 || true
  echo "La maison est comme avant l'exercice."
}

case ${2:-} in "") commencer ;; fini) finir ;; annuler) annuler ;; *) echo "fini, ou annuler ?" >&2; exit 1 ;; esac
