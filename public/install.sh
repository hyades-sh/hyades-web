#!/bin/sh
# Constellation CLI installer — https://hyades.sh
# Usage:
#   curl -fsSL https://hyades.sh/install.sh | sh
#   VERSION=v0.1.3 curl -fsSL https://hyades.sh/install.sh | sh
#   INSTALL_DIR=$HOME/.local/bin curl -fsSL https://hyades.sh/install.sh | sh

set -eu

REPO="hyades-sh/constellation"
BINARY="constellation"

need_cmd() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "Error: required command '$1' not found." >&2
    exit 1
  fi
}

need_cmd curl
need_cmd tar

OS=$(uname -s | tr '[:upper:]' '[:lower:]')
case "$OS" in
  linux)  OS="linux" ;;
  darwin) OS="darwin" ;;
  *)
    echo "Error: unsupported OS '$OS'. Prebuilt binaries are available for Linux and macOS." >&2
    exit 1
    ;;
esac

ARCH=$(uname -m)
case "$ARCH" in
  x86_64|amd64)  ARCH="amd64" ;;
  arm64|aarch64) ARCH="arm64" ;;
  *)
    echo "Error: unsupported architecture '$ARCH'. Supported: amd64, arm64." >&2
    exit 1
    ;;
esac

VERSION="${VERSION:-}"
if [ -z "$VERSION" ]; then
  echo "Fetching latest Constellation release..."
  RELEASE_JSON=$(curl -fsSL "https://api.github.com/repos/${REPO}/releases/latest")
  VERSION=$(printf '%s\n' "$RELEASE_JSON" | sed -n 's/.*"tag_name":[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1)
  if [ -z "$VERSION" ]; then
    echo "Error: could not determine latest release tag from GitHub." >&2
    echo "You can specify one explicitly: VERSION=v0.1.3 curl -fsSL https://hyades.sh/install.sh | sh" >&2
    exit 1
  fi
fi

ARCHIVE="${BINARY}_${VERSION}_${OS}_${ARCH}.tar.gz"
BASE_URL="https://github.com/${REPO}/releases/download/${VERSION}"

TMP_DIR=$(mktemp -d)
trap 'rm -rf "$TMP_DIR"' EXIT

echo "Downloading ${ARCHIVE}..."
curl -fsSL "${BASE_URL}/${ARCHIVE}" -o "${TMP_DIR}/${ARCHIVE}"

echo "Verifying SHA-256 checksum..."
if curl -fsSL "${BASE_URL}/checksums.txt" -o "${TMP_DIR}/checksums.txt"; then
  EXPECTED=$(grep " ${ARCHIVE}\$" "${TMP_DIR}/checksums.txt" | awk '{print $1}')
  if [ -n "$EXPECTED" ]; then
    if command -v sha256sum >/dev/null 2>&1; then
      ACTUAL=$(sha256sum "${TMP_DIR}/${ARCHIVE}" | awk '{print $1}')
    elif command -v shasum >/dev/null 2>&1; then
      ACTUAL=$(shasum -a 256 "${TMP_DIR}/${ARCHIVE}" | awk '{print $1}')
    else
      echo "Warning: neither sha256sum nor shasum found; skipping checksum verification." >&2
      ACTUAL="$EXPECTED"
    fi
    if [ "$EXPECTED" != "$ACTUAL" ]; then
      echo "Error: checksum mismatch for ${ARCHIVE}." >&2
      echo "  expected: ${EXPECTED}" >&2
      echo "  actual:   ${ACTUAL}" >&2
      exit 1
    fi
  fi
fi

tar -xzf "${TMP_DIR}/${ARCHIVE}" -C "${TMP_DIR}"
chmod +x "${TMP_DIR}/${BINARY}"

if [ -n "${INSTALL_DIR:-}" ]; then
  TARGET_DIR="$INSTALL_DIR"
elif [ -d "/usr/local/bin" ] && [ -w "/usr/local/bin" ]; then
  TARGET_DIR="/usr/local/bin"
else
  TARGET_DIR="${HOME}/.local/bin"
fi

mkdir -p "$TARGET_DIR"
mv "${TMP_DIR}/${BINARY}" "${TARGET_DIR}/${BINARY}"

echo ""
echo "Installed ${BINARY} ${VERSION} to ${TARGET_DIR}/${BINARY}"

case ":${PATH}:" in
  *":${TARGET_DIR}:"*) ;;
  *)
    echo ""
    echo "Add ${TARGET_DIR} to your PATH:"
    echo "  export PATH=\"${TARGET_DIR}:\$PATH\""
    ;;
esac

echo ""
echo "Next steps:"
echo "  ${BINARY} ui --demo                                  # preview the UI locally"
echo "  ${BINARY} signup --managed https://mesh.hyades.sh    # sign up with a beta invite code"
echo "  ${BINARY} --help"
