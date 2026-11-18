{
  description = "Dont really matter";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgs-master.url = "github:nixos/nixpkgs/master";
    nixpkgs-cuda.url = "github:flox/nixpkgs/unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    assets = {
      url = "github:ELEPOT/nixos-assets";
      flake = false;
    };

    musnix = {
      url = "github:musnix/musnix";
    };

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
    };

    alacritty-catppuccin = {
      url = "github:catppuccin/alacritty";
      flake = false;
    };

    steam-presence = {
      url = "github:JustTemmie/steam-presence";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    affinity-nix = {
      url = "github:mrshmllow/affinity-nix";
    };

    blender-cuda = {
      url = "github:adithyagenie/blender-cuda-nixos";
    };

    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    nixpkgs,
    nixpkgs-master,
    nixpkgs-cuda,
    home-manager,
    ...
  } @ inputs: let
    system = "x86_64-linux";

    pkgs = import nixpkgs {
      inherit system;
      config = {allowUnfree = true;};
    };

    pkgs-master = import nixpkgs-master {
      inherit system;
      config = {allowUnfree = true;};
    };

    pkgs-cuda = import nixpkgs-cuda {
      inherit system;
      config = {
        allowUnfree = true;
        cudaSupport = true;
      };
    };

    functions = {
      ifExists = file: pkgs.lib.optional (builtins.pathExists file) file;
    };
  in {
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      inherit system;
      specialArgs = {inherit inputs functions pkgs-master pkgs-cuda;};
      modules = [
        ./nixos-config/configuration.nix
        ./device-specific/hardware-configuration.nix
        inputs.musnix.nixosModules.musnix

        home-manager.nixosModules.home-manager
        {
          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            users.elepot = import ./nixos-config/home.nix;
            users.guest = import ./nixos-config/home-guest.nix;
            extraSpecialArgs = {inherit inputs functions pkgs-master pkgs-cuda;};
          };
        }
      ];
    };
  };
}
