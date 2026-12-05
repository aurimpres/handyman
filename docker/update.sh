#!/bin/bash
# Pull the latest prod image (ghcr) and restart.
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
cd "${ROOT_DIR}"

COMPOSE="docker compose -f docker-compose.prod.yml"
$COMPOSE pull web
$COMPOSE up -d

# Reclaim the now-dangling previous image so the disk doesn't creep up each deploy.
docker image prune -f

echo "Done. Handyman updated and restarted."
