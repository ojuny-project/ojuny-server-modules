# go2rtc

`go2rtc` is a service module for `ojuny-modular-server`. It runs the go2rtc
camera stream gateway for RTSP, WebRTC and related camera protocols.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Install and enable

```console
server-modules install ojuny-server-modules:go2rtc
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- API and WebRTC port: `1984`.
- Internal name: `go2rtc.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.

Set `streams` to a map of stream names to go2rtc source URLs or lists of
source URLs. RTSP clients may also need the default RTSP port `8554` reachable
on the host.

## Data

go2rtc keeps no persistent application database. Runtime state is managed by
its systemd unit.

## Secrets

Camera credentials can appear in stream source URLs. Keep secrets in a local
override or secret file outside the flake; do not put them in a page or in
`metadata.json`.

## Remove

```console
server-modules remove ojuny-server-modules:go2rtc
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- Optional Frigate and Home Assistant integration is not configured
  automatically.
