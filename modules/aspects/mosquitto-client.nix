{
  den.aspects.mosquitto-client = {
    nixos = {
      age.secrets.mosquitto-client-password = {
        file = ../../agenix/mqtt-password.age;
        owner = "jhakonen";
        mode = "0400";
      };
    };

    provides.jhakonen.homeManager = { config, osConfig, pkgs, ... }: let
      passwordFile = osConfig.age.secrets.mosquitto-client-password.path;
      domain = config.catalog.services.mosquitto.public.domain;
    in {
      home.packages = [ pkgs.mosquitto ];

      home.shellAliases = {
        mosquitto_sub = "mosquitto_sub -h ${domain} -p 8883 -u koti -P $(cat ${passwordFile})";
        mosquitto_pub = "mosquitto_pub -h ${domain} -p 8883 -u koti -P $(cat ${passwordFile})";
      };
    };
  };
}
