# Storage and permissions

## Storage layout

| Path | Filesystem | Intended use | Privacy model |
|---|---|---|---|
| `/home/USERNAME` | ext4 | Source code, environments, credentials, private work | User-owned home directory |
| `/media/Data` | NTFS | Large datasets, shared artifacts, capacity-heavy results | Shared volume with Linux permissions enabled |

The Windows OS partition is separate and is not mounted for regular users. `/media/Data` is the large NTFS data partition, not the Windows system partition.

Check current capacity rather than relying on a historical number:

```bash
df -h /home /media/Data
```

## Choosing a location

Prefer `/home/USERNAME` for:

- Git repositories and active source trees;
- SSH keys, tokens, and application credentials;
- Conda environments and Python virtual environments;
- private or sensitive research material; and
- workloads with many small files.

Prefer `/media/Data` for:

- large datasets;
- checkpoints and model outputs;
- shared project assets; and
- files that may also need Windows access.

NTFS does not provide the same Linux-native permission semantics and performance characteristics as ext4. Administrators can access both locations.

## Create a private directory on Data

Folder names do not create privacy. A leading dot only hides a name from ordinary listings.

Create a user-owned directory with owner-only access:

```bash
mkdir -m 700 "/media/Data/$USER"
```

If the path already exists, inspect it before changing anything:

```bash
stat -c '%A %U:%G %n' "/media/Data/$USER"
```

The private form is:

```text
drwx------ username:username /media/Data/username
```

If an existing directory is owned by another account or by `root`, contact the administrator rather than applying recursive permission changes.

## Permission notation

Each octal digit represents owner, group, and everyone else. `4` is read, `2` is write, and `1` is directory traversal/execute.

| Mode | Typical meaning |
|---|---|
| `700` | Owner only |
| `750` | Owner full access; group can read/traverse |
| `755` | Owner full access; everyone can read/traverse |
| `770` | Owner and group full access |
| `775` | Owner/group write; everyone can read/traverse |

For directories, read permits listing names, write permits creating/removing entries, and execute permits traversal. Access also depends on every parent directory in the path.

Inspect the full path:

```bash
namei -l /media/Data/project/path
```

Inspect ACLs when available:

```bash
getfacl -p /media/Data/project/path
```

## Shared project directories

Do not solve collaboration by applying `chmod -R 777`. Ask the administrator to create or assign a project group, then use group ownership, setgid directories, and a group-appropriate umask.

## Safe cleanup

Find large top-level directories in your home:

```bash
du -xh --max-depth=1 "$HOME" 2>/dev/null | sort -h
```

Find files larger than 10 GiB:

```bash
find "$HOME" -xdev -type f -size +10G -printf '%s %p\n' | sort -n
```

Review paths before deletion. Avoid recursive operations on shared or unfamiliar directories.
