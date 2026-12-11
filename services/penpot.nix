{ config, pkgs, ... }:

let
  penpotDir = "/home/marufs/Penpot";
  penpotVersion = "2.18";

  penpotFlags = "disable-email-verification enable-smtp enable-prepl-server disable-secure-session-cookies enable-mcp";
  penpotPublicUri = "http://localhost:9001";
  # Generate a real one with: python3 -c "import secrets; print(secrets.token_urlsafe(64))"
  penpotSecretKey = "change-this-insecure-key";
in
{
  # Persistent data dirs (mirrors the Komga pattern: tmpfiles + bind mounts).
  # Frontend + backend share ./assets, postgres lives in ./postgres.
  systemd.tmpfiles.rules = [
    "d ${penpotDir} 0775 marufs users -"
    "d ${penpotDir}/assets 0775 marufs users -"
    "d ${penpotDir}/postgres 0700 marufs users -"
  ];

  # Create the shared `penpot` network (equivalent to compose `networks: penpot:`).
  # Required so containers can reach each other by name
  # (penpot-frontend, penpot-postgres, penpot-valkey, penpot-mailpit, ...).
  systemd.services.init-penpot-network = {
    description = "Create the penpot container network";
    after = [ "network.target" ];
    wantedBy = [ "multi-user.target" ];
    path = [ pkgs.podman ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    script = ''
      podman network inspect penpot >/dev/null 2>&1 || \
        podman network create penpot
    '';
  };

  virtualisation.oci-containers.containers = {
    # Dev-only stack: do NOT autostart at boot. 8 containers (JVM backend,
    # postgres, valkey, ...) cost ~10s (admin-console alone 9.9s) and spike
    # NVMe/CPU right when greetd + niri start. Start on demand with:
    #   systemctl start podman-penpot-backend podman-penpot-frontend [...]
    penpot-frontend = {
      autoStart = false;
      image = "docker.io/penpotapp/frontend:${penpotVersion}";
      networks = [ "penpot" ];
      ports = [ "9001:8080" ];
      volumes = [ "${penpotDir}/assets:/opt/data/assets" ];
      dependsOn = [
        "penpot-backend"
        "penpot-admin-console"
        "penpot-mcp"
        "penpot-exporter"
      ];
      environment = {
        TZ = "Asia/Dhaka";
        PENPOT_FLAGS = penpotFlags;
        PENPOT_HTTP_SERVER_MAX_BODY_SIZE = "367001600";
        PENPOT_HTTP_SERVER_MAX_MULTIPART_BODY_SIZE = "367001600";
        PENPOT_PUBLIC_URI = penpotPublicUri;
        PENPOT_ADMIN_CONSOLE_URI = "http://penpot-admin-console:3000";
      };
    };

    penpot-backend = {
      autoStart = false;
      image = "docker.io/penpotapp/backend:${penpotVersion}";
      networks = [ "penpot" ];
      volumes = [ "${penpotDir}/assets:/opt/data/assets" ];
      dependsOn = [
        "penpot-postgres"
        "penpot-valkey"
      ];
      environment = {
        TZ = "Asia/Dhaka";
        PENPOT_FLAGS = penpotFlags;
        PENPOT_PUBLIC_URI = penpotPublicUri;
        PENPOT_HTTP_SERVER_MAX_BODY_SIZE = "367001600";
        PENPOT_HTTP_SERVER_MAX_MULTIPART_BODY_SIZE = "367001600";
        PENPOT_SECRET_KEY = penpotSecretKey;
        PENPOT_DATABASE_URI = "postgresql://penpot-postgres/penpot";
        PENPOT_DATABASE_USERNAME = "penpot";
        PENPOT_DATABASE_PASSWORD = "penpot";
        PENPOT_ADMIN_CONSOLE_URI = "http://penpot-admin-console:3000";
        PENPOT_REDIS_URI = "redis://penpot-valkey/0";
        PENPOT_OBJECTS_STORAGE_BACKEND = "fs";
        PENPOT_OBJECTS_STORAGE_FS_DIRECTORY = "/opt/data/assets";
        PENPOT_TELEMETRY_ENABLED = "true";
        PENPOT_TELEMETRY_REFERER = "compose";
        PENPOT_SMTP_DEFAULT_FROM = "no-reply@example.com";
        PENPOT_SMTP_DEFAULT_REPLY_TO = "no-reply@example.com";
        PENPOT_SMTP_HOST = "penpot-mailpit";
        PENPOT_SMTP_PORT = "1025";
        PENPOT_SMTP_USERNAME = "";
        PENPOT_SMTP_PASSWORD = "";
        PENPOT_SMTP_TLS = "false";
        PENPOT_SMTP_SSL = "false";
      };
    };

    penpot-admin-console = {
      autoStart = false;
      image = "docker.io/penpotapp/admin-console:${penpotVersion}";
      networks = [ "penpot" ];
      dependsOn = [ "penpot-postgres" ];
      environment = {
        TZ = "Asia/Dhaka";
        PENPOT_PUBLIC_URI = penpotPublicUri;
        PENPOT_SECRET_KEY = penpotSecretKey;
        PENPOT_DATABASE_URI = "postgresql://penpot-postgres/penpot";
        PENPOT_DATABASE_USERNAME = "penpot";
        PENPOT_DATABASE_PASSWORD = "penpot";
        PENPOT_INTERNAL_URI = "http://penpot-frontend:8080";
      };
    };

    penpot-mcp = {
      autoStart = false;
      image = "docker.io/penpotapp/mcp:${penpotVersion}";
      networks = [ "penpot" ];
      environment = {
        TZ = "Asia/Dhaka";
      };
    };

    penpot-exporter = {
      autoStart = false;
      image = "docker.io/penpotapp/exporter:${penpotVersion}";
      networks = [ "penpot" ];
      dependsOn = [ "penpot-valkey" ];
      environment = {
        TZ = "Asia/Dhaka";
        PENPOT_FLAGS = penpotFlags;
        PENPOT_PUBLIC_URI = penpotPublicUri;
        PENPOT_SECRET_KEY = penpotSecretKey;
        PENPOT_INTERNAL_URI = "http://penpot-frontend:8080";
        PENPOT_REDIS_URI = "redis://penpot-valkey/0";
      };
    };

    penpot-postgres = {
      autoStart = false;
      image = "docker.io/library/postgres:15";
      networks = [ "penpot" ];
      volumes = [ "${penpotDir}/postgres:/var/lib/postgresql/data" ];
      extraOptions = [ "--stop-signal=SIGINT" ];
      environment = {
        TZ = "Asia/Dhaka";
        POSTGRES_INITDB_ARGS = "--data-checksums";
        POSTGRES_DB = "penpot";
        POSTGRES_USER = "penpot";
        POSTGRES_PASSWORD = "penpot";
      };
    };

    penpot-valkey = {
      autoStart = false;
      image = "docker.io/valkey/valkey:8.1";
      networks = [ "penpot" ];
      environment = {
        TZ = "Asia/Dhaka";
        VALKEY_EXTRA_FLAGS = "--maxmemory 128mb --maxmemory-policy volatile-lfu";
      };
    };

    penpot-mailpit = {
      autoStart = false;
      image = "docker.io/axllent/mailpit:v1";
      networks = [ "penpot" ];
      ports = [ "8025:8025" ];
    };
  };
}
