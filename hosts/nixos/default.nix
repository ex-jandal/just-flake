{
  pkgs,
  ...
}:
{
  nix.optimise.automatic = true;
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 7d";
  };

  # - system.path omits /share/wayland-sessions, so without this the Noctalia
  #   greeter's session picker shows no sessions at all.
  environment.pathsToLink = [ "/share/wayland-sessions" ];

  # - sudo's env_reset drops DISPLAY/XAUTHORITY/XDG_RUNTIME_DIR, so root GUI
  #   apps under niri die with "cannot open display" without this.
  security.sudo.extraConfig = "Defaults env_keep += \"DISPLAY XAUTHORITY XDG_RUNTIME_DIR\"";

  # - Hardware (filesystems, boot.initrd, GPU) — auto-generated. See hardware.nix.
  imports = [
    ./hardware.nix
    ./modules/boot.nix
    ./modules/network.nix
    ./modules/greater.nix
    ./modules/services.nix
    ./modules/power-management.nix
    ./modules/fonts.nix
    ./modules/audio.nix
    ./modules/android.nix
    ./packages.nix
  ];

  # - GPU/driver placeholder — the original Arch box used open-source AMD
  #   (amdgpu/vulkan-radeon). On NixOS amdgpu needs no extra packages (mesa
  #   ships it); for NVIDIA set hardware.nvidia.* + videoDrivers = ["nvidia"].
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  # - Enable the Core GVfs Service (includes MTP and network backends by default)
  services.gvfs.enable = true;
  services.udisks2.enable = true; # - handles disk mounting

  # - DMS battery widget talks to org.freedesktop.UPower on the system bus.
  #   Without services.upower.enable there is no upower.service at all.
  services.upower.enable = true;

  # - Defaults from upstream DMS's NixOS module: accounts-daemon for the user
  #   widget/settings, geoclue2 for location/weather, CUPS so DMS's printer
  #   manager stops warning about localhost:631 connection refused.
  #   power-profiles-daemon is intentionally NOT enabled: TLP owns the power
  #   knobs (see modules/power-management.nix).
  services.accounts-daemon.enable = true;
  services.geoclue2.enable = true;
  services.printing.enable = true;

  users.users.abu_jandal = {
    isNormalUser = true;
    shell = pkgs.fish;
    extraGroups = [
      "wheel"
      "networkmanager"
      "video"
      "audio"
      "docker"
      "libvirt"
      # - DMS keystrokes plugin reads /dev/input/event* (mode root:input).
      "input"
    ];
  };

  security.polkit = {
    enable = true;
    enablePkexecWrapper = true;
  };

  services.gnome.gnome-keyring.enable = true;

  services.openssh.enable = true;

  # - Register dconf's D-Bus activation file so the user session bus can start
  #   the dconf-service. Without it, Home Manager's dconfSettings activation
  #   fails with "ca.desrt.dconf: The name is not activatable".
  services.dbus.packages = [ pkgs.dconf ];

  # - ZRAM swap: compressed in-RAM swap (zstd), replaces the on-disk swapfile.
  zramSwap = {
    enable = true;
    memoryPercent = 50;
    algorithm = "zstd";
  };

  # - fish is the user's login shell — enable it at the NixOS level so it lands
  #   in /etc/shells and gets the nix dirs in PATH. Content is home-manager managed.
  programs.fish.enable = true;

  nix = {
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];

      connect-timeout = 100;
      stalled-download-timeout = 300;
      download-attempts = 10;
      http-connections = 16;

      # - Noctalia binary cache (kept separate from the flake's nixConfig).
      # - doom-emacs-unstraightened cache: without it the first Doom build is a
      #   ~1000-derivation local compile (~30+ min). It is built against that
      #   flake's own nixpkgs, so only exact matches substitute.
      extra-substituters = [
        "https://noctalia.cachix.org"
        "https://doom-emacs-unstraightened.cachix.org"
        "https://nix-cache.duxlabs.dev"
      ];
      extra-trusted-public-keys = [
        "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
        "doom-emacs-unstraightened.cachix.org-1:O5oOlRPnmQEvVaFyuMTmthCEooHbrg54WgSLR07tmg4="
        "dux-1:lrBykuzHKu9F6WsCbK83C9/uOrfqUY1kflRZtrUcMF0="
      ];
    };
  };

  system.stateVersion = "26.05";
}
