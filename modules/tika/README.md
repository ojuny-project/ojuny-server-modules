# Apache Tika

`tika` is a service module for `ojuny-modular-server`. It runs the Apache Tika
document text extraction API for document management and conversion workflows.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Integration

- `paperless` can use Tika for document text extraction.
- `gotenberg` pairs with Tika for conversion and extraction pipelines.

## Install and enable

```console
server-modules install ojuny-server-modules:tika
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Loopback HTTP port: `9998`.
- The service is registered local-only and is not published by the reverse
  proxy or DNS.

## Data

- Tika runs as a dynamic user with state and cache under its service runtime
  directories. It stores no documents; extracted text is returned directly.

## Secrets

No secret is stored in the page or the metadata. Tika is exposed only on the
local interface.

## Remove

```console
server-modules remove ojuny-server-modules:tika
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- OCR support is controlled by `enableOcr`; no custom Tika configuration file
  is exposed.
