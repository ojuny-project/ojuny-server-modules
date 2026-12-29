{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "outline: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "outline";
    resolvedOptionPath = if optionPath != null then optionPath else "outline";
    cfg = config.ojuny.${resolvedOptionPath};
    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    fqdn = "${cfg.host_name}.${serviceDomain}";
    listenAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
    hasPublicHost = cfg.public_host != null && cfg.public_host != "";
    publicBase =
      if hasPublicHost then
        "${if config.ojuny.proxy.tls then "https" else "http"}://${cfg.public_host}"
      else
        null;
    baseUrl =
      if cfg.public_url != "" then
        cfg.public_url
      else if publicBase != null then
        publicBase
      else
        "http://${fqdn}";
    hasOidc = cfg.oidc_client_id != "";
    storage =
      if cfg.storage_type == "local" then
        {
          storageType = "local";
          localRootDir = cfg.data_dir;
        }
      else
        {
          storageType = "s3";
          accessKey = cfg.s3_access_key;
          secretKeyFile = cfg.s3_secret_key_file;
          uploadBucketUrl = cfg.s3_endpoint;
          uploadBucketName = cfg.s3_bucket;
          region = cfg.s3_region;
          forcePathStyle = true;
        };
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Outline as a team wiki and knowledge base.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 3005;
        description = "Outline HTTP port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "outline";
        description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with TLS.";
      };

      public_url = lib.mkOption {
        type = lib.types.str;
        default = "";
        description = "Optional public URL for Outline. Empty derives it from public_host or host_name.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose Outline directly or through the reverse proxy.";
      };

      database_url = lib.mkOption {
        type = lib.types.str;
        default = "local";
        description = "PostgreSQL URL, or local to use the local PostgreSQL instance.";
      };

      redis_url = lib.mkOption {
        type = lib.types.str;
        default = "local";
        description = "Redis URL, or local to use a local Outline Redis server.";
      };

      data_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/outline/data";
        description = "Local upload directory used when storage_type is local.";
      };

      storage_type = lib.mkOption {
        type = lib.types.enum [
          "local"
          "s3"
        ];
        default = "local";
        description = "Store uploads on the local filesystem or in S3-compatible storage.";
      };

      s3_bucket = lib.mkOption {
        type = lib.types.str;
        default = "outline";
        description = "S3-compatible bucket name for uploads.";
      };

      s3_endpoint = lib.mkOption {
        type = lib.types.str;
        default = "";
        description = "S3-compatible endpoint URL, for example a Garage, RustFS or SeaweedFS gateway.";
      };

      s3_region = lib.mkOption {
        type = lib.types.str;
        default = "us-east-1";
        description = "Region name used for S3-compatible requests.";
      };

      s3_access_key = lib.mkOption {
        type = lib.types.str;
        default = "";
        description = "S3 access key ID.";
      };

      s3_secret_key_file = lib.mkOption {
        type = lib.types.str;
        default = "";
        description = "File containing the S3 secret access key.";
      };

      force_https = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Redirect requests to HTTPS inside Outline. Leave disabled behind a TLS-terminating proxy.";
      };

      oidc_client_id = lib.mkOption {
        type = lib.types.str;
        default = "";
        description = "Optional OIDC client ID for Keycloak or Authelia login.";
      };

      oidc_client_secret_file = lib.mkOption {
        type = lib.types.str;
        default = "";
        description = "File containing the OIDC client secret.";
      };

      oidc_auth_url = lib.mkOption {
        type = lib.types.str;
        default = "";
        description = "OIDC authorization endpoint URL.";
      };

      oidc_token_url = lib.mkOption {
        type = lib.types.str;
        default = "";
        description = "OIDC token endpoint URL.";
      };

      oidc_userinfo_url = lib.mkOption {
        type = lib.types.str;
        default = "";
        description = "OIDC userinfo endpoint URL.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.outline.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
        {
          assertion =
            cfg.storage_type != "s3"
            || (
              cfg.s3_endpoint != ""
              && cfg.s3_bucket != ""
              && cfg.s3_access_key != ""
              && cfg.s3_secret_key_file != ""
            );
          message = "Outline S3 storage requires s3_endpoint, s3_bucket, s3_access_key and s3_secret_key_file.";
        }
        {
          assertion =
            !hasOidc
            || (
              cfg.oidc_client_secret_file != ""
              && cfg.oidc_auth_url != ""
              && cfg.oidc_token_url != ""
              && cfg.oidc_userinfo_url != ""
            );
          message = "Outline OIDC login requires oidc_client_secret_file, oidc_auth_url, oidc_token_url and oidc_userinfo_url.";
        }
      ];

      networking.firewall.allowedTCPPorts = lib.mkIf (cfg.expose == "direct") [ cfg.port ];

      services.outline = {
        enable = true;
        port = cfg.port;
        publicUrl = baseUrl;
        forceHttps = cfg.force_https;
        databaseUrl = cfg.database_url;
        redisUrl = cfg.redis_url;
        storage = storage;
        oidcAuthentication = lib.mkIf hasOidc {
          clientId = cfg.oidc_client_id;
          clientSecretFile = cfg.oidc_client_secret_file;
          authUrl = cfg.oidc_auth_url;
          tokenUrl = cfg.oidc_token_url;
          userinfoUrl = cfg.oidc_userinfo_url;
          displayName = "OpenID";
        };
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Outline";
        description = "Team wiki and knowledge base";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        dashboard.category = "Knowledge";
        health.path = "/";
      };
    };
  }
