#!/usr/bin/env bash
exec bash "$(dirname -- "${BASH_SOURCE[0]}")/mount-drive.sh" \
    "${GRANITE_BACKUP_REMOTE:-backup:}" "${GRANITE_BACKUP_MOUNT:-"$HOME/backup"}" backup
