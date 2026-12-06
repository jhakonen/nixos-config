{
  den.aspects.tunneli.nixos = { config, ... }: {
    services.caddy.virtualHosts.${config.catalog.services.kalenteri.public.domain} = {
      # Käytä Let's Encrypt sertifikaattia
      useACMEHost = "jhakonen.com";
      extraConfig = ''
        reverse_proxy https://${config.catalog.nodes.veljen-nassi.ip.tailscale}:20003 {
          transport http {
            tls_insecure_skip_verify
          }
        }
      '';
    };
  };

  den.aspects.kanto.nixos = { config, ... }: {
    # Palvelun valvonta
    services.gatus.settings.endpoints = [{
      name = "Kalenteri";
      url = "https://${config.catalog.services.kalenteri.public.domain}";
      conditions = [ "[STATUS] == 200" ];
    }];
  };
}
