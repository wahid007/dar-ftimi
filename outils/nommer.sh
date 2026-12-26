#!/bin/bash
# Écrit votre compte GitHub et le nom de votre application partout où il le faut : bash outils/nommer.sh NOM
set -euo pipefail
nom=${1:?donnez le nom de votre application, en minuscules, sans espace}
[[ "$nom" =~ ^[a-z][a-z0-9-]+$ ]] || { echo "Des minuscules, des chiffres et des tirets seulement" >&2; exit 1; }
compte=$(gh api user --jq .login)
fichiers=$(grep -rlE "votre-(nom|appli)" .github livraison)
# Le registre veut des minuscules ; l'adresse du dépôt, elle, garde les majuscules de votre compte
sed -i "s#ghcr.io/votre-nom/votre-appli#ghcr.io/${compte,,}/$nom#g; s#votre-nom#$compte#g; s#votre-appli#$nom#g" $fichiers
echo "$compte/$nom, écrit dans $(wc -w <<< "$fichiers") fichiers"
