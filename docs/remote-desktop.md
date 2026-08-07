# Remote desktop

> [!NOTE]
> Remote desktop access was tested successfully with a regular lab account on August 6, 2026. Earlier reports that remote desktop could not be used are no longer current.

The server runs xrdp, but RDP is intentionally reachable only from the server itself. Access it through SSH:

```text
RDP client -> 127.0.0.1:13389 -> SSH tunnel -> server 127.0.0.1:3389 -> xrdp
```

Do not connect an RDP client directly to `142.244.63.221:3389`.

## Windows

Download both files from [`scripts/windows`](../scripts/windows):

- `connect-lab-rdp.cmd`
- `connect-lab-rdp.ps1`

Keep them in the same directory and double-click `connect-lab-rdp.cmd`. The launcher:

1. asks for the user's lab-server username;
2. starts the SSH tunnel;
3. waits for the local forwarded port;
4. opens Windows Remote Desktop; and
5. closes the tunnel when the RDP client exits.

The first SSH connection may ask for host-key confirmation. Compare the fingerprint with the one in the repository README.

At the xrdp login screen, choose **Xorg** and enter the same regular-user account. Never use the administrator account for a desktop session.

## macOS

Install an RDP client such as Windows App. In Terminal:

```bash
ssh -N -L 13389:127.0.0.1:3389 USERNAME@142.244.63.221
```

Leave that terminal open. In the RDP client, connect to:

```text
127.0.0.1:13389
```

Choose **Xorg** at the server login screen.

## Linux

Start the same SSH tunnel:

```bash
ssh -N -L 13389:127.0.0.1:3389 USERNAME@142.244.63.221
```

Then use Remmina or FreeRDP. Example:

```bash
xfreerdp /v:127.0.0.1:13389 /u:USERNAME /dynamic-resolution
```

## Manual tunnel on any platform

The helper in [`scripts/posix/open-rdp-tunnel.sh`](../scripts/posix/open-rdp-tunnel.sh) wraps the SSH command for macOS/Linux. It only opens the tunnel; the RDP client remains platform-specific.

To use another local port:

```bash
LAB_RDP_LOCAL_PORT=23389 ./open-rdp-tunnel.sh USERNAME
```

Connect the RDP client to `127.0.0.1:23389`.

## Session notes

- The Ubuntu 22.04 jellyfish wallpaper is expected.
- `Ctrl+Alt+T` opens a terminal. `whoami` confirms the account.
- A GNOME Keyring prompt expects the regular user's password, not the administrator password.
- The color-management authorization policy has been configured for remote sessions. Reconnect if an old prompt remains.
- `(base)` in a terminal indicates that Conda's base environment is active.
- Closing an RDP window may leave the Linux session running. Log out from Ubuntu when the session is no longer needed.

## Security model

SSH authenticates and encrypts the outer tunnel. xrdp is bound to loopback, so it is not exposed directly to the campus or public network. Do not alter the tunnel endpoint to expose port 3389.
