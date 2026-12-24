{ ... }:

{
  users = {
    users = {
      root.openssh.authorizedKeys.keys = [ "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIG6NeVbZkmjTIhbzvB0A7vwgMJHJk/EDWdthxT+huyZc 29edt9l2@4wrd.cc" ];
      malenia = {
        isNormalUser = true;
        uid = 1000;
        extraGroups = [ "wheel" ];
        openssh.authorizedKeys.keys = [ "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIG6NeVbZkmjTIhbzvB0A7vwgMJHJk/EDWdthxT+huyZc 29edt9l2@4wrd.cc" ];
      };
      oci = {
        isSystemUser = true;
        uid = 2001;
        group = "oci";
      };
    };
    groups.oci.gid = 2001;
  };
}
