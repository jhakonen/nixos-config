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
  };
}
