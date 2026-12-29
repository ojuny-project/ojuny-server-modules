# Printing and scanning

`printing` is a meta-module for `ojuny-modular-server`. It has no page, factory
or option path. Install and ensure install its members and their missing
dependencies.

## Required repositories

- `ojuny-server-modules`

## Dependencies and members

The bundle members are local module IDs:

- `cups`
- `avahi`
- `saned`
- `scanservjs`

Optional integrations: none.

## Install and enable

```console
server-modules ensure ojuny-server-modules:printing
```

`install` on a meta-module runs the same ensure operation. It installs every
missing member page and every missing dependency, then leaves current member
pages untouched. Enable each member on its own page and rebuild.

## Ports and DNS

Every member page registers its own service. See the `cups`, `avahi`, `saned`
and `scanservjs` README files.

## Data and secrets

Every member page owns its data paths and secrets.

## Remove

A meta-module has no page. Remove the member pages individually:

```console
server-modules remove ojuny-server-modules:cups
server-modules remove ojuny-server-modules:avahi
server-modules remove ojuny-server-modules:saned
server-modules remove ojuny-server-modules:scanservjs
```

Disable each page first and rebuild.

## Limits

- No page, factory or option path.
- No backup field.
- No Docker page dependency.
- `reinstall` and `remove` are refused for the bundle. Operate on the members.
