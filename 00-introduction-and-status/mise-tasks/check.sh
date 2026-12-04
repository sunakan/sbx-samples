#!/usr/bin/env bash
set -euo pipefail

fail() {
  printf '[check] FAIL: %s\n' "$*" >&2
  exit 1
}

run_command() {
  printf '[check] Running:' >&2
  printf ' %q' "$@" >&2
  printf '\n' >&2

  if "$@" >/dev/null; then
    printf '[check] PASS\n' >&2
  else
    local status=$?
    fail "command exited with status ${status}: $*"
  fi
}

json_check() {
  local description="$1"
  local filter="$2"
  shift 2
  local output status stderr_file stderr_output
  stderr_file="$(mktemp)"

  printf '[check] Running:' >&2
  printf ' %q' "$@" >&2
  printf '\n' >&2

  if output="$("$@" 2>"$stderr_file")"; then
    :
  else
    status=$?
    stderr_output="$(cat "$stderr_file")"
    rm -f "$stderr_file"
    printf '%s\n' "$output" >&2
    printf '%s\n' "$stderr_output" >&2
    fail "command exited with status ${status}: $*"
  fi

  stderr_output="$(cat "$stderr_file")"
  rm -f "$stderr_file"
  if [[ -n "$stderr_output" ]]; then
    printf '[check] stderr from %s:\n%s\n' "$1" "$stderr_output" >&2
  fi

  if ! jq -e "$filter" <<<"$output" >/dev/null; then
    printf '%s\n' "$output" >&2
    fail "unexpected JSON from $*: ${description}"
  fi

  printf '[check] PASS: %s\n' "$description" >&2
  printf '%s' "$output"
}

if ! command -v sbx >/dev/null 2>&1; then
  fail 'sbx command not found'
fi

if ! command -v jq >/dev/null 2>&1; then
  fail 'jq command not found (install jq to validate JSON output)'
fi

run_command sbx --help
run_command sbx version --format yaml

run_command sbx daemon stop
json_check 'daemon is stopped' \
  '.status == "stopped"' \
  sbx daemon status --format json >/dev/null

run_command sbx daemon start --detach
json_check 'daemon is running' \
  '.status == "running"' \
  sbx daemon status --format json >/dev/null

version_json="$(json_check 'client/server versions and revisions match' \
  '.client.version != null and .client.revision != null and .server.state == "running" and .server.version == .client.version and .server.revision == .client.revision' \
  sbx version --format json)"

json_check 'all applicable diagnose checks pass (skip is allowed)' \
  '.summary.fail == 0 and .summary.warn == 0 and ([.checks[].status] | all(. == "pass" or . == "skip"))' \
  sbx diagnose --format json >/dev/null

json_check 'sandbox list is a JSON array' \
  'type == "array"' \
  sbx ls --format json >/dev/null

printf '[check] All checks passed. sbx client version: %s\n' \
  "$(jq -r '.client.version' <<<"$version_json")"
