# Jenkins

`jenkins` is a service module for `ojuny-modular-server`. It runs Jenkins as a
local Java CI server with Git and Nix available to build jobs.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None. Optional integrations include `forgejo` and `gitea`.

## Install and enable

```console
server-modules install ojuny-server-modules:jenkins
```

Enable the module on the installed page and rebuild. Complete the initial
administrator setup through the Jenkins web interface.

## Ports and DNS

- Port: `8087`.
- Internal name: `jenkins.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.

## Data

- Jenkins home and jobs: `/var/lib/ojuny/jenkins`.

## Secrets

No secret is stored in the page or metadata. Jenkins credentials and the
administrator account live in its home directory.

## Remove

```console
server-modules remove ojuny-server-modules:jenkins
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- Forgejo and Gitea connections are configured in Jenkins with the Git plugin.
