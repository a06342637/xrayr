#!/usr/bin/env bash
set -euo pipefail

APP_NAME="bossdsa"
REPO="bossdsa/bossdsa"
INSTALL_DIR="/usr/local/${APP_NAME}"
CONFIG_DIR="/etc/${APP_NAME}"
SERVICE_NAME="${APP_NAME}"
INSTALL_URL="https://raw.githubusercontent.com/${REPO}/master/install.sh"
SCRIPT_URL="https://raw.githubusercontent.com/${REPO}/master/${APP_NAME}.sh"

red='\033[0;31m'
green='\033[0;32m'
yellow='\033[0;33m'
plain='\033[0m'

need_root() {
  [ "${EUID}" -eq 0 ] || { echo -e "${red}Error:${plain} run as root" >&2; exit 1; }
}

is_installed() {
  [ -f "/etc/systemd/system/${SERVICE_NAME}.service" ] && [ -x "${INSTALL_DIR}/${APP_NAME}" ]
}

check_install() {
  is_installed || { echo -e "${red}${APP_NAME} is not installed${plain}" >&2; exit 1; }
}

install_app() {
  need_root
  bash <(curl -fsSL "${INSTALL_URL}") "${1:-}"
}

update_app() {
  need_root
  bash <(curl -fsSL "${INSTALL_URL}") "${1:-}"
}

uninstall_app() {
  need_root
  check_install
  systemctl stop "${SERVICE_NAME}" || true
  systemctl disable "${SERVICE_NAME}" || true
  rm -f "/etc/systemd/system/${SERVICE_NAME}.service"
  systemctl daemon-reload
  systemctl reset-failed || true
  rm -rf "${INSTALL_DIR}" "${CONFIG_DIR}"
  rm -f "/usr/bin/${APP_NAME}"
  echo -e "${green}${APP_NAME} uninstalled${plain}"
}

start_app() {
  need_root
  check_install
  systemctl start "${SERVICE_NAME}"
}

stop_app() {
  need_root
  check_install
  systemctl stop "${SERVICE_NAME}"
}

restart_app() {
  need_root
  check_install
  systemctl restart "${SERVICE_NAME}"
}

status_app() {
  check_install
  systemctl status "${SERVICE_NAME}" --no-pager -l
}

log_app() {
  check_install
  journalctl -u "${SERVICE_NAME}.service" -e --no-pager -f
}

enable_app() {
  need_root
  check_install
  systemctl enable "${SERVICE_NAME}"
}

disable_app() {
  need_root
  check_install
  systemctl disable "${SERVICE_NAME}"
}

config_app() {
  need_root
  check_install
  "${EDITOR:-vi}" "${CONFIG_DIR}/config.yml"
}

version_app() {
  check_install
  "${INSTALL_DIR}/${APP_NAME}" version
}

update_shell() {
  need_root
  curl -fsSL "${SCRIPT_URL}" -o "/usr/bin/${APP_NAME}"
  chmod +x "/usr/bin/${APP_NAME}"
  echo -e "${green}${APP_NAME} management script updated${plain}"
}

usage() {
  cat <<EOF
${APP_NAME} management

Usage:
  ${APP_NAME} install [version]
  ${APP_NAME} update [version]
  ${APP_NAME} uninstall
  ${APP_NAME} start
  ${APP_NAME} stop
  ${APP_NAME} restart
  ${APP_NAME} status
  ${APP_NAME} log
  ${APP_NAME} enable
  ${APP_NAME} disable
  ${APP_NAME} config
  ${APP_NAME} version
  ${APP_NAME} update_shell
EOF
}

case "${1:-}" in
  install) install_app "${2:-}" ;;
  update) update_app "${2:-}" ;;
  uninstall) uninstall_app ;;
  start) start_app ;;
  stop) stop_app ;;
  restart) restart_app ;;
  status) status_app ;;
  log) log_app ;;
  enable) enable_app ;;
  disable) disable_app ;;
  config) config_app ;;
  version) version_app ;;
  update_shell) update_shell ;;
  ""|help|-h|--help) usage ;;
  *) usage; exit 1 ;;
esac
