# Alerting stack bundle

`alerting` is a meta-module for `ojuny-modular-server`. It has no page, factory
or option path. Install and ensure install its member pages and their missing
dependencies.

## Required repositories

- `ojuny-server-modules`

## Members

- `alertmanager`
- `karma`

## Integrations

- `monitoring`
- `ntfy-sh`
- `gotify`

## Install and enable

```console
server-modules ensure ojuny-server-modules:alerting
```

`install` on a meta-module runs the same ensure operation. It installs every
missing member page and every missing dependency, then leaves current member
pages untouched. Enable each member on its own page and rebuild.

## Data and secrets

Every member page owns its data paths and secrets.

## Remove

A meta-module has no page. Remove the member pages individually:

```console
server-modules remove ojuny-server-modules:alertmanager
server-modules remove ojuny-server-modules:karma
```

Disable each page first and rebuild.

## Limits

- No page, factory or option path.
- No backup field.
- No Docker page dependency.
