# Homelab

<img src="images/rack.webp" alt="Server rack with a glass door and blue lighting, holding a small display, a Raspberry Pi and a network switch" width="500">

My home setup, built on two Raspberry Pi 4Bs:

- **[ASRPI](asrpi)** is the server. It runs 29 Docker containers.
- **[TVPi](tvpi)** is the media player. It runs Kodi.

## Network

![Network diagram: the router connects over powerline to an adapter feeding a Wi-Fi extender and an 8-port switch, which connects Aiche-PC, ASRPI and TVPi](images/network.png)

The router reaches the switch over powerline. Pi-hole on ASRPI is the local DNS server, and remote access goes through a ZeroTier mesh VPN.

## Services

Glance is the start page for everything:

![Glance dashboard listing services by category](images/glance-services.png)

| Category | Services |
| --- | --- |
| Network | Pi-hole, nginx, ZeroTier |
| Monitoring | Grafana, Prometheus, Node Exporter, Observium, Uptime Kuma, motionEye |
| Management | Portainer, Glance |
| Media | Jellyfin, Jellyseerr, Radarr, Sonarr, Prowlarr, FlareSolverr, qBittorrent, Gluetun, File Browser |
| Tools | IT Tools, Stirling PDF, MeTube, ConvertX, Code-Server |
| AI | Open WebUI, Ollama |
| Automation | n8n, Twitch Drops Miner |

Images and ports are listed in [ASRPI's README](asrpi).

## Monitoring

Grafana panels embedded in Glance:

![Glance dashboard with CPU, memory and temperature graphs](images/glance-graphs.png)

## Repository layout

| Path | Contents |
| --- | --- |
| [`asrpi/`](asrpi) | ASRPI's containers and compose files |
| [`tvpi/`](tvpi) | TVPi |
| [`scripts/`](scripts) | Host scripts |
| [`images/`](images) | Photo, diagram and screenshots |

## Scripts

### `BACKUP.sh`

Uploads the folders on the external drive at `/mnt/external` to Proton Drive with Proton's Drive CLI, and reports each folder's result on Telegram. Runs nightly at 2 AM:

```
0 2 * * * /bin/bash /BACKUP.sh >> /mnt/external/Backup-Logs/backup_$(date +\%Y-\%m-\%d).log 2>&1
```

It reads `BOT_TOKEN` and `CHAT_ID` from a `backup.env` file in the same folder.

It merges into the existing backup and keeps changed files as new revisions, so files deleted from the drive stay in the backup. It skips the run if a backup is still going, and aborts if the drive isn't mounted.

### `WAKE.sh`

Wakes a PC over the LAN with `etherwake`:

```bash
./WAKE.sh <mac-address>
```