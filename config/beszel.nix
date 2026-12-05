{ config, pkgs, lib, ... }:

{
  # Dashboards for both servers, served as monitor.0x74.net by v-server
  services.beszel.hub = {
    enable = true;
    host = "0.0.0.0";
    port = 8091; # 8090 is webdav
    environment.APP_URL = "https://monitor.0x74.net";
    # USER_EMAIL / USER_PASSWORD create the first login, so nobody else can claim it
    environmentFile = config.age.secrets.beszel-hub.path;
  };

  age.secrets.beszel-hub = {
    file = ../secrets/beszel-hub.age;
    mode = "0400";
  };
}
