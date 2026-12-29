# Buildbot master

`buildbot-master` is a service module for `ojuny-modular-server`. It runs the
Buildbot CI controller with a PostgreSQL database, web UI and worker protocol
endpoint.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `postgresql`

## Integrations

- `forgejo`
- `gitea`

## Install and enable

```console
server-modules install ojuny-server-modules:buildbot-master
```

Enable the page, enable the shared PostgreSQL page, and rebuild. The default
builder clones `repository` on `branch` and runs `build_command` on a worker.

## Ports and DNS

- Web/API port: `8010`.
- Worker protocol port: `9989`.
- Internal name: `buildbot.<server-hostname>.<domain>`.
- Exposure: `proxy` by default or `direct`.

## Data

- Buildbot master directory: `/home/buildbot/master`.
- Worker password file: `/var/lib/ojuny/buildbot/worker-password`.
- Database: `buildbot` in the shared PostgreSQL instance.

## Secrets

`ojuny-buildbot-secrets.service` generates the shared worker password file with
group-readable permissions. No plain worker password is stored in the flake or
the generated configuration.

## Remove

```console
server-modules remove ojuny-server-modules:buildbot-master
```

Disable the page first and rebuild. Remove `buildbot-worker` pages first.

## Limits

- No backup field.
- No Docker page dependency.
- The default builder is a single Nix flake check; custom factories can be
  configured through the provider options.
