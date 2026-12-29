#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
unit_dir="${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user"

if [[ ! -x /usr/bin/thinkutils ]]; then
  printf 'ThinkUtils is not installed at /usr/bin/thinkutils.\n' >&2
  exit 1
fi

mkdir -p "$unit_dir"
cp "$script_dir/../thinkutils.service" "$unit_dir/thinkutils.service"
systemctl --user daemon-reload
systemctl --user enable thinkutils.service
printf 'ThinkUtils will start at the next graphical login.\n'
