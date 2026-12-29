# Smart home

`smart-home` is a meta-module for `ojuny-modular-server`. It has no page,
factory or option path. Install and ensure install its member pages and their
missing dependencies.

## Required repositories

- `ojuny-server-modules`

## Members

- `home-assistant`
- `mosquitto`
- `zigbee2mqtt`
- `zwave-js-ui`
- `matter-server`
- `esphome`
- `node-red`

## Optional integration

The following pages integrate with the smart-home stack but are not installed
as members:

- `frigate`
- `go2rtc`
- `homebridge`
- `evcc`
- `ebusd`

## Install and enable

```console
server-modules ensure ojuny-server-modules:smart-home
```

`install` on a meta-module runs the same ensure operation. It installs every
missing member page and every missing dependency, then leaves current member
pages untouched. Enable each member on its own page and rebuild.

## Ports and DNS

Every member page registers its own services. See the member README files.

## Data and secrets

Every member page owns its data paths and secrets.

## Remove

A meta-module has no page. Remove the member pages individually:

```console
server-modules remove ojuny-server-modules:node-red
```

Disable each page first and rebuild.

## Limits

- No page, factory or option path.
- No backup field.
- No Docker page dependency.
