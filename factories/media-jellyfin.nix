{ instance ? null, name ? null, optionPath ? null }:
if instance != null then
  throw "media-jellyfin: instance must be null for a service module"
else
{ config, lib, pkgs, ... }:
let
  resolvedName = if name != null then name else "media-jellyfin";
  resolvedOptionPath = if optionPath != null then optionPath else "media.jellyfin";
  familyRoot = if optionPath != null then lib.head (lib.splitString "." optionPath) else "media";
  cfg = config.ojuny.${familyRoot}.jellyfin;
  media = config.ojuny.${familyRoot};
  movies = media.movies or { };
  shows = media.shows or { };
  mediaExpose = media.expose or "proxy";
  configRoot = media.config_root or "/var/lib/ojuny/media-config";
  mediaRoot = media.root or "/var/lib/ojuny/media";
  seerrBind = if mediaExpose == "proxy" then "127.0.0.1" else "0.0.0.0";
  seerrService = "${resolvedName}-seerr";
  ldap = config.ojuny.ldap;

  bootstrapMarker = "/var/lib/ojuny/jellyfin-bootstrap-complete";

  jellyfinLdapPlugin = pkgs.fetchurl {
    url = "https://github.com/jellyfin/jellyfin-plugin-ldapauth/releases/download/v24/ldap-authentication_24.0.0.0.zip";
    sha256 = "3be1f9d6a6ce9ea375e556dd30136d178a8dbe35cbe866d30d3451dc3ff7e804";
  };
