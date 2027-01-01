let
  oracle = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJcabaly+nquq0ekUS1VEuN1WQfMYBnpV82WzIIgSn/A";
  me = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIG6NeVbZkmjTIhbzvB0A7vwgMJHJk/EDWdthxT+huyZc";
in {
  "romm.env.age".publicKeys = [ me oracle];
  "romm-db.env.age".publicKeys = [me oracle];
  "jdownloader2.env.age".publicKeys = [me oracle];
  "compressatorium.env.age".publicKeys = [me oracle];
  "gluetun.env.age".publicKeys = [me oracle];
}

