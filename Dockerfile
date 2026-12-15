FROM mcr.microsoft.com/dotnet/sdk:10.0 AS depotdownloader

ARG DEPOT_DOWNLOADER_VERSION=3.4.0
RUN git clone --depth 1 --branch DepotDownloader_${DEPOT_DOWNLOADER_VERSION} \
      https://github.com/SteamRE/DepotDownloader.git /src

WORKDIR /src/DepotDownloader

RUN rm -f /src/global.json && \
    grep -rlE 'net9\.0' /src --include=*.csproj --include=*.props | xargs -r sed -i 's/net9\.0/net10.0/g' && \
    dotnet publish -c Release -r linux-x64 --self-contained true \
      -p:PublishSingleFile=true \
      -o /out

FROM debian:trixie-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN dpkg --add-architecture i386 \
    && apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        gnupg \
        unzip \
        procps \
        xvfb \
        xauth \
        lib32gcc-s1 \
        crudini \
    && mkdir -p /etc/apt/keyrings \
    && curl -fsSL https://dl.winehq.org/wine-builds/winehq.key \
        | gpg --dearmor -o /etc/apt/keyrings/winehq.gpg \
    && echo "deb [signed-by=/etc/apt/keyrings/winehq.gpg] https://dl.winehq.org/wine-builds/debian/ bookworm main" \
        > /etc/apt/sources.list.d/winehq.list \
    && apt-get update && apt-get install -y --install-recommends winehq-stable \
    && apt-get purge -y gnupg && apt-get autoremove -y \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

COPY --from=depotdownloader /out/ /depotdownloader/
RUN chmod +x /depotdownloader/DepotDownloader

LABEL maintainer="support@indifferentbroccoli.com" \
      name="indifferentbroccoli/astroneer-server-docker" \
      github="https://github.com/indifferentbroccoli/astroneer-server-docker" \
      dockerhub="https://hub.docker.com/r/indifferentbroccoli/astroneer-server-docker"

ENV XDG_RUNTIME_DIR=/tmp/runtime-steam \
    HOME=/home/steam \
    WINEARCH=win64 \
    WINEPREFIX=/home/steam/.wine \
    WINEDEBUG=-all \
    SERVER_DIR=/data/server-files

COPY ./scripts /home/steam/server/

COPY branding /branding

RUN useradd -m -u 1000 -s /bin/bash steam && \
    mkdir -p $SERVER_DIR $XDG_RUNTIME_DIR && \
    chown -R steam:steam $HOME $SERVER_DIR $XDG_RUNTIME_DIR && \
    chmod 777 $HOME $SERVER_DIR $XDG_RUNTIME_DIR && \
    chmod +x /home/steam/server/*.sh

USER steam

WORKDIR /home/steam/server

VOLUME ["/data/server-files"]

EXPOSE 8777/udp 27015/udp

ENTRYPOINT ["/home/steam/server/init.sh"]