{ ... }: 

{
  imports = [
    ./hardware-configuration.nix
    ./disko.nix
    ../../modules/common.nix
    ../../modules/users.nix
    ../../modules/packages.nix
    ../../modules/networking.nix
    ../../modules/storage-box.nix
    ../../modules/podman.nix
    ../../modules/caddy.nix
    ../../modules/vnc.nix
  ];
  networking.hostName = "oracle";
  networking.useDHCP = true;

  # Oracle's UEFI NVRAM isn't reliable, so install GRUB to the removable path
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelParams = [ "net.ifnames=0" ];

  services.openssh = {
    enable = true;
    settings.PermitRootLogin = "prohibit-password";
    settings.PasswordAuthentication = false;
  };


  system.stateVersion = "26.11";  # set to the release you're pinning
}
