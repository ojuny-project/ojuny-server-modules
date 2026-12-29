# Klipper

`klipper` is a service module for `ojuny-modular-server`. It runs the Klipper
3D printer firmware host service and exposes its API socket for Moonraker.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None. Optional integrations include `moonraker`, `mainsail`, `fluidd`, and
`spoolman`.

## Install and enable

```console
server-modules install ojuny-server-modules:klipper
```

Enable the module on the installed page and rebuild.

## Ports and DNS

Klipper listens on no network port. It exposes `/run/klipper/api` for Moonraker
and `/run/klipper/tty` for the printer connection.

## Data

- Printer configuration and logs: `/var/lib/klipper`.
- Generated initial configuration: `/var/lib/klipper/printer.cfg`.

## Secrets

Klipper stores no application password. Restrict access to the API socket
through filesystem permissions and the web frontend.

## Printer configuration

Set `mcuSerial`, `mcuBaud`, `kinematics`, `maxVelocity`, and `maxAccel` on the
page. Add printer-specific stepper, heater, and fan sections with
`extraConfig` or edit `/var/lib/klipper/printer.cfg` through Mainsail or Fluidd
while `mutableConfig` is enabled.

## Remove

```console
server-modules remove ojuny-server-modules:klipper
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- Klipper firmware binaries are built separately with `klipper-genconf`; this
  module runs the host service only.
