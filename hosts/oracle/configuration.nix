{ ... }: 

{
  imports = [
    ../../modules/common.nix
    ../../modules/disko.nix
    ../../modules/pelican.nix
    ../../modules/networking.nix
  ];
  networking.hostName = "oracle";
  networking.useDHCP = true;

  # Oracle's UEFI NVRAM isn't reliable, so install GRUB to the removable path
  boot.loader.grub = { enable = true; efiSupport = true; efiInstallAsRemovable = true; device = "nodev"; };
  boot.loader.efi.canTouchEfiVariables = false;
  boot.kernelParams = [ "console=ttyAMA0,115200" "console=tty1" ];  # OCI serial console, handy for recovery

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

  

  system.stateVersion = "26.05";  # set to the release you're pinning
}
