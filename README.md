# XrayR 中文部署说明

这是迁移到 `bossdsa/bossdsa` 仓库的 XrayR。项目内部仍然叫 `XrayR`，命令、二进制名、配置目录也仍然是 `XrayR`，只是下载地址、Release、Docker 镜像地址都改到了当前仓库。

只要这个仓库、Release 或你的本地备份还在，原来的 `XrayR-project/XrayR` 删除仓库、删除 Release、删除 Docker 镜像，都不会影响这里已经发布的 `v0.9.10`。

本项目支持在线部署，也支持离线部署。离线部署可以不用 Docker Hub、也不用登录 Docker 账号；只要你提前保存好 Release 附件或桌面本地备份，就能在服务器上导入 Docker 镜像或解压普通安装包运行。

## 你应该用哪个方式

普通 Linux 服务器建议用一键安装：

```bash
bash <(curl -Ls -H "Accept: application/vnd.github.raw" https://api.github.com/repos/bossdsa/bossdsa/contents/install.sh?ref=master)
```

Docker 服务器建议用在线镜像：

```bash
docker pull ghcr.io/bossdsa/bossdsa:latest
```

Docker 详细教程看这里：

```bash
DOCKER-使用说明.md
```

如果担心 GitHub Container Registry 以后不能拉镜像，就下载 Release 里的 Docker 离线备份：

```bash
XrayR-docker-linux-amd64.tar.gz
XrayR-docker-linux-arm64.tar.gz
```

完全离线部署看这一节：

```bash
Docker 离线备份部署
```

## 支持内容

XrayR 是服务端后端程序，负责连接你的面板并下发节点能力。客户端是否能连，取决于你的面板节点协议和客户端本身是否支持该协议。

保留原 XrayR 支持的协议：

- V2ray / VMess
- VLESS
- Trojan
- Shadowsocks
- XTLS / REALITY 等 Xray-core 支持的能力

保留原 XrayR 支持的面板：

- sspanel-uim
- v2board
- PMPanel
- ProxyPanel
- WHMCS / V2RaySocks
- GoV2Panel
- BunPanel

常见客户端只要支持你的节点协议即可使用，例如 v2rayN、v2rayNG、Shadowrocket、Stash、Clash Meta 系列、sing-box 系列客户端等。

## 平台支持

Release 二进制包保留多平台构建：

- Linux
- Windows
- macOS
- FreeBSD
- OpenBSD
- Android

Linux 额外包含这些架构：

```bash
amd64
386
arm
arm64
mips
mipsle
mips64
mips64le
riscv64
s390x
ppc64le
```

Docker 在线镜像支持：

```bash
linux/amd64
linux/arm64
```

## 一键安装

在 Linux 服务器上使用 `root` 执行：

```bash
bash <(curl -Ls -H "Accept: application/vnd.github.raw" https://api.github.com/repos/bossdsa/bossdsa/contents/install.sh?ref=master)
```

安装指定版本：

```bash
bash <(curl -Ls -H "Accept: application/vnd.github.raw" https://api.github.com/repos/bossdsa/bossdsa/contents/install.sh?ref=master) v0.9.10
```

如果服务器不支持上面的 `<(...)` 写法，可以分两步执行：

```bash
curl -L -H "Accept: application/vnd.github.raw" -o install.sh https://api.github.com/repos/bossdsa/bossdsa/contents/install.sh?ref=master
bash install.sh v0.9.10
```

安装后的主要路径：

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

## 配置文件怎么改

安装后主要改这个文件：

```bash
/etc/XrayR/config.yml
```

配置模板在仓库里：

```bash
release/config/config.yml.example
```

最常改的是 `Nodes` 里的面板地址、节点密钥、节点 ID、节点类型：

```yaml
Nodes:
  - PanelType: "NewV2board"
    ApiConfig:
      ApiHost: "https://你的面板地址"
      ApiKey: "你的节点密钥"
      NodeID: 1
      NodeType: V2ray
```

`PanelType` 按你的面板类型填写。常见值示例：

```yaml
PanelType: "NewV2board"
PanelType: "SSpanel"
PanelType: "PMpanel"
PanelType: "ProxyPanel"
```

`NodeType` 按你的面板节点类型填写。常见值示例：

```yaml
NodeType: V2ray
NodeType: Trojan
NodeType: Shadowsocks
```

改完配置后重启：

```bash
XrayR restart
```

看日志排错：

```bash
XrayR log
```

常见配置文件位置：

```bash
/etc/XrayR/config.yml
/etc/XrayR/dns.json
/etc/XrayR/route.json
/etc/XrayR/custom_inbound.json
/etc/XrayR/custom_outbound.json
/etc/XrayR/rulelist
```

## Docker 在线部署

不需要 Docker 账号。只要服务器安装了 Docker，就可以拉公开镜像。

完整 Docker 教程见 [DOCKER-使用说明.md](DOCKER-使用说明.md)，里面写了在线部署、离线部署、配置文件怎么填、怎么查看日志、怎么更新镜像。

先准备配置目录：

```bash
mkdir -p /etc/XrayR
```

如果服务器上有本仓库源码，可以复制模板：

```bash
cp release/config/config.yml.example /etc/XrayR/config.yml
```

如果服务器上没有源码，可以直接从 GitHub 下载模板：

```bash
curl -L -H "Accept: application/vnd.github.raw" -o /etc/XrayR/config.yml https://api.github.com/repos/bossdsa/bossdsa/contents/release/config/config.yml.example?ref=master
```

