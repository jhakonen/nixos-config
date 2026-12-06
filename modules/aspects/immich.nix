{
  den.aspects.kanto.nixos = { config, pkgs, ... }: {
    environment.systemPackages = [ pkgs.immich-cli ];

    services.immich = {
      enable = true;
      port = config.catalog.services.immich.port;
      accelerationDevices = [
        # Tarvitaan videoiden laitteistokoodausta varten
        "/dev/dri/renderD128"
      ];

      # Pätsää videotoiston asetusvalikko (toistonopeus / videolaatu) näkymään
      # ohjainpalkin yläpuolelle. Ilman pätsiä valikon alarivi jää harmaaksi
      # eikä siihen pysty klikkaamaan.
      # Perustuu korjaukseen:
      #   https://github.com/immich-app/immich/pull/33544
      # Poista kun nixpkgsin immich on versiossa, joka sisältää korjauksen
      # (ensimmäinen korjattu julkaisu on v3.4.3).
      package = pkgs.immich.overrideAttrs (old: {
        patches = (old.patches or [ ]) ++ [
          ../../data/immich-pr-33544-video-settings-menu.patch
        ];
      });
    };

    # Ota käyttöön videon laitteistopohjainen koodaustuki
    hardware.graphics = {
      enable = true;
      extraPackages = with pkgs; [
        intel-media-driver
      ];
    };
    users.users.immich.extraGroups = [ "video" "render" ];

    # Paljasta Immich jhakonen.com domainissa
    services.nginx = let
      vhost = {
        locations."/" = {
          proxyPass = "http://[::1]:${toString config.catalog.services.immich.port}";
          proxyWebsockets = true;
          recommendedProxySettings = true;
        };
        extraConfig = ''
          client_max_body_size 50000M;
          proxy_read_timeout   600s;
          proxy_send_timeout   600s;
          send_timeout         600s;
        '';
        # Käytä Let's Encrypt sertifikaattia
        addSSL = true;
        useACMEHost = "jhakonen.com";
      };
    in {
      enable = true;
      virtualHosts.${config.catalog.services.immich.public.domain} = vhost;
      virtualHosts.${config.catalog.services.immich.tailscale.domain} = vhost;
    };

    # Varmuuskopiointi
    #   Käynnistä:
    #     systemctl start restic-backups-immich-oma.service
    #     systemctl start restic-backups-immich-veli.service
    #   Snapshotit:
    #     sudo restic-immich-oma snapshots
    #     sudo restic-immich-veli snapshots
    my.services.restic.backups = let
      bConfig = {
        paths = [ config.services.immich.mediaLocation ];
      };
    in {
      immich-oma = bConfig // {
        repository = "rclone:nas-oma:/backups/restic/immich";
        timerConfig.OnCalendar = "01:00";
      };
      immich-veli = bConfig // {
        repository = "rclone:nas-veli:/home/restic/immich";
        timerConfig.OnCalendar = "Sat 02:00";
        checkOpts = [ "--read-data-subset" "5%" ];
      };
    };

    # Palvelun valvonta
    services.gatus.settings.endpoints = [{
      name = "Immich";
      url = "https://${config.catalog.services.immich.public.domain}";
      conditions = [ "[STATUS] == 200" ];
    }];
  };

  den.aspects.tunneli.nixos = { config, ... }: let
    proxyUrl = "https://${config.catalog.services.immich.tailscale.domain}";
  in {
    # Perustuu ohjeisiin:
    #   https://dataswamp.org/~solene/2026-10-21-caddy-forward-auth-public-share-links.html
    services.caddy.extraConfig = ''
      (share_key_immich) {
        reverse_proxy ${proxyUrl} {
          method GET
          rewrite /api/users/me?key={args[0]}
          @valid_key status 403
          handle_response @valid_key {
            vars share_key valid
          }
          handle_response {
            respond 404
          }
        }
        reverse_proxy ${proxyUrl}
      }
    '';
    services.caddy.virtualHosts.${config.catalog.services.immich.share.domain} = {
      # Käytä Let's Encrypt sertifikaattia
      useACMEHost = "jhakonen.com";
      extraConfig = ''
        # a visitor must not be able to send its own credentials
        request_header -X-Immich-Share-Key
        request_header -X-Immich-Share-Slug
        request_header -X-Immich-User-Token
        request_header -X-Immich-Session-Token
        request_header -X-Api-Key
        request_header -Authorization

        # page of a share: /share/<key> and /share/<key>/photos/<asset>
        @share_page path_regexp page ^/share/([A-Za-z0-9_-]+)(/photos/[0-9a-f-]{36})?/?$

        # API routes used by a share page, with ?key=<key>
        @api_read {
          method GET
          path_regexp ^/api/(shared-links/me|albums/[0-9a-f-]{36}(/map-markers)?|assets/[0-9a-f-]{36}(/original|/thumbnail|/video/playback|/video/stream/.+)?|timeline/buckets?)$
          expression `{query.key}.matches("^[A-Za-z0-9_-]+$")`
        }
        @api_post {
          method POST
          path /api/shared-links/login /api/download/info /api/download/archive
          expression `{query.key}.matches("^[A-Za-z0-9_-]+$")`
        }
        @api_delete {
          method DELETE
          path_regexp ^/api/assets/[0-9a-f-]{36}/video/stream/.+$
          expression `{query.key}.matches("^[A-Za-z0-9_-]+$")`
        }

        # requests without a key, and static files of the web interface
        @share_config {
          method GET
          path /api/public/config /api/server/config /api/server/features /api/server/media-types
        }
        @share_static {
          method GET
          path /_app/* /*.css /*.png /*.svg /service-worker.js
        }

        handle @share_page {
          import share_key_immich {re.page.1}
        }

        handle @api_read {
          import share_key_immich {query.key}
        }

        handle @api_post {
          import share_key_immich {query.key}
        }

        handle @api_delete {
          import share_key_immich {query.key}
        }

        handle @share_config {
          reverse_proxy ${proxyUrl}
        }

        handle @share_static {
          reverse_proxy ${proxyUrl}
        }

        handle {
          respond 404
        }
      '';
    };
  };
}
