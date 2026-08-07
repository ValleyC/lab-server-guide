# Troubleshooting

Start with the narrowest relevant check and capture the exact error text. Redact credentials, private keys, tokens, and sensitive paths before sharing logs.

## SSH times out

1. Confirm the host is `142.244.63.221` and the port is `22`.
2. Confirm the client network can reach the university/lab network; connect the required VPN if applicable.
3. Test with `ssh -v USERNAME@142.244.63.221` and retain the last relevant lines.
4. Ask whether another lab member can connect. This distinguishes a client/network issue from a server outage.

## SSH reports `Permission denied`

- Confirm the username: `ssh USERNAME@142.244.63.221`.
- If using a key, inspect which identities the client offers with `ssh -v`.
- On macOS/Linux, a private key normally needs mode `600`: `chmod 600 ~/.ssh/id_ed25519`.
- Do not repeatedly guess passwords. Contact an administrator for account recovery.

## SSH host key warning

The expected ED25519 fingerprint is:

```text
SHA256:kiCGXITxBmFlUtyAEsxdLH9jSSSBa1McELyjoq/Thd0
```

If the presented fingerprint differs, stop. Do not delete the saved key merely to suppress the warning. Confirm any deliberate server reinstallation or key rotation with a lab administrator through a separate channel.

## RDP cannot connect directly

This is expected: xrdp listens only on the server's loopback interface. Open the SSH tunnel first, then connect the RDP client to `127.0.0.1:13389`. See [Remote desktop](remote-desktop.md).

## The local RDP port is already in use

Close an older tunnel or choose another local port:

```bash
ssh -N -L 13390:127.0.0.1:3389 USERNAME@142.244.63.221
```

Then connect the RDP client to `127.0.0.1:13390`.

On Windows PowerShell, inspect the default port with:

```powershell
Get-NetTCPConnection -LocalPort 13389 -ErrorAction SilentlyContinue
```

## Desktop shows only the jellyfish wallpaper

That is the standard Ubuntu GNOME background, not evidence of the wrong account. Press the Super/Windows key and type `Terminal`, or right-click the desktop and choose **Open in Terminal** if present. Verify the session with:

```bash
whoami
hostname
echo "$HOME"
```

## "Login keyring did not unlock"

The desktop keyring is separate from administrator privileges. Enter your regular server-account password. The prompt can occur when the keyring password and login password became different, or when the desktop session did not pass the login secret to the keyring. It is not asking for the administrator password.

If the prompt repeats in a fresh session after your user password succeeds, report it rather than sharing either password.

## "Authentication is required to create a color managed device"

The server policy has been adjusted for remote desktop sessions. If the prompt returns, note the time, account, and whether it appeared immediately after login; then report it. Do not enter an administrator password supplied by another person.

## `/media/Data` is missing

```bash
findmnt /media/Data
df -h /media/Data
ls -ld /media/Data
```

If `findmnt` returns nothing, stop writing to that path: an ordinary directory may be masking the missing mount. Report the condition to an administrator.

## Permission denied on a file or directory

Inspect every component of the path:

```bash
namei -l /full/path/to/item
stat -c '%A %a %U:%G %n' /full/path/to/item
getfacl /full/path/to/item
```

The restrictive component may be a parent directory. Do not work around it with `chmod -R 777`; ask the owner or administrator for the smallest appropriate access change.

## No space left on device

```bash
df -h ~ /media/Data
du -h --max-depth=1 ~ | sort -h
```

Delete or archive only data you own. Remember that open-but-deleted files can continue consuming space until the owning process exits; an administrator can investigate if `df` and `du` differ substantially.

## GPU is busy or unavailable

```bash
nvidia-smi
nvidia-smi --query-compute-apps=pid,process_name,used_memory --format=csv
```

Map listed PIDs with `ps -o user,pid,etime,cmd -p PID`. Coordinate with the process owner. If `nvidia-smi` itself fails, capture its complete output and report it; do not reset the GPU or replace drivers.

## What to include in a support report

- Your username and client operating system.
- Whether the failure affects SSH, RDP, storage, GPU, or a specific application.
- Exact time including timezone.
- Exact command and sanitized error output.
- Whether it previously worked and what changed.
- Results of the relevant checks above.
