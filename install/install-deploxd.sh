#!/usr/bin/env sh
set -eu

# Deplox Host Daemon (deploxd) 1-Line Bootstrap Script
# Target: Linux VPS (Ubuntu, Debian, Alpine, Fedora) with Podman & cgroups v2
# Overhead: <30 MB RAM, zero Docker daemon required, built-in Autonomous Self-Cleaning Janitor

DEFAULT_SERVER_URL="https://api.deplox.cloud"
SERVER_URL="${DEPLOX_SERVER_URL:-${DEFAULT_SERVER_URL}}"
DAEMON_TOKEN="${DEPLOX_DAEMON_TOKEN:-}"
NODE_ID="${DEPLOX_NODE_ID:-}"
PUBLIC_IP="${DEPLOX_PUBLIC_IP:-}"
PROXY_ADDR="${DEPLOX_PROXY_ADDR:-:80}"
PROXY_TLS_ADDR="${DEPLOX_PROXY_TLS_ADDR:-:443}"
TLS_MODE="${DEPLOX_TLS_MODE:-auto}"
TLS_EMAIL="${DEPLOX_TLS_EMAIL:-}"
INSTALL_SYSTEMD=0
NO_SYSTEMD=0
VERSION="${DEPLOX_VERSION:-latest}"
REPO="${DEPLOX_REPO:-}"
DOWNLOAD_URL="${DEPLOX_DOWNLOAD_URL:-}"
INSTALL_DIR="${DEPLOX_INSTALL_DIR:-/usr/local/bin}"

usage() {
  cat <<'EOF'
Usage: install-deploxd.sh [options]

Options:
  --server <url>            Control plane URL (env: DEPLOX_SERVER_URL, default: https://api.deplox.cloud)
  --token <token>           Node join/daemon token (env: DEPLOX_DAEMON_TOKEN)
  --node-id <id>            Node identifier (env: DEPLOX_NODE_ID, default: hostname)
  --public-ip <ip>          Explicit public IPv4 address (env: DEPLOX_PUBLIC_IP)
  --proxy-addr <addr>       EdgeProxy HTTP listen addr (env: DEPLOX_PROXY_ADDR, default: :80)
  --proxy-tls-addr <addr>   EdgeProxy HTTPS listen addr (env: DEPLOX_PROXY_TLS_ADDR, default: :443)
  --tls-mode <mode>         EdgeProxy TLS mode: local, acme, auto (env: DEPLOX_TLS_MODE, default: auto)
  --tls-email <email>       ACME registration email (env: DEPLOX_TLS_EMAIL)
  --install-systemd         Write /etc/deplox/deploxd.env and enable systemd service (auto-enabled when --token is set)
  --no-systemd              Skip systemd unit installation even when --token is provided
  --version <tag|latest>    Release tag to install (env: DEPLOX_VERSION, default: latest)
  --repo <owner/repo>       Use GitHub Releases from owner/repo instead of get.deplox.cloud (env: DEPLOX_REPO)
  --download-url <url>      Override base download URL (env: DEPLOX_DOWNLOAD_URL, default: https://get.deplox.cloud/releases/<version>)
  --install-dir <dir>       Destination binary directory (env: DEPLOX_INSTALL_DIR, default: /usr/local/bin)
  -h, --help                Show this help message and exit
EOF
}

require_value() {
  if [ "$#" -lt 2 ] || [ -z "${2:-}" ]; then
    echo "ERROR: Option $1 requires a value." >&2
    exit 1
  fi
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --server)
      require_value "$@"
      SERVER_URL="$2"
      shift 2
      ;;
    --server=*)
      SERVER_URL="${1#*=}"
      shift
      ;;
    --token)
      require_value "$@"
      DAEMON_TOKEN="$2"
      shift 2
      ;;
    --token=*)
      DAEMON_TOKEN="${1#*=}"
      shift
      ;;
    --node-id)
      require_value "$@"
      NODE_ID="$2"
      shift 2
      ;;
    --node-id=*)
      NODE_ID="${1#*=}"
      shift
      ;;
    --public-ip)
      require_value "$@"
      PUBLIC_IP="$2"
      shift 2
      ;;
    --public-ip=*)
      PUBLIC_IP="${1#*=}"
      shift
      ;;
    --proxy-addr)
      require_value "$@"
      PROXY_ADDR="$2"
      shift 2
      ;;
    --proxy-addr=*)
      PROXY_ADDR="${1#*=}"
      shift
      ;;
    --proxy-tls-addr)
      require_value "$@"
      PROXY_TLS_ADDR="$2"
      shift 2
      ;;
    --proxy-tls-addr=*)
      PROXY_TLS_ADDR="${1#*=}"
      shift
      ;;
    --tls-mode)
      require_value "$@"
      TLS_MODE="$2"
      shift 2
      ;;
    --tls-mode=*)
      TLS_MODE="${1#*=}"
      shift
      ;;
    --tls-email)
      require_value "$@"
      TLS_EMAIL="$2"
      shift 2
      ;;
    --tls-email=*)
      TLS_EMAIL="${1#*=}"
      shift
      ;;
    --install-systemd)
      INSTALL_SYSTEMD=1
      shift
      ;;
    --no-systemd)
      NO_SYSTEMD=1
      shift
      ;;
    --version)
      require_value "$@"
      VERSION="$2"
      shift 2
      ;;
    --version=*)
      VERSION="${1#*=}"
      shift
      ;;
    --repo)
      require_value "$@"
      REPO="$2"
      shift 2
      ;;
    --repo=*)
      REPO="${1#*=}"
      shift
      ;;
    --download-url)
      require_value "$@"
      DOWNLOAD_URL="$2"
      shift 2
      ;;
    --download-url=*)
      DOWNLOAD_URL="${1#*=}"
      shift
      ;;
    --install-dir)
      require_value "$@"
      INSTALL_DIR="$2"
      shift 2
      ;;
    --install-dir=*)
      INSTALL_DIR="${1#*=}"
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "ERROR: Unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

