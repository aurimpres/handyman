#!/bin/bash
# Pull latest image and restart — same as Plane-web's update.sh
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
cd "${ROOT_DIR}"

docker compose pull web
docker compose up -d

echo "Done. Handyman updated and restarted."
