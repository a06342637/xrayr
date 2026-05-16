# XrayR

这是迁移到 `bossdsa/bossdsa` 仓库的 XrayR。项目名称、命令、二进制名、配置目录仍然保持 `XrayR`，只是下载地址和镜像地址改到当前仓库。

## 支持内容

协议支持：

- V2ray / VMess
- VLESS
- Trojan
- Shadowsocks
- XTLS / REALITY 等 Xray-core 支持的能力

面板支持：

- sspanel-uim
- v2board
- PMPanel
- ProxyPanel
- WHMCS / V2RaySocks
- GoV2Panel
- BunPanel

也就是说，原 XrayR 支持的协议、面板和客户端下发方式都保留，不改成 `bossdsa`。

平台支持：

- Release 二进制包保留原 XrayR 的多平台构建：Linux、Windows、macOS、FreeBSD、OpenBSD、Android
- Linux 额外包含 amd64、386、arm、arm64、mips、mipsle、mips64、mips64le、riscv64、s390x、ppc64le 等架构
- Docker 在线镜像支持 `linux/amd64` 和 `linux/arm64`
- Docker 离线备份镜像也会随 Release 上传，防止在线镜像失效

## 一键安装

在 Linux 服务器上使用 `root` 执行：

```bash
bash <(curl -Ls -H "Accept: application/vnd.github.raw" https://api.github.com/repos/bossdsa/bossdsa/contents/install.sh?ref=master)
```

安装指定版本：

```bash
bash <(curl -Ls -H "Accept: application/vnd.github.raw" https://api.github.com/repos/bossdsa/bossdsa/contents/install.sh?ref=master) v0.9.10
```

安装后路径：

```bash
/usr/local/XrayR/XrayR
/etc/XrayR/config.yml
/usr/bin/XrayR
/usr/bin/xrayr
```

首次安装会复制默认配置，但不会强制启动。先编辑配置：

```bash
XrayR config
```

然后启动：

```bash
XrayR start
XrayR status
XrayR log
```

## 常用命令

```bash
XrayR start          # 启动
XrayR stop           # 停止
XrayR restart        # 重启
XrayR status         # 查看状态
XrayR log            # 查看日志
XrayR config         # 编辑配置
XrayR update         # 更新到最新版本
XrayR update v0.9.10 # 更新到指定版本
XrayR version        # 查看版本
XrayR uninstall      # 卸载
```

小写命令也保留：

```bash
xrayr status
xrayr restart
```

## 配置教程

配置模板在：

```bash
release/config/config.yml.example
```

安装后复制到：

```bash
/etc/XrayR/config.yml
```

主要改这些项：

```yaml
Nodes:
  - PanelType: "NewV2board"
    ApiConfig:
      ApiHost: "https://你的面板地址"
      ApiKey: "你的节点密钥"
      NodeID: 1
      NodeType: V2ray
```

`NodeType` 按你的面板节点类型填写，例如：

```yaml
NodeType: V2ray
NodeType: Trojan
NodeType: Shadowsocks
```

常见配置文件：

```bash
/etc/XrayR/dns.json
/etc/XrayR/route.json
/etc/XrayR/custom_inbound.json
/etc/XrayR/custom_outbound.json
/etc/XrayR/rulelist
```

改完配置后重启：

```bash
XrayR restart
```

看日志排错：

```bash
XrayR log
```

## Docker 本地部署

不需要 Docker 账号。只要服务器安装了 Docker，就可以拉公开镜像。

先准备配置：

```bash
mkdir -p /etc/XrayR
cp release/config/config.yml.example /etc/XrayR/config.yml
vi /etc/XrayR/config.yml
```

直接运行：

```bash
docker pull ghcr.io/bossdsa/bossdsa:latest
docker run -d --name XrayR --restart=always --network=host \
  -v /etc/XrayR:/etc/XrayR \
  ghcr.io/bossdsa/bossdsa:latest
```

查看日志：

```bash
docker logs -f XrayR
```

停止并删除：

```bash
docker rm -f XrayR
```

## Docker 离线备份

为了防止在线 Docker 镜像被删除或拉不下来，每个 `v*` Release 会额外上传 Docker 镜像备份包。固定说明目录在：

```bash
docker-backup/
```

Release 里会有这些文件：

```bash
XrayR-docker-linux-amd64.tar.gz
XrayR-docker-linux-amd64.tar.gz.sha256
XrayR-docker-linux-arm64.tar.gz
XrayR-docker-linux-arm64.tar.gz.sha256
```

普通 Intel / AMD 服务器下载 `linux-amd64`，ARM64 服务器下载 `linux-arm64`。导入方式：

```bash
wget -O XrayR-docker-linux-amd64.tar.gz https://github.com/bossdsa/bossdsa/releases/download/v0.9.10/XrayR-docker-linux-amd64.tar.gz
wget -O XrayR-docker-linux-amd64.tar.gz.sha256 https://github.com/bossdsa/bossdsa/releases/download/v0.9.10/XrayR-docker-linux-amd64.tar.gz.sha256
sha256sum -c XrayR-docker-linux-amd64.tar.gz.sha256
gunzip -c XrayR-docker-linux-amd64.tar.gz | docker load
docker run -d --name XrayR --restart=always --network=host \
  -v /etc/XrayR:/etc/XrayR \
  xrayr:latest
```

更详细的说明见 [docker-backup/README.md](docker-backup/README.md)。

也可以用仓库里的 `docker-compose.yml`：

```bash
docker compose up -d
docker compose logs -f
```

如果 GitHub 镜像下载不稳定，也可以在本仓库目录本地构建镜像：

```bash
docker build -t xrayr-local .
docker run -d --name XrayR --restart=always --network=host \
  -v /etc/XrayR:/etc/XrayR \
  xrayr-local
```

## 发布说明

推送 `v*` tag 会自动生成 Release 压缩包，文件名保持原来的格式：

```bash
XrayR-linux-64.zip
XrayR-linux-arm64-v8a.zip
```

Docker 镜像发布到：

```bash
ghcr.io/bossdsa/bossdsa:latest
```

Docker 离线备份也会上传到同一个 Release 附件里，固定说明目录是 `docker-backup/`。

## 许可证

本项目保留原 MPL-2.0 许可证，见 [LICENSE](LICENSE)。
