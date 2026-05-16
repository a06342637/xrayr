# bossdsa

`bossdsa` is a panel-compatible Xray backend service.

## One-command install

Run as root on a systemd-based Linux server:

```bash
bash <(curl -Ls https://raw.githubusercontent.com/bossdsa/bossdsa/master/install.sh)
```

Install a specific version:

```bash
bash <(curl -Ls https://raw.githubusercontent.com/bossdsa/bossdsa/master/install.sh) v0.9.6
```

## Management

```bash
bossdsa status
bossdsa log
bossdsa restart
bossdsa config
bossdsa update
```

Config files are stored in `/etc/bossdsa/`.

## Docker

```bash
docker run -d --name bossdsa --restart=always --network=host \
  -v /etc/bossdsa:/etc/bossdsa \
  ghcr.io/bossdsa/bossdsa:latest
```

## Release

Pushing a tag such as `v0.9.6` builds release ZIP files and publishes a GHCR image:

```bash
git tag v0.9.6
git push origin v0.9.6
```

## License

MPL-2.0. See [LICENSE](LICENSE).
