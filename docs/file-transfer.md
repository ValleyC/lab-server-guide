# File transfer

Use SSH-based tools for code, datasets, results, and checkpoints. The examples assume the `jie-lab` alias from [SSH access](ssh-access.md); replace it with `USERNAME@142.244.63.221` if the alias is not configured.

## `scp`

Upload a file:

```bash
scp ./results.csv jie-lab:~/project/results.csv
```

Upload a directory recursively:

```bash
scp -r ./project jie-lab:~/
```

Download a result directory:

```bash
scp -r jie-lab:~/project/results ./results
```

These commands also work in current Windows PowerShell when the OpenSSH client is installed.

## `rsync`

For large or repeated transfers, `rsync` sends only changes and can retain partial files:

```bash
rsync -avh --partial --progress ./dataset/ jie-lab:~/Data/dataset/
rsync -avh --partial --progress jie-lab:~/project/results/ ./results/
```

A trailing slash means "contents of this directory." Without it, the directory itself is copied. Preview destructive synchronization options such as `--delete` with `--dry-run`; do not use them casually on shared storage.

Native Windows does not include `rsync` by default. Use WSL, Git Bash with an rsync installation, or `scp`.

## SFTP

For an interactive session:

```bash
sftp jie-lab
sftp> put local-file.dat
sftp> get remote-file.dat
sftp> exit
```

Graphical SFTP clients can use the same host, port 22, username, and SSH key as the terminal connection.

## VS Code

The Remote - SSH extension edits files through the server connection without copying the entire project locally. Follow [SSH access](ssh-access.md#vs-code-remote-ssh) for setup. Source-control actions then occur on the server, so verify the active Git identity before committing.

## Integrity checks

For important datasets, calculate a checksum before and after transfer:

```bash
sha256sum large-file.tar.zst
```

On Windows PowerShell:

```powershell
Get-FileHash .\large-file.tar.zst -Algorithm SHA256
```

## Paths, quoting, and data handling

- Quote paths containing spaces: `scp "./my result.csv" 'jie-lab:~/my project/'`.
- Transfer into a directory you own; verify permissions after moving data into shared locations.
- Do not place credentials in command-line URLs or scripts.
- Use approved storage and transfer procedures for sensitive or regulated research data.
- Prefer SSH tools over RDP clipboard or drive redirection for multi-gigabyte transfers.
