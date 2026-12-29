# Wyoming Piper

`wyoming-piper` is a service module for `ojuny-modular-server`. It runs the
Wyoming text-to-speech service backed by Piper for Home Assistant Assist.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Integration

- `home-assistant`: point the Wyoming integration at the configured host and
  port.
- `wyoming-satellite`: satellites play speech synthesized by this service.
- `wyoming-faster-whisper` and `wyoming-openwakeword`: speech-to-text and wake
  word companions.

## Install and enable

```console
server-modules install ojuny-server-modules:wyoming-piper
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Wyoming protocol port: `10200`.
- Bind address: `127.0.0.1` by default. Set `bind_address` to `0.0.0.0` when
  other hosts need access.
- The module registers a TCP service with `expose = "local"` and no dashboard
  link.

## Data

Piper voices and downloaded models live under `/var/lib/wyoming/piper`, owned
by the dynamic service user.

## Secrets

No secret is stored in the page, metadata or Nix store.

## Remove

```console
server-modules remove ojuny-server-modules:wyoming-piper
```

Disable the page first and rebuild. Remove `/var/lib/wyoming/piper` separately
when cached voices are no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- The voice name must be available to the Piper package or a local voice path.
