# CryptPad

`cryptpad` is a service module for `ojuny-modular-server`. It runs CryptPad for
end-to-end encrypted collaborative documents, sheets and whiteboards with an
internal nginx front for the HTTP and websocket ports.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None. Hedgedoc is an alternative collaborative Markdown editor.

## Install and enable

```console
server-modules install ojuny-server-modules:cryptpad
```

Enable the module on the installed page and rebuild. For public deployments set
`publicHost` so CryptPad's unsafe origin uses the TLS URL served by Caddy.

## Ports and DNS

- Loopback front port: `3000`.
- Internal CryptPad HTTP port: `3001`.
- Internal CryptPad websocket port: `3003`.
- Internal name: `cryptpad.<server-hostname>.<domain>`.
- Exposure: `proxy` through Caddy with websocket upgrades enabled.

## Data

- CryptPad state: `/var/lib/cryptpad`.

## Secrets

CryptPad generates user-side encryption keys in the browser and stores its
server state locally. No secret is stored in the page or metadata. Admin
signing keys and sandbox origins are configured through the factory settings.

## Remove

```console
server-modules remove ojuny-server-modules:cryptpad
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- Browsers require a secure context for full cryptographic features; use HTTPS
  through `publicHost` outside localhost.
- Public instances should configure a separate `safeOrigin`.
