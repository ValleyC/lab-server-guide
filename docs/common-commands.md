# Common commands

This is a compact reference, not a substitute for checking a command's manual page (`man COMMAND`) before using unfamiliar options.

## Identity and system

```bash
whoami                         # current account
id                             # UID and group memberships
hostname                       # server name
date                           # server time
uptime                         # load average and uptime
cat /etc/os-release            # operating-system release
```

## Files and navigation

```bash
pwd                            # current directory
ls -lah                        # detailed listing, including hidden files
cd ~/project                   # change directory
mkdir -p results/run-001       # create nested directories
cp -a source destination       # copy while preserving metadata
mv old-name new-name           # move or rename
du -sh PATH                    # total size of a path
du -h --max-depth=1 PATH | sort -h
```

Before `rm`, resolve the path with `pwd`, `realpath PATH`, and `ls`. Deleted server files generally do not go to a desktop recycle bin.

## Find and search

```bash
find . -type f -name '*.py'
grep -RIn --exclude-dir=.git 'search text' .
find . -type f -size +10G -printf '%s %p\n' | sort -n
```

## Storage

```bash
df -h ~ /media/Data            # filesystem capacity
findmnt /media/Data            # mount source and options
du -sh ~/* 2>/dev/null | sort -h
```

`df` reports filesystem capacity; `du` reports space used by visible files under a path. They answer different questions.

## Processes and jobs

```bash
ps -u "$USER" -f               # your processes
ps -eo user,pid,%cpu,%mem,etime,cmd --sort=-%cpu | head
jobs -l                        # jobs started by this shell
kill PID                       # request graceful termination
tail -f FILE.log               # follow a log
```

Only signal processes you own. Inspect a PID before acting: `ps -fp PID`.

## GPU

```bash
nvidia-smi
watch -n 2 nvidia-smi
nvidia-smi --query-compute-apps=pid,process_name,used_memory --format=csv
```

## Permissions

```bash
stat -c '%A %a %U:%G %n' PATH
namei -l /full/path/to/file
getfacl PATH
chmod 700 PRIVATE_DIRECTORY
chmod 600 PRIVATE_FILE
```

See [Storage and permissions](storage-and-permissions.md) before changing modes or ACLs.

## Network checks

```bash
ss -lnt                         # listening TCP sockets visible to you
ssh -v jie-lab                  # verbose SSH diagnosis
```

Remote desktop is intentionally not exposed as a public TCP service; use its SSH tunnel.

## Archives and checksums

```bash
tar -czf archive.tar.gz DIRECTORY
tar -xzf archive.tar.gz
sha256sum FILE
```

Check the archive destination has sufficient space before packing a large dataset.

## Git

```bash
git status
git diff
git log --oneline --decorate -n 10
git switch -c descriptive-branch
git add PATH
git commit
```

Never commit passwords, tokens, SSH private keys, environment files containing secrets, or sensitive datasets. If a secret is committed, removing the line in a later commit is not sufficient; report it so the credential can be revoked and history can be handled safely.
