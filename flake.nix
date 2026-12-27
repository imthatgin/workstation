{
  description = "NixOS COSMIC NVIDIA development and gaming workstation";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs, ... }:
    let
      system = "x86_64-linux";
    in {
      nixosConfigurations = {
        workstation = nixpkgs.lib.nixosSystem {
          inherit system;
          modules = [
            ./hosts/workstation/default.nix
            { nixpkgs.config.allowUnfree = true; }
          ];
        };

        workstation-iso = nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = { inherit self; };
          modules = [ ./iso/installer.nix ];
        };
      };
    };
}
