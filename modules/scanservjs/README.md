# ScanServJS

`scanservjs` is a service module for `ojuny-modular-server`. It runs the
ScanServJS web frontend for SANE scanners and exposes the scanning UI through
the service registry.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `saned`

The dependency page is installed automatically. It provides network scanner
access; ScanServJS can also scan local scanner hardware through SANE.

## Integration

- `avahi` for mDNS scanner and service discovery.
- `cups` for printing and scan-to-print workflows.

## Install and enable

```console
server-modules install ojuny-server-modules:scanservjs
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Web port: `8090` on loopback when proxied.
- Internal name: `scanservjs.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.

## Data

- State directory: `/var/lib/ojuny/scanservjs`.
- Scanned images, previews and device metadata live under the state directory.
- Set `scannerHost` to a `saned` host to configure the SANE network backend in
  `/etc/sane.d/net.conf`.

## Secrets

No secret is stored in the page or the metadata. Network scanner access is
controlled by the `saned` host configuration.

## Remove

```console
server-modules remove ojuny-server-modules:scanservjs
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- Scanner drivers come from the SANE backends enabled by the base system.
