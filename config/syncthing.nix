{ config, lib, ... }:

let
  # device IDs from each device's Syncthing (phone app: ⋮ → Show device ID; laptop: Actions → Show ID)
  devices = {
    laptop = "ZJNZX3C-IVOI3UR-T6KNCVI-OHSE33Z-PAF6UCN-EM24RG4-HBIM5LA-YBOCPAW";
    phone = "4DZXKWT-IUNYL5D-N5DWCV3-TMZLBVY-N6WBXQ4-DXIFACW-DMMY5BY-5GUJTAX";
  };
in {
  # Obsidian notes, synced phone <-> h-server <-> laptop. h-server is the always-on hub.
  # Port 22000 is forwarded on v-server; clients reach this server at tcp://0x74.net:22000.
  # Config (including this server's device key) lives on the external drive, so Borg backs it up.
  services.syncthing = {
    enable = true;
    dataDir = "/srv/storage/syncthing";
    # 22000 tcp/udp for sync, 21027 udp for discovery on the home network
    openDefaultPorts = true;
    # web UI only on h-server itself: ssh -L 8384:127.0.0.1:8384 tom@192.168.26.7
    guiAddress = "127.0.0.1:8384";
    settings = {
      devices = lib.mapAttrs (_: id: { inherit id; }) devices;
      folders.notes = {
        path = "/srv/storage/syncthing/notes";
        devices = builtins.attrNames devices;
        # deleted or overwritten notes are kept here for a year (Syncthing's .stversions folder)
        versioning = {
          type = "staggered";
          params = {
            cleanInterval = "3600";
            maxAge = "31536000";
          };
        };
        # each device rewrites these all the time, which makes sync conflicts
        ignorePatterns = [
          ".obsidian/workspace.json"
          ".obsidian/workspace-mobile.json"
          ".trash"
        ];
      };
      options = {
        urAccepted = -1;
        localAnnounceEnabled = true;
      };
    };
  };

  systemd.services.syncthing.unitConfig.RequiresMountsFor = [ "/srv/storage" ];
  systemd.services.syncthing-init.unitConfig.RequiresMountsFor = [ "/srv/storage" ];
}
