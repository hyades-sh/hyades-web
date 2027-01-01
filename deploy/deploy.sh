#!/bin/sh
# Optional: build locally and rsync dist/ directly to your server.
# Usage:
#   EC2_HOST=ec2-user@<your-server-ip> SSH_KEY=~/.ssh/<key>.pem ./deploy/deploy.sh

set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
PROJECT_DIR=$(dirname "$SCRIPT_DIR")

EC2_HOST="${EC2_HOST:?Set EC2_HOST (e.g. ec2-user@your-server-ip)}"
REMOTE_DIR="${REMOTE_DIR:-~/hyades-web/dist}"
SSH_OPTS=""
if [ -n "${SSH_KEY:-}" ]; then
  SSH_OPTS="-i ${SSH_KEY}"
fi

cd "$PROJECT_DIR"
ASTRO_TELEMETRY_DISABLED=1 npm run build

ssh $SSH_OPTS "$EC2_HOST" "mkdir -p ${REMOTE_DIR}"
rsync -avz --delete -e "ssh $SSH_OPTS" "${PROJECT_DIR}/dist/" "${EC2_HOST}:${REMOTE_DIR}/"

echo ""
echo "Synced dist/ to ${EC2_HOST}:${REMOTE_DIR}/"
echo "Test: curl -fsSI https://hyades.sh/ && curl -fsSL https://hyades.sh/install.sh | head -n 5"
