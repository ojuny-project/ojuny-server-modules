# Wyoming Faster-Whisper

`wyoming-faster-whisper` is a service module for `ojuny-modular-server`. It runs
the Wyoming speech-to-text server backed by Faster-Whisper for Home Assistant
Assist.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Integration

- `home-assistant`: point the Wyoming integration at the configured host and
  port.
- `wyoming-satellite`: satellites send captured audio to this service.
- `wyoming-piper`: text-to-speech companion for Assist.

## Install and enable

```console
server-modules install ojuny-server-modules:wyoming-faster-whisper
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Wyoming protocol port: `10300`.
- Bind address: `127.0.0.1` by default. Set `bind_address` to `0.0.0.0` when
  other hosts need access.
- The module registers a TCP service with `expose = "local"` and no dashboard
  link.

## Data

The model cache and downloaded models live under
`/var/lib/wyoming/faster-whisper`, owned by the dynamic service user.

## Secrets

No secret is stored in the page, metadata or Nix store.

## Remove

```console
server-modules remove ojuny-server-modules:wyoming-faster-whisper
```

Disable the page first and rebuild. Remove `/var/lib/wyoming/faster-whisper`
separately when cached models are no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- CUDA inference requires a compatible NVIDIA driver and device access.
