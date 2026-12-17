#!/usr/bin/env bash
# Install the Playbooks plugin into the local omp profile.
#
# The supported path is the plugin installer, which also registers the package:
#
#   omp plugin install github:algochad/castiron-playbooks
#
# This script is the fallback for a build without plugin support: it puts the
# two skills and the built-in playbook where omp discovers them.
#
# Usage: bash install.sh [--skills-only]
#
#   ~/.omp/agent/skills/playbook-reader/   the reader skill (the CLI loads user skills here)
#   ~/.omp/agent/skills/playbook-author/   the author skill
#   ~/.omp/agent/playbooks/<id>/           the built-in playbook, where the reader skill looks
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROFILE="${OMP_PROFILE_DIR:-$HOME/.omp}"

if [[ ! -d "$HERE/skills" ]]; then
  echo "run this from the plugin root (no skills/ here)" >&2
  exit 1
fi

mkdir -p "$PROFILE/agent/skills" "$PROFILE/agent/playbooks"

for s in playbook-reader playbook-author; do
  rm -rf "$PROFILE/agent/skills/$s"
  cp -r "$HERE/skills/$s" "$PROFILE/agent/skills/$s"
done

for p in "$HERE"/playbooks/*/; do
  id="$(basename "$p")"
  rm -rf "$PROFILE/agent/playbooks/$id"
  cp -r "$p" "$PROFILE/agent/playbooks/$id"
done

echo "installed the skills and the built-in playbooks into $PROFILE/agent"
echo "restart omp (or start a new session) to pick them up"
