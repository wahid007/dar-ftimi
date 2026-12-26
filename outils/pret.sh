#!/bin/bash
# Suis-je prêt à rendre ? Depuis le dépôt : bash outils/pret.sh NOM
# Regarde le dépôt, GitHub et le serveur. Ne change rien.
nom=${1:?donnez le nom de votre application}
manque=0
voir() { # phrase, commande…
  if "${@:2}" >/dev/null 2>&1; then echo "✓ $1"; else echo "✗ $1"; manque=$((manque + 1)); fi
}
IMAGE=$(sed -n 's/^  IMAGE: //p' .github/workflows/chaine.yml)
source livraison/reglages.conf
maison() { sudo bash -c "cd /srv/$nom && $1"; }

remplis() { ! grep -rln "À REMPLIR" --include=*.md --include=*.sh --include=*.yml --exclude=pret.sh .; }
documents() { ls README.md MENACES.md SECURITE.md INCIDENT.md docs/{cadrage,preuves,recit,demonstration}.md; }
envoye() { [ -z "$(git status --porcelain)" ] && git fetch -q origin main && [ "$(git rev-parse origin/main)" = "$(git rev-parse HEAD)" ]; }
verte() { [ "$(gh run list --branch main --workflow chaine.yml --limit 1 --json conclusion --jq '.[0].conclusion')" = success ]; }
fermee() { # une règle active sur main, qui demande les trois travaux
  local demandes
  demandes=$(gh api "repos/{owner}/{repo}/rules/branches/main" --jq '.[] | select(.type == "required_status_checks") | .parameters.required_status_checks[].context')
  for travail in essais controles image; do grep -qx $travail <<< "$demandes" || return 1; done
}
analyse() { [ "$(gh api "repos/{owner}/{repo}/code-scanning/default-setup" --jq .state)" = configured ] && [ "$(gh api "repos/{owner}/{repo}/code-scanning/alerts?state=open&per_page=100" --jq '[.[] | select(.rule.security_severity_level == "high" or .rule.security_severity_level == "critical")] | length')" = 0 ]; }
sans_secret() { docker compose -f outils/compose.yaml run --rm secrets; }
exceptions() { # chacune a une date de fin, et elle n'est pas passée
  local jour
  [ "$(grep -c -- '- id:' outils/exceptions.yaml)" = "$(grep -c 'expired_at:' outils/exceptions.yaml)" ] || return 1
  for jour in $(sed -n 's/.*expired_at: *//p' outils/exceptions.yaml); do [[ "$jour" > "$(date +%F)" ]] || return 1; done
}
signee() { docker run --rm "$COSIGN" verify-attestation --type slsaprovenance1 --certificate-oidc-issuer https://token.actions.githubusercontent.com --certificate-identity "$ORIGINE" "$IMAGE:production"; }
verifie() { maison ". ./reglages.conf; [ -n \"\$ORIGINE\" ]"; }
en_service() { curl -fsS -m 5 "$SITE" && [ "$(docker image inspect "$(maison 'sed -n s/^IMAGE=//p .env')" --format '{{.Id}}')" = "$(docker pull -q "$IMAGE:production" >/dev/null; docker image inspect "$IMAGE:production" --format '{{.Id}}')" ]; }
sauvee() { maison '[ -n "$(find sauvegardes -name "20*" -size +0 -mmin -1560)" ]'; }
sonne() { maison '. ./reglages.conf; [ -n "$ALERTE" ]' && systemctl is-active "veiller-$nom.timer"; }
fini() { ! sudo test -e "/var/lib/incident-$nom"; }

echo "Le dépôt"
voir "les huit documents sont là" documents
voir "plus rien « à remplir »" remplis
voir "tout est envoyé sur main" envoye
echo "GitHub"
voir "la chaîne est verte" verte
voir "main est fermée, avec ses trois travaux" fermee
voir "l'analyse du code ne voit rien de grave" analyse
echo "La chaîne"
voir "aucun secret, dans toute l'histoire" sans_secret
voir "chaque exception a une date de fin à venir" exceptions
voir "l'image de production est signée par la chaîne" signee
echo "Le serveur"
voir "il refuse une image sans preuve" verifie
voir "il sert la version de production" en_service
voir "une sauvegarde de moins d'un jour" sauvee
voir "une alerte est branchée" sonne
voir "aucun exercice d'incident n'est resté ouvert" fini

[ $manque = 0 ] && echo "Vous pouvez rendre." || { echo "Il reste $manque point(s)."; exit 1; }
