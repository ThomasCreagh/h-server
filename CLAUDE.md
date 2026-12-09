# h-server (home) NixOS config

The home server. It runs the apps; the VPS **v-server** (repo `ThomasCreagh/v-server`, its `/etc/nixos/CLAUDE.md`
has the full picture) terminates TLS and proxies to this machine over WireGuard.

- `wg0` 192.168.26.7 (VPS is 192.168.26.1). `wg0` is a trusted interface, so services listen on 0.0.0.0 and are
  only reachable through the VPS.
- `wlan0` home network: only SSH (22) and Jellyfin's discovery ports are open. The home router blocks inbound IPv6.
- All internet traffic routes through the VPS, except traffic to 91.98.237.217 itself, which goes via wlan0.
- The owner usually has **no physical access**. Never risk networking, WireGuard, SSH or boot.

## Layout

- One module per service in `config/`, listed in `flake.nix`:
  - immich (2283)
  - jellyfin (8096)
  - vaultwarden (8222)
  - radicale (5232)
  - webdav for Seedvault (8090)
  - beszel hub (8091) and agent
  - opencloud (9200)
  - minecraft (25565)
  - gear (8001)
  - weather (3001)
  - open-webui (127.0.0.1:8080)
  - postgresql
- Apps run as their own users. Every new public service also needs a vhost in v-server's `config/nginx.nix` and a
  Gatus check in its `config/gatus.nix`.
- Big data lives on the external drive `/srv/storage` (916GB ext4). Services stored there should set
  `unitConfig.RequiresMountsFor = [ "/srv/storage" ]` so they can't fill the SSD if the drive is missing.
- `./rebuild` (run as root) does `git add .`, switch, commits and **pushes to GitHub** (public repo). Auto-upgrade
  runs nightly at about 04:40.

## Working here as Claude

- Sessions run on the VPS and reach this machine as `ssh tom@192.168.26.7`. `tom` has no sudo for Claude, and
  `/etc/nixos` is root-owned.
- Workflow:
  1. Change and build in `~/nixos-staging`. Sync it first with
     `git fetch /etc/nixos main && git reset --hard FETCH_HEAD`.
  2. Build with `nix build --no-link .#nixosConfigurations.h-server.config.system.build.toplevel`.
  3. Compare with `nix store diff-closures /run/current-system <out>`.
  4. Give the owner the `cp` command to apply.
- Secrets: agenix. Encrypt with the h-server host key from `secrets/secrets.nix`. Never print secret values.

## Privacy

Family members' personal data lives here.

- Work on configuration, logs, service health and disk usage only.
- Never open, read, list in detail, copy or search the contents of:
  - `/srv/storage/immich` (photos)
  - `/srv/storage/opencloud` (files)
  - `/srv/storage/backup` (vault and phone backups)
  - `/var/lib/vaultwarden`
  - anyone's mail
- Sizes are fine. Ask the owner before anything that needs to look inside.
