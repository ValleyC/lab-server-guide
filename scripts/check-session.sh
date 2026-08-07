#!/usr/bin/env bash
set -u

printf 'Account:  '
whoami
printf 'Host:     '
hostname
printf 'Home:     %s\n' "$HOME"
printf 'Time:     '
date --iso-8601=seconds

printf '\nSystem load\n'
uptime

printf '\nStorage\n'
df -h "$HOME" /media/Data 2>&1

printf '\nData mount\n'
findmnt /media/Data 2>&1 || printf '/media/Data is not mounted.\n'

printf '\nGPU\n'
if command -v nvidia-smi >/dev/null 2>&1; then
  nvidia-smi --query-gpu=name,driver_version,memory.total,memory.used,utilization.gpu \
    --format=csv,noheader
else
  printf 'nvidia-smi is not available in this shell.\n'
fi
