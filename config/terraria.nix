{ config, pkgs, lib, ... }:

let
  stateDir = "/var/lib/terraria";

  # one-time move of the server files and worlds out of /home/tom, skipped once copied
  migrate = pkgs.writeShellScript "terraria-migrate" ''
    set -eu
    PATH=${pkgs.coreutils}/bin
    if [ ! -e ${stateDir}/server ]; then
      cp -a /home/tom/terraria-server ${stateDir}/server
    fi
    if [ ! -e ${stateDir}/.local/share/Terraria ] && [ -d /home/tom/.local/share/Terraria ]; then
      mkdir -p ${stateDir}/.local/share
      cp -a /home/tom/.local/share/Terraria ${stateDir}/.local/share/Terraria
    fi
    chown -R terraria:terraria ${stateDir}
  '';
in {
  users.users.terraria = {
    isSystemUser = true;
    group = "terraria";
    home = stateDir;
  };
  users.groups.terraria = {};

  systemd.services.terraria = {
    description = "Terraria Server";
    after = [ "network.target" ];
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "simple";
      ExecStartPre = "+${migrate}";
      ExecStart = "${stateDir}/server/TerrariaServer.bin.x86_64 -config ${stateDir}/server/serverconfig.txt";
      Restart = "always";
      User = "terraria";
      StateDirectory = "terraria";
      # "-": the directory only exists once the migration has run
      WorkingDirectory = "-${stateDir}/server";
    };
  };
}
