# Docker 离线镜像备份说明

这个目录只放说明，不直接放 Docker 镜像大文件。

真正的 Docker 离线镜像会随每个 `v*` Release 上传到 GitHub Release 附件里。这样做是为了避免把几十 MB 甚至更大的镜像 tar 包直接塞进 git 仓库。

这些 Docker 镜像可以完全离线部署。服务器不需要 Docker 账号，不需要 Docker Hub，也不需要从 GHCR 在线拉镜像；把 `.tar.gz` 镜像包和 `.sha256` 校验文件复制到服务器后，用 `docker load` 导入即可。

完整 Docker 部署、配置文件填写、日志查看、更新镜像说明见：

```bash
DOCKER-使用说明.md
```

当前版本：

```bash
v0.9.11
```

Release 地址：

```bash
https://github.com/a06342637/xrayr/releases/tag/v0.9.11
```

## 文件怎么选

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

`.tar.gz` 是 Docker 镜像备份包，`.sha256` 是校验文件。

## 在线下载并导入

普通 Intel / AMD 服务器：

```bash
wget -O XrayR-docker-linux-amd64.tar.gz https://github.com/a06342637/xrayr/releases/download/v0.9.11/XrayR-docker-linux-amd64.tar.gz
wget -O XrayR-docker-linux-amd64.tar.gz.sha256 https://github.com/a06342637/xrayr/releases/download/v0.9.11/XrayR-docker-linux-amd64.tar.gz.sha256
sha256sum -c XrayR-docker-linux-amd64.tar.gz.sha256
gunzip -c XrayR-docker-linux-amd64.tar.gz | docker load
```

ARM64 服务器：

```bash
wget -O XrayR-docker-linux-arm64.tar.gz https://github.com/a06342637/xrayr/releases/download/v0.9.11/XrayR-docker-linux-arm64.tar.gz
wget -O XrayR-docker-linux-arm64.tar.gz.sha256 https://github.com/a06342637/xrayr/releases/download/v0.9.11/XrayR-docker-linux-arm64.tar.gz.sha256
sha256sum -c XrayR-docker-linux-arm64.tar.gz.sha256
gunzip -c XrayR-docker-linux-arm64.tar.gz | docker load
```

导入后的镜像名是：

```bash
xrayr:latest
```

## 运行容器

先准备配置：

```bash
mkdir -p /etc/XrayR
vi /etc/XrayR/config.yml
```

配置文件最少要改 `Nodes` 里的面板信息：

```yaml
Nodes:
  - PanelType: "NewV2board"
    ApiConfig:
      ApiHost: "https://你的面板地址"
      ApiKey: "你的节点密钥"
      NodeID: 1
      NodeType: V2ray
```

`PanelType` 是面板类型，`ApiHost` 是面板地址，`ApiKey` 是节点密钥，`NodeID` 是节点 ID，`NodeType` 是节点协议类型。更完整的配置说明见 [DOCKER-使用说明.md](../DOCKER-使用说明.md)。

运行：

```bash
docker run -d --name XrayR --restart=always --network=host \
  -v /etc/XrayR:/etc/XrayR \
  xrayr:latest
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

## 本地备份在哪里

桌面也有一份完整本地备份：

```bash
C:\Users\adminuser\Desktop\xrayr
```

如果 GitHub Release 以后也没了，就从桌面备份里的这个目录拿 Docker 镜像：

```bash
C:\Users\adminuser\Desktop\xrayr\releases\v0.9.11\assets
```

如果 GitHub Release 也打不开，就从这个桌面目录复制离线镜像到服务器：

```bash
XrayR-docker-linux-amd64.tar.gz
XrayR-docker-linux-amd64.tar.gz.sha256
```

或者 ARM64 服务器复制：

```bash
XrayR-docker-linux-arm64.tar.gz
XrayR-docker-linux-arm64.tar.gz.sha256
```

## 在线镜像

如果 GitHub Container Registry 能正常访问，可以直接拉在线镜像，不需要 Docker 账号：

```bash
docker pull ghcr.io/a06342637/xrayr:latest
```

离线备份的作用是防止在线镜像以后被删除或无法拉取。
