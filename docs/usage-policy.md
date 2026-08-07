# Shared-server usage policy

This repository documents the working conventions for the lab server. Lab-specific data governance or university policy takes precedence where it is stricter.

## Accounts and access

- Use only your assigned account; do not share credentials or SSH private keys.
- Do not use another member's account to bypass a permission or configuration problem.
- Regular research work should not require administrator access.
- Administrators must not distribute the administrator password as a convenience.
- Lock or disconnect unattended remote desktop sessions.

## System changes

Lab members must not independently:

- reboot or shut down the server;
- install or replace kernel, GPU driver, network, SSH, RDP, firewall, mount, or authentication components;
- change system-wide permissions or ownership;
- expose new network services or public ports;
- disable security controls.

Request a system change through the repository issue tracker. Include the technical requirement, version constraints, expected users, reproducibility impact, and a rollback consideration.

## Power controls

Power-off, reboot, suspend, and hibernate requests from unprivileged desktop sessions are denied by server policy. This protects other users' processes from an accidental click in GNOME or xrdp.

For planned maintenance, an administrator must coordinate the downtime and run the appropriate command through `sudo` from a terminal. Do not attempt to bypass the policy, hold the chassis power button, or interrupt AC power.

Short presses of the chassis power, reboot, suspend, and hibernate controls are configured to be ignored after the next scheduled reboot. A hardware-enforced long press cannot be intercepted by Ubuntu.

## Compute coordination

The server has one GPU and no job scheduler. Before a long GPU run:

- inspect current use with `nvidia-smi`;
- coordinate with the lab through the agreed scheduling channel;
- identify your job through an informative command, log path, or shared note;
- avoid monopolizing CPU, memory, GPU, or I/O when others are working;
- checkpoint work that cannot be cheaply repeated.

Never terminate another member's process. Escalate abandoned or harmful jobs to an administrator.

## Storage

- Keep active code and environment definitions in your home or project space.
- Place large datasets and artifacts in an intentionally named directory under `/media/Data`.
- Make private directories mode `700`; use group-managed directories for intentional collaboration.
- Check permissions rather than inferring privacy from a directory name.
- Remove obsolete caches, temporary files, duplicate datasets, and unneeded checkpoints.
- Do not delete or reorganize another member's data.
- Do not assume server storage is a backup. Maintain an approved independent copy of irreplaceable data.

## Security and research data

- Do not commit passwords, tokens, private keys, or sensitive datasets to Git.
- Use SSH tunneling for RDP; do not ask for port 3389 to be exposed publicly.
- Verify unexpected SSH host-key changes before reconnecting.
- Follow applicable IRB, sponsor, export-control, and university requirements for research data.
- Report suspected credential exposure, unauthorized access, malware, or data loss privately and promptly.

See [SECURITY.md](../SECURITY.md) for the reporting procedure.
