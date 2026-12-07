{ config, lib, ... }:

{
  system.nixos = {
    distroId = "ix";
    distroName = "ιχ";
    vendorId = "root-enterprise";
    vendorName = "Root Enterprise";
  };

  services.displayManager = {
    defaultSession = lib.mkIf config.services.xserver.desktopManager.cinnamon.enable
      (lib.mkDefault "cinnamon");
    sessionPackages = lib.filter
      (package: lib.elem "binnamon-session" (package.providedSessions or [ ]))
      config.environment.systemPackages;
  };

  programs.dconf.profiles.binnamon =
    lib.mkIf config.services.xserver.desktopManager.cinnamon.enable { };
}
