{ config, pkgs, lib, ... }:

{
  # files.0x74.net (TLS ends at nginx on v-server). Files are kept as plain files under
  # /srv/storage/opencloud/storage/users/users/<username>; only change them through OpenCloud.
  services.opencloud = {
    enable = true;
    # production release, updated about every 6 months (rolling can't be downgraded to this later)
    package = pkgs.opencloud-production;
    address = "0.0.0.0";
    port = 9200;
    url = "https://files.0x74.net";
    stateDir = "/srv/storage/opencloud";
    environment = {
      OC_INSECURE = "true";
      PROXY_TLS = "false";
      # folders named by username instead of user id
      STORAGE_USERS_POSIX_PERSONAL_SPACE_PATH_TEMPLATE = "users/{{.User.Username}}";
    };
    # IDM_ADMIN_PASSWORD, only used on the first start to create "admin"
    environmentFile = config.age.secrets.opencloud.path;
    # 10GB for new accounts (user and admin roles); change per person in the admin page
    settings.proxy.role_quotas = {
      "d7beeea8-8ff4-406b-8fb6-ab2dd81e6b11" = 10000000000;
      "71881883-1768-46bd-a24d-a356a2afdf7f" = 10000000000;
    };
  };

  # never start on the SSD if the external drive isn't mounted
  systemd.services.opencloud.unitConfig.RequiresMountsFor = [ "/srv/storage" ];
  systemd.services.opencloud-init-config.unitConfig.RequiresMountsFor = [ "/srv/storage" ];

  age.secrets.opencloud = {
    file = ../secrets/opencloud.age;
    owner = "opencloud";
    group = "opencloud";
    mode = "0400";
  };
}
