# bossdsa

`bossdsa` 是一个基于 Xray-core 的后端服务，支持对接多种面板，适合用 systemd 或 Docker 部署。

## 一键安装

在 Linux 服务器上用 `root` 执行：

```bash
bash <(curl -Ls -H "Accept: application/vnd.github.raw" https://api.github.com/repos/bossdsa/bossdsa/contents/install.sh?ref=master)
```

如果要安装指定版本：

```bash
bash <(curl -Ls -H "Accept: application/vnd.github.raw" https://api.github.com/repos/bossdsa/bossdsa/contents/install.sh?ref=master) v0.9.7
```

安装完成后，配置目录是：

```bash
/etc/bossdsa/
```

主配置文件是：

```bash
/etc/bossdsa/config.yml
```

首次安装会复制默认配置，但不会强制启动。先改好配置，再启动：

```bash
bossdsa config
bossdsa start
bossdsa status
bossdsa log
```

## 常用命令

```bash
bossdsa start          # 启动
bossdsa stop           # 停止
bossdsa restart        # 重启
bossdsa status         # 查看状态
bossdsa log            # 查看日志
bossdsa config         # 编辑配置
bossdsa update         # 更新到最新版本
bossdsa update v0.9.7  # 更新到指定版本
bossdsa version        # 查看版本
bossdsa uninstall      # 卸载
```

## 配置说明

默认配置模板在仓库里：

```bash
release/config/config.yml.example
```

安装后会复制到：

```bash
/etc/bossdsa/config.yml
```

你主要需要修改：

```yaml
ApiHost: "https://你的面板地址"
ApiKey: "你的节点密钥"
NodeID: 1
NodeType: V2ray
```

其他常见文件：

```bash
/etc/bossdsa/dns.json
/etc/bossdsa/route.json
/etc/bossdsa/custom_inbound.json
/etc/bossdsa/custom_outbound.json
/etc/bossdsa/rulelist
```

修改配置后重启：

```bash
bossdsa restart
```

## Docker 部署

先准备配置目录：

```bash
mkdir -p /etc/bossdsa
```

把 `release/config/config.yml.example` 改好后放到：

```bash
/etc/bossdsa/config.yml
```

运行容器：

```bash
docker run -d --name bossdsa --restart=always --network=host \
  -v /etc/bossdsa:/etc/bossdsa \
  ghcr.io/bossdsa/bossdsa:latest
```

也可以使用仓库里的 `docker-compose.yml`：

```bash
docker compose up -d
```

## 发布新版本

推送一个 `v*` tag 会自动触发 GitHub Actions，生成 Linux/Windows/macOS 等 ZIP 包，并发布 GHCR 镜像。

示例：

```bash
git tag v0.9.7
git push origin v0.9.7
```

Release 生成完成后，一键安装脚本会自动下载最新 Release。

## 仓库结构

```bash
install.sh                # 一键安装脚本
bossdsa.sh                # 服务器上的管理命令脚本
bossdsa.service           # systemd 服务文件
Dockerfile                # Docker 镜像构建文件
docker-compose.yml        # Docker Compose 示例
release/config/           # 默认配置模板和规则文件
.github/workflows/        # 自动构建 Release 和 Docker 镜像
```

## 许可

本项目使用 MPL-2.0 许可证，见 [LICENSE](LICENSE)。
