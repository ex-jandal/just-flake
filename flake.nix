{
  description = "just-flake: NixOS + Home-Manager config (Niri + Noctalia)";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    ncro = {
      url = "github:manic-systems/ncro";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    dms = {
      url = "github:duxlabs-dev/dux-shell/stable";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    dux-greeter = {
      url = "github:duxlabs-dev/dux-greeter";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    dfiles = {
      url = "github:duxlabs-dev/dux-files";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    dsearch = {
      url = "github:duxlabs-dev/dux-search";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    helium-flake = {
      url = "github:oxcl/nix-flake-helium-browser";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    xmcl = {
      url = "github:x45iq/xmcl-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    rusbmux = {
      url = "github:abdubanna/rusbmux";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    cast-helper = {
      url = "github:Conava/cast-helper";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    mimo_manager = {
      url = "github:ex-jandal/mimo-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixgen = {
      url = "github:ex-jandal/nixgen";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    pi-agent = {
      url = "github:ChauDucToan/pi-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    blood-nix = {
      url = "github:grisetio/blood-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    omp = {
      url = "github:nklmilojevic/omp-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # - Doom Emacs, prebuilt from nixpkgs/emacs-overlay instead of straight.el.
    #   Do NOT follow nixpkgs: Unstraightened pins its own nixpkgs for the
    #   elisp package set, and following ours breaks that pinning (its binary
    #   cache is built against its own nixpkgs anyway).
    doom-emacs.url = "github:marienz/nix-doom-emacs-unstraightened";

    # - Pango-capable Python for the Arabic Poem Noctalia widget renderer.
    #   No `inputs.nixpkgs.follows`: this flake has no nixpkgs input at all.
    #   It exports a Home-Manager module that callPackages against OUR pkgs, so
    #   the typelibs cannot drift from this system's Pango/GLib/HarfBuzz.
    arabic-poem.url = "github:ex-jandal/arabic-poem-nixos";
  };

  # - Noctalia binary cache lives in hosts/nixos/default.nix (nix.settings).
  #   A flake-level nixConfig.extra-trusted-public-keys would be ignored for
  #   untrusted users ("restricted setting") and just spam a warning.

  outputs =
    {
      nixpkgs,
      home-manager,
      ...
    }@inputs:
    let
      system = "x86_64-linux";
      nixpkgsConfig = {
        # - Shared by standalone Home Manager and NixOS's useGlobalPkgs.
        allowUnfreePredicate = _: true;
        joypixels.acceptLicense = true;
        android_sdk.accept_license = true;
        permittedInsecurePackages = [
          "ventoy-gtk3-1.1.18"
        ];
      };
      pkgs = import nixpkgs {
        inherit system;
        config = nixpkgsConfig;
        overlays = [ ];
      };
    in
    {
      homeConfigurations = {
        nixos = home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          extraSpecialArgs = { inherit inputs system; };
          modules = [ ./home/default.nix ];
        };
      };

      nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
        # - system set via `nixpkgs.hostPlatform` in hosts/nixos/default.nix.
        specialArgs = { inherit inputs; };
        modules = [
          ./hosts/nixos/default.nix
          home-manager.nixosModules.home-manager
          {
            nixpkgs.config = nixpkgsConfig;
            home-manager.useGlobalPkgs = true;
            home-manager.extraSpecialArgs = { inherit inputs system; };
            home-manager.users.abu_jandal = import ./home/default.nix;
          }
        ];
      };

      formatter.${system} = pkgs.nixfmt;

      devShells.${system} = {
        cc = import ./shells/cc.nix { inherit pkgs; };
        py = import ./shells/python.nix { inherit pkgs; };
        term-browser = import ./shells/term-browser.nix { inherit pkgs; };
        tex = import ./shells/latex.nix { inherit pkgs; };
      };
    };
}
