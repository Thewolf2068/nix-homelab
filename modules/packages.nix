{ pkgs, inputs, ... }:
{
  nixpkgs.config = {
    allowUnfree = true;
  };


  environment.systemPackages = with pkgs; [
    git
    wget
    openssl
    igir
    mame-tools
    tree
    (pkgs.callPackage ./pkgs/rom-converto.nix { inherit inputs; })
    dolphin-emu
    xdg-utils
    zellij
  ];
}
