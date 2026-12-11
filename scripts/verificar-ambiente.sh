#!/usr/bin/env bash
printf '=== DISTRIBUIÇÃO ===\n'
cat /etc/os-release
printf '\n=== KERNEL ===\n'; uname -r
printf '\n=== FERRAMENTAS ===\n'
for c in git java javac gcc g++ python3 node npm code htop btop strace gdb; do
 if command -v "$c" >/dev/null 2>&1; then printf '%s: %s\n' "$c" "$(command -v "$c")"; else printf '%s: ausente\n' "$c"; fi
done
printf '\n=== VERSÕES ===\n'
for c in git java javac gcc g++ python3 node npm; do
 if command -v "$c" >/dev/null 2>&1; then "$c" --version 2>&1 | head -n 1; fi
done
printf '\n=== RECURSOS ===\n'; free -h; df -h /; lsblk -f
