#!/usr/bin/env bash
# First-time installation on the server.
#
# Prerequisites:
#   - Docker Engine + Docker Compose v2
#   - echo $GHCR_PAT | docker login ghcr.io -u aurimpres --password-stdin
#   - .env file present in /opt/handyman/
#
# Usage:
#   bash docker/setup.sh
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
cd "${ROOT_DIR}"

REGISTRY="ghcr.io/aurimpres/handyman"

# 1. Pull latest image
echo "[1/3] Pulling image from GitHub Container Registry..."
docker compose pull web

# 2. Start services
echo "[2/3] Starting services..."
docker compose up -d

# 3. Wait for healthy and run migrations via entrypoint
echo "[3/3] Waiting for web to be healthy..."
sleep 10
docker compose logs --tail=30 web

echo ""
echo "Setup complete!"
echo "  App: https://handyman.aurim-dev.space"
echo ""
echo "To update later: bash docker/update.sh"
