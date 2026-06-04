# MikroTik Home Network Hardening

> VLAN-segmented home lab on RB750Gr3 (hEX) with CFTV/IoT isolation and security hardening.

| | |
|---|---|
| **Stack** | MikroTik RouterOS (`.rsc` exports) |
| **Visibility** | Public |
| **Type** | Network design / personal infrastructure |

## Overview

Documentation and RouterOS configuration exports for a residential network: multiple VLANs (LAN, cameras, IoT, emergency management), dual-WAN readiness, and WiFi SSID mapping via trunk to PoE access points.

## Features

- **VLAN segmentation** — separate SSIDs and ports for LAN, CFTV, IoT
- **Hardening** — firewall and service restrictions (see exports)
- **Topology diagrams** — ASCII layout in this README
- **Versioned exports** — original vs final `.rsc` snapshots for rollback comparison

## Prerequisites

- MikroTik RB750Gr3 or compatible device
- Basic RouterOS knowledge
- Optional: PoE switch + EAP access points (as in topology)

## Quick start

1. Review `export-final-2026-03-27.rsc` (or latest `*.rsc`) before applying.
2. Backup current config: `/export file=backup-before-import`.
3. Import in lab or maintenance window; validate VLANs and DHCP per segment.
4. Compare with `export-original-2026-03-26.rsc` for diff of hardening changes.

## Configuration

| File | Description |
|------|-------------|
| `hex-home.rsc` / `hex-simple.rsc` | Variant configs |
| `rb750gr3-vlan-final.rsc` | VLAN-focused layout |
| `export-*.rsc` | Full exports (dated) |
| `backup-pos-pppoe.backup` | Binary backup snapshot |

**Review all firewall rules and admin access** after import — defaults in exports reflect a specific home environment.

## Topology (summary)

```
[WAN] ── ether1 ── RB750Gr3 ── ether3 (trunk) ── PoE APs (VLANs 10/30/40)
                      ├── ether4 → CFTV wired (VLAN 20)
                      └── ether5 → emergency management (VLAN 99)
```

See the full ASCII diagram in commit history or extend this README locally.

## Project layout

```
mikrotik-hardening/
├── README.md
├── export-original-2026-03-26.rsc
├── export-final-2026-03-27.rsc
├── hex-home.rsc
└── ...
```

## Security & data handling

- Exports may contain interface names, IP plans, or MAC references from a private network — review before sharing forks publicly.
- Change default passwords and disable unused services after import.

## Related projects

- [giovanni-portfolio](https://github.com/GiovanniLatorre/giovanni-portfolio)

## License

MIT License — see [LICENSE](LICENSE).
