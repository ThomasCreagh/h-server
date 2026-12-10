{ config, pkgs, lib, ... }:

let
  local = "/srv/storage/backup";
  rsync = "${pkgs.rsync}/bin/rsync -a --delete";
  mcStdin = "/run/minecraft-server.stdin";
in {
  # Everything that matters ends up on the external drive, then goes nightly to the Hetzner Storage Box
  # (Helsinki) with Borg. Sub-account u745829-sub1 only sees /h-server/; v-server uses its own sub-account.

  # gear's and Immich's databases (02:30, before Borg)
  services.postgresqlBackup = {
    enable = true;
    location = "${local}/postgresql";
    compression = "zstd";
    startAt = "*-*-* 02:30:00";
  };
  systemd.services.postgresqlBackup.unitConfig.RequiresMountsFor = [ "/srv/storage" ];

  services.borgbackup.jobs.storagebox = {
    repo = "ssh://u745829-sub1@u745829-sub1.your-storagebox.de:23/./borg";
    paths = [
      "/srv/storage"
      "/etc/ssh/ssh_host_ed25519_key"
      "/etc/ssh/ssh_host_ed25519_key.pub"
    ];
    # films and anything Immich/Jellyfin can regenerate
    exclude = [
      "/srv/storage/media"
      "/srv/storage/immich/thumbs"
      "/srv/storage/immich/encoded-video"
      "/srv/storage/jellyfin/cache"
      "/srv/storage/lost+found"
    ];
    encryption = {
      mode = "repokey-blake2";
      passCommand = "cat ${config.age.secrets.borg-pass.path}";
    };
    environment.BORG_RSH = "ssh -i ${config.age.secrets.borg-ssh.path} -o StrictHostKeyChecking=yes";
    extraArgs = [ "--remote-path=borg-1.4" ];
    # xattrs (OpenCloud's metadata) are kept by default
    compression = "auto,zstd";
    doInit = true;
    startAt = "*-*-* 03:30:00";
    # the first upload takes about a day; a timer firing meanwhile doesn't start a second run
    readWritePaths = [ local ];
    # copy what lives on the SSD onto the external drive first
    preHook = ''
      ${pkgs.util-linux}/bin/mountpoint -q /srv/storage || { echo "/srv/storage isn't mounted" >&2; exit 1; }
      mkdir -p ${local}/radicale ${local}/gear-uploads ${local}/open-webui ${local}/minecraft
      ${rsync} /var/lib/radicale/ ${local}/radicale/
      ${rsync} /var/lib/gear/uploads/ ${local}/gear-uploads/
      ${rsync} /var/lib/private/open-webui/ ${local}/open-webui/
      if systemctl -q is-active minecraft-server; then
        echo save-off > ${mcStdin}
        echo "save-all flush" > ${mcStdin}
        sleep 20
      fi
      ${rsync} /var/lib/minecraft/ ${local}/minecraft/ || mcFailed=1
      if systemctl -q is-active minecraft-server; then echo save-on > ${mcStdin}; fi
      [ -z "''${mcFailed:-}" ]
    '';
    # in case the script stopped between save-off and save-on
    postHook = ''
      if systemctl -q is-active minecraft-server; then echo save-on > ${mcStdin} || true; fi
    '';
    prune.keep = {
      daily = 7;
      weekly = 4;
      monthly = 6;
    };
  };
  systemd.services.borgbackup-job-storagebox.unitConfig.RequiresMountsFor = [ "/srv/storage" ];
  # "-": fine if Minecraft is ever disabled
  systemd.services.borgbackup-job-storagebox.serviceConfig.ReadWritePaths = [ "-${mcStdin}" ];

  programs.ssh.knownHosts.storagebox = {
    hostNames = [ "[u745829-sub1.your-storagebox.de]:23" ];
    publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIICf9svRenC/PLKIL9nk6K/pxQgoiFC41wTNvoIncOxs";
  };

  age.secrets.borg-ssh.file = ../secrets/borg-ssh.age;
  age.secrets.borg-pass.file = ../secrets/borg-pass.age;
}
