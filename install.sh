#!/usr/bin/env bash
# Install the Playbooks plugin into the local omp profile.
#
# Usage: bash install.sh [--plugin-only]
#
# Default: install three things, because they are discovered differently:
#   ~/.omp/plugins/node_modules/playbooks/  the plugin package (plugin scan)
#   ~/.omp/agent/skills/playbook-reader/     the reader skill  (the CLI loads user skills here)
#   ~/.omp/agent/skills/playbook-author/     the author skill
#   ~/.omp/agent/playbooks/<id>/             the built-in playbook, where the reader skill looks
#
# --plugin-only installs just the plugin package (for builds where marketplace-installed
# plugins are what surfaces).
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROFILE="${OMP_PROFILE_DIR:-$HOME/.omp}"
PLUGIN_ONLY=0
[[ "${1:-}" == "--plugin-only" ]] && PLUGIN_ONLY=1

if [[ ! -f "$HERE/.omp-plugin/plugin.json" ]]; then
  echo "run this from the plugin root (no .omp-plugin/plugin.json here)" >&2
  exit 1
fi

mkdir -p "$PROFILE/plugins/node_modules/playbooks" "$PROFILE/agent/skills" "$PROFILE/agent/playbooks"
rm -rf "$PROFILE/plugins/node_modules/playbooks/.omp-plugin" "$PROFILE/plugins/node_modules/playbooks/skills" "$PROFILE/plugins/node_modules/playbooks/playbooks"
cp -r "$HERE/.omp-plugin" "$HERE/skills" "$HERE/playbooks" "$PROFILE/plugins/node_modules/playbooks/"

if [[ $PLUGIN_ONLY -eq 0 ]]; then
  for s in playbook-reader playbook-author; do
    rm -rf "$PROFILE/agent/skills/$s"
    cp -r "$HERE/skills/$s" "$PROFILE/agent/skills/$s"
  done
  for p in "$HERE"/playbooks/*/; do
    id="$(basename "$p")"
    rm -rf "$PROFILE/agent/playbooks/$id"
    cp -r "$p" "$PROFILE/agent/playbooks/$id"
  done
fi

echo "installed into $PROFILE (plugin package, skills and playbooks)"
echo "restart omp (or start a new session) to pick them up"
