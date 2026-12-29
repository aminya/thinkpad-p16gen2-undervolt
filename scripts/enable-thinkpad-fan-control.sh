#!/usr/bin/env bash
set -euo pipefail

config=/etc/modprobe.d/thinkpad-fan-control.conf
options=$(modprobe -c)
found_enabled=false

while IFS= read -r line; do
  [[ $line =~ ^options[[:space:]]+thinkpad_acpi[[:space:]] ]] || continue
  for option in $line; do
    case "$option" in
      fan_control=1|fan_control=Y|fan_control=y) found_enabled=true ;;
      fan_control=*)
        printf 'Conflicting thinkpad_acpi option: %s\n' "$option" >&2
        printf 'Resolve the existing configuration before running this script.\n' >&2
        exit 1
        ;;
    esac
  done
done <<< "$options"

if [[ $found_enabled == true ]]; then
  printf 'thinkpad_acpi fan_control=1 is already configured.\n'
  exit 0
fi

if [[ -e $config ]]; then
  printf 'Refusing to overwrite existing file: %s\n' "$config" >&2
  exit 1
fi

printf 'options thinkpad_acpi fan_control=1\n' | sudo tee "$config" > /dev/null
printf 'Configured fan control in %s. Reboot to apply.\n' "$config"
printf 'If thinkpad_acpi is loaded from the initramfs, rebuild it before rebooting.\n'
