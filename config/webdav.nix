{ config, pkgs, lib, ... }:
{
  # Seedvault (Android backup) target, exposed as dav.0x74.net via v-server
  services.webdav = {
    enable = true;
    environmentFile = config.age.secrets.webdav.path;
    settings = {
      address = "0.0.0.0";
      port = 8090;
      directory = "/srv/storage/backup/seedvault";
      behindProxy = true;
      permissions = "CRUD";
      users = [
        {
          username = "tom";
          password = "{env}WEBDAV_PASSWORD";
        }
      ];
    };
  };

  systemd.tmpfiles.rules = [
    "d /srv/storage/backup/seedvault 0700 webdav webdav -"
  ];

  age.secrets.webdav = {
    file = ../secrets/webdav.age;
    owner = "webdav";
    group = "webdav";
    mode = "0400";
  };
}
