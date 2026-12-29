# Harmonia

`harmonia` is a service module for `ojuny-modular-server`. It runs the
lightweight read-only Harmonia Nix binary cache with optional signing keys.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Install and enable

```console
server-modules install ojuny-server-modules:harmonia
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Port: `5000`.
- Internal name: `harmonia.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.
- Cache info: `/nix-cache-info`.

Add the cache URL as a Nix substituter on clients and configure its public key
when `signKeyPath` is used.

## Data

Harmonia serves the host Nix store and keeps no separate cache database. It
uses socket activation and serves store paths read-only.

## Secrets

No secret is stored in the flake. Set `signKeyPath` to a Nix secret signing key
file outside the flake when the cache should sign its NARs.

## Remove

```console
server-modules remove ojuny-server-modules:harmonia
```

Disable the page first and rebuild. Remove the cache from client substituters
and trusted keys.

## Limits

- No backup field.
- No Docker page dependency.
- Optional object storage integration (`garage`, `rustfs` or `seaweedfs`) and
  monitoring integration are not configured automatically.