SERVER_URL_TRIMMED="${SERVER_URL%/}"
case "${SERVER_URL_TRIMMED}" in
  https://app.deplox.cloud|http://app.deplox.cloud)
    echo "==> [Deplox] Rewriting --server from app.deplox.cloud (web UI) to ${DEFAULT_SERVER_URL} (daemon API)..."
    SERVER_URL="${DEFAULT_SERVER_URL}"
    ;;
esac

if [ "${INSTALL_SYSTEMD}" -eq 0 ] && [ "${NO_SYSTEMD}" -eq 0 ] && [ -n "${DAEMON_TOKEN}" ] && command -v systemctl >/dev/null 2>&1; then
  INSTALL_SYSTEMD=1
fi

if [ -z "${NODE_ID}" ]; then
  NODE_ID="$(hostname 2>/dev/null || echo vps-local-01)"
fi

OS="$(uname -s)"
if [ "${OS}" != "Linux" ]; then
  echo "ERROR: deploxd requires Linux (detected: ${OS})." >&2
  exit 1
fi

RAW_ARCH="$(uname -m)"
case "${RAW_ARCH}" in
  x86_64|amd64) ARCH="amd64" ;;
  aarch64|arm64) ARCH="arm64" ;;
  *)
    echo "ERROR: Unsupported architecture: ${RAW_ARCH}" >&2
    exit 1
    ;;
esac

echo "==> [Deplox] Verifying Linux cgroups v2 unified hierarchy..."
if [ ! -f /sys/fs/cgroup/cgroup.controllers ]; then
  echo "ERROR: cgroups v2 unified hierarchy (/sys/fs/cgroup/cgroup.controllers) is required." >&2
  exit 1
fi

echo "==> [Deplox] Checking Podman runtime socket & dependencies..."
if command -v apt-get >/dev/null 2>&1; then
  NEED_PKGS=""
  command -v podman >/dev/null 2>&1 || NEED_PKGS="${NEED_PKGS} podman"
  command -v git >/dev/null 2>&1 || NEED_PKGS="${NEED_PKGS} git"
  command -v nft >/dev/null 2>&1 || NEED_PKGS="${NEED_PKGS} nftables"
  command -v curl >/dev/null 2>&1 || NEED_PKGS="${NEED_PKGS} curl ca-certificates"
  if [ -n "${NEED_PKGS}" ]; then
    apt-get update -qq && apt-get install -y -qq ${NEED_PKGS}
  fi
  if ! command -v wg >/dev/null 2>&1; then
    apt-get install -y -qq wireguard-tools >/dev/null 2>&1 || true
  fi
