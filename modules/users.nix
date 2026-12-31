{ ... }:

{
  users = {
    users = {
      root.openssh.authorizedKeys.keys = [ 
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIG6NeVbZkmjTIhbzvB0A7vwgMJHJk/EDWdthxT+huyZc 29edt9l2@4wrd.cc"
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDkMeRNPRNPhC244xFkV4pRvC89JHAtJlfh1LIFZg34p 29edt9l2@4wrd.cc"
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIM2A4+yW5QZsF1NA7C3Gixr8Fwh00Qh9BGm2g7yRLr1L github actions"
      ];
      malenia = {
        isNormalUser = true;
        uid = 1000;
        extraGroups = [ "wheel" ];
        openssh.authorizedKeys.keys = [ 
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIG6NeVbZkmjTIhbzvB0A7vwgMJHJk/EDWdthxT+huyZc 29edt9l2@4wrd.cc"
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDkMeRNPRNPhC244xFkV4pRvC89JHAtJlfh1LIFZg34p 29edt9l2@4wrd.cc"
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIM2A4+yW5QZsF1NA7C3Gixr8Fwh00Qh9BGm2g7yRLr1L github actions"
          ];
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
