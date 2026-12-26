#!/bin/bash
# Écrit la version exacte et l'empreinte de chaque bibliothèque, jamais plus jeune que sept jours : bash outils/figer.sh
for liste in requirements requirements-essais; do
  docker run --rm -u "$(id -u):$(id -g)" -e HOME=/tmp -v "$PWD:/app" -w /app ghcr.io/astral-sh/uv:python3.14-trixie-slim \
    uv pip compile -q --upgrade --generate-hashes --exclude-newer "7 days" --custom-compile-command "bash outils/figer.sh" "$liste.in" -o "$liste.txt"
done
