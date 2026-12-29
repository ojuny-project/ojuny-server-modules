# GitLab

`gitlab` is a service module for `ojuny-modular-server`. It runs a full GitLab
server with PostgreSQL, Redis, integrated CI and repository features behind the
core proxy.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `postgresql`
- `redis`

Dependency pages are installed automatically. GitLab provisions its PostgreSQL
database and role and starts its own Redis server socket.

## Integration

- `gitlab-runner`: optional CI runner.
- `any-of(garage, rustfs, seaweedfs)`: optional S3-compatible object storage.

## Install and enable

```console
server-modules install ojuny-server-modules:gitlab
```

Enable the module on the installed page and rebuild. The initial root password
is written to `/var/lib/ojuny/gitlab/secrets/initial_root_password`.

## Ports and DNS

- Web port: `8097` (loopback Nginx frontend to GitLab Workhorse).
- Internal name: `gitlab.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.

## Data

- GitLab state, repositories, uploads and logs: `/var/lib/ojuny/gitlab/state`.
- Generated secrets and initial root password: `/var/lib/ojuny/gitlab/secrets`.
- PostgreSQL database: `gitlab`, owned by role `gitlab`.

## Secrets

`ojuny-gitlab-secrets.service` generates the Rails secret key base, database
key base, OTP key base, OIDC signing key, Active Record encryption keys and
initial root password on first start. The database uses local socket peer
authentication. No secret is stored in the page or metadata.

## Remove

```console
server-modules remove ojuny-server-modules:gitlab
```

Disable the page first and rebuild. Remove the state directory, secrets
directory and database separately when they are no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- GitLab is resource-intensive; size the host accordingly.
- Container registry, Pages and object storage are not enabled by this module.
