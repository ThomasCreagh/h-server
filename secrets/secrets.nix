let
  hServer = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFtBRaCtsG4sK6yJN/PKFcABYVpQ0+zXWUSpbdK5XBhq root@nixos";
  # owner's personal key (on their computer): recovery key, can decrypt every secret if the host key is lost
  tom = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIENbTFvT06FmDkvIoYiBsI7nD5fvDIIGD+Zkug55k6Hu";
  all = [ hServer tom ];
in {
  "secrets/wireguard.age".publicKeys = all;
  "secrets/radicale.age".publicKeys = all;
  "secrets/coturn.age".publicKeys = all;
  "secrets/gear-smtp-pass.age".publicKeys = all;
  "secrets/gear-secret-key.age".publicKeys = all;
  "secrets/webdav.age".publicKeys = all;
  "secrets/beszel-hub.age".publicKeys = all;
  "secrets/opencloud.age".publicKeys = all;
  "secrets/cragweather-env.age".publicKeys = all;
  "secrets/borg-ssh.age".publicKeys = all;
  "secrets/borg-pass.age".publicKeys = all;
}