in
{
  options.ojuny.${familyRoot}.jellyfin = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Run Jellyfin.";
    };

    hardware_acceleration = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Enable hardware transcoding.";
    };

    hardware_type = lib.mkOption {
      type = lib.types.enum [
        "none"
        "amf"
        "qsv"
        "nvenc"
        "v4l2m2m"
        "vaapi"
        "rkmpp"
      ];
      default = "none";
      description = "Jellyfin hardware acceleration type.";
    };

    hardware_device = lib.mkOption {
      type = lib.types.str;
      default = "";
      description = "Hardware acceleration device. Empty lets Jellyfin choose.";
    };

    host_name = lib.mkOption {
      type = lib.types.str;
      default = "jellyfin";
      description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
    };

    seerr = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Seerr.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 5056;
        description = "Seerr host port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "seerr";
        description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };

      image = lib.mkOption {
        type = lib.types.str;
        default = "ghcr.io/seerr-team/seerr:latest";
        description = "Seerr container image.";
      };
    };
  };

  config = {
    systemd.tmpfiles.rules = lib.mkIf cfg.seerr.enable [
      "d ${configRoot}/seerr 0775 1000 1000 -"
    ];

    services.jellyfin = lib.mkIf cfg.enable {
      enable = true;
      group = "media";
      openFirewall = false;
      configDir = "${configRoot}/jellyfin/config";
      dataDir = "${configRoot}/jellyfin/data";
      cacheDir = "${mediaRoot}/cache/jellyfin";
      hardwareAcceleration = {
        enable = cfg.hardware_acceleration;
        type = cfg.hardware_type;
        device = if cfg.hardware_device != "" then cfg.hardware_device else null;
      };
    };

    systemd.services.ojuny-jellyfin-ldap-uninstall = lib.mkIf cfg.enable {
      description = "Keep Jellyfin plugin-free until the machine account exists";
      wantedBy = [ "multi-user.target" ];
      before = [ "jellyfin.service" ];
      after = [ "systemd-tmpfiles-setup.service" ];
      unitConfig.ConditionPathExists = "!${bootstrapMarker}";
      path = [ pkgs.coreutils ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = false;
      };
      script = ''
        set -eu
        rm -rf ${lib.escapeShellArg "${configRoot}/jellyfin/data/plugins/LDAP-Auth"}
      '';
    };

    systemd.services.ojuny-jellyfin-ldap = lib.mkIf cfg.enable {
      description = "Install and configure the Jellyfin LDAP plugin";
      wantedBy = [ "multi-user.target" ];
      after = [
        "ojuny-media-provision.service"
        "ojuny-ldap-secrets.service"
        "systemd-tmpfiles-setup.service"
      ];
      requires = [ "ojuny-media-provision.service" ];
      unitConfig.ConditionPathExists = bootstrapMarker;
      path = [
        pkgs.coreutils
        pkgs.gnused
        pkgs.unzip
      ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = false;
        UMask = "0027";
      };
      script = ''
        set -eu
        data=${lib.escapeShellArg "${configRoot}/jellyfin/data"}
        plugin="$data/plugins/LDAP-Auth"
        configurations="$data/plugins/configurations"
        install -d -m 0750 -o jellyfin -g media "$data/plugins" "$configurations"
        rm -rf "$plugin"
        install -d -m 0750 -o jellyfin -g media "$plugin"
        unzip -q -o ${jellyfinLdapPlugin} -d "$plugin"
        chown -R jellyfin:media "$plugin"

        password="$(sed -n 's/^LDAP_ADMIN_PASSWORD=//p' ${lib.escapeShellArg "${ldap.stateDir}/admin-password"})"
        cat > "$configurations/LDAP-Auth.xml" <<EOF
        <?xml version="1.0" encoding="utf-8"?>
        <PluginConfiguration xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema">
          <LdapServer>127.0.0.1</LdapServer>
          <LdapPort>${toString ldap.port}</LdapPort>
          <UseSsl>false</UseSsl>
          <UseStartTls>false</UseStartTls>
          <SkipSslVerify>false</SkipSslVerify>
          <LdapBindUser>cn=admin,${ldap.baseDn}</LdapBindUser>
          <LdapBindPassword>$password</LdapBindPassword>
          <LdapBaseDn>ou=people,${ldap.baseDn}</LdapBaseDn>
          <LdapSearchFilter>(uid={username})</LdapSearchFilter>
          <LdapAdminBaseDn>ou=groups,${ldap.baseDn}</LdapAdminBaseDn>
          <LdapAdminFilter>(memberUid={username})</LdapAdminFilter>
          <EnableLdapAdminFilterMemberUid>true</EnableLdapAdminFilterMemberUid>
          <LdapSearchAttributes>uid, cn, mail</LdapSearchAttributes>
          <CreateUsersFromLdap>true</CreateUsersFromLdap>
          <LdapUidAttribute>uid</LdapUidAttribute>
          <LdapUsernameAttribute>uid</LdapUsernameAttribute>
          <LdapPasswordAttribute>userPassword</LdapPasswordAttribute>
          <EnableAllFolders>true</EnableAllFolders>
        </PluginConfiguration>
        EOF
        chown jellyfin:media "$configurations/LDAP-Auth.xml"
        chmod 0640 "$configurations/LDAP-Auth.xml"

        ${pkgs.systemd}/bin/systemctl --no-block try-restart jellyfin.service
      '';
    };

    systemd.services.jellyfin = lib.mkIf cfg.enable {
      after = [ "ojuny-jellyfin-ldap-uninstall.service" ];
      wants = [ "ojuny-jellyfin-ldap-uninstall.service" ];
    };

    ojuny.services.${resolvedName} = lib.mkIf cfg.enable {
      enable = true;
      displayName = "Jellyfin";
      description = "Media server";
      port = 8096;
      protocol = "http";
      hostName = cfg.host_name;
      expose = mediaExpose;
      dashboard.category = "Media";
    };

    virtualisation.docker.enable = lib.mkIf cfg.seerr.enable true;
    virtualisation.oci-containers.backend = lib.mkIf cfg.seerr.enable "docker";

    virtualisation.oci-containers.containers.seerr = lib.mkIf cfg.seerr.enable {
      image = cfg.seerr.image;
      ports = [ "${seerrBind}:${toString cfg.seerr.port}:5055" ];
      volumes = [ "${configRoot}/seerr:/app/config" ];
      extraOptions = [
        "--add-host=${cfg.host_name}.${config.networking.hostName}.${config.ojuny.domain}:host-gateway"
        "--add-host=${movies.host_name or "radarr"}.${config.networking.hostName}.${config.ojuny.domain}:host-gateway"
        "--add-host=${shows.host_name or "sonarr"}.${config.networking.hostName}.${config.ojuny.domain}:host-gateway"
      ];
      environment = {
        TZ = if config.time.timeZone != null then config.time.timeZone else "UTC";
      };
    };

    ojuny.services.${seerrService} = lib.mkIf cfg.seerr.enable {
      enable = true;
      displayName = "Seerr";
      description = "Media request manager";
      port = cfg.seerr.port;
      protocol = "http";
      hostName = cfg.seerr.host_name;
      expose = mediaExpose;
      dashboard.category = "Media";
    };
  };
}
