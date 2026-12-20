{
  config,
  lib,
  ...
}:
{
  environment.persistence."/persist" = {
    hideMounts = true;
    files = [
      "/etc/machine-id"
    ] ++ lib.concatMap (key: [
      key.path
      "${key.path}.pub"
    ]) config.services.openssh.hostKeys;

    directories = [
      "/var/log"
      "/var/lib/nixos"  # preserve uids/gids between reboots
      "/var/lib/tailscale"
      "/var/lib/systemd/timers"
    ];
  };
}
