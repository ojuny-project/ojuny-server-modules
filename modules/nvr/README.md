# NVR stack

`nvr` is a meta-module for `ojuny-modular-server`. It has no page, factory or
option path. Install and ensure install its member pages and their missing
dependencies.

## Required repositories

- `ojuny-server-modules`

## Members

- `frigate`
- `go2rtc`
- `mosquitto`

Every member is a local module ID. The optional `home-assistant` integration can
consume Frigate camera events and MQTT topics.

## Install and enable

```console
server-modules ensure ojuny-server-modules:nvr
```

`install` on a meta-module runs the same ensure operation. It installs every
missing member page and every missing dependency, then leaves current member
pages untouched. Enable each member on its own page and rebuild.

## Ports and DNS

Every member page registers its own service. See the member README files.

## Data and secrets

Every member page owns its data paths and secrets.

## Remove

A meta-module has no page. Remove the member pages individually:

```console
server-modules remove ojuny-server-modules:frigate
```

Disable each page first and rebuild.

## Limits

- No page, factory or option path.
- No backup field.
- No Docker page dependency.
- `reinstall` and `remove` are refused for the bundle. Operate on the members.
