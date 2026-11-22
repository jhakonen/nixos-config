{ inputs, ... }:
{
  den.aspects.kanto.nixos = { config, pkgs, ... }: let
    seqImage = inputs.seq-image { inherit pkgs; };
    syslogInputImage = inputs.seq-input-syslog-image { inherit pkgs; };
    seqCfg = config.catalog.services.seq;
  in {
    systemd.tmpfiles.rules = [
      "d /var/lib/seq 0755 root root -"
    ];

    virtualisation.oci-containers.containers.seq = {
      image = "${seqImage.image_name}@${seqImage.image_digest}";
      environment = {
        ACCEPT_EULA = "Y";
        SEQ_FIRSTRUN_NOAUTHENTICATION = "true";
        TZ = "Europe/Helsinki";
      };
      volumes = [
        "/var/lib/seq:/data:rw"
      ];
      ports = [
        "127.0.0.1:${toString seqCfg.port}:80"
      ];
    };

    virtualisation.oci-containers.containers.seq-input-syslog = {
      image = "${syslogInputImage.image_name}@${syslogInputImage.image_digest}";
      dependsOn = [ "seq" ];
      environment = {
        ACCEPT_EULA = "Y";
        SEQ_ADDRESS = "http://127.0.0.1:${toString seqCfg.port}";
        UDP_LISTEN_PORT = toString seqCfg.syslog_port;
      };
      extraOptions = [
        "--network=host"
      ];
    };

    services.nginx = {
      enable = true;
      virtualHosts.${seqCfg.public.domain} = {
        locations."/" = {
          proxyPass = "http://127.0.0.1:${toString seqCfg.port}";
          proxyWebsockets = true;
          recommendedProxySettings = true;
        };
        # Käytä Let's Encrypt sertifikaattia
        addSSL = true;
        useACMEHost = "jhakonen.com";
      };
    };

    # Puhkaise reiät palomuuriin (HTTPS + Syslog UDP)
    networking.firewall.allowedTCPPorts = [ seqCfg.public.port ];
    networking.firewall.allowedUDPPorts = [ seqCfg.syslog_port ];

    # Varmuuskopiointi (vain asetukset, ei lokidataa)
    #   Käynnistä:
    #     systemctl start restic-backups-seq-oma.service
    #     systemctl start restic-backups-seq-veli.service
    #   Snapshotit:
    #     sudo restic-seq-oma snapshots
    #     sudo restic-seq-veli snapshots
    my.services.restic.backups = let
      bConfig = {
        paths = [ "/var/lib/seq" ];
        exclude = [
          "/var/lib/seq/Stream"
          "/var/lib/seq/Logs"
        ];
      };
    in {
      seq-oma = bConfig // {
        repository = "rclone:nas-oma:/backups/restic/seq";
        timerConfig.OnCalendar = "01:00";
      };
      seq-veli = bConfig // {
        repository = "rclone:nas-veli:/home/restic/seq";
        timerConfig.OnCalendar = "Sat 02:00";
      };
    };

    # Palvelun valvonta
    services.gatus.settings.endpoints = [{
      name = "Seq";
      url = "https://${seqCfg.public.domain}";
      conditions = [ "[STATUS] == 200" ];
    }];
  };

  den.aspects.raami.nixos = { pkgs, ... }: {
    # Seq:n osoite ja API-avain on konfiguroitu käsin komennoilla:
    #   seqcli config set -k connection.serverUrl -v https://seq.kanto.lan.jhakonen.com
    #   seqcli config set -k connection.apiKey -v your-api-key
    environment.systemPackages = [ pkgs.seq-cli ];
  };

  # Lähetä kaikkien koneiden systemd-journal lokit syslogilla Seq-palvelimelle
  den.default.nixos = { config, options, ... }: {
    services.journald =
      if options ? services.journald.settings.Journal then
        { settings.Journal.ForwardToSyslog = false; } # NixOS 26.11+
      else
        { forwardToSyslog = false; }; # NixOS 26.05
    services.rsyslogd = {
      enable = true;
      defaultConfig = "";
      extraConfig = ''
        module(load="imjournal" StateFile="imjournal.state" IgnorePreviousMessages="on")

        # Podmanin journald-ajuri merkitsee Seq-kontin lokit tasolle PRIORITY=3 (error),
        # vaikka Seq:n konsoliviestissä on tarkempi [AIKA LVL]-etuliite.
        # Välitetään Seq:n lokit RSYSLOG_SyslogProtocol23Format-muodossa
        # vastaavalla RFC 5424 PRI -arvolla (oletuksena INFO).
        template(
          name="seqNormalized"
          type="string"
          string="<%$.seq_pri%>1 %TIMESTAMP:::date-rfc3339% %HOSTNAME% %APP-NAME% %PROCID% %MSGID% %STRUCTURED-DATA% %msg%\n"
        )

        if ($programname == "seq") then {
          set $.seq_level = re_extract($msg, "^\\[[0-9]{2}:[0-9]{2}:[0-9]{2} (VRB|DBG|INF|WRN|ERR|FTL)\\]", 0, 1, "");
          if ($.seq_level == "VRB" or $.seq_level == "DBG") then
            set $.seq_pri = 15;
          else if ($.seq_level == "WRN") then
            set $.seq_pri = 12;
          else if ($.seq_level == "ERR") then
            set $.seq_pri = 11;
          else if ($.seq_level == "FTL") then
            set $.seq_pri = 10;
          else
            set $.seq_pri = 14;

          action(
            type="omfwd"
            target="kanto.tailscale.jhakonen.com"
            port="${toString config.catalog.services.seq.syslog_port}"
            protocol="udp"
            template="seqNormalized"
          )
          stop
        }

        # Kaikki muut palvelut
        *.* action(
          type="omfwd"
          target="kanto.tailscale.jhakonen.com"
          port="${toString config.catalog.services.seq.syslog_port}"
          protocol="udp"
          template="RSYSLOG_SyslogProtocol23Format"
        )
      '';
    };
  };
}
