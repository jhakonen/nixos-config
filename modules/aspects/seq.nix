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

        *.* action(
          type="omfwd"
          target="kanto.lan.jhakonen.com"
          port="${toString config.catalog.services.seq.syslog_port}"
          protocol="udp"
          template="RSYSLOG_SyslogProtocol23Format"
        )
      '';
    };
  };
}
