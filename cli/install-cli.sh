#!/usr/bin/env sh
set -eu

BASE_URL="${DEPLOX_CLI_BASE_URL:-https://get.deplox.cloud/cli/releases}"
CHANNEL="${DEPLOX_CLI_CHANNEL:-stable}"
VERSION="${DEPLOX_CLI_VERSION:-}"
INSTALL_DIR="${DEPLOX_INSTALL_DIR:-}"

while [ $# -gt 0 ]; do
  case "$1" in
    --channel)
      CHANNEL="$2"
      shift 2
      ;;
    --version)
      VERSION="$2"
      shift 2
      ;;
    --install-dir)
      INSTALL_DIR="$2"
      shift 2
      ;;
    --base-url)
      BASE_URL="$2"
      shift 2
      ;;
    -h|--help)
      echo "Usage: install-cli.sh [--channel stable|rc|dev] [--version vX.Y.Z] [--install-dir DIR]"
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      exit 1
      ;;
  esac
done

case "${CHANNEL}" in
  stable|latest) CHANNEL="stable"; CHANNEL_DIR="latest" ;;
  rc) CHANNEL="rc"; CHANNEL_DIR="rc" ;;
  dev) CHANNEL="dev"; CHANNEL_DIR="dev" ;;
  *)
    echo "Unsupported channel '${CHANNEL}'. Use stable, rc, or dev." >&2
    exit 1
    ;;
esac

if [ -z "${INSTALL_DIR}" ]; then
  if [ "$(id -u)" -eq 0 ]; then
    INSTALL_DIR="/usr/local/bin"
  else
    INSTALL_DIR="${HOME}/.local/bin"
  fi
fi

OS="$(uname -s | tr '[:upper:]' '[:lower:]')"
case "${OS}" in
  linux) GOOS="linux" ;;
  darwin) GOOS="darwin" ;;
  *)
    echo "Unsupported operating system: ${OS}" >&2
    exit 1
    ;;
esac

ARCH="$(uname -m)"
case "${ARCH}" in
  x86_64|amd64) GOARCH="amd64" ;;
  arm64|aarch64) GOARCH="arm64" ;;
  *)
    echo "Unsupported architecture: ${ARCH}" >&2
    exit 1
    ;;
esac

BASE_URL="${BASE_URL%/}"
ASSET="deplox-${GOOS}-${GOARCH}"

download() {
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL "$1" -o "$2"
  elif command -v wget >/dev/null 2>&1; then
    wget -qO "$2" "$1"
  else
    echo "Either curl or wget is required." >&2
    exit 1
  fi
}

sha256_file() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | awk '{print $1}'
  elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 "$1" | awk '{print $1}'
  else
    echo "Either sha256sum or shasum is required to verify the download." >&2
    exit 1
  fi
}

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "${TMP_DIR}"' EXIT INT TERM

EXPLICIT_VERSION="false"
if [ -n "${VERSION}" ]; then
  EXPLICIT_VERSION="true"
else
  download "${BASE_URL}/${CHANNEL_DIR}/VERSION" "${TMP_DIR}/VERSION"
  VERSION="$(tr -d '[:space:]' < "${TMP_DIR}/VERSION")"
fi

if [ -z "${VERSION}" ]; then
  echo "Failed to resolve CLI version." >&2
  exit 1
fi

if [ "${EXPLICIT_VERSION}" = "false" ] && [ "${CHANNEL}" = "stable" ]; then
  case "${VERSION}" in
    *-*)
      echo "Refusing prerelease version '${VERSION}' on stable channel." >&2
      exit 1
      ;;
  esac
fi

download "${BASE_URL}/${VERSION}/SHA256SUMS" "${TMP_DIR}/SHA256SUMS"
EXPECTED="$(awk -v target="${ASSET}" '{f=$2; sub(/^\*/, "", f); if (f == target) {print $1; exit}}' "${TMP_DIR}/SHA256SUMS")"
if [ -z "${EXPECTED}" ]; then
  echo "Checksum entry for ${ASSET} not found in SHA256SUMS." >&2
  exit 1
fi

download "${BASE_URL}/${VERSION}/${ASSET}" "${TMP_DIR}/${ASSET}"
ACTUAL="$(sha256_file "${TMP_DIR}/${ASSET}")"
if [ "${ACTUAL}" != "${EXPECTED}" ]; then
  echo "SHA-256 verification failed for ${ASSET}: expected ${EXPECTED}, got ${ACTUAL}" >&2
  exit 1
fi

mkdir -p "${INSTALL_DIR}"
chmod 0755 "${TMP_DIR}/${ASSET}"
mv "${TMP_DIR}/${ASSET}" "${INSTALL_DIR}/deplox"

echo "Installed deplox ${VERSION} to ${INSTALL_DIR}/deplox"
case ":${PATH}:" in
  *":${INSTALL_DIR}:"*) ;;
  *)
    echo "Add ${INSTALL_DIR} to your PATH:"
    echo "  export PATH=\"${INSTALL_DIR}:\$PATH\""
    ;;
esac
