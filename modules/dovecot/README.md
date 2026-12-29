# Dovecot

`dovecot` is a service module for `ojuny-modular-server`. It runs Dovecot as
the IMAP and POP3 mailbox server for a self-hosted mail stack.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None. When Postfix is enabled, Dovecot adds an LMTP socket owned by the
`postfix` user for local mail delivery. Stalwart and Maddy are alternative mail
stacks.

## Install and enable

```console
server-modules install ojuny-server-modules:dovecot
```

Enable the module on the installed page and rebuild. Accounts authenticate
through the system `dovecot2` PAM service.

## Ports and DNS

- IMAP: `143`, IMAPS: `993`.
- POP3: `110`, POP3S: `995`.
- DNS label: `dovecot`.
- Exposure: `direct` by default; `local` keeps the firewall closed.

## Data

- Maildir root: `/var/vmail`, with one directory per system user.
- The `vmail` user and group own the mail directory.
- Dovecot runtime state is kept under `/var/lib/dovecot`.

## Secrets

Authentication uses system PAM accounts. No secret is stored in the page or
metadata. TLS certificates are expected to be supplied by the mail stack or
base configuration.

## Remove

```console
server-modules remove ojuny-server-modules:dovecot
```

Disable the page first and rebuild. Mail directories remain in `/var/vmail`.

## Limits

- No backup field.
- No Docker page dependency.
- Mailbox accounts are system users; a virtual user database is not configured.
- No web interface is provided.
