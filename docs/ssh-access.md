# SSH access

## Direct connection

OpenSSH is available in current Windows, macOS, and Linux environments:

```bash
ssh USERNAME@142.244.63.221
```

On first connection, verify the ED25519 fingerprint before accepting it:

```text
SHA256:kiCGXITxBmFlUtyAEsxdLH9jSSSBa1McELyjoq/Thd0
```

The shell prompt may look like:

```text
(base) username@jie-han-lab-admin:~$
```

- `(base)` is the active Conda environment.
- `username` is the logged-in account.
- `jie-han-lab-admin` is the server hostname; it does not imply administrator access.

Verify identity explicitly:

```bash
whoami
id
printf '%s\n' "$HOME"
```

## Recommended SSH client configuration

Add this entry to `~/.ssh/config` on macOS/Linux or `%USERPROFILE%\.ssh\config` on Windows:

```sshconfig
Host lab-server
    HostName 142.244.63.221
    User USERNAME
    IdentityFile ~/.ssh/id_ed25519
    ServerAliveInterval 60
    ServerAliveCountMax 3
    IdentitiesOnly yes
```

Then connect with:

```bash
ssh lab-server
```

If an account still uses password authentication, either remove `IdentityFile` and `IdentitiesOnly` or set up a key first.

## SSH keys

Generate a dedicated Ed25519 key on the client:

```bash
ssh-keygen -t ed25519 -a 100 -C "USERNAME-lab-server"
```

On macOS/Linux, install the public key with:

```bash
ssh-copy-id USERNAME@142.244.63.221
```

If `ssh-copy-id` is unavailable, send the `.pub` file to the lab administrator through an approved channel. Never send the private key.

Protect local key material:

```bash
chmod 700 ~/.ssh
chmod 600 ~/.ssh/id_ed25519
chmod 644 ~/.ssh/id_ed25519.pub
```

## VS Code Remote SSH

Install Visual Studio Code and the **Remote - SSH** extension, then connect to `lab-server` from the Remote Explorer or command palette. Open a project under `/home/USERNAME` rather than copying it through the desktop session.

VS Code installs its remote server under the user's home directory. Monitor home-space consumption if many extensions or server versions accumulate.

Official reference: [VS Code Remote Development using SSH](https://code.visualstudio.com/docs/remote/ssh).

## Useful SSH patterns

Run one command without opening an interactive shell:

```bash
ssh lab-server 'nvidia-smi'
```

Forward a development service bound to port 8888 on the server:

```bash
ssh -N -L 8888:127.0.0.1:8888 lab-server
```

Bind forwarded ports to `127.0.0.1`, not `0.0.0.0`, unless there is a reviewed reason to expose them to the local network.

OpenSSH reference: [ssh_config(5)](https://man.openbsd.org/ssh_config).
