#!/usr/bin/env bash
set -euo pipefail

sample_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../00-introduction-and-status" && pwd)"
template="${sample_dir}/README.md.tmpl"
output="${sample_dir}/README.md"

if ! command -v sbx >/dev/null 2>&1; then
  printf 'error: sbx command not found\n' >&2
  exit 1
fi

if ! command -v jq >/dev/null 2>&1; then
  printf 'error: jq command not found (install jq to validate diagnose output)\n' >&2
  exit 1
fi

command_output() {
  local output_var="$1"
  shift
  local status_var=""
  if [[ "$1" == "--status-var" ]]; then
    status_var="$2"
    shift 2
  fi
  local result status stderr_file stderr_output
  stderr_file="$(mktemp)"

  printf '[generate-readme] Running:' >&2
  printf ' %q' "$@" >&2
  printf '\n' >&2

  set +e
  result="$("$@" 2>"$stderr_file")"
  status=$?
  set -e
  stderr_output="$(cat "$stderr_file")"
  rm -f "$stderr_file"

  printf '[generate-readme] Finished:' >&2
  printf ' %q' "$@" >&2
  printf ' (exit %s)\n' "$status" >&2

  if [[ -n "$status_var" ]]; then
    printf -v "$status_var" '%s' "$status"
    if [[ -n "$stderr_output" ]]; then
      printf '[generate-readme] stderr from %s:\n%s\n' "$1" "$stderr_output" >&2
    fi
  elif (( status != 0 )); then
    result="$(printf 'Command exited with status %s.\n\n%s' "$status" "$result")"
    if [[ -n "$stderr_output" ]]; then
      result="$(printf '%s\n\n%s' "$result" "$stderr_output")"
    fi
  elif [[ -n "$stderr_output" ]]; then
    printf '[generate-readme] stderr from %s:\n%s\n' "$1" "$stderr_output" >&2
  fi

  printf -v "$output_var" '%s' "$result"
}

command_output SBX_VERSION_JSON sbx version --format json
command_output SBX_VERSION_YAML sbx version --format yaml
command_output SBX_HELP sbx --help
command_output SBX_DAEMON_STOP sbx daemon stop
command_output SBX_DAEMON_STOPPED_STATUS sbx daemon status --format json
command_output SBX_DAEMON_START sbx daemon start --detach
command_output SBX_DAEMON_STARTED_STATUS sbx daemon status --format json
command_output SBX_DIAGNOSE --status-var SBX_DIAGNOSE_STATUS sbx diagnose --format json
if (( SBX_DIAGNOSE_STATUS != 0 )) ||
  ! jq -e '.summary.warn == 0 and .summary.fail == 0' <<<"$SBX_DIAGNOSE" >/dev/null; then
  printf 'error: sbx diagnose must exit 0 and report zero warnings and failures (exit %s)\n%s\n' \
    "$SBX_DIAGNOSE_STATUS" "${SBX_DIAGNOSE//$HOME/<HOME>}" >&2
  exit 1
fi
command_output SBX_LS sbx ls --format json

# Hide values that change on every run while preserving the JSON structure.
SBX_DAEMON_START="$(sed -E 's/(PID )[0-9]+/\1*****/g' <<<"$SBX_DAEMON_START")"
SBX_DIAGNOSE="$(sed -E \
  -e 's/(PID )[0-9]+/\1*****/g' \
  -e 's/collected \([0-9]+ bytes\)/collected (***** bytes)/g' \
  -e '/"id": "disk-space"/,/^[[:space:]]*}/ s/([0-9]+(\.[0-9]+)?)(GiB)/*****\3/g' \
  <<<"$SBX_DIAGNOSE")"

SBX_DAEMON_STOPPED_STATUS="${SBX_DAEMON_STOPPED_STATUS//$HOME/<HOME>}"
SBX_DAEMON_START="${SBX_DAEMON_START//$HOME/<HOME>}"
SBX_DAEMON_STARTED_STATUS="${SBX_DAEMON_STARTED_STATUS//$HOME/<HOME>}"
SBX_DIAGNOSE="${SBX_DIAGNOSE//$HOME/<HOME>}"
SBX_LS="${SBX_LS//$HOME/<HOME>}"

export SBX_VERSION_JSON SBX_VERSION_YAML SBX_HELP SBX_DAEMON_STOP SBX_DAEMON_STOPPED_STATUS
export SBX_DAEMON_START SBX_DAEMON_STARTED_STATUS SBX_DIAGNOSE SBX_LS

if ! command -v envsubst >/dev/null 2>&1; then
  printf 'error: envsubst command not found (install gettext, e.g. brew install gettext)\n' >&2
  exit 1
fi

printf '[generate-readme] Rendering README template\n' >&2
envsubst '${SBX_VERSION_JSON} ${SBX_VERSION_YAML} ${SBX_HELP} ${SBX_DAEMON_STOP} ${SBX_DAEMON_STOPPED_STATUS} ${SBX_DAEMON_START} ${SBX_DAEMON_STARTED_STATUS} ${SBX_DIAGNOSE} ${SBX_LS}' \
  < "$template" > "$output"

printf '[generate-readme] Generated %s\n' "$output"
