#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/.."

scratch="$(mktemp -d)"
trap 'rm -rf "$scratch"' EXIT
export HOME="$scratch" XDG_DATA_HOME="$scratch/data" XDG_CONFIG_HOME="$scratch/config" XDG_CACHE_HOME="$scratch/cache"
check_godot() {
  local output="$scratch/${log_name:-output}"
  godot --headless --path . "$@" > "$output" 2>&1 || { cat "$output"; exit 1; }
  cat "$output"
  if grep -Eq 'SCRIPT ERROR:|ERROR:' "$output"; then exit 1; fi
}
check_godot --import
check_godot --script res://tests/smoke.gd
check_godot --script res://tests/handling.gd
check_godot --script res://tests/timing.gd
mkdir "$scratch/records"
log_name=slow check_godot --script res://tests/concurrent_records.gd -- "$scratch/records" slow &
slow=$!
status=0
(log_name=fast check_godot --script res://tests/concurrent_records.gd -- "$scratch/records" fast) || status=$?
wait "$slow" || status=$?
if [ "$status" -ne 0 ]; then exit "$status"; fi
check_godot --quit-after 3
echo "accept: ok"
