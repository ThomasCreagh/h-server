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
    };
  };
}
