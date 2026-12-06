{ config, pkgs, lib, ... }:

{
  # Reachable as 0x74.net (port 25565 is forwarded on v-server; wg0 is already trusted here)
  services.minecraft-server = {
    enable = true;
    eula = true; # https://aka.ms/MinecraftEULA
    package = pkgs.papermc;
    declarative = true;
    jvmOpts = "-Xms2G -Xmx4G -XX:+UseG1GC -XX:+ParallelRefProcEnabled -XX:MaxGCPauseMillis=200";
    serverProperties = {
      server-port = 25565;
      motd = "h-server";
      white-list = true;
      enforce-whitelist = true;
      difficulty = "normal";
      max-players = 10;
      view-distance = 10;
      simulation-distance = 8;
    };
    # username = "uuid"; only these players can join
    whitelist = {
      untab = "cc2242da-2e01-4f9e-8769-fe7920800a33";
      _Mezix_ = "407353b6-f51d-4ceb-95eb-8eeddd4f246e";
    };
  };

  # Paper 26.x calls fchown while loading its data pack, which the module's
  # "~@chown" filter kills (SIGSYS). Same filter otherwise; with no capabilities it
  # can only chown files it already owns.
  systemd.services.minecraft-server.serviceConfig.SystemCallFilter = lib.mkForce [
    "@system-service"
    "~@keyring"
    "~@resources"
    "~@setuid"
    "~@privileged"
    "@chown"
  ];
  # Refuse other blocked calls instead of killing the server. The bundled spark
  # profiler tries perf_event_open ~25s after start and falls back when refused.
  systemd.services.minecraft-server.serviceConfig.SystemCallErrorNumber = "EPERM";

  # `sudo mc`: live server log, and every line typed goes to the server console.
  # Ctrl+C or Ctrl+D leaves the console; the server keeps running.
  environment.systemPackages = [
    (pkgs.writeShellScriptBin "mc" ''
      if [ ! -w /run/minecraft-server.stdin ]; then
        echo "run it with sudo: sudo mc" >&2
        exit 1
      fi
      journalctl -fu minecraft-server -n 30 -o cat &
      trap 'kill $!' EXIT
      while read -r line; do
        echo "$line" > /run/minecraft-server.stdin
      done
    '')
  ];
}
