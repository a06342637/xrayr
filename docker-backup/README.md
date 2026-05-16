# Docker 镜像备份说明

这个目录用于说明 Docker 镜像备份的固定位置和恢复方法。

真正的 Docker 镜像包不会直接提交到 git 仓库里，因为镜像 tar 包通常很大，容易超过 GitHub 普通仓库文件限制。每次发布 `v*` 版本时，GitHub Actions 会自动把离线镜像备份上传到同一个 Release 的附件里。

## 备份文件

Release 里会包含这些 Docker 备份文件：

```bash
XrayR-docker-linux-amd64.tar.gz
XrayR-docker-linux-amd64.tar.gz.sha256
XrayR-docker-linux-arm64.tar.gz
XrayR-docker-linux-arm64.tar.gz.sha256
```

选择方法：

- 普通 Intel / AMD 服务器：下载 `linux-amd64`
- ARM64 服务器：下载 `linux-arm64`

## 下载备份镜像

下面以 `v0.9.10` 的 `linux-amd64` 为例：

```bash
wget -O XrayR-docker-linux-amd64.tar.gz https://github.com/bossdsa/bossdsa/releases/download/v0.9.10/XrayR-docker-linux-amd64.tar.gz
wget -O XrayR-docker-linux-amd64.tar.gz.sha256 https://github.com/bossdsa/bossdsa/releases/download/v0.9.10/XrayR-docker-linux-amd64.tar.gz.sha256
sha256sum -c XrayR-docker-linux-amd64.tar.gz.sha256
```

ARM64 服务器把命令里的 `linux-amd64` 改成 `linux-arm64`。

## 导入并运行

导入镜像：

```bash
gunzip -c XrayR-docker-linux-amd64.tar.gz | docker load
```

导入后镜像名是：

```bash
xrayr:latest
```

准备配置：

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

## 在线镜像

如果 GitHub Container Registry 还能正常访问，可以直接拉在线镜像，不需要 Docker 账号：

```bash
docker pull ghcr.io/bossdsa/bossdsa:latest
```

离线备份的用途是防止在线镜像被删除或无法拉取。