编辑配置：

```bash
vi /etc/XrayR/config.yml
```

配置里最少要改这些：

```yaml
Nodes:
  - PanelType: "NewV2board"
    ApiConfig:
      ApiHost: "https://你的面板地址"
      ApiKey: "你的节点密钥"
      NodeID: 1
      NodeType: V2ray
```

`PanelType` 填你的面板类型，`NodeType` 填面板里这个节点的协议类型。详细字段解释见 [DOCKER-使用说明.md](DOCKER-使用说明.md)。

运行容器：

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

重启：

```bash
docker restart XrayR
```

停止并删除：

```bash
docker rm -f XrayR
```

也可以用仓库里的 `docker-compose.yml`：

```bash
docker compose up -d
docker compose logs -f
```

## Docker 离线备份部署

每个 `v*` Release 会额外上传 Docker 离线镜像，防止在线镜像被删除或拉不下来。

这一节就是 Docker 的完全离线部署方式。服务器不需要登录 Docker 账号，也不需要从 Docker Hub 拉镜像；只要把 `.tar.gz` 镜像包和 `.sha256` 校验文件复制到服务器，就可以 `docker load` 导入运行。

桌面本地备份里也已经保存了 Docker 离线镜像。位置是：

```bash
C:\Users\adminuser\Desktop\xrayr\releases\v0.9.10\assets
```

Release 位置：

```bash
https://github.com/bossdsa/bossdsa/releases/tag/v0.9.10
```

普通 Intel / AMD 服务器下载：

```bash
XrayR-docker-linux-amd64.tar.gz
XrayR-docker-linux-amd64.tar.gz.sha256
```

ARM64 服务器下载：

```bash
XrayR-docker-linux-arm64.tar.gz
XrayR-docker-linux-arm64.tar.gz.sha256
```

如果你不走 GitHub 下载，也可以直接从桌面本地备份复制同名文件到服务器：

```bash
C:\Users\adminuser\Desktop\xrayr\releases\v0.9.10\assets
```

以普通 Intel / AMD 服务器为例：

```bash
wget -O XrayR-docker-linux-amd64.tar.gz https://github.com/bossdsa/bossdsa/releases/download/v0.9.10/XrayR-docker-linux-amd64.tar.gz
wget -O XrayR-docker-linux-amd64.tar.gz.sha256 https://github.com/bossdsa/bossdsa/releases/download/v0.9.10/XrayR-docker-linux-amd64.tar.gz.sha256
sha256sum -c XrayR-docker-linux-amd64.tar.gz.sha256
gunzip -c XrayR-docker-linux-amd64.tar.gz | docker load
```

导入后镜像名是：

```bash
xrayr:latest
```

运行：

```bash
docker run -d --name XrayR --restart=always --network=host \
  -v /etc/XrayR:/etc/XrayR \
  xrayr:latest
```

更详细的离线镜像说明见 [docker-backup/README.md](docker-backup/README.md)。

## 普通安装包离线部署

如果服务器不用 Docker，也可以离线部署普通二进制包。

需要准备这些文件：

```bash
XrayR-linux-64.zip
XrayR-linux-64.zip.dgst
```

ARM64 服务器用：

```bash
XrayR-linux-arm64-v8a.zip
XrayR-linux-arm64-v8a.zip.dgst
```

这些文件在 GitHub Release 里，也已经备份到本地桌面：

```bash
C:\Users\adminuser\Desktop\xrayr\releases\v0.9.10\assets
```

把对应 zip 复制到服务器后执行：

```bash
unzip XrayR-linux-64.zip
chmod +x XrayR
vi config.yml
./XrayR --config config.yml
```

## 本地构建 Docker 镜像

如果 GitHub 镜像下载不稳定，也可以在本仓库目录本地构建：

```bash
docker build -t xrayr-local .
docker run -d --name XrayR --restart=always --network=host \
  -v /etc/XrayR:/etc/XrayR \
  xrayr-local
```

## 手动下载 Release 安装包

Release 下载页：

```bash
https://github.com/bossdsa/bossdsa/releases/tag/v0.9.10
```

常见文件：

```bash
XrayR-linux-64.zip          # Linux amd64
XrayR-linux-arm64-v8a.zip   # Linux arm64
XrayR-windows-64.zip        # Windows 64 位
XrayR-macos-64.zip          # macOS Intel
XrayR-macos-arm64-v8a.zip   # macOS Apple Silicon
```

Linux 手动运行示例：

```bash
unzip XrayR-linux-64.zip
chmod +x XrayR
./XrayR --config config.yml
```

## 备份和恢复

桌面本地备份目录：

```bash
C:\Users\adminuser\Desktop\xrayr
```

里面已经备份了：

- 完整 git mirror
- git bundle 单文件仓库备份
- 当前源码快照
- `v0.9.10` Release 的全部 50 个附件
- Docker 离线镜像
- SHA256 校验文件

如果 GitHub 仓库以后没了，先看桌面备份里的：

```bash
README-备份说明.md
```

## 发布说明

推送 `v*` tag 会自动生成 Release 压缩包，文件名保持原来的格式。

Docker 镜像发布到：

```bash
ghcr.io/bossdsa/bossdsa:latest
ghcr.io/bossdsa/bossdsa:v0.9.10
```

Docker 离线备份也会上传到同一个 Release 附件里。

## 许可证

本项目保留原 MPL-2.0 许可证，见 [LICENSE](LICENSE)。
