# GPU and long-running jobs

The server currently has one NVIDIA RTX A6000 with approximately 48 GB of GPU memory. There is no batch scheduler, so GPU and CPU contention must be coordinated among lab members.

## Inspect GPU state

```bash
nvidia-smi
watch -n 2 nvidia-smi
```

For a compact process view:

```bash
nvidia-smi --query-compute-apps=pid,process_name,used_memory \
  --format=csv,noheader,nounits
```

Map a process ID to its owner and command:

```bash
ps -o user,pid,etime,%cpu,%mem,cmd -p PID
```

Do not stop or signal another user's process. Contact its owner, or a lab administrator if the owner cannot be identified.

## Run an experiment visibly

For an interactive test:

```bash
conda activate myproject
python train.py
```

Check GPU allocation from another terminal with `nvidia-smi`. Since there is one GPU, `CUDA_VISIBLE_DEVICES=0` merely makes the allocation explicit:

```bash
CUDA_VISIBLE_DEVICES=0 python train.py
```

## Run after disconnecting

`tmux` and `screen` are not currently part of the standard installation. For a non-interactive job, use `nohup`, redirect both output streams, and save its PID:

```bash
mkdir -p logs
nohup python train.py > logs/train-$(date +%F-%H%M%S).log 2>&1 &
echo $! > train.pid
disown
```

Inspect it later:

```bash
ps -fp "$(cat train.pid)"
tail -f logs/train-*.log
```

Stop your own job gracefully first:

```bash
kill "$(cat train.pid)"
```

Use `kill -9` only when a process you own does not respond to a normal termination signal. A saved PID can eventually be reused by another process, so inspect it with `ps` before signaling it.

## Good shared-server practice

- Announce long or memory-intensive GPU runs in the lab's coordination channel.
- Check GPU ownership before starting a large experiment.
- Set CPU worker counts deliberately; do not assume all cores are available.
- Write logs and checkpoints so interrupted work can resume.
- Remove obsolete checkpoints and caches when storage is constrained.
- Report reproducible driver or hardware failures; do not attempt system-level repair.

To inspect CPU and memory pressure:

```bash
uptime
free -h
ps -eo user,pid,%cpu,%mem,etime,cmd --sort=-%cpu | head -n 20
```
