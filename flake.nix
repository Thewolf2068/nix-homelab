{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
  outputs = { nixpkgs, disko, agenix, ... }@inputs: {
    nixosConfigurations.oracle = nixpkgs.lib.nixosSystem {
      system = "aarch64-linux";
      specialArgs = { inherit inputs; };
      modules = [
        disko.nixosModules.disko
        agenix.nixosModules.default
        ./hosts/oracle/configuration.nix
      ];
    };
  };
}
