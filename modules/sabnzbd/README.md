# SABnzbd

`sabnzbd` is a service module for `ojuny-modular-server`. It runs the SABnzbd
Usenet download client with its web UI.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Integrations

- `media-stack`
- `media-downloads`
- `readarr`

## Install and enable

```console
server-modules install ojuny-server-modules:sabnzbd
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Web UI port: `8082`.
- Internal name: `sabnzbd.<server-hostname>.<domain>`.
- Exposure: `proxy` by default or `direct`.

## Data

- State directory: `/var/lib/sabnzbd`.
- The service user joins the shared `media` group for library and download
  folder access.
- Download and complete directories are configured in the SABnzbd web UI.

## Secrets

Usenet provider credentials and API keys are configured in the SABnzbd web UI
and kept in its state configuration. No secret is stored in the flake.

## Remove

```console
server-modules remove ojuny-server-modules:sabnzbd
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- Usenet servers and categories are not seeded from Nix options.
