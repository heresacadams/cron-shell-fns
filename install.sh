#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
target_dir="${XDG_CONFIG_HOME:-$HOME/.config}/bashrc.d"
mkdir -p -- "$target_dir"

link_function="$target_dir/shell-functions.sh"
link_cron="$target_dir/cron-jobs.sh"

ln -sfn -- "$repo_dir/bashrc.d/functions.sh" "$link_function"
ln -sfn -- "$repo_dir/bashrc.d/cron_jobs.sh" "$link_cron"

printf 'linked %s\n' "$link_function"
printf 'linked %s\n' "$link_cron"

if ! grep -Fq 'bashrc.d/*.sh' "$HOME/.bashrc" 2>/dev/null; then
  printf '\nAdd this to ~/.bashrc if it is not there yet:\n'
  printf '  for f in ~/.config/bashrc.d/*.sh; do [ -r "$f" ] && . "$f"; done\n'
fi
