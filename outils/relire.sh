#!/bin/bash
# Relit les fichiers de .github/workflows avant de les envoyer : bash outils/relire.sh
docker run --rm -v "$PWD:/depot:ro" -w /depot rhysd/actionlint:1.7.12 "$@" && echo "Rien à signaler."
