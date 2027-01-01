#!/bin/sh
# Pull the latest built static site from GitHub Releases onto EC2 (zero downtime).
# Usage on EC2:
#   ./pull-ec2.sh
#   TARGET_DIR=~/hyades-web/dist ./pull-ec2.sh

set -eu

REPO="${REPO:-hyades-sh/hyades-web}"
TAG="${TAG:-latest}"
TARGET_DIR="${TARGET_DIR:-${HOME}/hyades-web/dist}"
URL="https://github.com/${REPO}/releases/download/${TAG}/hyades-web-dist.tar.gz"

PARENT_DIR=$(dirname "$TARGET_DIR")
mkdir -p "$PARENT_DIR" "$TARGET_DIR"

TMP_DIR=$(mktemp -d "${PARENT_DIR}/.dist-tmp.XXXXXX")
trap 'rm -rf "$TMP_DIR"' EXIT

echo "Downloading ${URL}..."
curl -fsSL "$URL" -o "${TMP_DIR}/dist.tar.gz"
mkdir -p "${TMP_DIR}/extracted"
tar -xzf "${TMP_DIR}/dist.tar.gz" -C "${TMP_DIR}/extracted"

# Replace contents in-place so Docker bind-mount inode stays valid for Caddy.
find "$TARGET_DIR" -mindepth 1 -maxdepth 1 -exec rm -rf {} +
cp -a "${TMP_DIR}/extracted/." "$TARGET_DIR/"

echo "Updated ${TARGET_DIR} from ${REPO}@${TAG}."
