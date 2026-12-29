#!/usr/bin/env bash
set -euo pipefail

paths=(
  /sys/module/thinkpad_acpi/parameters/fan_control
  /sys/firmware/acpi/platform_profile_choices
  /sys/firmware/acpi/platform_profile
  /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor
  /sys/devices/system/cpu/cpu0/cpufreq/energy_performance_preference
  /sys/devices/system/cpu/intel_pstate/max_perf_pct
)

for path in "${paths[@]}"; do
  printf '%s: ' "$path"
  if [[ -r "$path" ]]; then
    cat "$path"
  else
    printf 'unavailable\n'
  fi
done
