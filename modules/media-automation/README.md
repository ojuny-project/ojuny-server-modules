# Media automation

`media-automation` is a meta-module for `ojuny-modular-server`. It has no page,
factory or option path. Install and ensure install its members and their missing
dependencies.

## Required repositories

- `ojuny-server-modules`

## Members

- `media-stack`
- `jackett`
- `flaresolverr`
- `autobrr`
- `cross-seed`
- `recyclarr`
- `unpackerr`

Every member is a local module ID.

## Integration

The add-ons integrate with these optional media pages when they are present and
enabled:

- `media-downloads`
- `media-movies`
- `media-shows`
- `media-music`

## Install and enable

```console
server-modules ensure ojuny-server-modules:media-automation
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
server-modules remove ojuny-server-modules:unpackerr
```

Disable each page first and rebuild.

## Limits

- No page, factory or option path.
- No backup field.
- No Docker page dependency.
- `reinstall` and `remove` are refused for the bundle. Operate on the members.
- Shared download-client credentials stay on the media-downloads page.
