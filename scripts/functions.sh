#!/bin/bash

APP_ID=728470

LogInfo()    { printf '%s\n' "$1"; }
LogWarn()    { printf '\033[1;33m%s\033[0m\n' "$1"; }
LogError()   { printf '\033[1;31m%s\033[0m\n' "$1"; }
LogSuccess() { printf '\033[1;32m%s\033[0m\n' "$1"; }
LogAction()  { printf '\033[1;36m==== %s ====\033[0m\n' "$1"; }

server_is_installed() {
  [ -f "$SERVER_DIR/AstroServer.exe" ]
}

install_server() {
  LogAction "Installing server (branch: $STEAM_BRANCH)"

  local args=(-app "$APP_ID" -os windows -osarch 64 -dir "$SERVER_DIR" -validate)

  if [ "$STEAM_BRANCH" != "public" ]; then
    args+=(-beta "$STEAM_BRANCH")
  fi

  if ! /depotdownloader/DepotDownloader "${args[@]}"; then
    LogError "Server install failed"
    return 1
  fi

  LogAction "Building Confguration Files"
  wine AstroServer.exe -log 2>&1

  LogSuccess "Server installed"
}

require_vars() {
  local missing=()
  for var in "$@"; do
    [[ -z "${!var}" ]] && missing+=("$var")
  done
  if (( ${#missing[@]} )); then
    LogError "Missing required environment variable(s): ${missing[*]}"
    exit 1
  fi
}

crud_wrapper() {
  local file=$1 section=$2 key=$3 value=$4
  local config_dir="$SERVER_DIR/Astro/Saved/Config/WindowsServer"

  if [[ -z "$value" ]]; then
    LogInfo "Skipping $key in $file (no value set)"
    return 0
  fi

  crudini --set --ini-options=nospace "$config_dir/$file" "$section" "$key" "$value"
}

build_settings() {
  local astro='/Script/Astro.AstroServerSettings'

  if [[ -z "$PUBLIC_IP" ]]; then
    LogError "Missing required environment PUBLIC_IP"
    exit 1
  fi

  if [[ -z "$OWNER_NAME" ]]; then
    LogError "Missing required environment OWNER_NAME"
    exit 1
  fi

  LogAction "Applying Server Settings"
  crud_wrapper Engine.ini                URL      Port       "8777"
  crud_wrapper AstroServerSettings.ini   "$astro" PublicIP   "$PUBLIC_IP"
  crud_wrapper AstroServerSettings.ini   "$astro" ServerName "${SERVER_NAME:-Indifferent Broccoli Astroneer Server}"
  crud_wrapper AstroServerSettings.ini   "$astro" OwnerName  "$OWNER_NAME"
  crud_wrapper AstroServerSettings.ini   "$astro" ServerPassword  "${SERVER_PASSWORD:-}"
  crud_wrapper AstroServerSettings.ini   "$astro" MaxServerFramerate  "${SERVER_FPS:-60.000000}"
  crud_wrapper GameUserSettings.ini      /Script/Astro.AstroGameUserSettings MaxPlayers  "${MAX_PLAYERS:-8}"
}

backup_saves() {
  LogAction "Starting backup"
  local saves_dir=$SERVER_DIR/Astro/Saved/SaveGames
  local backup_dir=$SERVER_DIR/Astro/Saved/Backup

  mkdir -p "$backup_dir"
  
  if [ ! -d "$saves_dir" ]; then
    LogWarn "World '$save_file' does not exist yet, skipping backup"
    return
  fi

  local name="backups-$(date +%Y%m%d-%H%M%S).tar.gz"
  LogInfo "Backing up all saves in $saves_dir"
  tar -czf "$backup_dir/$name" -C "$saves_dir" .

  ls -1t "$backup_dir"/backup-*.tar.gz 2>/dev/null \
    | tail -n +$((BACKUPS_TO_KEEP + 1)) | xargs -r rm -f
}
