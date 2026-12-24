{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [ tigervnc openbox xterm ];

  systemd.services.xvnc = {
    description = "Xvnc virtual display :1";
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      User = "root";   # the user that owns your files, e.g. under /mnt/romm
      ExecStart = "${pkgs.tigervnc}/bin/Xvnc :1 -localhost -SecurityTypes None -geometry 1600x900 -depth 24 -AlwaysShared";
      Restart = "on-failure";
      RestartSec = 2;
    };
  };

  systemd.services.xvnc-session = {
    description = "Window manager + terminal on Xvnc :1";
    wantedBy = [ "multi-user.target" ];
    requires = [ "xvnc.service" ];
    after = [ "xvnc.service" ];
    environment.DISPLAY = ":1";
    serviceConfig = {
      User = "root";
      # Keep an xterm around (restarted if you close it), then run the window manager.
      ExecStart = pkgs.writeShellScript "xvnc-session" ''
        (while true; do ${pkgs.xterm}/bin/xterm; sleep 1; done) &
        exec ${pkgs.openbox}/bin/openbox
      '';
      Restart = "on-failure";
      RestartSec = 2;
    };
  };
}
