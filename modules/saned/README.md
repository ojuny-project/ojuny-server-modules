# SANE scanner daemon

`saned` is a service module for `ojuny-modular-server`. It runs the SANE
network scanner daemon so scanners attached to this host are available to remote
clients.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Integrations

- `avahi`
- `scanservjs`

## Install and enable

```console
server-modules install ojuny-server-modules:saned
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- SANE scanner protocol port: `6566`.
- Registered as a local TCP service.
- Firewall port 6566 is opened by default and can be disabled.
- Add client networks to `allowed_networks` so remote hosts are accepted by
  `saned.conf`.

## Data

SANE configuration is generated under `/etc/sane.d`. No persistent application
data directory is created. Scanner access uses the `scanner` group and the SANE
udev rules provided by NixOS.

## Secrets

No secret is stored in the page or metadata.

## Remove

```console
server-modules remove ojuny-server-modules:saned
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- Remote clients must be listed in `allowed_networks`.
