# ZeroTier One

`zerotierone` is a service module for `ojuny-modular-server`. It runs the
ZeroTier overlay network agent and its local controller API.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Integration

The module can be paired with `headscale` or `netbird` as alternative overlay
network services. No automatic wiring is required.

## Install and enable

```console
server-modules install ojuny-server-modules:zerotierone
```

Enable the module on the installed page and set the network IDs to join, then
rebuild.

## Ports and DNS

- Overlay transport and local controller port: `9993/udp`.
- The NixOS module opens UDP port `9993` and creates the `zt*` network
  interfaces. No web UI is registered with the dashboard, DNS or proxy.

## Data

ZeroTier identity and network state live in `/var/lib/zerotier-one`, owned by
the service.

## Secrets

The node identity and controller secrets are generated in
`/var/lib/zerotier-one` on first start. No secret is stored in the page,
metadata or Nix store.

## Remove

```console
server-modules remove ojuny-server-modules:zerotierone
```

Disable the page first and rebuild. Remove `/var/lib/zerotier-one` separately
when the node identity is no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- Netmasks and firewall rules for authorized networks are controlled outside
  this module by ZeroTier and the base network configuration.
