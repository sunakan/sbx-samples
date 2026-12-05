#!/usr/bin/env bash
set -euo pipefail

sample_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
sandbox_name=sample-01
shell_kit='docker.io/sbx/shell:1.1.0'
sandbox_created=false

for dependency in sbx jq envsubst; do
  if ! command -v "$dependency" >/dev/null 2>&1; then
    printf 'error: %s command not found\n' "$dependency" >&2
    exit 1
  fi
done

rendered_readme="$(mktemp "$sample_dir/.README.md.XXXXXX")"
cleanup() {
  if [[ "$sandbox_created" == true ]]; then
    sbx rm "$sandbox_name" --force >/dev/null || true
  fi
  rm -f "$rendered_readme"
}
trap cleanup EXIT

# Only include the sandbox created for this example.
sandbox_list() {
  sbx ls --format json | jq --arg name "$sandbox_name" '[.[] | select(.name == $name)]'
}

output_block() {
  local language="$1" output="$2"
  output="${output//$HOME/<HOME>}"
  printf '```%s\n%s\n```\n\n' "$language" "$output"
}

before="$(sandbox_list)"
if [[ "$before" != '[]' ]]; then
  printf 'error: sandbox %s already exists\n' "$sandbox_name" >&2
  exit 1
fi
printf '[generate-readme] Creating %s\n' "$sandbox_name" >&2
created="$(sbx create --name "$sandbox_name" --cpus 1 --memory 1g "$shell_kit")"
sandbox_created=true
created_list="$(sandbox_list)"
inspected="$(sbx inspect "$sandbox_name" --format json)"
stopped="$(sbx stop "$sandbox_name" --format json)"
stopped_list="$(sandbox_list)"
removed="$(sbx rm "$sandbox_name" --force --format json)"
sandbox_created=false
removed_list="$(sandbox_list)"

SBX_BEFORE="$(output_block json "$before")"$'\n\n'
SBX_CREATED="$(output_block text "$created")"$'\n\n'"$(output_block json "$created_list")"$'\n\n'
SBX_INSPECT="$(output_block json "$inspected")"$'\n\n'
SBX_STOPPED="$(output_block json "$stopped")"$'\n\n'"$(output_block json "$stopped_list")"$'\n\n'
SBX_REMOVED="$(output_block json "$removed")"$'\n\n'"$(output_block json "$removed_list")"$'\n\n'
SBX_SHELL_KIT="$shell_kit"
export SBX_SHELL_KIT SBX_BEFORE SBX_CREATED SBX_INSPECT SBX_STOPPED SBX_REMOVED

envsubst '${SBX_SHELL_KIT} ${SBX_BEFORE} ${SBX_CREATED} ${SBX_INSPECT} ${SBX_STOPPED} ${SBX_REMOVED}' \
  < "$sample_dir/README.md.tmpl" > "$rendered_readme"
chmod 644 "$rendered_readme"
mv "$rendered_readme" "$sample_dir/README.md"

printf '[generate-readme] Generated %s/README.md\n' "$sample_dir" >&2
