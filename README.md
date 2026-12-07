# Homelab

My home setup: two Raspberry Pi 4Bs running self-hosted services in Docker.

## Network

```mermaid
graph LR
    Router --- Switch
    Switch --- ASRPI["ASRPI<br/>Raspberry Pi 4B"]
    Switch --- TVPi["TVPi<br/>Raspberry Pi 4B"]
    Switch --- PC[Aiche-PC]
    Switch --- Laptop[Aiche-Laptop]
    Phone -. ZeroTier .- ASRPI
```

Pi-hole is the local DNS server. Remote access goes through a ZeroTier mesh VPN.

## Services

| Service | Purpose |
| --- | --- |
| Docker + Portainer | Runs and manages the containers |
| Pi-hole | Ad blocking and local DNS |
| Nginx Proxy | Reverse proxy |
| ZeroTier | Mesh VPN for remote access |
| Prometheus + Node Exporter | Metrics collection |
| Grafana | Metrics dashboards |
| Uptime Kuma | Uptime monitoring and alerts |
| Glance | Dashboard |
| Jellyfin | Media server |
| File Browser | Web file manager |
| Node-RED | Automation flows |
| Code-Server | VS Code in the browser |
| Open WebUI | AI chat interface |
| Stirling PDF | PDF tools |
| IT Tools | Developer utilities |

## Repository layout

| Path | Contents |
| --- | --- |
| [`asrpi/`](asrpi) | Compose files for ASRPI |
| [`tvpi/`](tvpi) | Compose files for TVPi |
| [`scripts/`](scripts) | Host scripts |

## Scripts

### `BACKUP.sh`

Syncs the external drive at `/mnt/external` to Proton Drive with `rclone`, and reports each folder's result on Telegram. Runs nightly at 2 AM:

```
0 2 * * * /bin/bash /BACKUP.sh >> /mnt/external/Backup-Logs/backup_$(date +\%Y-\%m-\%d).log 2>&1
```

It reads the Telegram credentials from `backup.env` in the same folder. Copy `backup.env.example` and fill it in.

`rclone sync` mirrors, so files deleted on the drive are also deleted from the backup on the next run.

### `WAKE.sh`

Wakes a PC over the LAN with `etherwake`:

```bash
./WAKE.sh <mac-address>
```

## Secrets

Never commit real credentials. Put them in `.env` files, which are gitignored, and commit a `.env.example` with empty values instead.
