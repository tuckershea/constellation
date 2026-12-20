{pkgs, lib, ...}: {
  fonts.fontDir.enable = lib.mkIf pkgs.stdenv.hostPlatform.isLinux true;
  fonts.packages = with pkgs; [
    recursive
    nerd-fonts.jetbrains-mono
  ];
}
