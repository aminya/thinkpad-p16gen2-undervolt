#!/usr/bin/env bash
set -euo pipefail

choices=/sys/firmware/acpi/platform_profile_choices
profile=/sys/firmware/acpi/platform_profile

if [[ ! -r "$choices" ]] || ! tr ' ' '\n' < "$choices" | grep -Fxq performance; then
  printf 'The performance platform profile is not available.\n' >&2
  exit 1
fi

printf 'performance\n' | sudo tee "$profile" > /dev/null
printf 'Platform profile: '
cat "$profile"
