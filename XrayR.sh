#!/usr/bin/env bash
set -euo pipefail

APP_NAME="XrayR"
REPO="bossdsa/bossdsa"
INSTALL_DIR="/usr/local/${APP_NAME}"
CONFIG_DIR="/etc/${APP_NAME}"
SERVICE_NAME="${APP_NAME}"
INSTALL_URL="https://api.github.com/repos/${REPO}/contents/install.sh?ref=master"
SCRIPT_URL="https://api.github.com/repos/${REPO}/contents/${APP_NAME}.sh?ref=master"

red='\033[0;31m'
green='\033[0;32m'
plain='\033[0m'

need_root() {
  [ "${EUID}" -eq 0 ] || { echo -e "${red}错误:${plain} 请使用 root 用户运行" >&2; exit 1; }
}

is_installed() {
  [ -f "/etc/systemd/system/${SERVICE_NAME}.service" ] && [ -x "${INSTALL_DIR}/${APP_NAME}" ]
}

check_install() {
  is_installed || { echo -e "${red}${APP_NAME} 未安装${plain}" >&2; exit 1; }
}

install_app() {
  need_root
  bash <(curl -fsSL -H "Accept: application/vnd.github.raw" "${INSTALL_URL}") "${1:-}"
}

update_app() {
  need_root
  bash <(curl -fsSL -H "Accept: application/vnd.github.raw" "${INSTALL_URL}") "${1:-}"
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
  rm -f "/usr/bin/${APP_NAME}" /usr/bin/xrayr
  echo -e "${green}${APP_NAME} 已卸载${plain}"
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
  curl -fsSL -H "Accept: application/vnd.github.raw" "${SCRIPT_URL}" -o "/usr/bin/${APP_NAME}"
  chmod +x "/usr/bin/${APP_NAME}"
  ln -sf "/usr/bin/${APP_NAME}" /usr/bin/xrayr
  echo -e "${green}${APP_NAME} 管理脚本已更新${plain}"
}

usage() {
  cat <<EOF
${APP_NAME} 管理命令

用法:
  ${APP_NAME} install [版本]    安装
  ${APP_NAME} update [版本]     更新
  ${APP_NAME} uninstall        卸载
  ${APP_NAME} start            启动
  ${APP_NAME} stop             停止
  ${APP_NAME} restart          重启
  ${APP_NAME} status           查看状态
  ${APP_NAME} log              查看日志
  ${APP_NAME} enable           设置开机自启
  ${APP_NAME} disable          取消开机自启
  ${APP_NAME} config           编辑配置
  ${APP_NAME} version          查看版本
  ${APP_NAME} update_shell     更新管理脚本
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
