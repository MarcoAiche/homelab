# ASRPI

Raspberry Pi 4B, the main server. External storage is mounted at `/mnt/external`.

## Containers

Ports are TCP on the host unless noted.

| Container | Image | Port |
| --- | --- | --- |
| **Network** | | |
| pihole | `pihole/pihole:latest` | 53 (TCP + UDP), 8081 (web) |
| nginx-proxy | `nginx:latest` | 80 |
| **Monitoring** | | |
| grafana | `grafana/grafana:12.0.2` | 3000 |
| prometheus | `prom/prometheus` | 9091 |
| node_exporter | `prom/node-exporter` | 9100 |
| observium | `dkrizic/observium:latest` | 8668 |
| observium-db | `mariadb:11` | internal |
| uptime-kuma | `louislam/uptime-kuma:2` | 3003 |
| motioneye | `ghcr.io/motioneye-project/motioneye:edge` | 8765, 9081 |
| **Management** | | |
| portainer | `portainer/portainer-ce:latest` | 9443, 8000 |
| glance | `glanceapp/glance:latest` | 7575 |
| **Media** | | |
| jellyfin | `jellyfin/jellyfin:latest` | 8096 |
| jellyseerr | `fallenbagel/jellyseerr:latest` | 5055 |
| radarr | `lscr.io/linuxserver/radarr:latest` | 7878 |
| sonarr | `lscr.io/linuxserver/sonarr:latest` | 8989 |
| prowlarr | `lscr.io/linuxserver/prowlarr:latest` | 9696 |
| flaresolverr | `ghcr.io/flaresolverr/flaresolverr:latest` | 8191 |
| gluetun | `qmcgaw/gluetun:latest` | 8085 |
| qbittorrent | `lscr.io/linuxserver/qbittorrent:latest` | none published |
| filebrowser | `filebrowser/filebrowser:s6` | 9090 |
| **Tools** | | |
| it-tools | `corentinth/it-tools:latest` | 8080 |
| StrilingPDF | `docker.stirlingpdf.com/stirlingtools/stirling-pdf:latest` | 8090 |
| metube | `ghcr.io/alexta69/metube` | 8100 |
| convertx | `ghcr.io/c4illin/convertx:latest` | 3001 |
| code-server | `lscr.io/linuxserver/code-server:latest` | 8443 |
| **Documents** | | |
| paperless-webserver-1 | `ghcr.io/paperless-ngx/paperless-ngx:latest` | 8010 |
| paperless-broker-1 | `docker.io/valkey/valkey:9-alpine` | internal |
| **AI** | | |
| open-webui | `ghcr.io/open-webui/open-webui:main` | 3002 |
| ollama | `ollama/ollama` | 11434 |
| **Automation** | | |
| n8n | `docker.n8n.io/n8nio/n8n` | 5678 |
| twitch-drops-miner | `rangermix/twitch-drops-miner:latest` | 4000 |
| homeassistant | `ghcr.io/home-assistant/home-assistant:stable` | 8123 (host network) |

## Compose projects

Only the [Paperless-ngx files](paperless) are in this repo so far.

| Project | Containers | File on ASRPI |
| --- | --- | --- |
| arr | 7 | `/opt/arr/docker-compose.yml` |
| uptime-kuma | 1 | `/opt/uptime-kuma/docker-compose.yml` |
| code-server | 1 | `/home/aiche/code-server/docker-compose.yml` |
| motioneye | 1 | `/home/aiche/motioneye/docker-compose.yml` |
| aiche | 1 | `docker-compose.yml` (full path not reported) |
| paperless | 2 | `/opt/paperless/docker-compose.yml` |

The other 18 containers are not part of a compose project.

## Tailscale

Runs directly on the host, not in Docker. ASRPI advertises the LAN as a subnet route and ignores Tailscale's DNS settings, because it hosts Pi-hole itself:

```bash
sudo tailscale up --advertise-routes=<lan-subnet> --accept-dns=false
```

IP forwarding is enabled in `/etc/sysctl.d/99-tailscale.conf`. Key expiry is turned off for ASRPI in the Tailscale console, so the route and DNS don't drop out.

## Paperless-ngx

Uses SQLite and limited workers to stay light on the Pi. To set it up, copy [`docker-compose.env.example`](paperless/docker-compose.env.example) to `docker-compose.env` and fill in the secret key.

| Path | Contents |
| --- | --- |
| `/opt/paperless/data`, `/opt/paperless/media` | Database and documents |
| `/mnt/external/Paperless/consume` | Import folder. Files are deleted from it after import. |
| `/mnt/external/Paperless/export` | Nightly local export, not uploaded by `BACKUP.sh` |

The export runs from root's crontab:

```
30 1 * * * docker compose -f /opt/paperless/docker-compose.yml exec -T webserver document_exporter ../export --delete
```
