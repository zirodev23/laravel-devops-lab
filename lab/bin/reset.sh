#!/usr/bin/env bash
# Destroy the whole lab (repos, images, server) and start from zero.
set -euo pipefail
cd "$(dirname "$0")/.."
read -rp "This deletes ALL lab data (Gitea repos, registry, VPS). Continue? [y/N] " ok
[ "$ok" = y ] || exit 0
docker compose --profile build down -v --remove-orphans
rm -rf .secrets .env
echo "Lab removed. Run 'make setup' to start again."
