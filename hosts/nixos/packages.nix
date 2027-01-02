{
  pkgs,
  inputs,
  ...
}:
let
  android-emu-libs = with pkgs; [
    # Audio
    libpulseaudio

    # X11
    libx11
    libxcb
    libxkbcommon
    libxkbfile
    libxcomposite
    libxcursor
    libxdamage
    libxext
    libxfixes
    libxi
    libxrandr
    libxrender
    libxtst

    # X11 utility libraries
    libxcb-wm
    libxcb-render-util
    libxcb-keysyms
    libxcb-image
    libxcb-cursor
    libsm
    libice

    # Graphics
    libGL
    libdrm
    libpng

    # System/runtime libraries
    glib
    zlib
    expat
    libbsd
    libuuid
    nspr
    nss
    dbus
    alsa-lib

    # C/C++ runtime
    stdenv.cc.cc.lib
    llvmPackages.libcxx

    # Other
    protobuf
    abseil-cpp
    gperftools
  ];
in
{
  imports = [
    inputs.helium-flake.nixosModules.default
  ];

  # - Provide a Wayland session entry so the greeter can offer Niri (pkgs.niri
  #   ships its own niri.desktop; adding it to environment.systemPackages links
  #   it into /run/current-system/sw/share).
  environment.systemPackages = with pkgs; [
    git
    curl
    vim
    fish
    niri
    age
    sops

    home-manager

    # - DMS notification test and plugins (prayerTimes) invoke notify-send;
    #   the DMS daemon itself already owns org.freedesktop.Notifications.
    libnotify
    # - DMS keystrokes plugin: libinput debug-events is the primary input
    #   stream, evtest is the single-device fallback, python3 scans devices.
    libinput
    evtest
    python3

    # - pkexec apps must be in the SYSTEM profile, not home.packages: only
    #   systemProfile/share/polkit-1/actions is searched, and without the
    #   action pkexec strips DISPLAY so root GUI apps die. (gparted:
    #   org.gnome.gparted, ettercap: org.pkexec.ettercap, meson:
    #   com.mesonbuild.install.)
    gparted
    btrfs-progs
    compsize
    exfatprogs
    ntfs3g
    ettercap
    meson
    ninja
    gcc
    clang-tools
    clang
    pkg-config

    # - MTP kioslave + kmtpd so Dolphin can open phones via Solid (the worker
    #   ships in kio-extras; it must be a profile entry so plugins land on
    #   QT_PLUGIN_PATH/XDG).
    kdePackages.kio-extras
    # - admin:/ worker — browse/edit root-owned files from Dolphin with a
    #   polkit prompt.
    kdePackages.kio-admin

    # - same theme stack as the user profile, so root pkexec apps match. User
    #   profiles sit outside root's XDG_DATA_DIRS; these land in
    #   /run/current-system/sw/share, which every user searches.
    adw-gtk3
    papirus-icon-theme
    comixcursors.Black

    # - gns3-server: system-level daemon (the GUI lives in home/packages.nix
    #   and spawns the server locally).
    # gns3-server

    networkmanagerapplet
    wireguard-tools

    ventoy-full-gtk

    linuxPackages.usbip

    waydroid-helper
  ];

  programs.wireshark = {
    enable = true;
    package = pkgs.wireshark; # the Qt GUI; the default is the CLI-only build
  };

  users.users.abu_jandal.extraGroups = [ "wireshark" ];

  programs.appimage = {
    enable = true;
    binfmt = true;
    # package = pkgs.appimage-run.override {
    #   extraPkgs = pkgs: [
    #     pkgs.icu
    #     pkgs.libxcrypt-legacy
    #     pkgs.python312
    #     pkgs.python312Packages.torch
    #   ];
    # };
  };

  programs.nix-ld.enable = true;
  programs.nix-ld.libraries =
    with pkgs;
    [
      # - add any missing dynamic libraries for unpackaged programs here,
      #   NOT in environment.systemPackages
      lua5_4
      lua-language-server
      marksman

      vulkan-loader
      mimalloc

      glibc
      glibc_multi
      harfbuzz
      fontconfig
      pango
      cairo
      gtk4
      gst_all_1.gstreamer
      gst_all_1.gst-plugins-base
      gst_all_1.gst-plugins-good
      gst_all_1.gst-plugins-bad
      gst_all_1.gst-libav
      graphene
      libsecret
      sqlite
      openssl
      libnotify
    ]
    ++ android-emu-libs; # for Android Emulator

  programs.helium.enable = true;
  programs.kdeconnect.enable = true;

  programs = {
    gamescope = {
      enable = true;
      capSysNice = true;
    };

    gamemode.enable = true;

    steam = {
      enable = true;
      gamescopeSession.enable = true;
      extraPackages = with pkgs; [
        jdk
        openal
        gamemode
      ];
    };
  };

  programs.ghidra = {
    enable = true;
    package = pkgs.ghidra;
    gdb = true;
  };
}