elif command -v dnf >/dev/null 2>&1; then
  NEED_PKGS=""
  command -v podman >/dev/null 2>&1 || NEED_PKGS="${NEED_PKGS} podman"
  command -v git >/dev/null 2>&1 || NEED_PKGS="${NEED_PKGS} git"
  command -v nft >/dev/null 2>&1 || NEED_PKGS="${NEED_PKGS} nftables"
  command -v curl >/dev/null 2>&1 || NEED_PKGS="${NEED_PKGS} curl ca-certificates"
  if [ -n "${NEED_PKGS}" ]; then
    dnf install -y -q ${NEED_PKGS}
  fi
  if ! command -v wg >/dev/null 2>&1; then
    dnf install -y -q wireguard-tools >/dev/null 2>&1 || true
  fi
elif command -v apk >/dev/null 2>&1; then
  NEED_PKGS=""
  command -v podman >/dev/null 2>&1 || NEED_PKGS="${NEED_PKGS} podman"
  command -v git >/dev/null 2>&1 || NEED_PKGS="${NEED_PKGS} git"
  command -v nft >/dev/null 2>&1 || NEED_PKGS="${NEED_PKGS} nftables"
  command -v curl >/dev/null 2>&1 || NEED_PKGS="${NEED_PKGS} curl ca-certificates"
  if [ -n "${NEED_PKGS}" ]; then
    apk add --no-cache -q ${NEED_PKGS}
  fi
  if ! command -v wg >/dev/null 2>&1; then
    apk add --no-cache -q wireguard-tools >/dev/null 2>&1 || true
  fi
fi
if command -v systemctl >/dev/null 2>&1; then
  systemctl enable --now podman.socket 2>/dev/null || true
fi

if ! command -v curl >/dev/null 2>&1; then
  echo "ERROR: curl is required to download deploxd." >&2
  exit 1
fi

if [ -n "${DOWNLOAD_URL}" ]; then
  BASE_URL="${DOWNLOAD_URL%/}"
elif [ -n "${REPO}" ]; then
  if [ "${VERSION}" = "latest" ]; then
    BASE_URL="https://github.com/${REPO}/releases/latest/download"
  else
    BASE_URL="https://github.com/${REPO}/releases/download/${VERSION}"
  fi
else
  BASE_URL="https://get.deplox.cloud/releases/${VERSION}"
fi

TMP_DIR="$(mktemp -d)"
cleanup() {
  rm -rf "${TMP_DIR}"
}
trap cleanup EXIT INT TERM

calc_sha256() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | awk '{print $1}'
  elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 "$1" | awk '{print $1}'
  else
    echo "ERROR: Neither sha256sum nor shasum is installed for checksum verification." >&2
    exit 1
  fi
}

BIN_NAME="deploxd-linux-${ARCH}"
echo "==> [Deplox] Downloading ${BIN_NAME} and SHA256SUMS from ${BASE_URL}..."
curl -fsSL "${BASE_URL}/SHA256SUMS" -o "${TMP_DIR}/SHA256SUMS"
curl -fsSL "${BASE_URL}/${BIN_NAME}" -o "${TMP_DIR}/${BIN_NAME}"

EXPECTED_SHA="$(awk -v f="${BIN_NAME}" '$2 == f || $2 == "*" f { print $1; exit }' "${TMP_DIR}/SHA256SUMS")"
if [ -z "${EXPECTED_SHA}" ]; then
  echo "ERROR: Checksum entry for ${BIN_NAME} not found in SHA256SUMS." >&2
  exit 1
fi

ACTUAL_SHA="$(calc_sha256 "${TMP_DIR}/${BIN_NAME}")"
if [ "${ACTUAL_SHA}" != "${EXPECTED_SHA}" ]; then
  echo "ERROR: SHA-256 mismatch for ${BIN_NAME} (expected ${EXPECTED_SHA}, got ${ACTUAL_SHA})." >&2
  exit 1
fi
echo "==> [Deplox] Verified SHA-256 checksum (${ACTUAL_SHA})"

mkdir -p "${INSTALL_DIR}"
chmod 0755 "${TMP_DIR}/${BIN_NAME}"
mv -f "${TMP_DIR}/${BIN_NAME}" "${INSTALL_DIR}/deploxd"

echo "==> [Deplox] Creating root cgroup v2 slice (/sys/fs/cgroup/deplox.slice)..."
mkdir -p /sys/fs/cgroup/deplox.slice
echo "+cpu +memory +io +pids" > /sys/fs/cgroup/cgroup.subtree_control 2>/dev/null || true
echo "+cpu +memory +io +pids" > /sys/fs/cgroup/deplox.slice/cgroup.subtree_control 2>/dev/null || true

