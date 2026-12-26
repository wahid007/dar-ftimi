#!/bin/bash
# Où passe le temps ? Les étapes de la dernière exécution, la plus longue en premier : bash outils/durees.sh [workflow.yml]
depot=$(gh repo view --json nameWithOwner --jq .nameWithOwner)
numero=$(gh run list --workflow "${1:-chaine.yml}" --status completed --limit 1 --json databaseId --jq '.[0].databaseId')
gh api "repos/$depot/actions/runs/$numero/jobs" --jq '.jobs[] | select(.conclusion != "skipped") | .name as $travail | .steps[] |
  select(.completed_at and .started_at) | ((.completed_at | fromdate) - (.started_at | fromdate)) as $s | select($s >= 2) | "\($s) s\t\($travail)\t\(.name)"' | sort -rn | head -12
gh run view "$numero" --json startedAt,updatedAt --jq '"\n\((.updatedAt | fromdate) - (.startedAt | fromdate)) s du début à la fin"'
