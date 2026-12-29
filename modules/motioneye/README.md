# motionEye

`motioneye` is a service module for `ojuny-modular-server`. It runs motionEye as
a camera web UI and motion recorder using the packaged motion and ffmpeg
packages.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None. The optional `go2rtc` and `frigate` modules can provide camera streams
alongside motionEye.

## Install and enable

```console
server-modules install ojuny-server-modules:motioneye
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Web UI port: `8765`.
- Internal name: `motioneye.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.

motionEye listens on loopback in proxy mode and trusts `X-Forwarded-For` from
`127.0.0.1` for its login rate limiting.

## Data

- Configuration, logs and media: the default `/var/lib/motioneye` state
  directory plus `mediaPath`, defaulting to
  `/var/lib/ojuny/motioneye/media`.
- The motionEye configuration file is generated at
  `/etc/motioneye/motioneye.conf`.

## Secrets

motionEye keeps its web login credentials in its own configuration directory.
No password is stored in the page or the metadata.

## Remove

```console
server-modules remove ojuny-server-modules:motioneye
```

Disable the page first and rebuild. Remove the state and media directories
separately when they are no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- Camera devices must be passed through to the host; the module does not create
  video devices.
