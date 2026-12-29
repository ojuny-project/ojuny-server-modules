# Wyoming OpenWakeWord

`wyoming-openwakeword` is a service module for `ojuny-modular-server`. It runs
the Wyoming wake word detection service backed by OpenWakeWord for Home
Assistant Assist.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Integration

- `home-assistant`: point the Wyoming integration at the configured host and
  port.
- `wyoming-satellite`: satellites use this service for wake word detection.
- `wyoming-faster-whisper` and `wyoming-piper`: speech-to-text and
  text-to-speech companions.

## Install and enable

```console
server-modules install ojuny-server-modules:wyoming-openwakeword
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Wyoming protocol port: `10400`.
- Bind address: `127.0.0.1` by default. Set `bind_address` to `0.0.0.0` when
  other hosts need access.
- The module registers a TCP service with `expose = "local"` and no dashboard
  link.

## Data

Custom wake word model directories are read from the paths listed in
`customModelsDirectories`. The service runtime directory is ephemeral.

## Secrets

No secret is stored in the page, metadata or Nix store.

## Remove

```console
server-modules remove ojuny-server-modules:wyoming-openwakeword
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- Only directories containing `*.tflite` models can be preloaded.
