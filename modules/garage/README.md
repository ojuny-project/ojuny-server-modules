# Garage

`garage` is a service module for `ojuny-modular-server`. It runs the Garage
S3-compatible object store as a shared storage backend for other modules.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Integration

- `immich`, `ente`, `outline`, `paperless`, `attic`, `backrest`,
  `nextcloud`: optional clients using Garage as S3 storage.

## Install and enable

```console
server-modules install ojuny-server-modules:garage
```

Enable the module on the installed page and rebuild. After the first start,
assign the single-node layout and create S3 keys with the `garage` CLI:

```console
garage status
garage layout assign -z garage -c 100G <node-id>
garage layout apply --version 1
garage key create app
garage bucket create app
garage bucket allow --read --write --owner app --key app
```

## Ports and DNS

- S3 API port: `3900`.
- Admin API port: `3903` on loopback.
- RPC port: `3901` on loopback for a single node.
- Exposure: `local` by default, or `proxy`/`direct`.
- Internal name: `garage.<server-hostname>.<domain>`.

## Data

- Garage metadata and object data: `/var/lib/garage`.
- Generated RPC secret and admin token: `/var/lib/ojuny/garage/garage.env`.

## Secrets

`ojuny-garage-secrets.service` generates `GARAGE_RPC_SECRET` and
`GARAGE_ADMIN_TOKEN` on first start. S3 access keys are created with the
`garage` CLI and are not stored in the flake.

## Remove

```console
server-modules remove ojuny-server-modules:garage
```

Disable the page first and rebuild. Remove `/var/lib/garage` separately when
the object data is no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- Only a single-node Garage layout is prepared by default.
- Clients still need their bucket and credentials configured.
