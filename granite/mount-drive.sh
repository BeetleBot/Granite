#!/usr/bin/env bash
set -euo pipefail

remote=$1
mountpoint=$2
if ! command -v rclone >/dev/null; then
    printf '%s\n' 'Install rclone and configure the remote first.' >&2
    exit 1
fi
runtime_dir=${XDG_RUNTIME_DIR:-"${XDG_STATE_HOME:-"$HOME/.local/state"}"}
state_dir="$runtime_dir/granite"
umask 077
mkdir -p -- "$state_dir" "$mountpoint"
exec 9>"$state_dir/$3.lock"
flock -n 9 || exit 1
if mountpoint -q -- "$mountpoint"; then
    printf 'Already mounted at %s\n' "$mountpoint"
    exit 0
fi

rclone mount "$remote" "$mountpoint" --dir-cache-time 5m </dev/null >"$state_dir/$3.log" 2>&1 &
pid=$!
for ((attempt=0; attempt<50; attempt++)); do
    if mountpoint -q -- "$mountpoint"; then
        printf 'Mounted at %s\n' "$mountpoint"
        exit 0
    fi
    kill -0 "$pid" 2>/dev/null || break
    sleep 0.2
done
kill "$pid" 2>/dev/null || true
printf 'Mount failed. See %s\n' "$state_dir/$3.log" >&2
exit 1
