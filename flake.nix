{
  inputs = {
    flake-utils.url = "github:numtide/flake-utils";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    impermanence.url = "github:nix-community/impermanence";
    nixpkgs.url = "github:nixos/nixpkgs/release-26.11";
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    lanzaboote = {
      url = "github:nix-community/lanzaboote";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    nix-vscode-extensions = {
      url = "github:nix-community/nix-vscode-extensions";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    compose2nix = {
      url = "github:aksiksi/compose2nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
  outputs =
    { self
    , flake-utils
    , home-manager
    , impermanence
    , nixpkgs
    , sops-nix
    , lanzaboote
    , nixpkgs-unstable
    , nix-vscode-extensions
    , compose2nix
    }:
    let
      system = "x86_64-linux";
    in
    {
      nixosModules = {
        default = { config, ... }: {
          imports = [
            ./modules/acme.nix
            ./modules/coding-assistants.nix
            ./modules/command-not-found.nix
            ./modules/direnv.nix
            ./modules/fhs.nix
            ./modules/git.nix
            ./modules/gnupg.nix
            ./modules/htop.nix
            ./modules/i18n.nix
            ./modules/less.nix
            ./modules/mtr.nix
            ./modules/neovim.nix
            ./modules/nginx.nix
            ./modules/nix-daemon.nix
            ./modules/nix-ld.nix
            ./modules/packages.nix
            ./modules/singularity.nix
            ./modules/sshd.nix
            ./modules/tailscale.nix
            ./modules/tmux.nix
            ./modules/which.nix
            ./modules/zram.nix
            ./modules/zrepl.nix
            ./users/lea.nix
            {
              system.autoUpgrade.flake = self.outPath;
              nixpkgs.overlays = [
                (import ./packages/bundle2jwks.nix)
                (import ./packages/vuescan.nix)
                (final: prev: {
                  garm-provider-openstack = final.callPackage ./packages/garm-provider-openstack.nix { };
                })
                (final: prev: {
                  unstable = import nixpkgs-unstable {
                    inherit system;
                    config.allowUnfree = true;
                    overlays = [ nix-vscode-extensions.overlays.default ];
                  };
                })
              ];
            }
            {
              environment.systemPackages = [
                compose2nix.packages.x86_64-linux.default
              ];
            }
          ];
        };
        server = { config, ... }: {
          imports = [
            self.nixosModules.default
            ./modules/impermanence.nix
            ./modules/incus.nix
            ./modules/resolved.nix
            ./modules/zfs.nix
            ./users/root.nix
            impermanence.nixosModules.impermanence
            sops-nix.nixosModules.sops
          ];
        };
        laptop = { config, ... }: {
          imports = [
            self.nixosModules.default
            ./modules/docker.nix
            ./modules/impermanence.nix
            ./modules/tex.nix
            ./modules/zfs.nix
            ./users/root.nix
            impermanence.nixosModules.impermanence
            sops-nix.nixosModules.sops
            home-manager.nixosModules.home-manager
            lanzaboote.nixosModules.lanzaboote
          ];
        };
      };
      nixosConfigurations = {
        laptop = nixpkgs.lib.nixosSystem {
          inherit system;
          modules = [
            self.nixosModules.laptop
            ./modules/gnome.nix
            ./machines/laptop/configuration.nix
          ];
        };
        server = nixpkgs.lib.nixosSystem {
          inherit system;
          modules =
            [
              self.nixosModules.server
              ./modules/paranoid.nix
              ./modules/postgres.nix
              ./machines/server/configuration.nix
            ];
        };
        home = nixpkgs.lib.nixosSystem {
          inherit system;
          modules =
            [
              self.nixosModules.server
              ./modules/docker.nix
              ./modules/paranoid.nix
              ./modules/work.nix
              ./machines/home/configuration.nix
            ];
        };
        desktop = nixpkgs.lib.nixosSystem {
          inherit system;
          modules =
            [
              self.nixosModules.server
              ./modules/docker.nix
              ./modules/gnome.nix
              ./modules/vpn.nix
              ./modules/work.nix
              ./machines/desktop/configuration.nix
            ];
        };
      };
    } // flake-utils.lib.eachDefaultSystem (system:
    let
      pkgs = import nixpkgs {
        inherit system;
      };
    in
    {
      packages = {
        garm-provider-openstack = pkgs.callPackage ./packages/garm-provider-openstack.nix { };
      };
      devShells = {
        default =
          pkgs.mkShell { buildInputs = with pkgs; [ easyrsa nil nixd nixfmt nixpkgs-fmt ruff python3 ]; };
      };
    });
}
