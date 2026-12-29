# Stalwart

`stalwart` is a service module for `ojuny-modular-server`. It runs the Stalwart
all-in-one mail and collaboration server with a web admin listener, SMTP,
submission and IMAP listeners.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Integration

- `dovecot`, `postfix` and `maddy` are alternative or companion mail services.

## Install and enable

```console
server-modules install ojuny-server-modules:stalwart
```

Enable the module on the installed page and rebuild. Configure the mail domain,
accounts and TLS certificates through the Stalwart web admin.

## Ports and DNS

- Web admin: `8084` on loopback, internal name
  `stalwart.<server-hostname>.<domain>`, exposure `proxy`.
- SMTP: `25`; submission: `587`; IMAP: `143`.
- The mail ports are opened in the firewall when `openFirewall` is enabled.

## Data

- Data directory: `/var/lib/ojuny/stalwart`.
- Mailboxes, configuration and RocksDB indexes live under the data directory.

## Secrets

No secret is stored in the page or the metadata. Mail account credentials and
TLS material are managed in the Stalwart data directory or through its web
admin.

## Remove

```console
server-modules remove ojuny-server-modules:stalwart
```

Disable the page first and rebuild. Remove the data directory separately when
mailboxes are no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- TLS certificates and DNS records for mail domains are configured separately.
- Only plain SMTP, submission and IMAP listeners are declared by default; add
  TLS listeners in Stalwart after supplying certificates.
