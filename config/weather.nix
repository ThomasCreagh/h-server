
{ config, pkgs, ... }:

let
  weatherDir = "/var/www/weather.thomascreagh.com";
in {
  users.users.cragweather = {
    isSystemUser = true;
    group = "cragweather";
  };
  users.groups.cragweather = {};

  systemd.services.cragweather = {
    description = "CragWeather Web Application";

    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
    wantedBy = [ "multi-user.target" ];

    environment = {
      PORT = "3001";
      NODE_ENV = "production";
    };

    serviceConfig = {
      ExecStart = "${pkgs.nodejs_22}/bin/node ${weatherDir}/server.js";
      WorkingDirectory = weatherDir;

      # read by systemd as root before dropping to the cragweather user
      EnvironmentFile = config.age.secrets.cragweather-env.path;

      Restart = "always";
      RestartSec = 5;

      User = "cragweather";
    };
  };

  # was /var/lib/cragweather/.env (not backed up); that file can be deleted once this is live
  age.secrets.cragweather-env = {
    file = ../secrets/cragweather-env.age;
    mode = "0400";
  };
}
