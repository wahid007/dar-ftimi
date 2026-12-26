#!/bin/bash
# Installe la maison de votre application, ou la met à jour : sudo bash livraison/installer.sh NOM
# NOM est aussi le « name » de compose.yaml. Rien n'est effacé : ni les données, ni les secrets, ni les réglages du serveur.
set -euo pipefail
[ "$(id -u)" = 0 ] || { echo "À lancer avec sudo" >&2; exit 1; }
nom=${1:?donnez le nom de votre application}
ici=$(cd "$(dirname "$0")" && pwd)
maison=/srv/$nom
grep -qx "name: $nom" "$ici/compose.yaml" || { echo "compose.yaml doit commencer par « name: $nom »" >&2; exit 1; }

install -d -m 700 "$maison" "$maison/secrets" "$maison/sauvegardes"
install -m 600 "$ici/compose.yaml" "$maison/compose.yaml"
[ -f "$maison/reglages.conf" ] || install -m 600 "$ici/reglages.conf" "$maison/reglages.conf"
for secret in $(grep -oE 'secrets/[a-z-]+\.txt' "$ici/compose.yaml"); do
  [ -s "$maison/$secret" ] || { openssl rand -hex 16 > "$maison/$secret"; echo "Secret tiré au hasard : $maison/$secret"; }
  chmod 644 "$maison/$secret" # le site n'est pas root ; le dossier, lui, est fermé
done
for script in suivre veiller sauver renouveler; do install -m 755 "$ici/$script.sh" "/usr/local/bin/$script"; done

source "$maison/reglages.conf"
minuterie() { # script, quand, rattraper un passage manqué ?
  printf '[Unit]\nDescription=%s %s\nAfter=docker.service\n\n[Service]\nType=oneshot\nExecStart=/usr/local/bin/%s %s\n' "$1" "$nom" "$1" "$nom" > "/etc/systemd/system/$1-$nom.service"
  printf '[Unit]\nDescription=%s %s, à heures fixes\n\n[Timer]\nOnCalendar=%s\nPersistent=%s\nAccuracySec=1s\n\n[Install]\nWantedBy=timers.target\n' "$1" "$nom" "$2" "$3" > "/etc/systemd/system/$1-$nom.timer"
}
minuterie suivre "${QUAND:-*:*:00}" false
minuterie veiller "*:*:30" false
minuterie sauver "*-*-* 23:00:00" true
systemctl daemon-reload
systemctl enable -q --now "suivre-$nom.timer" "veiller-$nom.timer" "sauver-$nom.timer"
echo "Installé dans $maison. Pour ne pas attendre la minuterie : sudo suivre $nom"
