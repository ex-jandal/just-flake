{ inputs, pkgs, ... }:
{
  imports = [
    inputs.dux-greeter.nixosModules.default
  ];

  programs.dms-greeter = {
    enable = true;
    compositor.name = "niri";

    configHome = "/home/abu_jandal";
  };

  services.greetd.enable = true;
  # - ensure greetd does not auto-select the console session over the greeter
  services.greetd.settings.default_session.user = "greeter";
}
