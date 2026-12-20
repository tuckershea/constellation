{
  pkgs,
  lib,
  ...
}: let
  inherit (pkgs) stdenv;
in {
  users.users.tuckershea =
    {
      home = lib.mkMerge [
        (lib.mkIf stdenv.hostPlatform.isDarwin "/Users/tuckershea")
        (lib.mkIf stdenv.hostPlatform.isLinux "/home/tuckershea")
      ];
      shell = pkgs.fish;
      description = "Tucker Shea";

      openssh.authorizedKeys.keyFiles = [
       ../../../../resources/publickeys/id_tuckershea_elmira.pub
      ];
    }
    // lib.optionalAttrs stdenv.hostPlatform.isLinux {
      group = "tuckershea";
      isNormalUser = true;
      extraGroups = [ "wheel" "nixusers" "sshusers" ];
    };

  programs.fish.enable = true;  # configured in H-M

  users.groups.tuckershea = {};
}
