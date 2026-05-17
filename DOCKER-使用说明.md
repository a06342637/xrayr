# XrayR Docker 详细使用说明

这份说明专门讲 Docker 方式怎么部署、怎么写配置、怎么离线恢复。普通安装方式看 [README.md](README.md)。

## Docker 部署逻辑

Docker 容器里只放 XrayR 程序。真正需要你改的是宿主机配置目录：

```bash
/etc/XrayR
```

容器运行时会把宿主机的 `/etc/XrayR` 挂进去：

```bash
-v /etc/XrayR:/etc/XrayR
```

所以你改配置时，改的是宿主机文件：

```bash
/etc/XrayR/config.yml
```

容器启动后会读取：

```bash
/etc/XrayR/config.yml
```

## 准备条件

服务器需要：

- Linux 系统
- root 权限
- 已安装 Docker
- 面板里的节点信息已经创建好

你需要提前准备这些面板信息：

- 面板地址，例如 `https://panel.example.com`
- 节点密钥，也就是面板给这个节点的 `ApiKey`
- 节点 ID，也就是 `NodeID`
- 节点类型，也就是 `NodeType`
- 面板类型，也就是 `PanelType`

## 在线 Docker 部署

创建配置目录：

```bash
mkdir -p /etc/XrayR
```

下载配置模板：

```bash
curl -L -H "Accept: application/vnd.github.raw" \
  -o /etc/XrayR/config.yml \
  https://api.github.com/repos/bossdsa/bossdsa/contents/release/config/config.yml.example?ref=master
```

编辑配置：

```bash
vi /etc/XrayR/config.yml
```

拉镜像，不需要 Docker 账号：

```bash
docker pull ghcr.io/bossdsa/bossdsa:latest
```

启动：

```bash
docker run -d --name XrayR --restart=always --network=host \
  -v /etc/XrayR:/etc/XrayR \
  ghcr.io/bossdsa/bossdsa:latest
```

查看日志：

```bash
docker logs -f XrayR
```

## 离线 Docker 部署

如果 GitHub Container Registry 拉不下来，或者以后在线镜像没了，用 Release 里的 Docker 离线备份。

Docker 可以完全离线部署。你只需要提前准备好两个文件：一个镜像包 `.tar.gz`，一个校验文件 `.sha256`。把这两个文件复制到服务器后，用 `docker load` 导入即可，不需要 Docker 账号，也不需要访问 Docker Hub。

普通 Intel / AMD 服务器下载：

```bash
wget -O XrayR-docker-linux-amd64.tar.gz https://github.com/bossdsa/bossdsa/releases/download/v0.9.11/XrayR-docker-linux-amd64.tar.gz
wget -O XrayR-docker-linux-amd64.tar.gz.sha256 https://github.com/bossdsa/bossdsa/releases/download/v0.9.11/XrayR-docker-linux-amd64.tar.gz.sha256
```

ARM64 服务器下载：

```bash
wget -O XrayR-docker-linux-arm64.tar.gz https://github.com/bossdsa/bossdsa/releases/download/v0.9.11/XrayR-docker-linux-arm64.tar.gz
wget -O XrayR-docker-linux-arm64.tar.gz.sha256 https://github.com/bossdsa/bossdsa/releases/download/v0.9.11/XrayR-docker-linux-arm64.tar.gz.sha256
```

校验并导入。普通 Intel / AMD 服务器执行：

```bash
sha256sum -c XrayR-docker-linux-amd64.tar.gz.sha256
gunzip -c XrayR-docker-linux-amd64.tar.gz | docker load
```

ARM64 服务器执行：

```bash
sha256sum -c XrayR-docker-linux-arm64.tar.gz.sha256
gunzip -c XrayR-docker-linux-arm64.tar.gz | docker load
```

导入后镜像名是：

```bash
xrayr:latest
```

准备配置并启动：

```bash
mkdir -p /etc/XrayR
vi /etc/XrayR/config.yml
docker run -d --name XrayR --restart=always --network=host \
  -v /etc/XrayR:/etc/XrayR \
  xrayr:latest
docker logs -f XrayR
```

## 用桌面本地备份离线部署

桌面本地备份目录：

```text
C:\Users\adminuser\Desktop\xrayr
```

Docker 离线镜像在：

```text
C:\Users\adminuser\Desktop\xrayr\releases\v0.9.11\assets
```

把下面两个文件复制到服务器同一个目录。

普通 Intel / AMD 服务器：

```text
XrayR-docker-linux-amd64.tar.gz
XrayR-docker-linux-amd64.tar.gz.sha256
```

ARM64 服务器：

```text
XrayR-docker-linux-arm64.tar.gz
XrayR-docker-linux-arm64.tar.gz.sha256
```

复制到服务器后，按上一节的 `sha256sum`、`docker load`、`docker run` 命令执行。

完整离线部署流程是：

```bash
sha256sum -c XrayR-docker-linux-amd64.tar.gz.sha256
gunzip -c XrayR-docker-linux-amd64.tar.gz | docker load
mkdir -p /etc/XrayR
vi /etc/XrayR/config.yml
docker run -d --name XrayR --restart=always --network=host \
  -v /etc/XrayR:/etc/XrayR \
  xrayr:latest
docker logs -f XrayR
```

