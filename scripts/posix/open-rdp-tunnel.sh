#!/usr/bin/env bash
set -euo pipefail

server="${LAB_SERVER:-142.244.63.221}"
local_port="${LAB_RDP_LOCAL_PORT:-13389}"
username="${1:-}"

if [[ -z "$username" ]]; then
  read -r -p "Lab server username: " username
fi

if [[ ! "$username" =~ ^[A-Za-z_][A-Za-z0-9_-]*$ ]]; then
  printf 'Username contains unsupported characters.\n' >&2
  exit 2
fi

if [[ ! "$local_port" =~ ^[0-9]+$ ]] || ((local_port < 1024 || local_port > 65535)); then
  printf 'LAB_RDP_LOCAL_PORT must be an integer from 1024 to 65535.\n' >&2
  exit 2
fi

printf 'Opening the tunnel on 127.0.0.1:%s. Keep this terminal open.\n' "$local_port"
printf 'Then connect an RDP client to 127.0.0.1:%s.\n' "$local_port"

exec ssh \
  -o ExitOnForwardFailure=yes \
  -o ServerAliveInterval=30 \
  -o ServerAliveCountMax=3 \
  -N \
  -L "${local_port}:127.0.0.1:3389" \
  "${username}@${server}"
