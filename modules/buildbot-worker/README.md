# Buildbot worker

`buildbot-worker` is a service module for `ojuny-modular-server`. It runs a
Buildbot worker node that executes jobs for the shared Buildbot master.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `buildbot-master`

## Integrations

- `forgejo`
- `gitea`

## Install and enable

```console
server-modules install ojuny-server-modules:buildbot-worker
```

Enable the page, enable `buildbot-master`, and rebuild. By default the worker
connects to the local master over port `9989` and uses the master worker name
and password file.

## Ports and DNS

The worker connects outbound to the master's worker protocol port. It listens on
no public port and has no HTTP service or DNS record.

## Data

- Worker home and build directory: `/var/lib/ojuny/buildbot-worker` and
  `/var/lib/ojuny/buildbot-worker/worker`.

## Secrets

The worker reads the generated password file created by `buildbot-master`. The
password is never stored in the flake.

## Remove

```console
server-modules remove ojuny-server-modules:buildbot-worker
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- Requires the shared Buildbot master to be enabled.
