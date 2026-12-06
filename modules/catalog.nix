# Perustuu ideaan blogista: https://jdheyburn.co.uk/blog/automating-service-configurations-with-nixos/
{ lib, ... }: let
  # Julkinen avain SSH:lla sisäänkirjautumista varten
  id-rsa-public-key =
      "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQDMqorF45N0aG+QqJbRt7kRcmXXbsgvXw7"
      + "+cfWuVt6JKLLLo8Tr7YY/HQfAI3+u1TPo+h7NMLfr6E1V3kAHt7M5K+fZ+XYqBvfHT7F8"
      + "jlEsq6azIoLWujiveb7bswvkTdeO/fsg+QZEep32Yx2Na5//9cxdkYYwmmW0+TXemilZH"
      + "l+mVZ8PeZPj+FQhBMsBM+VGJXCZaW+YWEg8/mqGT0p62U9UkolNFfppS3gKGhkiuly/kS"
      + "KjVgSuuKy6h0M5WINWNXKh9gNz9sNnzrVi7jx1RXaJ48sx4BAMJi1AqY3Nu50z4e/wUoi"
      + "AN7fYDxM/AHxtRYg4tBWjuNCaVGB/413h46Alz1Y7C43PbIWbSPAmjw1VDG+i1fOhsXnx"
      + "cLJQqZUd4Jmmc22NorozaqwZkzRoyf+i604QPuFKMu5LDTSfrDfMvkQFY9E1zZgf1LAZT"
      + "LePrfld8YYg/e/+EO0iIAO7dNrxg6Hi7c2zN14cYs+Z327T+/Iqe4Dp1KVK1KQLqJF0Hf"
      + "907fd+UIXhVsd/5ZpVl3G398tYbLk/fnJum4nWUMhNiDQsoEJyZs1QoQFDFD/o1qxXCOo"
      + "Cq0tb5pheaYWRd1iGOY0x2dI6TC2nl6ZVBB6ABzHoRLhG+FDnTWvPTodY1C7rTzUVyWOn"
      + "QZdUqOqF3C79F3f/MCrYk3/CvtbDtQ== jhakonen";

  nodes = addHostNames {
    ads-1700w = { # skanneri
      ip.private = "10.0.0.108";
      useIp = true;
    };
    dellxps13 = {};
    hl-l2445dw = { # tulostin
      ip.private = "10.0.0.107";
      useIp = true;
    };
    jetkvm = {};
    kanto = {
      ip.private = "10.0.0.100";
    };
    mervi = {};
    nas = {
      ip.private = "10.0.0.101";
    };
    nassuvm = {
      ip.private = "10.0.0.103";
    };
    raami = {};
    reititin = {
      ip.private = "10.0.0.1";
      useIp = true;
    };
    sonos-playbar = {
      ip.private = "10.0.0.226";
    };
    tinypilot = {};
    tunneli = {
      ip.tailscale = "100.125.41.58";
    };
    veljen-nassi = {
      ip.tailscale = "100.81.76.65";
    };
  };

  paths = {
    syncthing = {
      calibre = "/var/lib/calibre-library";
      muistiinpanot = "/var/lib/syncthing/Muistiinpanot";
      paivakirja = "/var/lib/syncthing/Päiväkirja";
    };
  };

  services = addServiceNames {
    beszel = {
      host = nodes.nassuvm;
      port = 10000;
      dashy = {
        section = "valvonta";
        description = "Valvontapaneeli";
        icon = "https://beszel.nassuvm.lan.jhakonen.com/static/icon.svg";
      };
      public = {
        domain = "beszel.nassuvm.lan.jhakonen.com";
        port = 443;
      };
    };
    calibre-web = {
      host = nodes.kanto;
      port = 17000;
      dashy = {
        section = "viihde";
        description = "E-kirjojen selaus";
        icon = "hl-calibre";
      };
      public = {
        domain = "calibre-web.kanto.lan.jhakonen.com";
        port = 443;
      };
    };
    dashy = {
      host = nodes.kanto;
      public = {
        domain = "dashy.kanto.lan.jhakonen.com";
      };
    };
    esphome = {
      host = nodes.kanto;
      port = 6052;
      dashy = {
        section = "palvelut";
        description = "ESPHome hallinta";
        icon = "hl-esphome";
      };
      public = {
        domain = "esphome.kanto.lan.jhakonen.com";
        port = 443;
      };
    };
    freshrss = {
      host = nodes.kanto;
      dashy = {
        section = "palvelut";
        description = "RSS lukija";
        icon = "hl-freshrss";
      };
      public = {
        domain = "freshrss.kanto.lan.jhakonen.com";
        port = 443;
      };
    };
    gatus = {
      host = nodes.kanto;
      port = 5000;
      dashy = {
        section = "valvonta";
        description = "Valvontapaneeli";
        icon = "hl-gatus";
      };
      public = {
        domain = "gatus.kanto.lan.jhakonen.com";
        port = 443;
      };
    };
    grafana = {
      host = nodes.kanto;
      port = 3000;
      dashy = {
        section = "valvonta";
        description = "Järjestelmän valvonta";
        icon = "hl-grafana";
      };
      public = {
        domain = "grafana.kanto.lan.jhakonen.com";
        port = 443;
      };
    };
    gitea = {
      host = nodes.kanto;
      port = 4000;
      dashy = {
        section = "palvelut";
        description = "Git palvelin";
        icon = "hl-gitea";
      };
      public = {
        domain = "gitea.kanto.lan.jhakonen.com";
        port = 443;
      };
    };
    home-assistant = {
      host = nodes.kanto;
      port = 8123;
      dashy = {
        section = "palvelut";
        description = "Kotiautomaation hallinta";
        icon = "hl-home-assistant";
      };
      public = {
        domain = "home-assistant.kanto.lan.jhakonen.com";
        port = 443;
      };
    };
    immich = {
      host = nodes.kanto;
      port = 19000;
      dashy = {
        section = "palvelut";
        description = "Mediakirjasto";
        icon = "hl-immich";
      };
      public = {
        domain = "immich.kanto.lan.jhakonen.com";
        port = 443;
      };
      share.domain = "immich-jako.jhakonen.com";
      tailscale.domain = "immich.kanto.tailscale.jhakonen.com";
    };
    influx-db = {
      host = nodes.kanto;
      port = 8086;
    };
    jetkvm = {
      host = nodes.jetkvm;
      port = 80;
      dashy = {
        section = "verkon hallinta";
        title = "JetKVM";
        description = "JetKVM etähallinta";
        icon = "hl-jetkvm";
      };
    };
    karakeep = {
      host = nodes.kanto;
      port = 18000;
      dashy = {
        section = "palvelut";
        description = "Kirjanmerkkien hallinta";
        icon = "https://karakeep.kanto.lan.jhakonen.com/favicon.ico";
      };
      public = {
        domain = "karakeep.kanto.lan.jhakonen.com";
        port = 443;
      };
    };
    kavita = {
      host = nodes.kanto;
      port = 6000;
      dashy = {
        section = "viihde";
        description = "E-kirjat";
        icon = "hl-kavita";
      };
      public = {
        domain = "kavita.kanto.lan.jhakonen.com";
        port = 443;
      };
    };
    kodi = {
      host = nodes.mervi;
      port = 8080;
      dashy = {
        section = "viihde";
        description = "Kodin hallintapaneeli";
        icon = "hl-kodi";
      };
    };
    llama-swap = {
      host = nodes.mervi;
      port = 14000;
      dashy = {
        section = "palvelut";
        description = "LLama Swap";
        icon = "https://raw.githubusercontent.com/mostlygeek/llama-swap/master/ui-svelte/public/favicon.svg";
      };
      public = {
        domain = "llama-swap.kanto.lan.jhakonen.com";
        port = 443;
      };
    };
    mosquitto = {
      host = nodes.kanto;
      port = 8883;
      insecure_port = 1883;
      public = {
        domain = "mqtt.kanto.lan.jhakonen.com";
      };
    };
    n8n = {
      host = nodes.kanto;
      dashy = {
        section = "palvelut";
        description = "Kotiautomaation ohjelmointi";
        icon = "hl-n8n";
      };
      public = {
        domain = "n8n.kanto.lan.jhakonen.com";
        port = 443;
      };
      tunnel = {
        domain = "n8n.tunneli.public.jhakonen.com";
      };
    };
    nas = {
      host = nodes.nas;
      port = 5001;
      https = true;
      dashy = {
        section = "palvelut";
        description = "Synology NAS hallintapaneeli";
        icon = "https://nas:5001/webman/favicon.ico";
      };
    };
    paperless = {
      host = nodes.kanto;
      port = 12000;
      dashy = {
        section = "palvelut";
        description = "Asiakirjojen hallinta";
        icon = "hl-paperless";
      };
      public = {
        domain = "paperless.kanto.lan.jhakonen.com";
        port = 443;
      };
    };
    radicale = {
      host = nodes.kanto;
      port = 5232;
      dashy = {
        section = "palvelut";
        description = "Yhteystietojen hallinta";
        icon = "hl-radicale";
      };
      public = {
        domain = "radicale.kanto.lan.jhakonen.com";
        port = 443;
      };
    };
    reititin = {
      host = nodes.reititin;
      port = 443;
      dashy = {
        section = "verkon hallinta";
        description = "Reititimen hallintapaneeli";
        icon = "hl-asus-router";
      };
    };
    rmfakecloud = {
      host = nodes.kanto;
      port = 11000;
      dashy = {
        section = "palvelut";
        description = "ReMarkablen palvelu";
        icon = "https://rmfakecloud.kanto.lan.jhakonen.com/favicon.ico";
      };
      public = {
        domain = "rmfakecloud.kanto.lan.jhakonen.com";
        port = 443;
      };
    };
    seq = {
      host = nodes.kanto;
      port = 5341;
      syslog_port = 514;
      dashy = {
        section = "valvonta";
        title = "Seq";
        description = "Lokien hallinta";
        icon = "https://seq.kanto.lan.jhakonen.com/favicon.png";
      };
      public = {
        domain = "seq.kanto.lan.jhakonen.com";
        port = 443;
      };
    };
    skanneri-ads-1700w = {
      host = nodes.ads-1700w;
      port = 80;
      dashy = {
        section = "verkon hallinta";
        title = "Brother ADS-1700W";
        description = "Skannerin hallintapaneeli";
        icon = "mdi-barcode-scan";
      };
    };
    sunshine-webui = {
      host = nodes.mervi;
      port = 47990;
      https = true;
      dashy = {
        section = "viihde";
        title = "Sunshine";
        description = "Sunshine pelipalvelimen hallintapaneeli";
        icon = "https://raw.githubusercontent.com/LizardByte/Sunshine/68ba1db24ab66df63fd525d15f95b95bc958beac"
             + "/src_assets/common/assets/web/images/favicon.ico";
      };
    };
    syncthing-dellxps13 = {
      host = nodes.dellxps13;
      port = 8384;
      dashy = {
        section = "syncthing";
        description = "Syncthing - Dell XPS 13";
        icon = "hl-syncthing";
      };
    };
    syncthing-kanto = {
      host = nodes.kanto;
      port = 8384;
      dashy = {
        section = "syncthing";
        description = "Syncthing - kanto";
        icon = "hl-syncthing";
      };
    };
    syncthing-mervi = {
      host = nodes.mervi;
      port = 8384;
      dashy = {
        section = "syncthing";
        description = "Syncthing - Mervi";
        icon = "hl-syncthing";
      };
    };
    syncthing-nas = {
      host = nodes.nas;
      port = 8384;
      dashy = {
        section = "syncthing";
        description = "Syncthing - NAS";
        icon = "hl-syncthing";
      };
    };
    syncthing-raami = {
      host = nodes.raami;
      port = 8384;
      dashy = {
        section = "syncthing";
        description = "Syncthing - Framework 13 Pro";
        icon = "hl-syncthing";
      };
    };
    kalenteri = {
      dashy = {
        section = "palvelut";
        description = "Synologyn Kalenteri";
        icon = "hl-synology-calendar";
      };
      public = {
        domain = "pahakone.jhakonen.com";
        port = 443;
      };
    };
    tinypilot = {
      host = nodes.tinypilot;
      port = 443;
      dashy = {
        section = "verkon hallinta";
        title = "Tinypilot";
        description = "Tinypilot etähallinta";
        icon = "hl-tinypilot";
      };
    };
    tulostin-hl-l2445dw = {
      host = nodes.hl-l2445dw;
      port = 80;
      dashy = {
        section = "verkon hallinta";
        title = "Brother HL-L2445DW";
        description = "Tulostimen hallintapaneeli";
        icon = "hl-printer";
      };
    };
    tvheadend = {
      host = nodes.kanto;
      port = 9981;
      htsp_port = 9982;
      dashy = {
        section = "viihde";
        title = "Tvheadend";
        description = "Tvheadend palvelimen hallintapaneeli";
        icon = "hl-tvheadend";
      };
    };
    zigbee2mqtt = {
      host = nodes.kanto;
      port = 8880;
      dashy = {
        section = "palvelut";
        description = "Zigbee modeemin hallintapaneeli";
        icon = "hl-zigbee2mqtt";
      };
      public = {
        domain = "zigbee2mqtt.kanto.lan.jhakonen.com";
        port = 443;
      };
    };
  };

  syncthing-devices = {
    "dellxps13".id = "WKELG45-M6XHPMK-LDYP7FI-AIWMZKK-P6ORZHW-KS3KTNL-GPYKNGX-ZBYIGQX";
    "mervi".id = "7BTJFDZ-XDJS5OX-FSBRLIB-PB7ACKK-3VEYRHA-LP5NKYN-KWLZ3QS-X2V36AR";
    "nas".id = "M5AL6GA-OEENQ5G-JN36HDW-M2KBKGB-TCEZIVL-EQXRGZX-BJRJZ4C-MX36TAL";
  };

  # Lisää node.hostName attribuutti jokaiseen nodeen
  addHostNames = nodes: builtins.mapAttrs (hostName: node: { inherit hostName; } // node) nodes;

  # Lisää service.name attribuutti jokaiseen palveluun
  addServiceNames = services: builtins.mapAttrs (name: service: { inherit name; } // service) services;

  # Muuttaa kunkin sanan ensimmäisen kirjaimen isoksi
  capitalize = input: builtins.concatStringsSep " " (map (word: capitalizeWord word) (lib.strings.splitString " " input));

  # Muuttaa merkkijonon esnsimmäisen kirjaimen isoksi
  capitalizeWord = word: (lib.strings.toUpper (builtins.substring 0 1 word)) + builtins.substring 1 1000 word;

  # Muuttaa merkkijonon erikoismerkit välilyönneiksi
  specialCharsToSpaces = input: lib.strings.stringAsChars (c: if (builtins.match "[-_]" c) == [] then " " else c) input;

  # Palauttaa palvelun nimen
  getServiceName = service: capitalize (specialCharsToSpaces service.name);

  # Palauttaa palvelun skeeman, eli http tai https, riippuen portista jota käytetään
  getServiceScheme = service: if ((service ? https) && service.https) || (getServicePort service) == 443 then "https" else "http";

  # Palauttaa palvelun portin
  getServicePort = service:
    if (service ? public.port) then
      service.public.port
    else
      service.port
    ;

  # Palauttaa palvelun osoitteen
  getServiceAddress = service:
    if (service ? public.domain) then
      service.public.domain
    else if (service ? host.useIp && service.host.useIp) then
      service.host.ip.private
    else
      service.host.hostName
    ;

  pickSyncthingDevices = names:
    lib.filterAttrs (n: _v: lib.elem n names) syncthing-devices;

  catalogOption = lib.mkOption {
    type = lib.types.attrsOf lib.types.unspecified;
    default = lib.recursiveUpdate ({
      inherit getServiceName;
      inherit getServiceScheme;
      inherit getServicePort;
      inherit getServiceAddress;
      inherit pickSyncthingDevices;

      inherit id-rsa-public-key;
      inherit nodes;
      inherit paths;
      inherit services;
      inherit syncthing-devices;
    })
    (import ../encrypted/private-catalog.nix);
  };
in {
  den.default.nixos = {
    options.catalog = catalogOption;
  };

  den.default.homeManager = {
    options.catalog = catalogOption;
  };
}
