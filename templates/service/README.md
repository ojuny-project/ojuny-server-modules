# <name>

`<id>` is a service module for `ojuny-modular-server`.

## Required repositories

- `<repo>`

## Dependencies

None.

## Install and enable

```console
server-modules install <repo>:<id>
```

Set the enable switch on the installed page to `true` and rebuild.

## Ports and DNS

Set `ojuny.services.<name>.port` and `hostName` in `factories/<id>.nix`. The
registry derives the DNS record, the proxy host and the firewall entry from it.

## Data

Document every persistent path here.

## Secrets

Do not put a secret in a page or in `metadata.json`. Use a secret file or an
environment file outside the flake.

## Remove

```console
server-modules remove <repo>:<id>
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
