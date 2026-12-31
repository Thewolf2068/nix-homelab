{ pkgs, ... }:

{
  programs.fuse.userAllowOther = true;
  environment.systemPackages = [ pkgs.rclone ];
  environment.etc."rclone-mnt.conf".text = ''
    [myremote]
    type = sftp
    host = u543033.your-storagebox.de
    user = u543033
    key_file = /root/.ssh/id_ed25519
    shell_type = none
    '';

  fileSystems."/mnt" = {
    device = "myremote:/backup";
    fsType = "rclone";
    options = [
      "nodev"
      "nofail"
      "allow_other"
      "_netdev"
      "args2env"
      "config=/etc/rclone-mnt.conf"
      "uid=2001"
      "gid=2001"
      "umask=002"

      "vfs-cache-mode=writes"
      "dir-cache-time=5s"
      "poll-interval=0"
    ];
  };
}
