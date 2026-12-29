# Recyclarr

`recyclarr` is a service module for `ojuny-modular-server`. It runs Recyclarr
on a systemd timer to synchronize TRaSH quality profiles and custom formats with
Radarr and Sonarr.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Integrations

- `media-stack`
- `media-movies`
- `media-shows`

## Install and enable

```console
server-modules install ojuny-server-modules:recyclarr
```

Enable the module on the installed page, point the Radarr and Sonarr URLs and
config files at the running instances, and rebuild.

## Ports and DNS

Recyclarr has no network listener and is registered as a local, portless service.

## Data

- Recyclarr state: `/var/lib/recyclarr`.
- Extracted API keys: `/var/lib/ojuny/recyclarr`.

## Secrets

`ojuny-recyclarr-secrets.service` reads the API keys from the configured
Servarr `config.xml` files before each sync and passes them to Recyclarr as
systemd credentials. No API key is stored in the flake.

## Remove

```console
server-modules remove ojuny-server-modules:recyclarr
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- At least one target must be enabled.
