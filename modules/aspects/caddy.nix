{
  den.aspects.caddy.nixos = { config, ... }: {
    # Salaisuudet
    age.secrets.acme-joker-credentials.file = ../../agenix/acme-joker-credentials.age;

    # Määrittele Let's Encryptin asetukset
    security.acme = {
      acceptTerms = true;
      defaults = {
        email = config.catalog.acmeEmail;
        dnsProvider = "joker";
        environmentFile = config.age.secrets.acme-joker-credentials.path;
      };
    };

    services.caddy = {
      enable = true;
      openFirewall = true;  # 80/tcp, 443/tcp ja 443/udp (HTTP/3)
    };
  };
}
