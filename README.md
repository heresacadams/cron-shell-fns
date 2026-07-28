# cron-shell-fns

Small Bash helpers for safe directory creation, quick navigation, file size checks, and cron entry bookkeeping. The entry point is a `.bashrc` snippet; there is no daemon, no network access, and no package install step.

## Quick start

```bash
git clone https://github.com/heresacadams/cron-shell-fns.git
cd cron-shell-fns
./install.sh
source ~/.config/bashrc.d/shell-functions.sh
source ~/.config/bashrc.d/cron-jobs.sh
```

To try the helpers without installing:

```bash
source bashrc.d/functions.sh
source bashrc.d/cron_jobs.sh
```

## Function reference

| Function | Arguments | Purpose |
| --- | --- | --- |
| `mkcd` | `directory` | Creates a directory and changes into it. |
| `ensure_dir` | `directory` | Creates a directory only when missing. |
| `file_size_bytes` | `file` | Prints the byte count of a regular file. |
| `is_larger_than` | `file bytes` | Returns success when the file is larger than the limit. |
| `human_size` | `bytes` | Formats a byte count as B, K, or M. |
| `path_is_under` | `path parent` | Checks whether a path resolves inside a parent directory. |
| `cron_line_valid` | `line` | Checks a five-field or `@daily`-style cron line. |
| `cron_job_contains` | `line` | Reports whether the current crontab contains an exact line. |
| `cron_job_install` | `line` | Appends a validated line to the current crontab. |
| `cron_job_remove` | `line` | Removes exact matching lines from the current crontab. |
| `cron_job_backup` | `file` | Writes the current crontab to a file. |
| `cron_job_restore` | `file` | Replaces the current crontab from a file. |

## Environment

| Variable | Default | Purpose |
| --- | --- | --- |
| `XDG_CONFIG_HOME` | `$HOME/.config` | Base directory used by `install.sh` for links. |
| `HOME` | current user home | Used by the install script and sample config paths. |

## Exit codes

| Code | Meaning |
| --- | --- |
| `0` | Success. |
| `1` | File or path check failed. |
| `2` | Missing argument, invalid byte limit, or invalid cron line. |

## Sample session

```bash
$ mkcd /tmp/demo/logs
$ pwd
/tmp/demo/logs
$ printf 'hello' > note.txt
$ file_size_bytes note.txt
5
$ is_larger_than note.txt 10; echo $?
1
$ cron_line_valid '15 2 * * * /bin/true'; echo $?
0
```

## Configuration

`config/cron-jobs.json` is a sample inventory for cron jobs. It is plain JSON and can be checked with `python3 -m json.tool config/cron-jobs.json`.

## Tests

```bash
./tests/run_tests.sh
```

The test script uses temporary directories and does not modify the current crontab.
