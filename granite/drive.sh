#!/usr/bin/env bash
exec bash "$(dirname -- "${BASH_SOURCE[0]}")/mount-drive.sh" \
    "${GRANITE_WORK_REMOTE:-work:}" "${GRANITE_WORK_MOUNT:-"$HOME/drive"}" work
