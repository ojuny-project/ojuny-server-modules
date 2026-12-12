# Nginx

`nginx` is a reusable module for `ojuny-modular-server`. Each instance gets its
own page, flake module, option namespace and `ojuny.services` entry. An instance
serves a static root or proxies an upstream over HTTP behind the core Caddy
proxy.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Install and enable

```console
server-modules install ojuny-server-modules:nginx --instance proxy1
server-modules install ojuny-server-modules:nginx --instance proxy2
```

The instance name must match `[a-z][a-z0-9_]*`. The default instance in
`metadata.json` is `proxy1`. Enable each page separately and rebuild.

## Ports and DNS

Every instance registers its own service with the default host name equal to
the instance name. Set a different `port` for every enabled instance. The
default port is `8080`, and the listener is HTTP on `127.0.0.1`. Caddy is the
public entry point.

## Settings

- `staticRoot`: directory served as the site root.
- `proxyUpstream`: upstream URL. When set, `/` is proxied to it.
- An instance needs at least one of the two settings.

## Data

A static root is a path outside the flake. The page does not create or copy it.

## Secrets

No secret is stored in the page or the metadata.

## Remove

```console
server-modules remove ojuny-server-modules:nginx --instance proxy1
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- The instance name is the only dynamic option path segment.
- Two enabled instances must not share a port.
