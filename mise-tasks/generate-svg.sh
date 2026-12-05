#!/usr/bin/env bash
set -euo pipefail

root_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "[generate-svg] Rendering assets/server-client.d2"
d2 "$root_dir/assets/server-client.d2" "$root_dir/assets/server-client.svg"
echo "[generate-svg] Rendering assets/pull-sbx-kit.d2"
d2 "$root_dir/assets/pull-sbx-kit.d2" "$root_dir/assets/pull-sbx-kit.svg"
echo "[generate-svg] Done"
