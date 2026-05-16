#!/usr/bin/env bash
set -euo pipefail

APP_NAME="XrayR"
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
  echo -e "${red}错误:${plain} $*" >&2
  exit 1
}

need_root() {
  [ "${EUID}" -eq 0 ] || die "请使用 root 用户运行"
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
    *) die "暂不支持当前架构: $(uname -m)" ;;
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
    die "系统需要 apt-get、dnf 或 yum"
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

release_asset_api_url() {
  local version="$1"
  local asset_name="$2"

  curl -fsSL "https://api.github.com/repos/${REPO}/releases/tags/${version}" |
    awk -v target="\"name\": \"${asset_name}\"" '
      /"url": "https:\/\/api.github.com\/repos\/.*\/releases\/assets\// {
        url = $2
        gsub(/[",]/, "", url)
      }
      index($0, target) {
        print url
        exit
      }
    '
}

download_asset() {
  local version="$1"
  local zip_name="$2"
  local dest="$3"
  local url="https://github.com/${REPO}/releases/download/${version}/${zip_name}"

  if curl -fL "$url" -o "$dest"; then
    return 0
  fi

  echo -e "${yellow}普通下载失败，尝试使用 GitHub API 下载...${plain}"
  local api_url
  api_url="$(release_asset_api_url "$version" "$zip_name")"
  [ -n "$api_url" ] || die "找不到 Release 资产: ${zip_name}"
  curl -fL -H "Accept: application/octet-stream" "$api_url" -o "$dest"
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
  curl -fsSL -H "Accept: application/vnd.github.raw" \
    "https://api.github.com/repos/${REPO}/contents/${APP_NAME}.sh?ref=master" \
    -o "${MANAGER_BIN}"
  chmod +x "${MANAGER_BIN}"
  ln -sf "${MANAGER_BIN}" /usr/bin/xrayr
}

install_app() {
  local version="$1"
  local asset="$2"
  local tmp_dir
  tmp_dir="$(mktemp -d)"
  trap "rm -rf '${tmp_dir}'" EXIT

  local zip_name="${APP_NAME}-${asset}.zip"

  echo -e "${green}开始安装 ${APP_NAME} ${version} (${asset})${plain}"
  download_asset "$version" "$zip_name" "${tmp_dir}/${zip_name}" || die "下载失败: ${zip_name}"

  rm -rf "${tmp_dir}/unpack"
  mkdir -p "${tmp_dir}/unpack"
  unzip -q "${tmp_dir}/${zip_name}" -d "${tmp_dir}/unpack"

  [ -f "${tmp_dir}/unpack/${APP_NAME}" ] || die "Release 压缩包里没有 ${APP_NAME} 可执行文件"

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
    echo -e "${yellow}首次安装完成。请先编辑 ${CONFIG_DIR}/config.yml，然后运行: ${APP_NAME} start${plain}"
  fi

  echo -e "${green}${APP_NAME} ${version} 安装完成。${plain}"
  echo "配置文件: ${CONFIG_DIR}/config.yml"
  echo "常用命令: ${APP_NAME} status | ${APP_NAME} log | ${APP_NAME} restart"
}

main() {
  need_root
  command -v systemctl >/dev/null 2>&1 || die "需要 systemd"
  install_base

  local version
  version="$(normalize_version "${1:-}" || true)"
  [ -n "$version" ] || die "无法获取最新 Release。请先等待 GitHub Release 构建完成。"

  install_app "$version" "$(detect_arch)"
}

main "$@"
