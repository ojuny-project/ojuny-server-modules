# <name>

`<id>` is a reusable module for `ojuny-modular-server`. Each instance gets its
own page, flake module, option namespace and `ojuny.services` entry.

## Required repositories

- `<repo>`

## Dependencies

None.

## Install and enable

```console
server-modules install <repo>:<id> --instance proxy1
server-modules install <repo>:<id> --instance proxy2
```

The instance name must match `[a-z][a-z0-9_]*`. The default instance in
`metadata.json` is `proxy1`.

## Ports and DNS

Each instance registers its own service with a distinct `port` and `hostName`.

## Data

Document every persistent path here.

## Secrets

Do not put a secret in a page or in `metadata.json`.

## Remove

```console
server-modules remove <repo>:<id> --instance proxy1
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- The instance name is the only dynamic option path segment.
