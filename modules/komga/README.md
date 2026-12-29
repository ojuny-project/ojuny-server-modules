# Komga

`komga` is a service module for `ojuny-modular-server`. It runs Komga as a
media server for comics, manga, and ebooks.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None. Optional integrations include `readarr` and `media-stack`.

## Install and enable

```console
server-modules install ojuny-server-modules:komga
```

Enable the module on the installed page and rebuild. Add libraries through the
Komga web interface.

## Ports and DNS

- Port: `8083`.
- Internal name: `komga.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.

## Data

- State and configuration: `/var/lib/ojuny/komga`.

## Secrets

No secret is stored in the page or metadata. Komga accounts and sessions are
stored in its state directory.

## Remove

```console
server-modules remove ojuny-server-modules:komga
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- Libraries are managed through the Komga web interface.