LAUNCH_CMD="sudo ${INSTALL_DIR}/deploxd --node-id ${NODE_ID}"
SERVER_URL_TRIMMED="${SERVER_URL%/}"
if [ -n "${SERVER_URL_TRIMMED}" ] && [ "${SERVER_URL_TRIMMED}" != "${DEFAULT_SERVER_URL}" ]; then
  LAUNCH_CMD="${LAUNCH_CMD} --server ${SERVER_URL}"
fi
if [ -n "${DAEMON_TOKEN}" ]; then
  LAUNCH_CMD="${LAUNCH_CMD} --token ${DAEMON_TOKEN}"
fi
if [ -n "${PUBLIC_IP}" ]; then
  LAUNCH_CMD="${LAUNCH_CMD} --public-ip ${PUBLIC_IP}"
fi
if [ -n "${PROXY_ADDR}" ]; then
  LAUNCH_CMD="${LAUNCH_CMD} --proxy-addr ${PROXY_ADDR}"
fi
if [ -n "${PROXY_TLS_ADDR}" ]; then
  LAUNCH_CMD="${LAUNCH_CMD} --proxy-tls-addr ${PROXY_TLS_ADDR}"
fi
if [ -n "${TLS_MODE}" ]; then
  LAUNCH_CMD="${LAUNCH_CMD} --tls-mode ${TLS_MODE}"
fi
if [ -n "${TLS_EMAIL}" ]; then
  LAUNCH_CMD="${LAUNCH_CMD} --tls-email ${TLS_EMAIL}"
fi

if [ "${INSTALL_SYSTEMD}" -eq 1 ]; then
  if ! command -v systemctl >/dev/null 2>&1; then
    echo "ERROR: --install-systemd requested, but systemctl was not found." >&2
    exit 1
  fi
  mkdir -p /etc/deplox /var/lib/deplox/data /var/lib/deplox/volumes /var/lib/deplox/certs /var/lib/deplox/crashes
  chmod 0700 /etc/deplox /var/lib/deplox /var/lib/deplox/data /var/lib/deplox/volumes /var/lib/deplox/certs /var/lib/deplox/crashes
  {
    printf "DEPLOX_SERVER_URL=%s\n" "${SERVER_URL}"
    printf "DEPLOX_DAEMON_TOKEN=%s\n" "${DAEMON_TOKEN}"
    printf "DEPLOX_PUBLIC_IP=%s\n" "${PUBLIC_IP}"
    printf "DEPLOX_PROXY_ADDR=%s\n" "${PROXY_ADDR}"
    printf "DEPLOX_PROXY_TLS_ADDR=%s\n" "${PROXY_TLS_ADDR}"
    printf "DEPLOX_TLS_MODE=%s\n" "${TLS_MODE}"
    printf "DEPLOX_TLS_EMAIL=%s\n" "${TLS_EMAIL}"
    printf "DEPLOX_CRASH_REPORTING=%s\n" "${DEPLOX_CRASH_REPORTING:-true}"
    printf "DEPLOX_DATA_DIR=/var/lib/deplox/data\n"
    printf "DEPLOX_VOLUME_DIR=/var/lib/deplox/volumes\n"
    printf "DEPLOX_CERT_DIR=/var/lib/deplox/certs\n"
  } > /etc/deplox/deploxd.env
  chmod 0600 /etc/deplox/deploxd.env

  if systemctl list-unit-files deplox-agent.service >/dev/null 2>&1 || [ -f /etc/systemd/system/deplox-agent.service ]; then
    echo "==> [Deplox] Stopping and disabling legacy deplox-agent.service before starting deploxd.service..."
    systemctl disable --now deplox-agent 2>/dev/null || true
    rm -f /etc/systemd/system/deplox-agent.service
  fi

  cat > /etc/systemd/system/deploxd.service <<EOF
[Unit]
Description=Deplox Host Daemon (deploxd)
After=network-online.target podman.socket
Wants=network-online.target podman.socket

[Service]
Type=simple
EnvironmentFile=/etc/deplox/deploxd.env
ExecStart=${INSTALL_DIR}/deploxd --node-id ${NODE_ID}
Restart=always
RestartSec=3

[Install]
WantedBy=multi-user.target
EOF

  systemctl daemon-reload
  systemctl enable --now deploxd
  echo "==> [Deplox] systemd service deploxd.service installed and started."
  exit 0
fi

echo "==> [Deplox] Installed ${INSTALL_DIR}/deploxd. Launch with:"
echo "    ${LAUNCH_CMD}"
