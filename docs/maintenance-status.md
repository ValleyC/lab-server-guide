# Maintenance status

Last verified: August 6, 2026.

This page records infrastructure changes that affect normal lab usage. It intentionally excludes credentials and other secrets.

## Resolved

### Remote desktop is available

Remote desktop was previously considered unavailable because exposing RDP through the network firewall was unsuccessful. It now works without exposing TCP port 3389:

```text
RDP client -> 127.0.0.1:13389 -> SSH tunnel -> server 127.0.0.1:3389 -> xrdp
```

- xrdp listens only on `127.0.0.1:3389` on the server.
- Access is carried inside the existing authenticated SSH connection.
- Regular-user login with the **Xorg** session has been confirmed.
- The xrdp service-account TLS permission problem was corrected.
- The recurring GNOME color-management authorization prompt was corrected.
- A GNOME Keyring prompt, if shown, expects the regular user's password—not an administrator password.

Use the Windows launcher or manual tunnel described in [Remote desktop](remote-desktop.md).

### Data storage mounts automatically

The large NTFS data partition is persistently mounted at `/media/Data`; an administrator no longer needs to visit the server and click the drive in the desktop after a restart.

The mount uses Linux permission enforcement with `default_permissions` and `allow_other`. Folder names do not determine privacy. Members requiring an owner-only directory should follow [Storage and permissions](storage-and-permissions.md).

The Linux-native `/home` filesystem remains separate and uses ext4.

### SSH protection

Fail2ban is active for SSH to reduce repeated password-guessing attacks. This does not replace strong passwords, SSH keys, or responsible credential handling.

### Accidental shutdown protection

Unprivileged GUI sessions are denied authorization to halt, power off, reboot, suspend, or hibernate the server. Planned power actions must be performed by an administrator through `sudo` after coordinating with active users.

A systemd-logind configuration also ignores ordinary chassis power, reboot, suspend, and hibernate button events. It will become active at the next scheduled reboot; the running login manager was not restarted while other users had active sessions.

## Pending on-site firmware setting

The server is a Dell Precision 7920 Tower. At the next coordinated on-site maintenance window, enter firmware setup with `F2`, then set:

- **Power Management → AC Recovery → Power On**
- **Power Management → Block Sleep → Enabled**

The current Ubuntu/Dell firmware interface does not expose a reliable remote write path for these settings. Do not attempt an unverified firmware-token write.

`AC Recovery → Power On` starts the machine after electricity is lost and later restored. It does not immediately restart a machine that was intentionally shut down while AC remained present. Wake-on-LAN or a scheduled firmware start would be separate recovery mechanisms.

Do not test AC recovery by interrupting power to a running system. Schedule a controlled test after all users have saved their work and the server has shut down cleanly.
