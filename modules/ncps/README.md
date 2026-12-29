# ncps

`ncps` is a service module for `ojuny-modular-server`. It runs ncps, a
pull-through Nix binary cache proxy with a local SQLite database and optional
S3-compatible or local cache storage.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None. The optional `attic`, `harmonia` and `monitoring` modules can provide an
upstream cache or monitoring, for example by pointing `upstreamUrls` at
Harmonia.

## Install and enable

```console
server-modules install ojuny-server-modules:ncps
```

Enable the module on the installed page and rebuild. Point clients at the
published cache URL and add the generated public key to
`nix.settings.trusted-public-keys`.

## Ports and DNS

- HTTP port: `8501`.
- Internal name: `ncps.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.
- Health endpoint: `/healthz`.

## Data

- Local storage and SQLite database: `dataDir`, defaulting to
  `/var/lib/ojuny/ncps`.
- The cache signing key is generated in `/var/lib/ncps` by services.ncps unless
  replaced.

## Secrets

An optional read token can be supplied through `tokenFile` outside the flake.
The cache signing key is generated locally by the service on first start. No
secret is stored in the page or the metadata.

## Remove

```console
server-modules remove ojuny-server-modules:ncps
```

Disable the page first and rebuild. Remove the cache directory separately when
it is no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- The module uses local storage; S3 storage options remain available through
  the base ncps module.
