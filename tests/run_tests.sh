#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=../bashrc.d/functions.sh
source "$repo_root/bashrc.d/functions.sh"
# shellcheck source=../bashrc.d/cron_jobs.sh
source "$repo_root/bashrc.d/cron_jobs.sh"

tmp_dir="$(mktemp -d)"
trap 'rm -rf "$tmp_dir"' EXIT
passed=0
failed=0

assert_eq() {
  local name=$1
  local expected=$2
  local actual=$3
  if [[ $expected == "$actual" ]]; then
    printf 'ok %s\n' "$name"
    passed=$((passed + 1))
  else
    printf 'not ok %s\n' "$name" >&2
    printf '  expected: %s\n' "$expected" >&2
    printf '  actual:   %s\n' "$actual" >&2
    failed=$((failed + 1))
  fi
}

assert_ok() {
  local name=$1
  shift
  if "$@"; then
    printf 'ok %s\n' "$name"
    passed=$((passed + 1))
  else
    printf 'not ok %s\n' "$name" >&2
    failed=$((failed + 1))
  fi
}

assert_fails() {
  local name=$1
  shift
  if "$@"; then
    printf 'not ok %s\n' "$name" >&2
    failed=$((failed + 1))
  else
    printf 'ok %s\n' "$name"
    passed=$((passed + 1))
  fi
}

assert_eq "mkcd creates and enters path" "$tmp_dir/work" "$(mkcd "$tmp_dir/work" && pwd)"
assert_ok "ensure_dir accepts existing directory" ensure_dir "$tmp_dir/work"
assert_fails "ensure_dir rejects missing argument" ensure_dir

printf 'hello' > "$tmp_dir/note.txt"
assert_eq "file_size_bytes counts bytes" "5" "$(file_size_bytes "$tmp_dir/note.txt")"
assert_ok "is_larger_than passes above limit" is_larger_than "$tmp_dir/note.txt" 4
assert_fails "is_larger_than rejects below limit" is_larger_than "$tmp_dir/note.txt" 5
assert_fails "is_larger_than rejects non-numeric limit" is_larger_than "$tmp_dir/note.txt" many
assert_eq "human_size renders bytes" "900B" "$(human_size 900)"
assert_eq "human_size renders kilobytes" "2K" "$(human_size 2048)"
assert_eq "human_size renders megabytes" "1M" "$(human_size 1048576)"
mkdir -p "$tmp_dir/other"
assert_ok "path_is_under accepts child path" path_is_under "$tmp_dir/work" "$tmp_dir"
assert_fails "path_is_under rejects sibling path" path_is_under "$tmp_dir/other" "$tmp_dir/work"

assert_ok "cron_line_valid accepts five fields" cron_line_valid "15 2 * * * /bin/true"
assert_ok "cron_line_valid accepts macros" cron_line_valid "@daily /bin/true"
assert_fails "cron_line_valid rejects short line" cron_line_valid "not a cron line"
assert_fails "cron_line_valid rejects empty command" cron_line_valid "15 2 * * * "

python3 -m json.tool "$repo_root/config/cron-jobs.json" >/dev/null
assert_eq "json config parses" "0" "$?"

printf '\n%d passed, %d failed\n' "$passed" "$failed"
if (( failed > 0 )); then
  exit 1
fi
