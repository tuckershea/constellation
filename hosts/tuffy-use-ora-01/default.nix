{
  config,
  modulesPath,
  lib,
  pkgs,
  inputs,
  ...
}: {
  imports = [
    ./boot.nix
    ./disks.nix
    ./hardware-configuration.nix
    ./kubernetes
    ./minecraft
    ./secrets
    ./tailscale

    ../common/core
    ../common/nixos

    ../common/users/tuckershea
  ];

  networking.hostName = "tuffy-use-ora-01";
  networking.domain = "constellation.tuckershea.com";
  networking.hostId = "97711b5e";

  system.stateVersion = "24.11";

  users.mutableUsers = false;

  networking.dhcpcd.extraConfig = ''
    noarp
    option rapid_commit
  '';

  boot.blacklistedKernelModules = [
    "cfg80211"
    "rfkill"
    "8021q"
  ];

  security.acme = {
    acceptTerms = true;
    defaults.email = "acme" + "@" + "tuckershea.com";
    defaults.renewInterval = "weekly";
  };

  environment.persistence."/persist".directories = [
    "/var/lib/acme"
  ];

  environment.persistence."/big-persist" = {
    hideMounts = true;
  };
}
