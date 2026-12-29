# Gotenberg

`gotenberg` is a service module for `ojuny-modular-server`. It runs a
stateless document-to-PDF conversion API with Chromium and LibreOffice.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Install and enable

```console
server-modules install ojuny-server-modules:gotenberg
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Port: `3001`.
- Internal name: `gotenberg.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.
- Health endpoint: `/health`.

## Data

Gotenberg is stateless and keeps no persistent conversion data.

## Secrets

HTTP basic authentication is disabled by default. To enable it, set
`enableBasicAuth` and point `environmentFile` at a systemd environment file
outside the flake containing `GOTENBERG_API_BASIC_AUTH_USERNAME` and
`GOTENBERG_API_BASIC_AUTH_PASSWORD`.

## Remove

```console
server-modules remove ojuny-server-modules:gotenberg
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- Remote `downloadFrom` conversion requests are rejected by default and can be
  enabled with `disableDownloadFrom = false`.
- Optional Paperless and Stirling PDF integration is not configured
  automatically.
