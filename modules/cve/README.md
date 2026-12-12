# CVE scanner

`cve` is a service module for `ojuny-modular-server`. It runs the CVE scanner
worker and its web panel, and exposes the panel through the core proxy.

## Required repositories

- `ojuny-server-modules`

The base server must also provide the `nix-cve` NixOS module. The module sets
`services.nix-cve`; it does not copy that backend into this repository.

## Dependencies

None.

## Install and enable

```console
server-modules install ojuny-server-modules:cve
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Loopback panel port: `8789`.
- Internal name: `cve.<server-hostname>.<domain>`.
- Exposure: `proxy`, LAN-only by default.

## Data

The scanner keeps its database in the `services.nix-cve` state directory. No
path is added to a backup set.

## Secrets

The panel authenticates against local accounts through PAM. No password is
stored in the page or the metadata.

## Remove

```console
server-modules remove ojuny-server-modules:cve
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- The base server must import the `nix-cve` flake module before the page can be
  enabled.
