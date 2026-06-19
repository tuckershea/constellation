{config, ...}: {
  services.dockerRegistry = {
    enable = true;
    enableDelete = true;
    enableGarbageCollect = true;
    garbageCollectDates = "weekly";
    listenAddress = "127.0.0.1";
    port = 5000;
    storagePath = "/var/lib/docker-registry";
  };

  # Enable nginx for reverse proxy
  services.nginx = {
    enable = true;
    # Docker Registry endpoint on port 5443 (avoids conflict with k8s ingress on 443)
    virtualHosts."oci.constellation.tuckershea.com" = {
      useACMEHost = "oci.constellation.tuckershea.com";
      onlySSL = true;
      listen = [
        {
          addr = "0.0.0.0";
          port = 5443;
          ssl = true;
        }
        {
          addr = "[::]";
          port = 5443;
          ssl = true;
        }
      ];

      locations."/" = {
        proxyPass = "http://127.0.0.1:5000";
        extraConfig = ''
          # Docker requires large body sizes for layer uploads
          client_max_body_size 0;

          # Disable request and response buffering for streaming
          proxy_request_buffering off;

          # Set headers for Docker registry
          proxy_set_header Host $host;
          proxy_set_header X-Real-IP $remote_addr;
          proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
          proxy_set_header X-Forwarded-Proto $scheme;

          # Chunked transfer encoding support
          chunked_transfer_encoding on;
        '';
      };
    };
  };

  # DNS-01 certificate via Cloudflare
  security.acme.certs."oci.constellation.tuckershea.com" = {
    domain = "oci.constellation.tuckershea.com";
    group = "nginx";
    dnsProvider = "cloudflare";
    environmentFile = config.sops.secrets.cloudflare_dns_api_token.path;
  };

  # Open firewall port for registry
  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [5443];

  # Persistence configuration
  environment.persistence."/persist".directories = [
    "/var/lib/acme"
    {
      directory = "/var/lib/docker-registry";
      user = "docker-registry";
      group = "docker-registry";
      mode = "0750";
    }
  ];
}
