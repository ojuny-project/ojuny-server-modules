# Ollama

`ollama` is a service module for `ojuny-modular-server`. It runs Ollama as a
local LLM runtime with an HTTP API and optional model preloading.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None. The optional `open-webui`, `librechat` and `local-ai` modules can use the
Ollama API when it is enabled.

## Install and enable

```console
server-modules install ojuny-server-modules:ollama
```

Enable the module on the installed page, optionally list models under `Models`
and rebuild. Listed models are pulled in the background after startup.

## Ports and DNS

- HTTP API port: `11434`.
- Exposure: `local` by default on loopback, `direct` on all interfaces, or
  `proxy` through the reverse proxy using `hostName` and optional `publicHost`.
- Health path: `/`.

## Data

- Models and runtime state: the default `/var/lib/ollama` directory and
  `/var/lib/ollama/models` model directory.

## Secrets

No secret is stored in the page or the metadata. Keep the API on loopback when
no authentication is configured, or place an authenticated reverse proxy in
front of it.

## Remove

```console
server-modules remove ojuny-server-modules:ollama
```

Disable the page first and rebuild. Remove `/var/lib/ollama` separately when
the downloaded models are no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- The module uses the default packaged Ollama build; GPU acceleration packages
  can be selected through the base NixOS Ollama options.
- Model pulls require network access on first start.
