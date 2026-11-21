{
  den.default.nixos = { config, lib, ... }: {
    users.users.jhakonen = {
      openssh.authorizedKeys.keys = [ config.catalog.id-rsa-public-key ];
      isNormalUser = true;
      extraGroups = [
        "wheel"  # Salli sudon käyttö
      ] ++ (lib.optionals config.networking.networkmanager.enable [
        "networkmanager"  # https://wiki.nixos.org/wiki/NetworkManager
      ]);
    };

    age.secrets.mosquitto-client-password = {
      file = ../../agenix/mqtt-password.age;
      owner = "jhakonen";
      mode = "0400";
    };
  };

  den.aspects.jhakonen.homeManager = { config, osConfig, pkgs, ... }: let
    passwordFile = osConfig.age.secrets.mosquitto-client-password.path;
  in {
    home.packages = [ pkgs.mosquitto ];

    home.shellAliases = {
      mosquitto_sub = "mosquitto_sub -h ${config.catalog.services.mosquitto.public.domain} -p 8883 -u koti -P $(cat ${passwordFile})";
      mosquitto_pub = "mosquitto_pub -h ${config.catalog.services.mosquitto.public.domain} -p 8883 -u koti -P $(cat ${passwordFile})";
    };
  };
}
