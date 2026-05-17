# Docker 离线镜像备份说明

这个目录只放说明，不直接放 Docker 镜像大文件。

真正的 Docker 离线镜像会随每个 `v*` Release 上传到 GitHub Release 附件里。这样做是为了避免把几十 MB 甚至更大的镜像 tar 包直接塞进 git 仓库。

当前版本：

```bash
v0.9.10
```

Release 地址：

```bash
https://github.com/bossdsa/bossdsa/releases/tag/v0.9.10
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
wget -O XrayR-docker-linux-amd64.tar.gz https://github.com/bossdsa/bossdsa/releases/download/v0.9.10/XrayR-docker-linux-amd64.tar.gz
wget -O XrayR-docker-linux-amd64.tar.gz.sha256 https://github.com/bossdsa/bossdsa/releases/download/v0.9.10/XrayR-docker-linux-amd64.tar.gz.sha256
sha256sum -c XrayR-docker-linux-amd64.tar.gz.sha256
gunzip -c XrayR-docker-linux-amd64.tar.gz | docker load
```

ARM64 服务器：

```bash
wget -O XrayR-docker-linux-arm64.tar.gz https://github.com/bossdsa/bossdsa/releases/download/v0.9.10/XrayR-docker-linux-arm64.tar.gz
wget -O XrayR-docker-linux-arm64.tar.gz.sha256 https://github.com/bossdsa/bossdsa/releases/download/v0.9.10/XrayR-docker-linux-arm64.tar.gz.sha256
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
C:\Users\adminuser\Desktop\xrayr\releases\v0.9.10\assets
```

## 在线镜像

如果 GitHub Container Registry 能正常访问，可以直接拉在线镜像，不需要 Docker 账号：

```bash
docker pull ghcr.io/bossdsa/bossdsa:latest
```

离线备份的作用是防止在线镜像以后被删除或无法拉取。
