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
yellow='\033[0;33m'
plain='\033[0m'

need_root() {
  [ "${EUID}" -eq 0 ] || { echo -e "${red}错误:${plain} 请使用 root 用户运行" >&2; exit 1; }
}

is_installed() {
  [ -f "/etc/systemd/system/${SERVICE_NAME}.service" ] && [ -x "${INSTALL_DIR}/${APP_NAME}" ]
}

check_install() {
  if ! is_installed; then
    echo -e "${red}请先安装 ${APP_NAME}${plain}" >&2
    return 1
  fi
}

check_uninstall() {
  if is_installed; then
    echo -e "${red}${APP_NAME} 已安装，请不要重复安装${plain}" >&2
    return 1
  fi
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
  check_install || return 1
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
  check_install || return 1
  systemctl start "${SERVICE_NAME}"
}

stop_app() {
  need_root
  check_install || return 1
  systemctl stop "${SERVICE_NAME}"
}

restart_app() {
  need_root
  check_install || return 1
  systemctl restart "${SERVICE_NAME}"
}

status_app() {
  check_install || return 1
  systemctl status "${SERVICE_NAME}" --no-pager -l
}

log_app() {
  check_install || return 1
  journalctl -u "${SERVICE_NAME}.service" -e --no-pager -f
}

enable_app() {
  need_root
  check_install || return 1
  systemctl enable "${SERVICE_NAME}"
}

disable_app() {
  need_root
  check_install || return 1
  systemctl disable "${SERVICE_NAME}"
}

config_app() {
  need_root
  check_install || return 1
  "${EDITOR:-vi}" "${CONFIG_DIR}/config.yml"
}

version_app() {
  check_install || return 1
  "${INSTALL_DIR}/${APP_NAME}" version
}

update_shell() {
  need_root
  curl -fsSL -H "Accept: application/vnd.github.raw" "${SCRIPT_URL}" -o "/usr/bin/${APP_NAME}"
  chmod +x "/usr/bin/${APP_NAME}"
  ln -sf "/usr/bin/${APP_NAME}" /usr/bin/xrayr
  echo -e "${green}${APP_NAME} 管理脚本已更新${plain}"
}

install_bbr() {
  need_root
  bash <(curl -fsSL https://raw.githubusercontent.com/chiakge/Linux-NetSpeed/master/tcp.sh)
}

check_status() {
  if ! is_installed; then
    return 2
  fi

  if systemctl is-active --quiet "${SERVICE_NAME}"; then
    return 0
  fi

  return 1
}

check_enabled() {
  systemctl is-enabled --quiet "${SERVICE_NAME}" 2>/dev/null
}

show_enable_status() {
  if check_enabled; then
    echo -e "是否开机自启: ${green}是${plain}"
  else
    echo -e "是否开机自启: ${red}否${plain}"
  fi
}

show_status() {
  local status=0
  check_status || status="$?"
  case "${status}" in
    0)
      echo -e "XrayR状态: ${green}已运行${plain}"
      show_enable_status
      ;;
    1)
      echo -e "XrayR状态: ${yellow}未运行${plain}"
      show_enable_status
      ;;
    2)
      echo -e "XrayR状态: ${red}未安装${plain}"
      ;;
  esac
}

before_show_menu() {
  echo
  read -rp "按回车返回主菜单: " _
  show_menu
}

usage() {
  cat <<EOF
${APP_NAME} 管理脚本使用方法:

用法:
  ${APP_NAME}              显示管理菜单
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
  ${APP_NAME} config           修改配置
  ${APP_NAME} version          查看版本
  ${APP_NAME} update_shell     升级维护脚本
EOF
}

show_menu() {
  echo -e "
  ${green}XrayR 后端管理脚本，${plain}${red}不适用于docker${plain}
--- https://github.com/${REPO} ---
  ${green}0.${plain} 修改配置
————————————————
  ${green}1.${plain} 安装 XrayR
  ${green}2.${plain} 更新 XrayR
  ${green}3.${plain} 卸载 XrayR
————————————————
  ${green}4.${plain} 启动 XrayR
  ${green}5.${plain} 停止 XrayR
  ${green}6.${plain} 重启 XrayR
  ${green}7.${plain} 查看 XrayR 状态
  ${green}8.${plain} 查看 XrayR 日志
————————————————
  ${green}9.${plain} 设置 XrayR 开机自启
 ${green}10.${plain} 取消 XrayR 开机自启
————————————————
 ${green}11.${plain} 一键安装 bbr (最新内核)
 ${green}12.${plain} 查看 XrayR 版本
 ${green}13.${plain} 升级维护脚本
 "

  show_status
  echo
  read -rp "请输入选择 [0-13]: " num

  case "${num}" in
    0) config_app && before_show_menu ;;
    1) check_uninstall && install_app "" ;;
    2) check_install && update_app "" ;;
    3) check_install && uninstall_app ;;
    4) start_app && before_show_menu ;;
    5) stop_app && before_show_menu ;;
    6) restart_app && before_show_menu ;;
    7) status_app && before_show_menu ;;
    8) log_app ;;
    9) enable_app && before_show_menu ;;
    10) disable_app && before_show_menu ;;
    11) install_bbr ;;
    12) version_app && before_show_menu ;;
    13) update_shell ;;
    *) echo -e "${red}请输入正确的数字 [0-13]${plain}" ;;
  esac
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
  "") show_menu ;;
  help|-h|--help) usage ;;
  *) usage; exit 1 ;;
esac
