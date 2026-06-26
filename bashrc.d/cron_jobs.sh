# shellcheck shell=bash
# Cron entry helpers; all commands read from or write to the current crontab.

cron_job_list() {
  crontab -l 2>/dev/null || true
}

cron_line_valid() {
  if [[ $# -ne 1 ]]; then
    printf 'usage: cron_line_valid <line>\n' >&2
    return 2
  fi
  local line=$1
  if [[ $line =~ ^@(reboot|yearly|annually|monthly|weekly|daily|hourly|midnight)[[:space:]]+[^[:space:]].*$ ]]; then
    return 0
  fi
  [[ $line =~ ^([^[:space:]]+[[:space:]]+){4}[^[:space:]]+[[:space:]]+[^[:space:]].*$ ]]
}

cron_job_contains() {
  if [[ $# -ne 1 ]]; then
    printf 'usage: cron_job_contains <line>\n' >&2
    return 2
  fi
  cron_job_list | grep -Fqx -- "$1"
}

cron_job_install() {
  if [[ $# -ne 1 ]]; then
    printf 'usage: cron_job_install <line>\n' >&2
    return 2
  fi
  if ! cron_line_valid "$1"; then
    printf 'invalid cron line: %s\n' "$1" >&2
    return 2
  fi
  if cron_job_contains "$1"; then
    return 0
  fi
  { cron_job_list; printf '%s\n' "$1"; } | crontab -
}

cron_job_remove() {
  if [[ $# -ne 1 ]]; then
    printf 'usage: cron_job_remove <line>\n' >&2
    return 2
  fi
  cron_job_list | grep -Fvx -- "$1" | crontab -
}

cron_job_backup() {
  if [[ $# -ne 1 ]]; then
    printf 'usage: cron_job_backup <file>\n' >&2
    return 2
  fi
  cron_job_list > "$1"
}

cron_job_restore() {
  if [[ $# -ne 1 ]]; then
    printf 'usage: cron_job_restore <file>\n' >&2
    return 2
  fi
  if [[ ! -f $1 ]]; then
    printf 'missing crontab file: %s\n' "$1" >&2
    return 1
  fi
  crontab "$1"
}
