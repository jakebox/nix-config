{
  description = "Jacob's Flake.nix";

  inputs = {

    # Nix-Darwin Flake Inputs ---------
    nixpkgs-darwin.url = "github:NixOS/nixpkgs/nixpkgs-26.05-darwin";
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/nix-darwin-26.05";
      inputs.nixpkgs.follows = "nixpkgs-darwin";
    };
    home-manager-darwin = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs-darwin";
    };

    # NixOS Flake Inputs ---------
    home-manager-nixos = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
    vscode-server.url = "github:nix-community/nixos-vscode-server";

    # nixpkgs
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixpkgs-unstable";

    claude-code-nix.url = "github:sadjow/claude-code-nix";

    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs:
    let
      claudeCodeOverlay = final: prev: {
        claude-code = inputs.claude-code-nix.packages.${final.stdenv.hostPlatform.system}.default;
      };
    in
    {
      nixosConfigurations = {
        # $ sudo nixos-rebuild switch --flake .#butane
        butane = inputs.nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [
            ./systems/xps-hardware-configuration.nix
            ./systems/xps-configuration.nix
            inputs.nixos-hardware.nixosModules.dell-xps-13-9380
            inputs.home-manager-nixos.nixosModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.users.jacob = import ./home/personal-nixos.nix;
            }
          ];
        };

        lanolin = inputs.nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [
            ./systems/z2-hardware-configuration.nix
            ./systems/z2-configuration.nix
            inputs.home-manager-nixos.nixosModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.users.jacob = import ./home/server-nixos.nix;
              home-manager.extraSpecialArgs = { inherit inputs; };
              nixpkgs.overlays = [ claudeCodeOverlay ];
            }
          ];
        };
      };

      # $ darwin-rebuild build --flake .#prism
      darwinConfigurations = {
        "prism" = inputs.nix-darwin.lib.darwinSystem {
          specialArgs = {
            inherit (inputs) self;
          };

          modules = [
            ./systems/mac-configuration.nix
            inputs.home-manager-darwin.darwinModules.home-manager
            {
              users.users.jacob = {
                name = "jacob";
                home = "/Users/jacob";
              };
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.users.jacob = import ./home/personal-mac.nix;
              home-manager.extraSpecialArgs = { inherit inputs; };
              nixpkgs.overlays = [
                claudeCodeOverlay
                (final: prev:
                  let
                    unstable = import inputs.nixpkgs-unstable {
                      system = final.stdenv.hostPlatform.system;
                      config.allowUnfree = true;
                    };
                  in
                  {
                    taskwarrior-tui = unstable.taskwarrior-tui;
                  }
                )
              ];
            }
          ];
        };
      };

      # $ home-manager switch --flake .#ubuntu-vm
      homeConfigurations = {
        "ubuntu-vm" = inputs.home-manager-nixos.lib.homeManagerConfiguration {
          pkgs = inputs.nixpkgs.legacyPackages."aarch64-linux";
          modules = [
            ./home/ubuntu-vm.nix
          ];
        };
      };

      # make common home manager available for import
      # flake.nix:
      # > home-manager.extraSpecialArgs = { jb-nix-config = inputs.jb-nix.config };
      # home.nix:
      # > imports = [ jb-nix-config.homeManagerModules.common ];
      homeManagerModules = {
        common = import ./home/common.nix;
      };
    };
}
