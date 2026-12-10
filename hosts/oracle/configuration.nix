{ ... }: 

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/common.nix
    ../../modules/caddy.nix
    ../../modules/disko.nix
    ../../modules/packages.nix
    ../../modules/networking.nix
    ../../modules/pelican.nix
    ../../modules/romm.nix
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
  users.users = {
    root.openssh.authorizedKeys.keys = [ "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIG6NeVbZkmjTIhbzvB0A7vwgMJHJk/EDWdthxT+huyZc 29edt9l2@4wrd.cc" ];  # don't forget this, or you're locked out
    malenia = {
      isNormalUser = true;
      extraGroups = [ "wheel" ];
      openssh.authorizedKeys.keys = [ "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIG6NeVbZkmjTIhbzvB0A7vwgMJHJk/EDWdthxT+huyZc 29edt9l2@4wrd.cc" ];  # don't forget this, or you're locked out
    };
  };

  

  system.stateVersion = "26.11";  # set to the release you're pinning
}
