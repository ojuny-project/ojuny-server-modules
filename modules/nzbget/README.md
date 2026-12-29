# NZBGet

`nzbget` is a service module for `ojuny-modular-server`. It runs NZBGet as a
Usenet download client with its web UI behind the base proxy.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None. The optional `media-stack` and `media-downloads` modules can share the
download root and connect NZBGet to the media automation stack.

## Install and enable

```console
server-modules install ojuny-server-modules:nzbget
```

Enable the module on the installed page and rebuild. Set the news server
credentials and download categories in the NZBGet web UI.

## Ports and DNS

- Web UI port: `6789`.
- Internal name: `nzbget.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.

NZBGet listens on loopback in proxy mode.

## Data

- Configuration: `/var/lib/nzbget/nzbget.conf`.
- Download root: `downloadDir`, defaulting to `/var/lib/ojuny/nzbget`, with
  `completed` and `incomplete` subdirectories.

## Secrets

The NZBGet web UI password and news server credentials are stored in
`/var/lib/nzbget/nzbget.conf` after you change them in the web UI. The default
template credentials should be changed on first use. No secret is stored in the
flake.

## Remove

```console
server-modules remove ojuny-server-modules:nzbget
```

Disable the page first and rebuild. Remove `/var/lib/nzbget` and the download
directory separately when they are no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- News server accounts and categories are configured in the web UI, not in the
  Nix page.
