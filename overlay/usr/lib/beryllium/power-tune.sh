#!/usr/bin/env bash
set -euo pipefail

# Conservative SDM845 idle power tuning for Xiaomi Poco F1 (mitigates pmaports#3023 idle drain)

# 1. Use schedutil governor across all CPU frequency policies
for gov in /sys/devices/system/cpu/cpufreq/policy*/scaling_governor; do
  if [[ -w "${gov}" ]]; then
    avail_file="$(dirname "${gov}")/scaling_available_governors"
    if [[ -r "${avail_file}" ]] && grep -qw "schedutil" "${avail_file}"; then
      echo "schedutil" > "${gov}" 2>/dev/null || true
    fi
  fi
done

# 2. Reduce background disk writeback wakeups for lower idle draw
if [[ -w /proc/sys/vm/dirty_writeback_centisecs ]]; then
  echo 1500 > /proc/sys/vm/dirty_writeback_centisecs 2>/dev/null || true
fi
if [[ -w /proc/sys/vm/laptop_mode ]]; then
  echo 5 > /proc/sys/vm/laptop_mode 2>/dev/null || true
fi

# 3. Enable runtime power management on non-critical i2c/spi/platform buses (leave USB UDC untouched)
for ctrl in /sys/bus/i2c/devices/*/power/control /sys/bus/spi/devices/*/power/control; do
  if [[ -w "${ctrl}" ]]; then
    echo "auto" > "${ctrl}" 2>/dev/null || true
  fi
done

echo "beryllium-power-tune: Applied SDM845 schedutil + low-idle-drain tuning."
