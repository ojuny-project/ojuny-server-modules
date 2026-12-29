# Open WebUI

`open-webui` is a service module for `ojuny-modular-server`. It runs Open WebUI
as a browser interface for Ollama and compatible LLM APIs.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `ollama`

The dependency page is installed automatically. Open WebUI connects to the local
Ollama API on loopback by default. The optional `librechat` and `local-ai`
modules can share the same model backend.

## Install and enable

```console
server-modules install ojuny-server-modules:open-webui
```

Enable Ollama first, then enable this page and rebuild. Create the first
administrator account in the web UI.

## Ports and DNS

- HTTP port: `3080`.
- Internal name: `open-webui.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.
- Health endpoint: `/health`.

## Data

- Application data, uploads and vector database: the default
  `/var/lib/open-webui` state directory.
- Generated session secret: `/var/lib/ojuny/open-webui/webui.env`.

## Secrets

`ojuny-open-webui-secrets.service` generates `WEBUI_SECRET_KEY` with mode
`0600` when the file is missing. Account passwords are stored in Open WebUI's
own database. No secret is stored in the flake.

## Remove

```console
server-modules remove ojuny-server-modules:open-webui
```

Disable the page first and rebuild. Remove `/var/lib/open-webui` separately
when the data is no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- Model list and GPU configuration come from the `ollama` module.
