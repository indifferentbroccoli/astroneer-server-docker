<!-- markdownlint-disable-next-line -->
![marketing_assets_banner](https://github.com/user-attachments/assets/b8b4ae5c-06bb-46a7-8d94-903a04595036)
[![GitHub License](https://img.shields.io/github/license/indifferentbroccoli/abiotic-factor-server-docker?style=for-the-badge&color=6aa84f)](https://github.com/indifferentbroccoli/astroneer-server-docker/blob/main/LICENSE)
[![GitHub Release](https://img.shields.io/github/v/release/indifferentbroccoli/abiotic-factor-server-docker?style=for-the-badge&color=6aa84f)](https://github.com/indifferentbroccoli/astroneer-server-docker/releases)
[![GitHub Repo stars](https://img.shields.io/github/stars/indifferentbroccoli/abiotic-factor-server-docker?style=for-the-badge&color=6aa84f)](https://github.com/indifferentbroccoli/astroneer-server-docker)
[![Discord](https://img.shields.io/discord/798321161082896395?style=for-the-badge&label=Discord&labelColor=5865F2&color=6aa84f)](https://discord.gg/indifferentbroccoli)
[![Docker Pulls](https://img.shields.io/docker/pulls/indifferentbroccoli/astroneer-server-docker?style=for-the-badge&color=6aa84f)](https://hub.docker.com/r/indifferentbroccoli/astroneer-server-docker)

Game server hosting

Fast RAM, high-speed internet

Eat lag for breakfast

[Try our Astroneer server hosting free for 2 days!](https://indifferentbroccoli.com/astroneer-server-hosting)

## Astroneer Dedicated Server Docker

A Docker container for running an Astroneer dedicated server. Server files are downloaded with
[DepotDownloader](https://github.com/SteamRE/DepotDownloader). The server binary is
Windows-only and runs via Wine.

## Server Requirements

| Resource | Minimum | Recommended |
|----------|---------|-------------|
| CPU      | 2 cores | 4+ cores    |
| RAM      | 8GB     | 16GB         |
| Storage  | 15GB    | 20GB        |

## How to use

Copy the .env.example file to a new file called .env. Then use either `docker compose` or `docker run`

> [!IMPORTANT]
> The server runs as user and group 1000, not root. The folder you mount must be owned by that user, for example `sudo chown -R 1000:1000 ./server-files`.
> To use a different id, set `user: "1001:1001"` in docker compose or `--user 1001:1001` with docker run, and give your folder to that id instead.

### Docker compose

```yaml
services:
  astroneer:
    platform: linux/amd64
    image: indifferentbroccoli/astroneer-server-docker
    restart: unless-stopped
    container_name: astroneer
    stop_grace_period: 30s
    ports:
      - 8777:8777/udp
    env_file:
      - .env
    volumes:
      - ./server-files:/data/server-files
```

Then run:

```bash
docker compose up -d
```

### Docker Run

```bash
docker run -d \
    --restart unless-stopped \
    --name astroneer \
    --stop-timeout 30 \
    -p 8777:8777/udp \
    --env-file .env \
    -v ./server-files:/data/server-files \
    indifferentbroccoli/astroneer-server-docker
```

## Environment Variables

| Variable          | Default                                    | Info                                                                          |
|-------------------|--------------------------------------------|-------------------------------------------------------------------------------|
| SERVER_NAME       | Indifferent Broccoli Astroneer Server | Name shown in the server browser                                              |
| SERVER_PASSWORD   |                                    | Password required to join. Leave empty for no password                        |
| SERVER_FPS                  | 60.000000                                   | Game ticks per second. This defaults at 30, we recommend 60 and set it to that as a default.                                                                               |
| PUBLIC_IP                  |                                    | **REQUIRED** Public IP that others will use to find the server.                                                                              |
| OWNER_NAME                           |                                    | **REQUIRED** Steam username of the owner/admin of the server.                                                                                                                                             |
| MAX_PLAYERS       | 8                                          | Maximum number of players                                                     |
| UPDATE_ON_START   | false                                       | Download and validate server files on every startup. Set to `false` to skip   |
| STEAM_BRANCH      | public                                     | Steam branch to install                                                       |
| BACKUPS_TO_KEEP   | 2                                          | Number of world backups taken on startup to keep                              |

## Port Forwarding

Forward the following ports to your server:

* `8777/udp` - Game port

### Console Output
> [!IMPORTANT]  
> The Astroneer Dedicated Server does not output any logs or console information. 


## Support

For issues and questions:
* GitHub Issues: [Report an issue](https://github.com/indifferentbroccoli/astroneer-server-docker/issues)
* Game Server Hosting: [indifferentbroccoli.com](https://indifferentbroccoli.com)
-->
