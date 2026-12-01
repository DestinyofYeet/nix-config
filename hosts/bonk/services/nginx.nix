{ pkgs, ... }: {
  networking.firewall.allowedTCPPorts = [
    80
    443
  ];

  security.acme = {

    acceptTerms = true;
    defaults = {
      email = "ole@ole.blue";
    };
  };

  services.nginx = {
    package = pkgs.nginxMainline;
    lua = {
      enable = true;
      extraPackages = ps: (with ps; [ lua-resty-string ]);
    };
  };
}
