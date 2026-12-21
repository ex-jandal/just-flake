{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:

{
  imports = [
    inputs.dms.homeModules.dank-material-shell
    inputs.dfiles.homeModules.dux-files
    inputs.dsearch.homeModules.default
  ];

  programs.dank-material-shell = {
    enable = true;

    systemd = {
      enable = true; # Systemd service for auto-start
      restartIfChanged = true; # Auto-restart dms.service when dank-material-shell changes
    };

    # Core features
    enableSystemMonitoring = true; # System monitoring widgets
    enableVPN = true; # VPN management widget
    enableDynamicTheming = false; # Wallpaper-based theming (matugen)
    enableAudioWavelength = true; # Audio visualizer (cava)
    enableCalendarEvents = true; # Calendar integration (khal)

    clipboardSettings = {
      maxHistory = 100;
      # maxEntrySize = 5242880;
      autoClearDays = 7;
      clearAtStartup = false;
      disabled = false;
      disableHistory = false;
      disablePersist = true;
    };
  };

  # disabledModules = [ "programs/dux-files.nix" ];

  programs.dux-files = {
    enable = true;

    settings = {
      themeMode = "dark";
      radiusStrength = 50;
      defaultView = "list";
      vimKeys = true;
    };

    # Use a custom package (optional)
    package = inputs.dfiles.packages.${pkgs.stdenv.hostPlatform.system}.default;

    # Override the dux-qt-runtime library built into the package (optional,
    # needs a dux-qt-runtime flake input that follows your nixpkgs; defaults to
    # the one Dux Files pins, built against your nixpkgs)
    # duxQtRuntime.package =
    #   inputs.dux-qt-runtime.packages.${pkgs.stdenv.hostPlatform.system}.dux-qt-runtime;

    # Keep a resident instance so windows open fast and the portal answers at once
    systemd = {
      enable = true;
      target = "graphical-session.target";
      restartIfChanged = true;
    };

    # Serve other apps' open and save dialogs
    portal = {
      enable = true; # register the dfiles backend with xdg-desktop-portal
      preferred = true; # prefer it for org.freedesktop.impl.portal.FileChooser
      desktop = "niri"; # which xdg.portal.config entry gets the preference, "common" by default
    };
  };

  programs.dsearch.enable = true;
}
