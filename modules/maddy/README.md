# Maddy

`maddy` is a service module for `ojuny-modular-server`. It runs Maddy as an
all-in-one SMTP and IMAP mail server with local mailbox storage.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None. Optional integrations include `dovecot`, `postfix`, and `stalwart`.

## Install and enable

```console
server-modules install ojuny-server-modules:maddy
```

Enable the module on the installed page and rebuild. Set the real mail hostname,
primary domain, and local domains before accepting external mail.

## Ports and DNS

- SMTP: `25/tcp`.
- Submission: `587/tcp`.
- IMAP: `143/tcp`.

Configure MX and SPF records for `primaryDomain` and point them at the host. TLS
is enabled when both `tlsCertFile` and `tlsKeyFile` are set.

## Data

- Maddy configuration and state: `/etc/maddy` and `/var/lib/maddy`.
- Local mailbox SQLite storage lives in `/var/lib/maddy`.

## Secrets

No secret is stored in the page or metadata. Create mailbox accounts and
passwords with `maddyctl` or supply a systemd environment file through
`services.maddy.secrets`. TLS keys are referenced by path at runtime.

## Remove

```console
server-modules remove ojuny-server-modules:maddy
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- Without explicit TLS certificate files, Maddy runs the minimal unencrypted
  upstream configuration for local testing only.
