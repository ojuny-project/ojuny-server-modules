# Element Web

`element-web` is a service module for `ojuny-modular-server`. It serves the
Element Matrix web client as a static site behind an internal nginx front and
the base Caddy reverse proxy.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None. When one of `matrix-synapse`, `matrix-tuwunel` or `matrix-dendrite` is
enabled, its host name and server name are used automatically unless overridden
on the page.

## Install and enable

```console
server-modules install ojuny-server-modules:element-web
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Loopback port: `8086`.
- Internal name: `element.<server-hostname>.<domain>`.
- Exposure: `proxy` through Caddy.

Set `publicHost` to serve a public FQDN with the public TLS certificate.

## Data

No persistent application data is stored on the server; Element keeps user
settings in the browser.

## Secrets

No secret is stored in the page or metadata. The generated Element
configuration embeds only the Matrix homeserver URL and server name.

## Remove

```console
server-modules remove ojuny-server-modules:element-web
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- Element should be served on a different host name from the homeserver.
