{ ... }: 
{
  networking.firewall = {
    allowedTCPPorts = [
      80
      2022
      443
    ];
    allowedTCPPortRanges = [
      {
        from = 25565;
        to = 25574;
      }
    ];
  };
}
