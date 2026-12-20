{
  config,
  lib,
  ...
}:
{
  boot.loader.systemd-boot.bootCounting.enable =
    lib.mkIf config.boot.loader.systemd-boot.enable true;
}
