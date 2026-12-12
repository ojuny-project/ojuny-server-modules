# Office

`office` is a service module for `ojuny-modular-server`. It runs Collabora
Online and connects it to Nextcloud document editing.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `nextcloud`

The dependency page is installed automatically. Office requires Nextcloud to be
enabled.

## Install and enable

```console
server-modules install ojuny-server-modules:office
```

Enable Nextcloud first, then enable Office on its page and rebuild.

## Ports and DNS

- Loopback port: `9980`.
- Internal name: `collabora.<server-hostname>.<domain>`.
- Exposure: `proxy` through Caddy.

## Data

Collabora keeps its state in the default `services.collabora-online` state
directory. No path is added to a backup set.

## Secrets

No secret is stored in the page or the metadata. The WOPI configuration reads
the Nextcloud URL and the generated LDAP admin password from files outside the
flake.

## Remove

```console
server-modules remove ojuny-server-modules:office
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- Only Nextcloud is supported as the document host.
