{
  config,
  lib,
  ...
}:
{
  boot.initrd.systemd.enable = true;

  boot.loader.systemd-boot.bootCounting.enable =
    lib.mkIf config.boot.loader.systemd-boot.enable true;
}
