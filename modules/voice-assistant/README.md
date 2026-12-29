# Voice assistant stack bundle

`voice-assistant` is a meta-module for `ojuny-modular-server`. It has no page,
factory or option path. Install and ensure install its member pages and their
missing dependencies.

## Required repositories

- `ojuny-server-modules`

## Members

- `wyoming-piper`
- `wyoming-faster-whisper`
- `wyoming-openwakeword`
- `wyoming-satellite`

Every member is a local module ID.

## Integration

- `home-assistant`: connect the Wyoming services to the Home Assistant Assist
  pipeline.

## Install and enable

```console
server-modules ensure ojuny-server-modules:voice-assistant
```

`install` on a meta-module runs the same ensure operation. It installs every
missing member page and every missing dependency, then leaves current member
pages untouched. Enable each member on its own page and rebuild.

## Ports and DNS

Every member page registers its own local TCP service:

- Piper text-to-speech: `10200`.
- Faster-Whisper speech-to-text: `10300`.
- OpenWakeWord wake word detection: `10400`.
- Wyoming satellite endpoint: `10700`.

## Data and secrets

Every member page owns its data paths and secrets. Model caches live under
`/var/lib/wyoming`.

## Remove

A meta-module has no page. Remove the member pages individually:

```console
server-modules remove ojuny-server-modules:wyoming-piper
```

Disable each page first and rebuild.

## Limits

- No page, factory or option path.
- No backup field.
- No Docker page dependency.
- `reinstall` and `remove` are refused for the bundle. Operate on the members.
