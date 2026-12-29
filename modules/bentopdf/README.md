# BentoPDF

`bentopdf` is a service module for `ojuny-modular-server`. It serves the
client-side BentoPDF PDF editing toolkit as a static site through an internal
nginx virtual host.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Integrations

- `stirling-pdf`

## Install and enable

```console
server-modules install ojuny-server-modules:bentopdf
```

Enable the page and rebuild.

## Ports and DNS

- Port: `8097`.
- Internal name: `bentopdf.<server-hostname>.<domain>`.
- Exposure: `proxy` by default or `direct`.

## Data

BentoPDF is a static client-side application. PDF files are processed in the
browser and are not uploaded to the server.

## Secrets

No credentials are used by the static toolkit.

## Remove

```console
server-modules remove ojuny-server-modules:bentopdf
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- Uses a local nginx virtual host for static files; the core reverse proxy
  remains the entry point for `proxy` exposure.