ARM64 服务器把文件名里的 `linux-amd64` 改成 `linux-arm64`。

## 配置文件怎么写

配置文件路径：

```bash
/etc/XrayR/config.yml
```

最重要的是 `Nodes` 这一段。你至少要改下面这些值：

```yaml
Nodes:
  - PanelType: "NewV2board"
    ApiConfig:
      ApiHost: "https://你的面板地址"
      ApiKey: "你的节点密钥"
      NodeID: 1
      NodeType: V2ray
```

字段解释：

- `PanelType`：你的面板类型。
- `ApiHost`：你的面板地址，必须带 `http://` 或 `https://`。
- `ApiKey`：面板给这个节点的密钥。
- `NodeID`：面板里的节点 ID。
- `NodeType`：节点类型，必须和面板里这个节点的协议一致。

常见 `PanelType`：

```yaml
PanelType: "NewV2board"
PanelType: "SSpanel"
PanelType: "PMpanel"
PanelType: "Proxypanel"
PanelType: "V2RaySocks"
PanelType: "GoV2Panel"
PanelType: "BunPanel"
```

常见 `NodeType`：

```yaml
NodeType: V2ray
NodeType: Vmess
NodeType: Vless
NodeType: Trojan
NodeType: Shadowsocks
NodeType: Shadowsocks-Plugin
```

## 最小配置示例

这是一个容易看懂的最小示例。把面板地址、密钥、节点 ID、节点类型改成你自己的。

```yaml
Log:
  Level: warning
  AccessPath:
  ErrorPath:
DnsConfigPath:
RouteConfigPath:
InboundConfigPath:
OutboundConfigPath:
ConnectionConfig:
  Handshake: 4
  ConnIdle: 30
  UplinkOnly: 2
  DownlinkOnly: 4
  BufferSize: 64
Nodes:
  - PanelType: "NewV2board"
    ApiConfig:
      ApiHost: "https://你的面板地址"
      ApiKey: "你的节点密钥"
      NodeID: 1
      NodeType: V2ray
      Timeout: 30
      EnableVless: false
      VlessFlow: "xtls-rprx-vision"
      SpeedLimit: 0
      DeviceLimit: 0
      RuleListPath:
      DisableCustomConfig: false
    ControllerConfig:
      ListenIP: 0.0.0.0
      SendIP: 0.0.0.0
      UpdatePeriodic: 60
      EnableDNS: false
      DNSType: AsIs
      EnableProxyProtocol: false
      EnableFallback: false
      DisableLocalREALITYConfig: false
      EnableREALITY: false
      CertConfig:
        CertMode: none
```

如果你用普通节点，先保持：

```yaml
CertMode: none
EnableREALITY: false
EnableFallback: false
```

等普通连接跑通后，再按你的面板要求开启 TLS、REALITY、fallback 等高级功能。

## 配好后怎么重启

如果容器已经在运行，改完 `/etc/XrayR/config.yml` 后执行：

```bash
docker restart XrayR
docker logs -f XrayR
```

日志里如果看到连接面板成功、拉取节点成功，就说明配置基本正确。

## 常用 Docker 命令

查看容器：

```bash
docker ps -a | grep XrayR
```

查看日志：

```bash
docker logs -f XrayR
```

重启：

```bash
docker restart XrayR
```

停止：

```bash
docker stop XrayR
```

删除容器：

```bash
docker rm -f XrayR
```

查看镜像：

```bash
docker images | grep -E 'bossdsa|xrayr'
```

## 更新 Docker 镜像

在线更新：

```bash
docker pull ghcr.io/bossdsa/bossdsa:latest
docker rm -f XrayR
docker run -d --name XrayR --restart=always --network=host \
  -v /etc/XrayR:/etc/XrayR \
  ghcr.io/bossdsa/bossdsa:latest
```

离线更新：

```bash
sha256sum -c XrayR-docker-linux-amd64.tar.gz.sha256
gunzip -c XrayR-docker-linux-amd64.tar.gz | docker load
docker rm -f XrayR
docker run -d --name XrayR --restart=always --network=host \
  -v /etc/XrayR:/etc/XrayR \
  xrayr:latest
```

ARM64 服务器把文件名里的 `linux-amd64` 改成 `linux-arm64`。

## 常见问题

容器启动后马上退出：

```bash
docker logs XrayR
```

通常是 `/etc/XrayR/config.yml` 没有创建、YAML 缩进错了、面板地址或密钥填错了。

拉不到在线镜像：

```bash
docker pull ghcr.io/bossdsa/bossdsa:latest
```

如果网络拉不下来，改用离线镜像 `XrayR-docker-linux-*.tar.gz`。

配置改了没生效：

```bash
docker restart XrayR
```

端口不通：

```bash
docker logs -f XrayR
```

先确认面板下发的节点端口、服务器安全组、防火墙都放行。Docker 使用 `--network=host`，容器不会再额外做端口映射。
