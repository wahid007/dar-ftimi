#!/bin/bash
# npm sans l'installer : bash outils/npm.sh audit
docker run --rm -u "$(id -u):$(id -g)" -e HOME=/tmp -e NPM_CONFIG_UPDATE_NOTIFIER=false -v "$PWD:/app" -w /app node:26-slim npm "$@"
