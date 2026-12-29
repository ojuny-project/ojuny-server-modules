# LocalAI

`local-ai` is a service module for `ojuny-modular-server`. It runs LocalAI as a
package-only local model inference API server.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None. Optional integrations include `ollama`, `open-webui`, and `librechat`.

## Install and enable

```console
server-modules install ojuny-server-modules:local-ai
```

Enable the module on the installed page and rebuild.

## Models

Place model files and model YAML definitions in `/var/lib/ojuny/local-ai/models`
or set `modelsDir` to another persistent directory. The service serves the
OpenAI-compatible API at `http://127.0.0.1:<port>/v1`.

## Ports and DNS

- Port: `8088`.
- Internal name: `local-ai.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.

## Data

- Configuration and state: `/var/lib/ojuny/local-ai`.
- Models: `/var/lib/ojuny/local-ai/models`.

## Secrets

No secret is stored in the page or metadata. Model files stay on the host and
are not copied into the Nix store.

## Remove

```console
server-modules remove ojuny-server-modules:local-ai
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- Model downloads and model definitions are managed separately from the flake.
