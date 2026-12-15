#!/usr/bin/env bash
set -euo pipefail

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
source "$repo/deploy.sh"

if [[ ! -d $transaction ]]; then
    printf '%s\n' 'No recorded Granite installation. Existing configurations are preserved.'
    exit 0
fi
exec 9>"$config_home/.granite.lock"
flock -n 9 || exit 1
restore_installation
printf '%s\n' 'Granite removed and backed-up configurations restored.'
