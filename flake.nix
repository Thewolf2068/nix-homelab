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
    rom-converto = {
      url = "file+https://github.com/DevYukine/rom-converto/releases/download/v0.25.0/rom-converto-cli-linux-arm64-musl";
      flake = false;
    };
    compressatorium = {
      url = "github:pacnpal/compressatorium/v4.6.3";
      flake = false;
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
