# shellcheck shell=bash
# Directory and file helpers for interactive shells.

mkcd() {
  if [[ $# -ne 1 ]]; then
    printf 'usage: mkcd <directory>\n' >&2
    return 2
  fi
  mkdir -p -- "$1" && cd -- "$1"
}

ensure_dir() {
  if [[ $# -ne 1 ]]; then
    printf 'usage: ensure_dir <directory>\n' >&2
    return 2
  fi
  [[ -d $1 ]] || mkdir -p -- "$1"
}

file_size_bytes() {
  if [[ $# -ne 1 ]]; then
    printf 'usage: file_size_bytes <file>\n' >&2
    return 2
  fi
  if [[ ! -f $1 ]]; then
    printf 'not a regular file: %s\n' "$1" >&2
    return 1
  fi
  wc -c < "$1" | tr -d '[:space:]'
}

is_larger_than() {
  if [[ $# -ne 2 ]]; then
    printf 'usage: is_larger_than <file> <bytes>\n' >&2
    return 2
  fi
  if [[ ! $2 =~ ^[0-9]+$ ]]; then
    printf 'byte limit must be a number: %s\n' "$2" >&2
    return 2
  fi
  local size
  size=$(file_size_bytes "$1") || return 2
  (( size > $2 ))
}

human_size() {
  if [[ $# -ne 1 || ! $1 =~ ^[0-9]+$ ]]; then
    printf 'usage: human_size <bytes>\n' >&2
    return 2
  fi
  local bytes=$1
  if (( bytes < 1024 )); then
    printf '%sB\n' "$bytes"
  elif (( bytes < 1048576 )); then
    printf '%dK\n' "$((bytes / 1024))"
  else
    printf '%dM\n' "$((bytes / 1048576))"
  fi
}

path_is_under() {
  if [[ $# -ne 2 ]]; then
    printf 'usage: path_is_under <path> <parent>\n' >&2
    return 2
  fi
  local path parent
  path=$(cd -- "$1" 2>/dev/null && pwd -P) || return 1
  parent=$(cd -- "$2" 2>/dev/null && pwd -P) || return 1
  if [[ $parent == / ]]; then
    [[ $path == /* ]]
  else
    [[ $path == "$parent" || $path == "$parent"/* ]]
  fi
}
