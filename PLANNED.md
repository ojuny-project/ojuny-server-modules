# Planned server modules

This file records the top home-server/homelab module candidates and their shared dependencies.

Dependency notation:
- Plain comma-separated names are hard dependencies (AND).
- `any-of(a, b, c)` is an OR-dependency: at least one provider must exist, and the module auto-integrates with whichever provider is present/enabled.
- `integration` uses the same `any-of(...)` notation for optional providers.
- In `metadata.json`, a plain string is a module reference and an OR group is `{ "anyOf": ["provider-a", "provider-b"] }`; `integration` uses the same entry shape and defaults to `[]`.

| name | service | dependencies | type | integration | description |
| --- | --- | --- | --- | --- | --- |
| actual | personal budget tracker | - | service | firefly-iii, firefly-iii-data-importer | Lightweight self-hosted budgeting app using local storage. |
| airsonic | Subsonic-compatible music server | - | service | media-stack | Java music streaming server for a shared music library. |
| alerting | alerting stack bundle | alertmanager, karma | meta | monitoring, ntfy-sh, gotify | Meta bundle for the Prometheus/Grafana alerting stack. |
| alertmanager | Prometheus alert router | monitoring | service | karma, alerta, ntfy-sh, gotify | Alert routing, deduplication, and silencing for existing monitoring. |
| alerta | incident and alert dashboard | postgresql | service | alertmanager, karma | Alert management UI and API with database-backed history. |
| alloy | log and metric collector | - | service | loki, monitoring | Grafana Alloy collector for shipping logs and metrics. |
| attic | Nix binary cache server | - | service | postgresql, any-of(garage, rustfs, seaweedfs), monitoring | Content-addressed Nix binary cache with token auth and local or S3 storage. |
| audiobookshelf | audiobook and podcast server | - | service | media-stack | Self-hosted audiobook and podcast library server. |
| authelia | SSO and forward-auth portal | redis | service | nextcloud, forgejo, gitea, outline | Lightweight authentication and MFA portal that can use base LDAP. |
| authentik | identity provider | postgresql, redis | service | nextcloud, forgejo, gitea, keycloak | Full identity provider with web UI, workers, and OIDC/SAML support. |
| autobrr | download automation daemon | - | service | media-stack, media-downloads | Watches announce feeds and triggers downloads in existing clients. |
| avahi | mDNS service discovery | - | service | cups, saned, home-assistant, scanservjs | Local network discovery service for printers, scanners, and devices. |
| backrest | restic backup web UI | - | service | restic-rest-server, any-of(garage, rustfs, seaweedfs) | Web UI and scheduler around restic repositories; contract scope decision needed. |
| bentopdf | static PDF toolkit | - | service | stirling-pdf | Package-only static client-side PDF editing toolkit. |
| bitwarden-official | official Bitwarden stack | postgresql | service | vaultwarden, passbolt | OCI-only official Bitwarden server stack; heavier than Vaultwarden. |
| bookstack | wiki and runbook documentation | mariadb | service | nextcloud, outline, wiki-js | PHP wiki with books, chapters, and page permissions. |
| buildbot-master | Buildbot controller | postgresql | service | forgejo, gitea | Python CI controller with web UI and worker coordination. |
| buildbot-worker | Buildbot worker | buildbot-master | service | forgejo, gitea | Buildbot worker node for running CI jobs. |
| calibre-web | Calibre library web frontend | - | service | readarr, media-stack | Web frontend for browsing and downloading an existing Calibre library. |
| clickhouse | column-oriented analytics database | - | service | plausible, monitoring | Shared OLAP database for analytics services. |
| commafeed | RSS reader | - | service | miniflux, freshrss | JVM-based RSS reader with embedded storage. |
| coturn | TURN and STUN relay | - | service | nextcloud-spreed-signaling, pairdrop, matrix-synapse, headscale | NAT traversal relay for calls, WebRTC, and push-style applications. |
| cross-seed | cross-seeding automation | - | service | media-stack, media-downloads | Matches existing torrents against trackers and clients. |
| cryptpad | encrypted collaborative documents | - | service | hedgedoc | End-to-end encrypted collaborative documents with strict HTTPS/WebSocket requirements. |
| cups | CUPS print server | - | service | avahi, scanservjs | Local and network printing service with printer sharing. |
| deye-dummycloud | solar inverter cloud emulator | - | service | home-assistant, mosquitto | Local emulation service for supported Deye solar inverters. |
| docspell | document management stack | postgresql | service | documents | OCI-based document management and OCR alternative to Paperless. |
| documents | document management stack bundle | paperless, gotenberg, tika | meta | postgresql, redis, any-of(garage, rustfs, seaweedfs) | Meta bundle for Paperless with conversion and extraction helpers. |
| domoticz | home automation hub | - | service | mosquitto, home-assistant | Lightweight alternative home automation controller. |
| dovecot | IMAP and POP3 mail server | - | service | postfix, stalwart | Mail delivery and mailbox server for a self-hosted mail stack. |
| dufs | lightweight web file server | - | service | filebrowser, sftpgo | Small Rust file server with upload and WebDAV support. |
| ebusd | heating bus daemon | - | service | mosquitto, home-assistant | Reads and controls eBUS heating systems. |
| element-web | Matrix web client | - | service | matrix-synapse, matrix-tuwunel, matrix-dendrite | Static Element web client served behind the base Caddy proxy. |
| emby | media server | - | service | plex, media-stack | OCI-only proprietary media server alternative to Plex and Jellyfin. |
| ente | encrypted photo storage | postgresql | service | any-of(garage, rustfs, seaweedfs) | End-to-end encrypted photo backup and gallery stack. |
| esphome | ESP device firmware dashboard | - | service | home-assistant, mosquitto | Dashboard and compiler for ESPHome devices. |
| evcc | EV charge controller | - | service | mosquitto, home-assistant | Solar-aware EV charging controller for home energy setups. |
| factorio | Factorio dedicated server | - | service | - | Dedicated Factorio game server with direct game port. |
| filebrowser | web file manager | - | service | sftpgo, dufs | Browser-based file upload, download, and file management UI. |
| firefly-iii | personal finance manager | any-of(mariadb, postgresql) | service | firefly-iii-data-importer, actual | Full-featured personal finance and budgeting application. |
| firefly-iii-data-importer | Firefly III import companion | firefly-iii | service | - | Companion importer service for Firefly III transaction data. |
| flaresolverr | Cloudflare challenge solver | - | service | jackett, media-stack | Internal browser proxy used by indexer managers. |
| fluidd | Klipper web frontend | moonraker | service | klipper, spoolman | Alternative Klipper control web interface. |
| forgejo | lightweight Git forge | postgresql | service | forgejo-runner, woodpecker-server, authelia, keycloak | Forgejo Git hosting with packages, registries, and actions support. |
| forgejo-runner | Forgejo Actions runner | forgejo | service | woodpecker-server | CI runner for Forgejo Actions with Docker or host executors. |
| freshrss | RSS feed reader | postgresql | service | miniflux, commafeed | PHP RSS aggregator with shared database support. |
| frigate | NVR object detection server | mosquitto | service | go2rtc, home-assistant | Camera recording and object detection NVR. |
| garage | S3-compatible object storage | - | service | immich, ente, outline, paperless, attic, backrest, nextcloud | Shared S3-compatible object store for module dependencies. |
| gatus | endpoint and status monitor | - | service | ntfy-sh, gotify | Lightweight YAML-configured uptime and health checker. |
| ghostfolio | investment portfolio tracker | postgresql, redis | service | - | Privacy-focused investment and portfolio tracker. |
| gitea | lightweight Git forge | postgresql | service | gitea-actions-runner, woodpecker-server, authelia, keycloak | Gitea Git hosting and collaboration server. |
| gitea-actions-runner | Gitea Actions runner | gitea | service | woodpecker-server | Legacy-compatible Gitea Actions runner. |
| gitlab | full Git and DevOps platform | postgresql, redis | service | gitlab-runner, any-of(garage, rustfs, seaweedfs) | Heavy GitLab server with integrated registry and CI surface. |
| gitlab-runner | GitLab CI runner | gitlab | service | - | Runner for GitLab CI jobs. |
| go2rtc | camera stream gateway | - | service | frigate, home-assistant | RTSP and WebRTC camera stream gateway. |
| goatcounter | lightweight web analytics | - | service | umami, plausible | Minimal privacy-friendly analytics with embedded SQLite storage. |
| gokapi | file sharing server | - | service | pairdrop, send | Simple expiring file sharing with admin management. |
| gonic | Subsonic-compatible music server | - | service | media-stack | Lightweight music streaming server. |
| gotenberg | document conversion service | - | service | paperless, stirling-pdf | Stateless document-to-PDF conversion API. |
| gotify | push notification server | - | service | uptime-kuma, healthchecks, alertmanager, frigate | Self-hosted push notification server with application tokens. |
| graylog | log search and analysis platform | mongodb, opensearch | service | logging | Centralized log collection and analysis UI. |
| grocy | household and stock management | - | service | homebox, home-assistant | Chores, stock, shopping, and meal planning app. |
| harmonia | Nix binary cache server | - | service | any-of(garage, rustfs, seaweedfs), monitoring | Lightweight readonly Nix cache with optional signing keys. |
| headplane | Headscale web UI | headscale | service | keycloak, authelia | Web administration UI for Headscale. |
| headscale | self-hosted Tailscale control server | postgresql | service | headplane, keycloak, authelia | Self-hosted control plane for Tailscale-compatible clients. |
| healthchecks | cron and dead-man monitor | postgresql | service | ntfy-sh, gotify | Monitors scheduled jobs and backup pings with alerts. |
| hedgedoc | collaborative Markdown editor | postgresql | service | nextcloud, cryptpad | Real-time Markdown collaboration server. |
| home-assistant | home automation hub | - | service | mosquitto, zigbee2mqtt, zwave-js-ui, matter-server, esphome, node-red, frigate | Central home automation controller with integrations and dashboards. |
| home-energy | home energy stack bundle | evcc, ebusd, deye-dummycloud | meta | home-assistant, mosquitto | Meta bundle for solar, EV, and heating telemetry/control. |
| homebox | home inventory manager | postgresql | service | grocy, home-assistant | Household inventory and asset tracking app. |
| homebridge | HomeKit bridge | - | service | home-assistant, mosquitto | Bridges non-HomeKit smart devices into Apple HomeKit. |
| immich | photo and video library | postgresql, redis, any-of(garage, rustfs, seaweedfs) | service | monitoring | High-performance self-hosted photo and video backup/server stack. |
| jackett | indexer proxy | - | service | flaresolverr, media-stack, readarr | Torznab proxy for many indexers. |
| jenkins | CI automation server | - | service | forgejo, gitea | Java CI server with plugin-based pipelines. |
| karakeep | bookmark and archive manager | postgresql, meilisearch | service | any-of(garage, rustfs, seaweedfs) | Bookmark hoarding and web archiving app with search. |
| karma | Alertmanager dashboard | alertmanager | service | monitoring, ntfy-sh, gotify | Alertmanager UI for grouping, silencing, and acknowledging alerts. |
| kavita | comics and ebook server | - | service | readarr, media-stack | Reading server for comics, manga, and ebooks. |
| kener | status and uptime page | redis | service | ntfy-sh, gotify | Self-hosted status page and uptime monitor. |
| keycloak | identity and access management | postgresql | service | authelia, authentik, nextcloud, forgejo, gitea | Full OIDC/SAML identity provider with heavy Java footprint. |
| klipper | 3D printer firmware host | - | service | moonraker, mainsail, fluidd, spoolman | Klipper host service for 3D printers. |
| komga | comics and manga server | - | service | readarr, media-stack | Media server for comics, manga, and ebooks. |
| librechat | AI chat interface | mongodb, meilisearch | service | ollama, local-ai | Multi-provider chat UI for local and remote LLM APIs. |
| linkding | bookmark manager | - | service | postgresql | Lightweight bookmark manager with optional PostgreSQL support. |
| linkwarden | bookmark and archive manager | postgresql | service | any-of(garage, rustfs, seaweedfs) | Collaborative bookmark manager with page archiving. |
| local-ai | local AI server | - | service | ollama, open-webui, librechat | Package-only local AI API server. |
| logging | logging stack bundle | loki, alloy | meta | monitoring, any-of(garage, rustfs, seaweedfs) | Meta bundle for Loki log storage with Alloy collection. |
| loki | log aggregation store | - | service | alloy, monitoring, any-of(garage, rustfs, seaweedfs) | Grafana Loki log store for existing monitoring. |
| maddy | all-in-one mail server | - | service | dovecot, postfix, stalwart | Small-footprint SMTP and IMAP mail server. |
| mainsail | Klipper web frontend | moonraker | service | klipper, spoolman | Klipper control web frontend. |
| mariadb | shared MariaDB host | - | service | firefly-iii, bookstack, photoprism, seafile, grocy | Shared MariaDB database host for module dependencies. |
| matrix-dendrite | Matrix homeserver | postgresql | service | element-web, coturn | Go-based Matrix homeserver alternative. |
| matrix-synapse | Matrix homeserver | postgresql, redis | service | element-web, coturn | Reference Matrix homeserver with federation and bridges. |
| matrix-tuwunel | Matrix homeserver | - | service | element-web, coturn | Lightweight Rust Matrix homeserver with embedded storage. |
| matrix-bridge-discord | Matrix Discord bridge | matrix-synapse | service | element-web | Appservice bridge between Discord and Matrix. |
| matrix-bridge-signal | Matrix Signal bridge | matrix-synapse | service | element-web | Appservice bridge between Signal and Matrix. |
| matrix-bridge-whatsapp | Matrix WhatsApp bridge | matrix-synapse | service | element-web | Appservice bridge between WhatsApp and Matrix. |
| matter-server | Matter controller service | - | service | home-assistant | Python Matter server for smart-home devices. |
| mealie | recipe manager | postgresql | service | tandoor-recipes | Self-hosted recipe collection and meal planner. |
| media-automation | media automation bundle | media-stack, jackett, flaresolverr, autobrr, cross-seed, recyclarr, unpackerr | meta | media-downloads, media-movies, media-shows, media-music | Meta bundle for media acquisition and cleanup add-ons. |
| meilisearch | full-text search service | - | service | karakeep, librechat, typesense | Shared lightweight search backend. |
| memcached | shared memory cache | - | service | redis, nextcloud | Shared in-memory cache for applications. |
| memos | lightweight notes | - | service | trilium, silverbullet | Short-form personal notes and memos server. |
| microbin | pastebin and file sharing | - | service | privatebin, yopass | Small pastebin with optional password protection. |
| minecraft-server | Minecraft server | - | service | - | Dedicated Minecraft server with direct game port. |
| miniflux | RSS feed reader | postgresql | service | freshrss, commafeed | Minimal RSS reader backed by PostgreSQL. |
| mongodb | shared MongoDB host | - | service | graylog, librechat | Shared document database host for module dependencies. |
| moonraker | Klipper API server | klipper | service | mainsail, fluidd, spoolman | API and websocket layer for Klipper. |
| mosquitto | MQTT broker | - | service | home-assistant, zigbee2mqtt, zwave-js-ui, frigate, esphome, node-red, evcc, ebusd | Shared MQTT message broker for home automation and telemetry. |
| motioneye | camera web frontend | - | service | go2rtc, frigate | Motion camera web UI and recorder. |
| navidrome | music streaming server | - | service | media-stack | Subsonic-compatible music server for large libraries. |
| ncps | Nix binary cache proxy | - | service | attic, harmonia, monitoring | Pull-through Nix binary cache proxy. |
| netbird | overlay network control stack | postgresql, redis | service | keycloak, authelia | NetBird client and server component integration with package-only server pieces. |
| nextcloud-addons | Nextcloud add-ons bundle | nextcloud, nextcloud-notify-push, nextcloud-whiteboard-server, nextcloud-spreed-signaling, coturn | meta | redis | Meta bundle for push, whiteboard, and Talk signaling add-ons. |
| nextcloud-notify-push | Nextcloud push notifications | nextcloud | service | redis | Push notification backend for existing Nextcloud. |
| nextcloud-spreed-signaling | Nextcloud Talk signaling backend | nextcloud, coturn | service | redis | High-performance signaling backend for Nextcloud Talk. |
| nextcloud-whiteboard-server | Nextcloud whiteboard backend | nextcloud | service | - | Whiteboard backend service for existing Nextcloud. |
| node-red | flow automation service | - | service | home-assistant, mosquitto | Visual flow automation server for home and integrations. |
| ntfy-sh | push notification server | - | service | uptime-kuma, healthchecks, alertmanager, frigate | HTTP/WebSocket push notification service for alerts. |
| nvr | NVR stack bundle | frigate, go2rtc, mosquitto | meta | home-assistant | Meta bundle for Frigate with stream gateway and MQTT. |
| nzbget | Usenet download client | - | service | media-stack, media-downloads | Usenet download client with web UI. |
| ollama | local LLM runtime | - | service | open-webui, librechat, local-ai | Local model serving runtime with an HTTP API. |
| open-webui | LLM web interface | ollama | service | librechat, local-ai | Browser interface for Ollama and compatible LLM APIs. |
| opensearch | search and log index | - | service | opensearch-dashboards, graylog, logging | OpenSearch server for log/index workloads. |
| opensearch-dashboards | OpenSearch web UI | opensearch | service | graylog | Dashboard UI for OpenSearch. |
| outline | team wiki | postgresql, redis | service | any-of(garage, rustfs, seaweedfs), keycloak, authelia | Modern team knowledge base with S3-compatible storage. |
| pairdrop | local file transfer | coturn | service | - | WebRTC file transfer service for local networks. |
| paperless | document management stack core | postgresql, redis | service | gotenberg, tika, any-of(garage, rustfs, seaweedfs) | Paperless-ngx document ingestion, OCR, and search. |
| passbolt | password manager | mariadb | service | vaultwarden, bitwarden-official | OCI-only team password manager with GPG-based secrets. |
| photoprism | photo management server | - | service | mariadb, any-of(garage, rustfs, seaweedfs) | Alternative AI-assisted photo management server. |
| plausible | privacy web analytics | postgresql, clickhouse | service | - | Lightweight privacy-focused web analytics with ClickHouse. |
| plex | media server | - | service | media-stack, tdarr | Unfree media server with direct client ports and Plex account auth. |
| postfix | SMTP mail server | - | service | dovecot, stalwart | SMTP server for self-hosted mail delivery and submission. |
| postgresql | shared PostgreSQL host | - | service | immich, paperless, outline, keycloak, headscale, plausible, firefly-iii | Shared PostgreSQL database host for module dependencies. |
| printing | printing and scanning bundle | cups, avahi, saned, scanservjs | meta | - | Meta bundle for CUPS, SANE, mDNS, and web scanning. |
| privatebin | encrypted pastebin | - | service | yopass, microbin | Client-side encrypted pastebin with configurable storage. |
| qdrant | vector database | - | service | ollama, open-webui, local-ai | Vector search database for AI/RAG workloads. |
| readarr | book acquisition manager | - | service | media-stack, media-downloads, kavita, komga, calibre-web | Book-focused *arr automation service. |
| recyclarr | TRaSH profile sync | - | service | media-stack, media-movies, media-shows | Synchronizes quality profiles and custom formats for Radarr/Sonarr. |
| redis | shared Redis/Valkey cache | - | service | immich, nextcloud, outline, authelia, kener, healthchecks, paperless, yopass, matrix-synapse, plausible, ghostfolio, netbird | Shared cache and queue host with optional Valkey package override. |
| resilio-sync | continuous file sync | - | service | syncthing, seafile | Unfree proprietary file synchronization alternative to Syncthing. |
| restic-rest-server | Restic repository server | - | service | backrest, zerobyte, any-of(garage, rustfs, seaweedfs) | Standalone REST backend for restic repositories. |
| rustfs | S3-compatible object storage | - | service | immich, ente, outline, paperless, attic, backrest, nextcloud | Alternative S3 object store with built-in console. |
| sabnzbd | Usenet download client | - | service | media-stack, media-downloads, readarr | Usenet download client with web UI. |
| saned | SANE scanner daemon | - | service | avahi, scanservjs | Local network scanner access service. |
| scanservjs | scanner web UI | saned | service | avahi, cups | Web frontend for SANE scanners. |
| seaweedfs | S3-compatible object storage | - | service | immich, ente, outline, paperless, attic, backrest, nextcloud | Package-only distributed S3/filer alternative to Garage and RustFS. |
| send | file sharing service | redis | service | pairdrop, gokapi | Simple expiring file sharing service. |
| seafile | file sync and share | mariadb, memcached | service | syncthing, resilio-sync | OCI-based file sync and share alternative to Nextcloud. |
| sftpgo | SFTP and file transfer server | - | service | filebrowser, dufs | Web admin and SFTP/WebDAV/FTP transfer server. |
| silverbullet | Markdown knowledge base | - | service | memos, trilium | Filesystem-backed Markdown note and knowledge server. |
| smart-home | smart-home stack bundle | home-assistant, mosquitto, zigbee2mqtt, zwave-js-ui, matter-server, esphome, node-red | meta | frigate, go2rtc, homebridge, evcc, ebusd | Meta bundle for the Home Assistant smart-home stack. |
| spoolman | filament inventory manager | - | service | moonraker, klipper | Filament spool inventory and usage tracker for 3D printing. |
| stalwart | all-in-one mail and collaboration server | - | service | dovecot, postfix, maddy | Modern all-in-one mail server with JMAP and web admin. |
| stirling-pdf | PDF editing and conversion toolkit | - | service | paperless, gotenberg | Web PDF toolkit for merge, split, OCR, and conversion. |
| syncthing | continuous file synchronization | - | service | resilio-sync, seafile | Peer-to-peer file sync daemon with web UI. |
| tandoor-recipes | recipe manager | postgresql | service | mealie | Recipe manager and meal planner alternative to Mealie. |
| tdarr | distributed media transcoding | - | service | media-stack, media-jellyfin, plex | Distributed media transcoding and library optimization. |
| teedy | document management | postgresql | service | docspell, paperless | OCI-based document management alternative. |
| terraria | Terraria dedicated server | - | service | - | Dedicated Terraria game server with direct game port. |
| tika | document text extraction API | - | service | paperless, gotenberg | Apache Tika extraction service used by document workflows. |
| transmission | torrent client | - | service | media-stack, media-downloads, readarr | Lightweight torrent client with web UI. |
| trilium | hierarchical notes server | - | service | memos, silverbullet | Rich hierarchical note-taking server. |
| typesense | search engine | - | service | meilisearch, qdrant | Shared full-text search backend alternative to Meilisearch. |
| umami | web analytics | postgresql | service | plausible, goatcounter | Lightweight privacy-friendly web analytics. |
| unpackerr | archive extraction daemon | - | service | media-stack, media-downloads | Extracts completed downloads for *arr applications. |
| uptime-kuma | uptime and status monitor | - | service | ntfy-sh, gotify | Self-hosted uptime monitor and status page. |
| vaultwarden | password manager | - | service | postgresql, passbolt, bitwarden-official | Lightweight Bitwarden-compatible password vault. |
| voice-assistant | local voice assistant stack | wyoming-piper, wyoming-faster-whisper, wyoming-openwakeword, wyoming-satellite | meta | home-assistant | Meta bundle for local wakeword, STT, TTS, and satellite services. |
| wiki-js | wiki server | postgresql | service | outline, bookstack | Node.js wiki with admin UI and database-backed pages. |
| woodpecker-agent | Woodpecker CI agent | woodpecker-server | service | forgejo, gitea, gitlab | CI agent for Woodpecker pipelines. |
| woodpecker-server | Woodpecker CI server | postgresql | service | forgejo, gitea, gitlab | SCM-integrated CI server with web UI. |
| wyoming-faster-whisper | local speech-to-text service | - | service | home-assistant, wyoming-satellite | Faster-Whisper STT service for Home Assistant Assist. |
| wyoming-openwakeword | wakeword detection service | - | service | home-assistant, wyoming-satellite | OpenWakeWord wakeword detection service. |
| wyoming-piper | local text-to-speech service | - | service | home-assistant, wyoming-satellite | Piper TTS service for Home Assistant Assist. |
| wyoming-satellite | voice satellite service | - | service | wyoming-piper, wyoming-faster-whisper, wyoming-openwakeword, home-assistant | Server-side satellite endpoint for local voice assistants. |
| yopass | one-time secret sharing | redis | service | privatebin, microbin | Client-side encrypted one-time secret sharing service. |
| zerobyte | backup automation web UI | - | service | restic-rest-server, any-of(garage, rustfs, seaweedfs) | Restic-based backup automation UI; contract scope decision needed. |
| zerotierone | overlay network client | - | service | headscale, netbird | ZeroTier overlay network agent and local controller. |
| zigbee2mqtt | Zigbee bridge | mosquitto | service | home-assistant | Zigbee to MQTT bridge for smart-home devices. |
| zwave-js-ui | Z-Wave control UI | mosquitto | service | home-assistant | Z-Wave JS web UI and MQTT integration. |
