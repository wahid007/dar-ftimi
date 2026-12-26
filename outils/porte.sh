#!/bin/bash
# Ferme « main » : rien n'y entre sans une demande où ces travaux sont verts.
#   bash outils/porte.sh essais image
#   bash outils/porte.sh essais image controles analyse     « analyse » : le défaut grave vu dans le code bloque aussi
set -euo pipefail
regle=$(python3 - "$@" <<'FIN'
import json, sys
travaux = [t for t in sys.argv[1:] if t != "analyse"]
regles = [
    {"type": "deletion"},
    {"type": "non_fast_forward"},
    {"type": "pull_request", "parameters": {"required_approving_review_count": 0, "dismiss_stale_reviews_on_push": False,
        "require_code_owner_review": False, "require_last_push_approval": False, "required_review_thread_resolution": False}},
    {"type": "required_status_checks", "parameters": {"strict_required_status_checks_policy": False,
        "required_status_checks": [{"context": t} for t in travaux]}},
]
if "analyse" in sys.argv:
    regles.append({"type": "code_scanning", "parameters": {"code_scanning_tools": [
        {"tool": "CodeQL", "security_alerts_threshold": "high_or_higher", "alerts_threshold": "errors"}]}})
print(json.dumps({"name": "Porte de main", "target": "branch", "enforcement": "active",
    "conditions": {"ref_name": {"include": ["~DEFAULT_BRANCH"], "exclude": []}}, "rules": regles}))
FIN
)
ancienne=$(gh api "repos/{owner}/{repo}/rulesets" --jq '.[] | select(.name == "Porte de main") | .id' < /dev/null)
if [ -n "$ancienne" ]; then vers=(-X PUT "repos/{owner}/{repo}/rulesets/$ancienne"); else vers=("repos/{owner}/{repo}/rulesets"); fi
gh api "${vers[@]}" --input - --jq '"main est fermée : " + .enforcement' <<< "$regle"
echo "Il faut : $*"
