# Tandoor Recipes

`tandoor-recipes` is a service module for `ojuny-modular-server`. It runs the
Tandoor Recipes recipe manager and meal planner against the shared PostgreSQL
database.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `postgresql`

The dependency page is installed automatically. Tandoor uses the shared
PostgreSQL socket at `/run/postgresql` by default.

## Integration

- `mealie` is an alternative recipe manager.

## Install and enable

```console
server-modules install ojuny-server-modules:tandoor-recipes
```

Enable the module on the installed page and rebuild. Create the administrator
account on first login.

## Ports and DNS

- Web port: `8086`, internal name `tandoor.<server-hostname>.<domain>`,
  exposure `proxy` or `direct`.
- PostgreSQL port: `5432`.

## Data

- Application state: `/var/lib/tandoor-recipes`.
- Recipe media: `/var/lib/tandoor-recipes/media`.
- Database: `tandoor_recipes`, owned by the `tandoor_recipes` role.

## Secrets

No secret is stored in the page or the metadata. Local PostgreSQL socket
authentication is used, and user passwords are hashed in the Tandoor database.

## Remove

```console
server-modules remove ojuny-server-modules:tandoor-recipes
```

Disable the page first and rebuild. The database and state directory remain
until removed separately.

## Limits

- No backup field.
- No Docker page dependency.
- The shared PostgreSQL server must be enabled by the `postgresql` page.
