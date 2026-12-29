# Wyoming Satellite

`wyoming-satellite` is a service module for `ojuny-modular-server`. It runs the
server-side Wyoming satellite endpoint that captures microphone audio and
connects to local voice assistant services.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Integration

- `wyoming-piper`: text-to-speech companion.
- `wyoming-faster-whisper`: speech-to-text companion.
- `wyoming-openwakeword`: wake word detection companion.
- `home-assistant`: Assist pipeline endpoint.

## Install and enable

```console
server-modules install ojuny-server-modules:wyoming-satellite
```

Enable the module on the installed page and rebuild. Configure the microphone
and sound commands for the host audio devices.

## Ports and DNS

- Wyoming protocol port: `10700`.
- Bind address: `127.0.0.1` by default. Set `bind_address` to `0.0.0.0` when
  other hosts need access.
- The module registers a TCP service with `expose = "local"` and no dashboard
  link.

## Data

- Satellite home directory for the default system user:
  `/var/lib/wyoming-satellite`.
- Audio wake and done sounds are read from the configured WAV paths.

## Secrets

No secret is stored in the page, metadata or Nix store.

## Remove

```console
server-modules remove ojuny-server-modules:wyoming-satellite
```

Disable the page first and rebuild. Remove `/var/lib/wyoming-satellite`
separately when it is no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- The service needs access to the host audio devices; the default system user
  is added to the `audio` group and device sandboxing is relaxed for audio
  capture and playback.
