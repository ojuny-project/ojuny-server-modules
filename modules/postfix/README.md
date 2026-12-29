# Postfix

`postfix` is a service module for `ojuny-modular-server`. It runs the Postfix
SMTP server for mail delivery and optional client submission.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Integrations

- `dovecot`
- `stalwart`

## Install and enable

```console
server-modules install ojuny-server-modules:postfix
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- SMTP port: `25`.
- Optional submission ports: `587` and `465`.
- Default exposure is `local`; `vpn-only` and `direct` are available.
- Ports are opened in the firewall only when `open_firewall` is enabled.

## Data

Postfix keeps its queue and configuration state in the NixOS Postfix state
directory and generated configuration under `/var/lib/postfix`.

## Secrets

Postfix does not store passwords in the flake. When submission is enabled, set
`tls_cert_file` and `tls_key_file` to certificate paths outside the flake. Relay
credentials belong in a separate SASL configuration outside the flake.

## Remove

```console
server-modules remove ojuny-server-modules:postfix
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- Submission requires TLS certificate and key files.
