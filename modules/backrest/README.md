# Backrest

`backrest` is a service module for `ojuny-modular-server`. It runs Backrest, a
web UI and scheduler around restic repositories.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Integrations

- `restic-rest-server`
- `garage`, `rustfs`, or `seaweedfs` (S3 repositories)

## Install and enable

```console
server-modules install ojuny-server-modules:backrest
```

Enable the page and rebuild. Create the initial Backrest login and configure
repositories and plans in the web UI.

## Ports and DNS

- Port: `9898`.
- Internal name: `backrest.<server-hostname>.<domain>`.
- Exposure: `proxy` by default or `direct`.

## Data

- Backrest configuration, operation log and authentication secret:
  `/var/lib/backrest`.
- Backrest cache: `/var/cache/backrest`.
- Backup source and repository paths are managed through Backrest itself; the
  module does not create a backup set or backup path.

## Secrets

Backrest generates its own JWT auth secret in its data directory. Repository
passwords and cloud credentials are kept in Backrest's configuration file or
environment outside the flake.

## Remove

```console
server-modules remove ojuny-server-modules:backrest
```

Disable the page first and rebuild.

## Limits

- No backup field in the registry.
- No Docker page dependency.
- Provides the restic binary from nixpkgs; Backrest does not download a managed
  restic binary.
