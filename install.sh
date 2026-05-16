#!/usr/bin/env bash
set -euo pipefail

APP_NAME="bossdsa"
REPO="bossdsa/bossdsa"
INSTALL_DIR="/usr/local/${APP_NAME}"
CONFIG_DIR="/etc/${APP_NAME}"
SERVICE_FILE="/etc/systemd/system/${APP_NAME}.service"
MANAGER_BIN="/usr/bin/${APP_NAME}"

red='\033[0;31m'
green='\033[0;32m'
yellow='\033[0;33m'
plain='\033[0m'

die() {
  echo -e "${red}Error:${plain} $*" >&2
  exit 1
}

need_root() {
  [ "${EUID}" -eq 0 ] || die "run this script as root"
}

detect_arch() {
  case "$(uname -m)" in
    x86_64|amd64) echo "linux-64" ;;
    i386|i686) echo "linux-32" ;;
    aarch64|arm64) echo "linux-arm64-v8a" ;;
    armv7l|armv7*) echo "linux-arm32-v7a" ;;
    armv6l|armv6*) echo "linux-arm32-v6" ;;
    armv5l|armv5*) echo "linux-arm32-v5" ;;
    s390x) echo "linux-s390x" ;;
    riscv64) echo "linux-riscv64" ;;
    *) die "unsupported architecture: $(uname -m)" ;;
  esac
}

install_base() {
  if command -v apt-get >/dev/null 2>&1; then
    apt-get update -y
    apt-get install -y curl wget unzip tar ca-certificates
  elif command -v dnf >/dev/null 2>&1; then
    dnf install -y curl wget unzip tar ca-certificates
  elif command -v yum >/dev/null 2>&1; then
    yum install -y epel-release || true
    yum install -y curl wget unzip tar ca-certificates
  else
    die "apt-get, dnf, or yum is required"
  fi
}

latest_version() {
  curl -fsSL "https://api.github.com/repos/${REPO}/releases/latest" |
    grep '"tag_name":' |
    sed -E 's/.*"([^"]+)".*/\1/'
}

normalize_version() {
  if [ "$#" -eq 0 ] || [ -z "${1:-}" ]; then
    latest_version
    return
  fi
  case "$1" in
    v*) echo "$1" ;;
    *) echo "v$1" ;;
  esac
}

write_service() {
  cat > "${SERVICE_FILE}" <<EOF
[Unit]
Description=${APP_NAME} Service
After=network.target nss-lookup.target
Wants=network.target

[Service]
User=root
Group=root
Type=simple
LimitAS=infinity
LimitRSS=infinity
LimitCORE=infinity
LimitNOFILE=999999
WorkingDirectory=${INSTALL_DIR}/
ExecStart=${INSTALL_DIR}/${APP_NAME} --config ${CONFIG_DIR}/config.yml
Restart=on-failure
RestartSec=10

[Install]
WantedBy=multi-user.target
EOF
}

install_manager() {
  curl -fsSL "https://raw.githubusercontent.com/${REPO}/master/${APP_NAME}.sh" -o "${MANAGER_BIN}"
  chmod +x "${MANAGER_BIN}"
}

install_app() {
  local version="$1"
  local asset="$2"
  local tmp_dir
  tmp_dir="$(mktemp -d)"
  trap "rm -rf '${tmp_dir}'" EXIT

  local zip_name="${APP_NAME}-${asset}.zip"
  local url="https://github.com/${REPO}/releases/download/${version}/${zip_name}"

  echo -e "${green}Installing ${APP_NAME} ${version} (${asset})${plain}"
  curl -fL "$url" -o "${tmp_dir}/${zip_name}" || die "download failed: ${url}"

  rm -rf "${tmp_dir}/unpack"
  mkdir -p "${tmp_dir}/unpack"
  unzip -q "${tmp_dir}/${zip_name}" -d "${tmp_dir}/unpack"

  [ -f "${tmp_dir}/unpack/${APP_NAME}" ] || die "release package does not contain ${APP_NAME}"

  mkdir -p "${INSTALL_DIR}" "${CONFIG_DIR}"
  local had_config=0
  [ -f "${CONFIG_DIR}/config.yml" ] && had_config=1
  install -m 0755 "${tmp_dir}/unpack/${APP_NAME}" "${INSTALL_DIR}/${APP_NAME}"

  for file in geoip.dat geosite.dat; do
    [ -f "${tmp_dir}/unpack/${file}" ] && install -m 0644 "${tmp_dir}/unpack/${file}" "${CONFIG_DIR}/${file}"
  done

  for file in config.yml dns.json route.json custom_outbound.json custom_inbound.json rulelist; do
    if [ -f "${tmp_dir}/unpack/${file}" ] && [ ! -f "${CONFIG_DIR}/${file}" ]; then
      install -m 0644 "${tmp_dir}/unpack/${file}" "${CONFIG_DIR}/${file}"
    fi
  done

  write_service
  install_manager

  systemctl daemon-reload
  systemctl enable "${APP_NAME}" >/dev/null

  if [ "${had_config}" -eq 1 ]; then
    systemctl restart "${APP_NAME}" || true
  else
    echo -e "${yellow}Fresh install detected. Edit ${CONFIG_DIR}/config.yml, then run: ${APP_NAME} start${plain}"
  fi

  echo -e "${green}${APP_NAME} ${version} installed.${plain}"
  echo "Config: ${CONFIG_DIR}/config.yml"
  echo "Command: ${APP_NAME} status | ${APP_NAME} log | ${APP_NAME} restart"
}

main() {
  need_root
  command -v systemctl >/dev/null 2>&1 || die "systemd is required"
  install_base

  local version
  version="$(normalize_version "${1:-}" || true)"
  [ -n "$version" ] || die "cannot resolve latest release. Push a v* tag first to create a GitHub Release."

  install_app "$version" "$(detect_arch)"
}

main "$@"
