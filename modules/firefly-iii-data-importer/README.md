# Firefly III Data Importer

`firefly-iii-data-importer` is a service module for `ojuny-modular-server`. It
runs the companion import web application for an existing Firefly III
instance.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `firefly-iii`

The dependency page is installed automatically. Firefly III must be enabled.

## Install and enable

```console
server-modules install ojuny-server-modules:firefly-iii-data-importer
```

Enable Firefly III first, then enable the importer page and rebuild.

## Ports and DNS

- Web port: `8092`.
- Internal name: `firefly-importer.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.

## Data

Importer state lives in `/var/lib/ojuny/firefly-iii-data-importer`.

## Secrets

Create a Firefly III personal access token and store it in a file outside the
flake, then set `access_token_file` to its path. Do not put the token in the
page or metadata.

## Remove

```console
server-modules remove ojuny-server-modules:firefly-iii-data-importer
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- The importer connects to the Firefly III URL derived from the `firefly-iii`
  module unless `firefly_url` is set explicitly.
