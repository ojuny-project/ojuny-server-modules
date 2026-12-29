# Stirling PDF

`stirling-pdf` is a service module for `ojuny-modular-server`. It runs the
free Stirling PDF web toolkit for merging, splitting, OCR and converting PDFs
and exposes it through the reverse proxy.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Integration

- `paperless` and `gotenberg` form document processing workflows alongside
  Stirling PDF.

## Install and enable

```console
server-modules install ojuny-server-modules:stirling-pdf
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Loopback HTTP port: `8083`.
- Internal name: `stirling-pdf.<server-hostname>.<domain>`.
- Exposure: `proxy` through the reverse proxy.

## Data

- Stirling PDF keeps its working state under `/var/lib/stirling-pdf` and its
  temporary files under the service runtime and cache directories.
- The module uses the MIT-only `stirling-pdf-free` package.

## Secrets

No secret is stored in the page or the metadata. When login is enabled, supply
initial credentials and extra settings through an environment file outside the
flake and point `environmentFile` at it.

## Remove

```console
server-modules remove ojuny-server-modules:stirling-pdf
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- The proprietary Stirling PDF feature set is not included.
